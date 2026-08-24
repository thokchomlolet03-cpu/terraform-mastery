# 08.01 Blast Radius Isolation & Decoupled State Architecture 🏰💣

> **"A single monolithic state file containing your company's entire infrastructure is an existential catastrophe waiting to happen. Isolate your blast radius by decoupling state files across architectural tiers and environments."**

---

## 1. The Monolithic State Anti-Pattern

In immature implementations, all infrastructure is placed in a single root module with one massive `terraform.tfstate`:

```
MONOLITHIC ANTI-PATTERN:
[ main.tf (VPC + RDS + EKS + S3 + IAM + CDN) ] ──► [ ONE STATE FILE ]
```

### Why This Leads to Disasters:
1. **Unbounded Blast Radius**: A typo on an IAM policy or auto-scaling rule can accidentally plan a destructive recreation of your core VPC or production database.
2. **Extreme Slowness**: Every `terraform plan` must refresh 500+ resources, taking 15+ minutes per run.
3. **Severe Lock Contention**: 20 engineers working on different microservices constantly block each other with state lock conflicts.

---

## 2. The Multi-Tier State Segmentation Architecture

In production enterprise architecture, state files are segmented by **Environment** and **Rate of Change (Volatility)**:

```mermaid
flowchart TD
    subgraph 00_Bootstrap (Changes Once a Year / Low Volatility)
        S0["00_bootstrap/<br/>(S3 State Buckets, DynamoDB Locks, KMS Keys, Base IAM)"]
    end

    subgraph 10_Networking (Changes Quarterly / Low-Medium Volatility)
        S1["10_networking/<br/>(VPCs, Subnets, Transit Gateways, Route Tables, NAT GWs)"]
    end

    subgraph 20_Database (Changes Rarely / HIGH RISK & STATEFUL)
        S2["20_database/<br/>(RDS PostgreSQL Clusters, DynamoDB Tables, Redis Caches)"]
    end

    subgraph 30_Compute (Changes Daily / High Volatility & Stateless)
        S3["30_compute/<br/>(EKS Clusters, Auto Scaling Groups, Launch Templates)"]
    end

    subgraph 40_Applications (Changes Multiple Times a Day)
        S4["40_applications/<br/>(Helm Releases, App Ingress, Microservice DNS Records)"]
    end

    S0 --> S1 --> S2 --> S3 --> S4
```

---

## 3. How Decoupled Stacks Communicate

When the `30_compute` stack needs the `vpc_id` and `subnet_ids` from `10_networking`, how do they share data without sharing state?

### Pattern A: Parameter Store / SSM / Secrets Manager (Recommended)
`10_networking` publishes its outputs to AWS SSM Parameter Store:
```hcl
# In 10_networking/main.tf
resource "aws_ssm_parameter" "vpc_id" {
  name  = "/network/prod/vpc_id"
  type  = "String"
  value = aws_vpc.main.id
}
```

`30_compute` reads the parameter via standard `data` source:
```hcl
# In 30_compute/main.tf
data "aws_ssm_parameter" "vpc_id" {
  name = "/network/prod/vpc_id"
}

resource "aws_instance" "web" {
  subnet_id = data.aws_ssm_parameter.vpc_id.value
}
```

### Pattern B: `terraform_remote_state` Data Source
```hcl
data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "prod-terraform-state-123456789012"
    key    = "networking/vpc.tfstate"
    region = "us-east-1"
  }
}

resource "aws_instance" "web" {
  subnet_id = data.terraform_remote_state.network.outputs.public_subnet_ids[0]
}
```
