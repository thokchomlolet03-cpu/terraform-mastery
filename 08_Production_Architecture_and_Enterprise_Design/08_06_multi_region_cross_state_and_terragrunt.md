# 08.06 Multi-Region Architecture, Cross-State Orchestration & Ecosystem Wrappers (Terragrunt) 🌍⚙️

> **"Global enterprise architectures require orchestrating resources across multiple cloud regions and decoupled environments. Mastering provider aliases, cross-state data contracts, and ecosystem orchestrators like Terragrunt is essential for senior infrastructure engineering."**

---

## 1. Multi-Region Architectures & Provider Aliasing (`alias`)

By default, a `provider "aws" {}` block represents a single default region. To deploy resources into multiple regions simultaneously (e.g. Primary in `us-east-1` and Disaster Recovery in `eu-west-1`):

```hcl
# Default Provider (Primary Region: N. Virginia)
provider "aws" {
  region = "us-east-1"
}

# Aliased Provider (DR Region: Ireland)
provider "aws" {
  alias  = "ireland"
  region = "eu-west-1"
}

# Resource in Primary Region
resource "aws_s3_bucket" "primary_storage" {
  bucket = "my-company-primary-data-us-east-1"
}

# Resource in DR Region using Provider Alias
resource "aws_s3_bucket" "replica_storage" {
  provider = aws.ireland
  bucket   = "my-company-replica-data-eu-west-1"
}
```

---

## 2. Passing Provider Aliases to Child Modules

When calling a reusable child module that needs access to multiple regions:

```hcl
# Root main.tf
module "multi_region_database" {
  source = "./modules/replicated_db"

  # Explicit provider mapping contract:
  providers = {
    aws.primary = aws
    aws.dr      = aws.ireland
  }
}
```

Inside the child module (`modules/replicated_db/versions.tf`):
```hcl
terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 5.0"
      configuration_aliases = [aws.primary, aws.dr] # Declares required aliases
    }
  }
}

resource "aws_dynamodb_table" "primary" {
  provider = aws.primary
  name     = "global-orders-table"
  ...
}

resource "aws_dynamodb_table_replica" "dr" {
  provider = aws.dr
  table_name = aws_dynamodb_table.primary.name
  ...
}
```

---

## 3. Cross-State Orchestration: Remote State vs. Cloud Parameter Stores

How do decoupled stacks (e.g. `10_networking` and `30_compute`) share parameters?

```
                    CROSS-STACK DATA SHARING MODELS
                    
  Model A: terraform_remote_state                Model B: Cloud SSM / Secrets Manager
  
  [ 10_networking ]                              [ 10_networking ]
         │                                              │
         ▼ (Writes output)                              ▼ (HTTP PUT Parameter)
  [ s3://tfstate/network.tfstate ]               [ AWS SSM Parameter Store: /net/vpc_id ]
         ▲                                              ▲
         │ (Directly reads remote state JSON)           │ (HTTP GET Parameter via data source)
  [ 30_compute ]                                 [ 30_compute ]
```

### Comparing the Two Models:

| Feature | `terraform_remote_state` | Cloud Parameter Store (AWS SSM / Consul) |
| :--- | :--- | :--- |
| **Coupling** | Tight: Compute must know exact S3 bucket, path, and IAM state permissions. | **Loose**: Compute only needs to know the parameter name (`/prod/network/vpc_id`). |
| **Security Risk** | 🚨 **High**: Gives compute pipeline full read access to network state, exposing all unencrypted network secrets. | 🟢 **Zero**: Compute IAM role only receives read access to that specific SSM key. |
| **Recommendation** | Legacy / Monolithic migrations. | **Enterprise Production Standard.** |

---

## 4. Ecosystem Orchestrators: Why Terragrunt & Terramate Exist 🏛️

In large organizations managing 50 AWS accounts and hundreds of environments (`dev`, `qa`, `staging`, `prod`), vanilla Terraform has two architectural limitations:

1. **Static `backend {}` Blocks**: Terraform does not allow variables or interpolation inside `backend "s3" {}`. You must duplicate bucket names and state keys across every directory.
2. **Boilerplate Duplication**: Copy-pasting the same `provider` and `versions` blocks into 100 folders violates DRY principles.

### How Terragrunt Solves This:
Terragrunt is a thin wrapper that executes on top of Terraform:

```
environments/
├── terragrunt.hcl           # Root config: Generates remote backend & provider blocks dynamically
├── dev/
│   └── vpc/terragrunt.hcl   # Inputs only: cidr = "10.0.0.0/16"
└── prod/
    └── vpc/terragrunt.hcl   # Inputs only: cidr = "10.100.0.0/16"
```

```hcl
# Root terragrunt.hcl
remote_state {
  backend = "s3"
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite"
  }
  config = {
    bucket         = "my-state-bucket-${get_aws_account_id()}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
  }
}
```

- **Dynamic Backend Generation**: Automatically calculates the S3 key path based on the directory structure.
- **Dependency Graphs Across Folders**: Automatically runs `terragrunt run-all apply`, calculating topological dependencies across separate state directories.
