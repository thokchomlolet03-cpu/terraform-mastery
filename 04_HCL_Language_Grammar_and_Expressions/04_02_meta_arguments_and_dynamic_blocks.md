# 04.02 Instance identity, `count`, `for_each`, and dynamic blocks

> Choose instance keys from stable domain identity; use dynamic blocks only to
> generate repeated nested configuration.

## Why this matters

Changing collection shape can change Terraform addresses even when the human
names look similar. Address changes can cause updates or replacements depending on
provider behavior. The central design question is not “list or map?” but “what
identity should remain stable as the collection changes?”

## Learning outcomes

After this lesson, you should be able to:

- predict addresses created by `count` and `for_each`;
- choose stable keys that represent durable identity;
- explain the known-value and sensitivity restrictions on `for_each`;
- distinguish resource-instance expansion from dynamic nested blocks;
- migrate identity deliberately rather than relying on positional coincidence.

## Analogy: numbered seats and named lockers

Seats are addressed by position: removing seat 1 shifts how later positions are
interpreted. Lockers can be addressed by durable names: removing Ada's locker does
not rename Ben's locker.

### Where the analogy breaks

Terraform does not automatically understand a business identity. A badly chosen
map key can be just as unstable as a list index. Address changes do not guarantee
remote destruction; the provider's plan determines whether changed arguments can
update in place or require replacement.

## First-principles reconstruction

### Inputs

- a non-negative whole number for `count`, or a map/set of strings for `for_each`;
- collection values known before remote resource operations;
- non-sensitive keys suitable for display in Terraform addresses;
- a block whose instances or nested blocks need repetition.

### Constraints

One block cannot use both `count` and `for_each`. `count` instances use numeric
indices. `for_each` instances use map keys or set members. Dynamic blocks generate
nested blocks and cannot generate meta-arguments such as `lifecycle`.

### Transformation

Terraform expands a resource or module block into addressed instances before
planning their operations. `dynamic` instead iterates a collection to construct
nested block bodies inside a containing block.

### Outputs

```text
count:    local_file.user[0]
          local_file.user[1]

for_each: local_file.user["ada"]
          local_file.user["ben"]
```

## Execution model

```mermaid
flowchart TD
    C["Collection"] --> Q{"What is durable identity?"}
    Q -->|Position or near-identical copies| N["count: numeric addresses"]
    Q -->|Stable domain key| F["for_each: keyed addresses"]
    N --> P["Review address and argument changes"]
    F --> P
    B["Repeated nested block content"] --> D["dynamic block"]
    D --> P
```

## Worked example

```hcl
variable "users" {
  type = map(object({
    message = string
  }))
}

resource "local_file" "user" {
  for_each = var.users

  filename = "${path.module}/${each.key}.txt"
  content  = each.value.message
}
```

The keys become part of persistent resource addresses. They must therefore be
stable, unique, known during planning, non-sensitive, and meaningful enough to
survive ordinary attribute changes. Do not use mutable display names as keys when
an immutable service identifier exists.

A dynamic nested block has a different purpose:

```hcl
dynamic "setting" {
  for_each = var.settings
  iterator = item
  content {
    namespace = item.value.namespace
    name      = item.value.name
    value     = item.value.value
  }
}
```

Prefer literal nested blocks when repetition is small; excessive dynamic content
can hide a module's interface.

## Safe experiment

1. Create three local files with `count` from a list of names.
2. Apply, remove the first name, and predict every address and argument change.
3. Review the plan without applying it.
4. Rebuild the example using a map and `for_each`.
5. Remove one key and compare the second plan.
6. Destroy the local resources.

## Failure laboratory

Attempt to use `random_id.example.hex` as a `for_each` key before it exists.
Observe why Terraform requires instance identity before remote operations. Restore
the valid configuration afterward.

## Retrieval questions

1. What becomes the identity of a `count` instance?
2. What properties make a good `for_each` key?
3. Why must `for_each` keys be known and non-sensitive?
4. Why does an address shift not by itself prove remote destruction?
5. What can a dynamic block generate, and what can it not generate?

## Teach-back prompt

Given five business objects, choose `count` or `for_each`, define their addresses,
and defend how those addresses behave when an object is inserted, renamed, or
removed.

## Official sources

- [`count` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/count)
- [`for_each` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/for_each)
- [Dynamic blocks](https://developer.hashicorp.com/terraform/language/expressions/dynamic-blocks)
- [Resource addressing](https://developer.hashicorp.com/terraform/cli/state/resource-addressing)

## Website storyboard

Show the same collection as indexed seats and keyed lockers. Learners remove an
element and predict address changes before the corresponding plan is revealed.
