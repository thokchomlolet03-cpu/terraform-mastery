# 04.04 Advanced HCL: Complex Types, Cartesian Matrixes & Defensive Evaluation 🧩⚡

> **"Mastering syntax is easy. The mark of a principal infrastructure engineer is the ability to model complex multi-dimensional data structures, transform them with Cartesian matrix operations (`setproduct`, `flatten`), and write resilient, crash-proof configurations using defensive evaluation (`try`, `can`)."**

---

## 1. Deep Structural Type Constraints & Optional Attributes

In production enterprise modules, input variables are rarely flat strings or lists. They are rich, multi-tiered data schemas.

### 1. The `object({})` vs `map()` Distinction
- `map(string)`: All keys must have values of the **same exact type** (`string`).
- `object({})`: Each key can have its own **unique, heterogeneous type constraint**:

```hcl
variable "cluster_config" {
  type = object({
    cluster_name       = string
    kubernetes_version = string
    enable_monitoring  = bool
    
    # Optional attribute with default (Terraform 1.3+)
    retention_days     = optional(number, 30)
    
    # Nested complex structural object
    node_pools = map(object({
      instance_type = string
      min_nodes     = number
      max_nodes     = number
      taints = optional(list(object({
        key    = string
        value  = string
        effect = string
      })), [])
    }))
  })

  description = "Production Kubernetes cluster topology schema with optional defaults"
}
```

### 2. The `tuple()` vs `list()` Distinction
- `list(string)`: Arbitrary length, all elements must be strings.
- `tuple([string, number, bool])`: Fixed length, positional type matching (element 0 is string, element 1 is number, element 2 is bool).

---

## 2. Matrix Generation: Cartesian Products (`setproduct`) & `flatten`

When deploying multi-region or multi-tier infrastructure, you frequently need to take the **Cartesian Product** of two or more independent dimensions (e.g. 3 Environments $\times$ 3 Regions $\times$ 2 Subnet Types = 18 subnets).

### The Problem: Deeply Nested Loops
If you write nested `for` loops, HCL produces a nested list of lists: `[[A1, A2], [B1, B2]]`. You cannot pass a nested list into a `for_each` loop directly.

### The Solution: `setproduct()` + `flatten()` Pipeline

```hcl
locals {
  environments = ["staging", "production"]
  subnets      = ["public", "private", "database"]

  # 1. Generate Cartesian Product: List of all 6 combinations
  environment_subnet_pairs = setproduct(local.environments, local.subnets)

  # 2. Transform into a flat, deterministic map keyed by unique string for for_each
  subnet_matrix = {
    for pair in local.environment_subnet_pairs :
    "${pair[0]}-${pair[1]}" => {
      env  = pair[0]
      type = pair[1]
    }
  }
}
```

```
Cartesian Matrix Result (local.subnet_matrix):
{
  "staging-public"      = { env = "staging",    type = "public" }
  "staging-private"     = { env = "staging",    type = "private" }
  "staging-database"    = { env = "staging",    type = "database" }
  "production-public"   = { env = "production", type = "public" }
  "production-private"  = { env = "production", type = "private" }
  "production-database" = { env = "production", type = "database" }
}
```

Now you can feed `local.subnet_matrix` straight into `for_each`:

```hcl
resource "aws_subnet" "tiers" {
  for_each = local.subnet_matrix

  cidr_block = cidrsubnet("10.0.0.0/16", 4, index(keys(local.subnet_matrix), each.key))
  tags = {
    Environment = each.value.env
    Tier        = each.value.type
  }
}
```

---

## 3. Advanced Flattening of Nested Customer Configs

Imagine a module input where users specify databases and their child read-replicas:

```hcl
variable "databases" {
  type = map(object({
    engine    = string
    replicas  = list(string)
  }))
  default = {
    users = {
      engine   = "postgres"
      replicas = ["us-east-1a", "us-east-1b"]
    }
    orders = {
      engine   = "mysql"
      replicas = ["us-west-2a"]
    }
  }
}

locals {
  # Flatten out the 2-level hierarchy into a single flat list of replicas
  flattened_replicas = flatten([
    for db_name, db_data in var.databases : [
      for az in db_data.replicas : {
        database_name = db_name
        engine        = db_data.engine
        az            = az
        unique_key    = "${db_name}-${az}"
      }
    ]
  ])

  # Convert into a map for safe for_each addressing
  replica_map = { for r in local.flattened_replicas : r.unique_key => r }
}
```

---

## 4. Defensive Coding & Safe Evaluation (`try`, `can`)

In dynamic configurations, attempting to access an attribute that does not exist or has an invalid type normally crashes Terraform Core with a fatal evaluation error.

### 1. `can()`: Boolean Evaluation Guard
Tests whether an expression evaluates without errors, returning `true` or `false`:

```hcl
variable "cidr_input" {
  type = string
}

locals {
  # Returns true if valid CIDR, false otherwise (without throwing an engine exception)
  is_valid_cidr = can(cidrnetmask(var.cidr_input))
}
```

### 2. `try()`: Fallback Value Cascading
Evaluates multiple expressions in sequence, returning the first one that does not throw an error:

```hcl
locals {
  # Gracefully attempts to read JSON payload; falls back to default empty map if corrupted/missing
  raw_payload = try(jsondecode(var.config_json_string), {})

  # Safely extracts nested port attribute with multiple fallback tiers
  app_port = try(
    local.raw_payload.server.network.port,
    local.raw_payload.port,
    8080 # Final hardcoded default
  )
}
```

```
try() Evaluation Chain:
  [ Check local.raw_payload.server.network.port ] ──(Error: "network" is null)──►
  [ Check local.raw_payload.port ]                ──(Error: "port" missing)────►
  [ Return Fallback: 8080 ]                       ──(Success!)
```

### Critical Defensive Rules:
1. **Never use `try()` to mask syntax errors**: `try()` is for handling dynamic external data or optional nested schemas, not for ignoring broken HCL syntax.
2. **Pair `can()` with variable `validation` blocks**: Use `can()` inside custom variable validation conditions to prevent cryptic runtime crashes.
