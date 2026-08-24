# 08.05 Native Testing Framework (`.tftest.hcl`) & Static Security Analysis 🧪🛡️

> **"Writing Terraform modules without automated testing is like shipping software without unit tests. Terraform 1.6+ introduced a native testing framework (`terraform test`) that validates input contracts, mocks cloud providers, and enforces architectural assertions before code ever touches production."**

---

## 1. The Native Testing Architecture (`terraform test`)

Historically, engineers relied on heavy third-party Go frameworks (like Terratest) that required compiling Go code and spinning up real, expensive cloud resources for every test run.

In Terraform 1.6+, testing is built directly into the CLI engine via declarative `.tftest.hcl` test files:

```mermaid
flowchart TD
    A["terraform test"] --> B["1. Discover Tests (tests/*.tftest.hcl)"]
    B --> C["2. Execute 'run' Blocks in Sequential Isolation"]
    C --> D{"Command Mode?"}
    D -- "command = plan" --> E["Unit Test: Evaluate AST & Outputs (No Cloud Resources Created)"]
    D -- "command = apply" --> F["Integration Test: Provision Temporary Sandbox & Run Assertions"]
    E & F --> G["3. Assert Conditions (assert { condition = ... })"]
    G --> H["4. Automatic Teardown (Clean State Cleanup)"]
```

---

## 2. Anatomy of a `.tftest.hcl` Test Suite

Create a `tests/unit_test.tftest.hcl` file inside your module directory:

```hcl
# tests/unit_test.tftest.hcl

# Global test variables
variables {
  environment = "test"
  vpc_cidr    = "10.0.0.0/16"
}

# Run 1: Unit Test (Validates Plan & Outputs without provisioning)
run "verify_cidr_allocation" {
  command = plan

  variables {
    vpc_cidr = "10.50.0.0/16"
  }

  # Assert output matches expected calculation
  assert {
    condition     = output.vpc_cidr == "10.50.0.0/16"
    error_message = "The calculated VPC CIDR output did not match the input variable."
  }

  # Assert subnet generation logic
  assert {
    condition     = length(output.private_subnet_ids) == 2
    error_message = "The module must generate exactly 2 private subnets by default."
  }
}

# Run 2: Validation Failure Test (Asserts custom validation rejects bad CIDRs)
run "reject_invalid_cidr_prefix" {
  command = plan

  variables {
    vpc_cidr = "10.0.0.0/28" # Invalid: violates /16 rule
  }

  # We expect this run to fail validation!
  expect_failures = [
    var.vpc_cidr,
  ]
}
```

---

## 3. Mock Providers in Native Tests (Zero-Cost Testing)

Terraform 1.7+ allows you to **mock providers entirely**, allowing you to test complex modules (EKS, RDS, CloudFront) with zero cloud credentials and zero AWS costs:

```hcl
# tests/mock_test.tftest.hcl

mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id   = "ami-mocked-12345"
      arn  = "arn:aws:ec2:us-east-1:123456789012:image/ami-mocked-12345"
      name = "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server"
    }
  }
}

run "test_with_mocked_ami" {
  command = plan

  assert {
    condition     = aws_instance.web.ami == "ami-mocked-12345"
    error_message = "EC2 instance did not pick up the mocked AMI ID."
  }
}
```

---

## 4. Static Code & Security Analysis in GitOps Pipelines 🔍

Prior to running `terraform plan` in your CI/CD runner, execute static code quality and security linters:

```mermaid
flowchart LR
    A["Git Push"] --> B["1. terraform fmt -check"]
    B --> C["2. tflint (Cloud & Schema Linter)"]
    C --> D["3. checkov / tfsec (Security & Policy Linter)"]
    D --> E["4. terraform test (Native Unit Tests)"]
    E --> F["5. terraform plan -out=tfplan (Speculative Plan)"]
```

### 1. `tflint`: Deep Cloud-Specific Linting
Catches vendor-specific invalid parameters that `terraform validate` misses (e.g. invalid EC2 instance types or deprecated provider arguments):
```bash
tflint --init
tflint --recursive
```

### 2. `checkov` / `tfsec`: Infrastructure Security Scanning
Scans HCL against CIS benchmarks and security standards:
- Catches unencrypted S3 buckets, overly permissive `0.0.0.0/0` security group rules, and missing KMS keys:
```bash
checkov -d . --framework terraform --quiet
```
