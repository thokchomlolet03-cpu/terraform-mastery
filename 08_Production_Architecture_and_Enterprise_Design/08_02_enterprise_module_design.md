# 08.02 Enterprise Module Design, Composition & Versioning 📦🏛️

> **"A module is a software API contract. Treat modules like shared library packages: enforce strict type validation, minimize exposed inputs, document explicit outputs, and enforce semantic version pinning."**

---

## 1. Standard Module Directory Layout

Every reusable child module must follow the standard directory layout:

```
modules/terraform-aws-secure-vpc/
├── README.md               # Complete documentation with inputs, outputs & usage
├── LICENSE                 # License terms (e.g. Apache 2.0 / Internal)
├── main.tf                 # Primary resource declarations
├── variables.tf            # Strictly typed input variables with descriptions & validations
├── outputs.tf              # Exported attributes with descriptions
├── versions.tf             # terraform {} block with minimum CLI & provider versions
└── examples/               # Working, runnable example configurations
    └── complete/
        ├── main.tf
        └── outputs.tf
```

---

## 2. Module Composition Patterns

### 1. Minimal Inputs, Sane Defaults:
Do not require callers to pass 50 variables. Provide hardened, secure defaults for everything except mandatory identifiers:

```hcl
variable "enable_flow_logs" {
  type        = bool
  default     = true
  description = "Whether to enable VPC Flow Logs to CloudWatch (default: true for enterprise security)."
}
```

### 2. Output Contracts:
Always expose outputs that downstream modules will need:
```hcl
output "vpc_id" {
  value       = aws_vpc.this.id
  description = "The ID of the provisioned Virtual Private Cloud."
}

output "private_subnet_ids" {
  value       = aws_subnet.private[*].id
  description = "List of IDs of private subnets."
}
```

---

## 3. Module Version Pinning in Root Configurations

**Never reference unversioned `main` branches of Git repositories in production!**

```hcl
module "production_vpc" {
  # HTTPS Git source with exact semantic version tag:
  source = "git::https://github.com/my-org/terraform-aws-vpc.git?ref=v2.4.1"

  # Or HCP Terraform / Private Registry:
  # source  = "app.terraform.io/my-org/vpc/aws"
  # version = "~> 2.4.0"

  environment = "production"
  cidr_block  = "10.100.0.0/16"
}
```

By pinning to `?ref=v2.4.1` or `version = "~> 2.4.0"`, changes made to the module library cannot break your production stack until you explicitly upgrade and test the dependency.
