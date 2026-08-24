# 07.01 CLI State Operations: Inspection, Mutation & Removal 🛠️💾

> **"Never manually edit raw `terraform.tfstate` JSON in a text editor. Direct JSON editing risks invalidating checksums, corrupting lineage, and bricking your backend. Use the native `terraform state` CLI subcommands."**

---

## 1. The Core `terraform state` Command Suite

```mermaid
flowchart TD
    subgraph Read-Only State Inspection
        L["terraform state list<br/>(Lists all resource addresses in state)"]
        S["terraform state show <address><br/>(Prints full JSON-decoded attributes)"]
    end

    subgraph Mutating State Operations (Modifies State DB)
        M["terraform state mv <source> <target><br/>(Renames/moves resource address in state)"]
        R["terraform state rm <address><br/>(Removes resource from state without deleting from cloud)"]
        P["terraform state pull / push<br/>(Direct raw state stdout/stdin pipelines)"]
    end
```

---

## 2. Deep Dive: `terraform state list` & `show`

### 1. Listing All Managed Resources:
```bash
terraform state list
# Output:
# aws_instance.web
# aws_security_group.allow_tls
# module.vpc.aws_subnet.public[0]
```

### 2. Inspecting a Single Resource's Attributes:
```bash
terraform state show aws_instance.web
# Output:
# # aws_instance.web:
# resource "aws_instance" "web" {
#     ami                          = "ami-0c55b159cbfafe1f0"
#     arn                          = "arn:aws:ec2:us-east-1:123456789012:instance/i-0a1b2c3d"
#     id                           = "i-0a1b2c3d"
#     instance_type                = "t3.micro"
#     private_ip                   = "10.0.1.42"
#     ...
# }
```

---

## 3. Deep Dive: `terraform state rm` (Decoupling Without Deletion)

What if you want to stop managing a resource with Terraform (or hand it off to another team) **without deleting the real cloud infrastructure**?

```bash
terraform state rm aws_instance.web
```

### What Physically Happens:
1. Terraform removes `aws_instance.web` from `terraform.tfstate`.
2. **Zero `HTTP DELETE` API calls are dispatched to AWS.** The virtual machine continues running undisturbed in the cloud.
3. You can now safely delete the `resource "aws_instance" "web"` block from your `.tf` files without triggering destruction.

---

## 4. Deep Dive: `terraform state mv` (CLI Refactoring)

If you rename a resource in code from `aws_instance.web` to `aws_instance.server`, Terraform assumes you deleted `web` and created `server` (triggering destroy-and-recreate).

To fix this via CLI:
```bash
terraform state mv aws_instance.web aws_instance.server
```

To move a resource into a child module:
```bash
terraform state mv aws_subnet.public module.vpc.aws_subnet.public
```
