# 06.02 The "Destroy-and-Recreate" Trap & Schema ForceNew Traps 💥⚠️

> **"The number one cause of unintended production outages caused by Terraform is failing to recognize the `ForceNew` destructive replacement indicator (`-/+`) in a `terraform plan` output."**

---

## 1. How to Read Terraform Plan Symbols Like a Senior Engineer

In `terraform plan`, symbols indicate the exact CRUD action planned:

| Symbol in Plan | Technical Meaning | Danger Level | API Calls Dispatched |
| :---: | :--- | :---: | :--- |
| `+` | **Create**: Resource does not exist; will be created. | 🟢 Low | `HTTP POST` |
| `~` | **Update in-place**: Mutable attributes modified; physical ID preserved. | 🟡 Medium | `HTTP PATCH` / `PUT` |
| `-` | **Destroy**: Resource will be deleted from cloud. | 🔴 High | `HTTP DELETE` |
| `-/+` or `+/-` | **Replace**: **DESTROY AND RECREATE** | 🚨 **EXTREME** | `HTTP DELETE` followed by `HTTP POST` |

---

## 2. Anatomy of a Destructive Plan Output

```text
Terraform will perform the following actions:

  # aws_instance.api_server must be replaced
-/+ resource "aws_instance" "api_server" {
      ~ ami                  = "ami-0123456789" -> "ami-0987654321" # forces replacement
      ~ id                   = "i-0a1b2c3d4e5f6g7h8" -> (known after apply)
      ~ private_ip           = "10.0.1.50" -> (known after apply)
        instance_type        = "t3.medium"
        # (12 unchanged attributes hidden)
    }

Plan: 1 to add, 0 to change, 1 to destroy.
```

### Notice the Words: `# forces replacement`
When the provider schema marks an attribute as `ForceNew: true`, modifying it in HCL forces Core to plan a total teardown of the physical resource.

---

## 3. Real-World Immutable Attributes Across Major Providers

| Resource | Argument That Triggers `ForceNew` Destruction | Business Impact |
| :--- | :--- | :--- |
| `aws_subnet` | `cidr_block` | Deletes entire subnet; crashes all VMs & databases in that subnet. |
| `aws_db_instance` | `kms_key_id` (Changing encryption key) | Drops and deletes the production database. |
| `aws_kms_key` | `key_usage` or `customer_master_key_spec` | Destroys cryptographic key; renders all encrypted data unrecoverable. |
| `aws_s3_bucket` | `bucket` (Bucket name) | Destroys existing bucket with all stored customer data. |
| `google_compute_subnetwork` | `ip_cidr_range` (reducing range) | Destroys Google Cloud subnet. |

---

## 4. Production Outage Prevention Checklist

Before running `terraform apply` in production:
1. **Never run with `--auto-approve`** in manual production environments.
2. **Search plan for `forces replacement`**:
   ```bash
   terraform plan -out=tfplan
   terraform show tfplan | grep -i "forces replacement"
   ```
3. **If replacement is required**:
   - Check if `create_before_destroy = true` is declared.
   - If managing stateful data (RDS/EBS/S3), take manual snapshots or create new resources in parallel and migrate traffic with DNS before tearing down the old resource.
