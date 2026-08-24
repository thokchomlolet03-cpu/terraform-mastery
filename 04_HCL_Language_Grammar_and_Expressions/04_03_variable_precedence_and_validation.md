# 04.03 Variable Precedence Hierarchy & Custom Validations ⚖️✅

> **"When multiple files, environment variables, and CLI flags supply values for the same variable, Terraform resolves collisions using a strict mathematical priority order. Memorizing this order is vital for both the Associate Exam and production CI/CD debugging."**

---

## 1. The Variable Precedence Hierarchy (Highest to Lowest)

When resolving the value of a variable `var.environment`, Terraform evaluates sources in this exact descending order:

```mermaid
flowchart TD
    A["1. CLI Flags (-var or -var-file) ──► HIGHEST PRIORITY"] --> B["2. *.auto.tfvars or *.auto.tfvars.json (Alphabetical)"]
    B --> C["3. terraform.tfvars.json"]
    C --> D["4. terraform.tfvars"]
    D --> E["5. Environment Variables (TF_VAR_name)"]
    E --> F["6. Default Value declared in variable block ──► LOWEST PRIORITY"]
```

```
================================================================================
                    VARIABLE PRECEDENCE PRIORITY ORDER
================================================================================
  1. CLI Flags:                  -var="env=prod" or -var-file="prod.tfvars"
  2. Auto-loaded files:          *.auto.tfvars / *.auto.tfvars.json (lexical order)
  3. JSON default vars:          terraform.tfvars.json
  4. HCL default vars:           terraform.tfvars
  5. Environment Variables:      TF_VAR_env="prod"
  6. In-code Default:            variable "env" { default = "dev" }
================================================================================
```

### Critical Exam Trap Scenario:
If `terraform.tfvars` sets `environment = "staging"` and an environment variable `export TF_VAR_environment="production"` is set:
- **Result**: `environment` will resolve to **`"staging"`** because `terraform.tfvars` (Priority 4) overrides environment variables (Priority 5).

---

## 2. Type Constraints: Primitive & Structural Types

Variables in HCL support strict type checking:

```hcl
variable "database_config" {
  type = object({
    instance_class    = string
    allocated_storage = number
    multi_az          = bool
    backup_retention  = optional(number, 7) # Terraform 1.3+ optional attribute with default
    allowed_cidrs     = list(string)
  })
  
  description = "Strongly typed database configuration object"
}
```

---

## 3. Custom Validations, Preconditions & Postconditions

### 1. Variable Input Validation (`validation` block):
Enforces guardrails on variable inputs before the DAG is even built:

```hcl
variable "vpc_cidr" {
  type        = string
  description = "The CIDR block for the VPC"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr)) && endswith(var.vpc_cidr, "/16")
    error_message = "The vpc_cidr must be a valid IPv4 CIDR block with a /16 prefix (e.g. 10.0.0.0/16)."
  }
}
```

### 2. Lifecycle Preconditions & Postconditions (Terraform 1.2+):
Guarantees preconditions before a resource is touched, and asserts postconditions on computed attributes after provisioning:

```hcl
resource "aws_instance" "web" {
  ami           = "ami-0123456789abcdef0"
  instance_type = "t3.micro"

  lifecycle {
    # Checked BEFORE creating/updating resource
    precondition {
      condition     = contains(["t3.micro", "t3.small"], var.instance_type)
      error_message = "Only burstable t3 instances are permitted in this environment."
    }

    # Checked AFTER the cloud API returns attributes
    postcondition {
      condition     = self.public_ip != ""
      error_message = "The provisioned EC2 instance must have an allocated public IP address."
    }
  }
}
```

### 3. Continuous Validation with `check` Blocks (Terraform 1.5+):
Monitors assertions across infrastructure without blocking provisioning:

```hcl
check "health_check_endpoint" {
  data "http" "status" {
    url = "https://${aws_lb.web.dns_name}/healthz"
  }

  assert {
    condition     = data.http.status.status_code == 200
    error_message = "The application load balancer returned a non-200 status code."
  }
}
```
