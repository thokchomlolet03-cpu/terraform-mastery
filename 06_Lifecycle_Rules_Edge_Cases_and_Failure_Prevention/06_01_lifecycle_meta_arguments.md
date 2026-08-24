# 06.01 Lifecycle Meta-Arguments: Engine-Level Execution Overrides 🎛️

> **"Lifecycle meta-arguments customize how the Terraform engine executes CRUD operations on a per-resource basis, providing fail-safes and zero-downtime mechanisms."**

---

## 1. The 4 Core Lifecycle Directives

The `lifecycle {}` block contains four primary directives:

```mermaid
flowchart TD
    subgraph Lifecycle Directives
        A["create_before_destroy = true<br/>(Inverts destroy-then-create to achieve zero downtime)"]
        B["prevent_destroy = true<br/>(Engine circuit breaker preventing accidental deletions)"]
        C["ignore_changes = [...]<br/>(Decouples attributes modified out-of-band/by autoscaling)"]
        D["replace_triggered_by = [...]<br/>(Forces resource recreation when upstream changes)"]
    end
```

---

## 2. Deep Dive: `create_before_destroy` (Zero-Downtime Replacements)

When an immutable attribute changes (e.g. EC2 AMI, Auto Scaling launch template):

### Default Behavior (Destroy-then-Create):
1. Calls `HTTP DELETE` on existing resource.
2. **Downtime window begins.**
3. Calls `HTTP POST` to create replacement resource.
4. If `POST` fails $\implies$ Complete service outage.

### With `create_before_destroy = true`:
1. Calls `HTTP POST` to create replacement resource with new name/ID.
2. Waits for health checks to pass.
3. Updates upstream load balancer target groups.
4. Calls `HTTP DELETE` on old resource.
5. **Downtime = 0 seconds.**

```hcl
resource "aws_launch_template" "asg_template" {
  name_prefix   = "web-template-"
  image_id      = var.new_ami_id
  instance_type = "t3.micro"

  lifecycle {
    create_before_destroy = true
  }
}
```

> [!WARNING]
> If a resource uses a **static unique name** (e.g. `name = "prod-db"` instead of `name_prefix = "prod-db-"`), `create_before_destroy` will fail with an `AlreadyExists` API error because the cloud provider will refuse to create a second resource with the same name before the first is destroyed.

---

## 3. Deep Dive: `prevent_destroy` (The Emergency Circuit Breaker)

Prevents accidental destruction of critical stateful assets (databases, production VPCs, storage buckets):

```hcl
resource "aws_db_instance" "production_database" {
  allocated_storage = 500
  engine            = "aurora-postgresql"
  instance_class    = "db.r6g.2xlarge"

  lifecycle {
    prevent_destroy = true
  }
}
```

### Engine Behavior:
If an engineer runs `terraform destroy` or removes this block from code:
- Terraform Core halts during the **plan phase** before any network calls:
```
Error: Instance cannot be destroyed
  Resource aws_db_instance.production_database has lifecycle.prevent_destroy set,
  but the plan calls for this resource to be destroyed.
```

---

## 4. Deep Dive: `ignore_changes` (Decoupling Out-of-Band Dynamics)

Some attributes are modified legitimately by external cloud systems (e.g., AWS Auto Scaling adjusting `desired_capacity`, or AWS adding default system tags).

```hcl
resource "aws_autoscaling_group" "web_asg" {
  min_size         = 2
  max_size         = 10
  desired_capacity = 2

  lifecycle {
    ignore_changes = [
      desired_capacity, # Ignore changes made by CloudWatch Alarm scaling policies
      tags["Environment"]
    ]
  }
}
```

To ignore all attribute changes (managing creation only):
```hcl
lifecycle {
  ignore_changes = all
}
```

---

## 5. Deep Dive: `replace_triggered_by` (Terraform 1.2+)

Forces a resource to be recreated whenever a referenced resource or attribute changes:

```hcl
resource "aws_instance" "web" {
  ami           = "ami-12345"
  instance_type = "t3.micro"

  lifecycle {
    # Recreate EC2 instance whenever user_data cloud-init script changes:
    replace_triggered_by = [
      terraform_data.bootstrap_script.output
    ]
  }
}
```
