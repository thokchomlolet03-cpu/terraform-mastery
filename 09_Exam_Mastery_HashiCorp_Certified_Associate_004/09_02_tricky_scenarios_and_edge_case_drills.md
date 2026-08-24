# 09.02 Tricky Exam Scenarios & High-Weightage Trap Drills 🪤⚡

> **"These are the exact scenarios where candidates lose marks due to subtle differences in command flags, precedence rules, and state behaviors."**

---

## 🎯 Trap Drill 1: Variable Precedence Collision

**Scenario**: You have the following configurations defined:
1. `variable "port" { default = 80 }` inside `variables.tf`
2. `export TF_VAR_port=8080` in your shell
3. `port = 9000` inside `terraform.tfvars`
4. `port = 3000` inside `staging.auto.tfvars`
5. You execute: `terraform plan -var="port=5000"`

**Question**: What value will `var.port` resolve to?
**Answer**: **`5000`**
**Mechanical Explanation**: CLI `-var` (Priority 1) overrides `.auto.tfvars` (Priority 2), which overrides `terraform.tfvars` (Priority 3), which overrides `TF_VAR_` (Priority 4), which overrides `default` (Priority 5).

---

## 🎯 Trap Drill 2: Exit Codes with `-detailed-exitcode`

**Scenario**: A CI/CD script runs `terraform plan -detailed-exitcode`.

**Question**: What do exit codes `0`, `1`, and `2` mean?
**Answer**:
- **`0`**: Succeeded with **zero changes** (Empty diff; code matches reality).
- **`1`**: Execution **error / failure** (Syntax error, backend unreachable, API failed).
- **`2`**: Succeeded with **changes present** (Diff contains additions, changes, or deletions).

---

## 🎯 Trap Drill 3: Refresh vs. Refresh-Only

**Scenario**: An engineer manually changed an EC2 tag in the AWS Console.
- Running `terraform plan` $\rightarrow$ Proposes **reverting** the tag back to what is defined in code.
- Running `terraform plan -refresh-only` $\rightarrow$ Proposes **updating `terraform.tfstate`** with the new AWS tag, leaving cloud infrastructure untouched.

---

## 🎯 Trap Drill 4: Moving Resources vs. Renaming in Code

**Scenario**: You rename `resource "aws_s3_bucket" "b1"` to `resource "aws_s3_bucket" "b2"` in code without any other changes.
- **What happens on apply?** Terraform will **delete bucket `b1` and attempt to create bucket `b2`** (causing data loss).
- **What is the modern declarative fix?** Add a `moved { from = aws_s3_bucket.b1; to = aws_s3_bucket.b2 }` block in code.

---

## 🎯 Trap Drill 5: Provider Binary Lockfile on New Architectures

**Scenario**: A developer on macOS (M3 ARM64) commits `.terraform.lock.hcl`. A Linux AMD64 CI/CD runner runs `terraform init`.
- **What happens?** The Linux runner verifies the `h1:` / `zh:` checksums for `linux_amd64`. If the initial lockfile was generated only for `darwin_arm64`, `terraform init` fails.
- **Fix**: Pre-populate cross-platform hashes in the lockfile using:
  ```bash
  terraform providers lock -platform=darwin_arm64 -platform=linux_amd64 -platform=windows_amd64
  ```
