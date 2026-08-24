# 07.03 Importing Unmanaged Cloud Infrastructure 📥🏢

> **"Bringing existing cloud resources (created manually or via legacy scripts) under Terraform control without recreating them or causing downtime."**

---

## 1. The Two Import Paradigms

```mermaid
flowchart TD
    subgraph 1. Imperative CLI Import (Legacy / Ad-Hoc)
        CLI["terraform import <address> <cloud-id>"]
    end

    subgraph 2. Declarative Import Blocks (Terraform 1.5+ Production Standard)
        Decl["import {<br/>  to = aws_s3_bucket.legacy<br/>  id = 'my-bucket-name'<br/>}"]
        Gen["terraform plan -generate-config-out=generated.tf"]
    end
```

---

## 2. Declarative `import` Blocks & Config Auto-Generation (Terraform 1.5+)

In modern Terraform, you never write imported resource HCL by guessing attributes.

### Step 1: Declare the `import` block in `imports.tf`:
```hcl
import {
  to = aws_s3_bucket.legacy_logs
  id = "my-company-production-logs-bucket"
}
```

### Step 2: Auto-Generate HCL Code:
Run `terraform plan` with the `-generate-config-out` flag:
```bash
terraform plan -generate-config-out=generated_resources.tf
```

### Step 3: Inspect Generated HCL:
Terraform connects to the AWS API, reads the live bucket configuration, and automatically writes the exact HCL block into `generated_resources.tf`:

```hcl
# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.
resource "aws_s3_bucket" "legacy_logs" {
  bucket              = "my-company-production-logs-bucket"
  force_destroy       = false
  object_lock_enabled = false
  tags = {
    Environment = "Production"
  }
}
```

### Step 4: Apply the Import:
```bash
terraform apply
```
- Terraform writes the resource mapping to `terraform.tfstate`.
- **Zero resources are created or modified in the cloud.**
- The unmanaged bucket is now 100% managed by Terraform!
