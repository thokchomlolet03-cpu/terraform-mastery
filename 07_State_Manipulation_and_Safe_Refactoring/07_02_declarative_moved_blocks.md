# 07.02 Declarative Refactoring with `moved` Blocks (Zero Downtime) 📦✨

> **"Running `terraform state mv` on a developer's laptop is an imperative hack that breaks multi-developer teams. Declarative `moved {}` blocks record refactorings directly in version control, executing state migrations automatically and safely across all environments."**

---

## 1. The Multi-Developer Refactoring Problem

Imagine a team of 10 engineers:
1. Alice refactors `aws_instance.web` to `aws_instance.api` in code and runs `terraform state mv` on her laptop.
2. Bob pulls Alice's git branch on his machine.
3. Bob runs `terraform plan` against the staging environment (which hasn't had the CLI state command run on it yet).
4. **Disaster**: Terraform plans to **destroy `aws_instance.web` and create a new `aws_instance.api`**.

---

## 2. The Declarative Solution: `moved` Blocks (Terraform 1.1+)

Instead of running imperative CLI commands, you declare the state address migration directly in your `.tf` files:

```hcl
# The Refactored Resource:
resource "aws_instance" "api" {
  ami           = "ami-0123456789"
  instance_type = "t3.micro"
}

# The Declarative Migration Block:
moved {
  from = aws_instance.web
  to   = aws_instance.api
}
```

```mermaid
flowchart LR
    subgraph Git Repository (*.tf files)
        Code["resource 'aws_instance' 'api' {...}"]
        Moved["moved {<br/>  from = aws_instance.web<br/>  to   = aws_instance.api<br/>}"]
    end

    subgraph CI/CD Runner / Multi-Engineer Execution
        Plan["terraform plan / apply"]
    end

    subgraph Remote State Database (.tfstate)
        State["State address renamed seamlessly in RAM/DB.<br/>Zero destruction! Zero downtime!"]
    end

    Code --> Plan
    Moved --> Plan
    Plan --> State
```

---

## 3. Advanced Refactoring: Moving into Child Modules

When refactoring a monolithic root module into reusable child modules:

```hcl
# Moved single resource into a child module:
moved {
  from = aws_vpc.main
  to   = module.networking.aws_vpc.main
}

# Moved an entire module:
moved {
  from = module.old_vpc
  to   = module.new_vpc
}
```

---

## 4. Refactoring `count` to `for_each` Without Downtime

When transitioning from index-based lists (`[0]`) to key-based maps (`["primary"]`):

```hcl
moved {
  from = aws_instance.web[0]
  to   = aws_instance.web["primary"]
}

moved {
  from = aws_instance.web[1]
  to   = aws_instance.web["secondary"]
}
```

This updates the state indices in-place without dispatching single delete or create API calls!
