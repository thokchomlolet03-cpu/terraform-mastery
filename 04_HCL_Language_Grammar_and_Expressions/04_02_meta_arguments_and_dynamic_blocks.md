# 04.02 Meta-Arguments, Dynamic Blocks & Collection Expressions 🧩

> **"Meta-arguments alter the engine's graph-generation behavior for a block. Understanding the critical difference between `count` and `for_each` is the difference between safe infrastructure scaling and catastrophic accidental deletions."**

---

## 1. The Critical Distinction: `count` vs. `for_each`

When you need to create multiple instances of a resource, HCL provides two meta-arguments:

### Mode A: `count` (Integer Indexing: Lists)

```hcl
variable "users" {
  type    = list(string)
  default = ["alice", "bob", "charlie"]
}

resource "aws_iam_user" "user" {
  count = length(var.users)
  name  = var.users[count.index]
}
```

#### Graph Addressing with `count`:
- `aws_iam_user.user[0]` $\rightarrow$ "alice"
- `aws_iam_user.user[1]` $\rightarrow$ "bob"
- `aws_iam_user.user[2]` $\rightarrow$ "charlie"

#### The `count` Deletion Trap ⚠️:
If you remove `"alice"` from the beginning of the list:
- `var.users` becomes `["bob", "charlie"]` (length: 2).
- `aws_iam_user.user[0]` now points to **"bob"** $\implies$ Terraform renames alice to bob.
- `aws_iam_user.user[1]` now points to **"charlie"** $\implies$ Terraform renames bob to charlie.
- `aws_iam_user.user[2]` is deleted $\implies$ Terraform **destroys charlie's user completely!**

---

### Mode B: `for_each` (Keyed Maps and Sets)

```hcl
variable "users_map" {
  type = map(string)
  default = {
    alice   = "Engineering"
    bob     = "Security"
    charlie = "Operations"
  }
}

resource "aws_iam_user" "user" {
  for_each = var.users_map
  name     = each.key
  tags = {
    Department = each.value
  }
}
```

#### Graph Addressing with `for_each`:
- `aws_iam_user.user["alice"]`
- `aws_iam_user.user["bob"]`
- `aws_iam_user.user["charlie"]`

#### Why `for_each` is Deterministic & Safe:
If you remove `"alice"`, Terraform specifically targets only `aws_iam_user.user["alice"]` for deletion. The addresses of `"bob"` and `"charlie"` remain unchanged!

```
Rule of Thumb:
- Use count ONLY for identical, anonymous copies (e.g., 3 identical stateless NAT gateways).
- Use for_each for any collection of distinct, named resources.
```

---

## 2. Dynamic Blocks: Generating Nested Blocks Programmatically

In HCL, nested blocks (like `ingress` rules inside `aws_security_group`) are not expressions; you cannot assign a list directly to them (`ingress = [...]` is invalid syntax).

To generate repeated nested blocks dynamically, use the `dynamic` construct:

```hcl
variable "service_ports" {
  type        = list(number)
  description = "List of TCP ports to open"
  default     = [80, 443, 8080]
}

resource "aws_security_group" "web" {
  name        = "web-access-rules"
  description = "Allow inbound traffic on web ports"

  dynamic "ingress" {
    for_each = var.service_ports
    iterator = port # Optional: defaults to block name ('ingress')
    content {
      from_port   = port.value
      to_port     = port.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
      description = "Allow inbound on port ${port.value}"
    }
  }
}
```

---

## 3. Advanced Collection Transforms with `for` Expressions & Splat `[*]`

HCL allows Python-like list and map comprehensions:

### List Comprehension:
```hcl
locals {
  admin_users = [for name, role in var.user_roles : name if role == "admin"]
}
```

### Map Comprehension:
```hcl
locals {
  subnet_map = { for s in aws_subnet.public : s.availability_zone => s.id }
}
```

### Splat Expressions (`[*]`):
Extract an attribute from a list of resources into a flat list:
```hcl
# Extracts all IDs from count-created subnets:
output "subnet_ids" {
  value = aws_subnet.public[*].id
}
```
