# 06.01 Lifecycle rules as graph constraints

> Lifecycle rules alter planning and graph traversal; they do not override remote
> uniqueness, capacity, dependency, health, or recovery constraints.

## Why this matters

Lifecycle settings are often taught as switches for safety or zero downtime. In
reality, they change a plan under specific conditions and can create new failure
modes. Correct use begins with the remote system's constraints and a reviewed plan.

## Learning outcomes

After this lesson, you should be able to:

- explain `create_before_destroy`, `prevent_destroy`, `ignore_changes`, and
  `replace_triggered_by` as planning rules;
- predict important propagation and configuration-removal behavior;
- identify unique-name, quota, dependency, and health constraints;
- distinguish change suppression from ownership design;
- verify lifecycle effects in a saved plan.

## Analogy: changing railway routing rules

A dispatcher can require a replacement train to arrive before retiring the old
one, block a planned retirement, or let another operator control one section. The
rules alter scheduling but cannot create another platform or guarantee passengers
have transferred.

### Where the analogy breaks

Terraform lifecycle behavior is encoded into an operation graph and state. In
particular, `create_before_destroy` can propagate to dependencies. Most lifecycle
settings are not retained when their configuration disappears, so deleting a block
also deletes protections such as `prevent_destroy` from the next configuration.

## First-principles reconstruction

### Inputs

- provider-planned create, update, replace, or delete actions;
- literal lifecycle settings processed before general expression evaluation;
- dependency edges and state-recorded lifecycle behavior;
- remote uniqueness, capacity, quota, and availability constraints.

### Constraints

`create_before_destroy` requires old and new objects to coexist and may propagate
to dependencies. `prevent_destroy` rejects a planned destruction only while the
rule remains in configuration. `ignore_changes` ignores selected arguments during
update planning but still considers them during create. `replace_triggered_by`
references managed resources or their attributes, not arbitrary plain values.

### Transformation

Terraform incorporates lifecycle rules while constructing its operation graph.
They can reverse replacement order, reject a plan, suppress selected update diffs,
or add replacement triggers. The provider still defines whether a direct argument
change is updatable or replace-only.

### Outputs

The plan is the evidence: it shows whether an object updates, replaces, deletes,
or is blocked. Availability remains a system property involving coexistence,
health checks, traffic routing, data migration, and rollback.

## Execution model

```mermaid
flowchart TD
    P["Provider-planned change"] --> L["Apply lifecycle graph rules"]
    L --> CBD["Change replacement order"]
    L --> PD["Reject destruction"]
    L --> IC["Suppress selected update differences"]
    L --> RT["Add replacement trigger"]
    CBD --> R["Review constraints and saved plan"]
    PD --> R
    IC --> R
    RT --> R
```

## Worked example

```hcl
resource "random_id" "release" {
  byte_length = 4

  keepers = {
    version = var.release_version
  }

  lifecycle {
    create_before_destroy = true
  }
}
```

Changing the keeper plans replacement, and the lifecycle rule requests creation
before destruction. This demonstrates ordering, not service availability.

Important boundaries:

- `prevent_destroy` is a last guard, not backup or authorization policy.
- Removing a protected resource block can still plan destruction because the rule
  is no longer present.
- `ignore_changes = all` means Terraform can create and destroy the object but will
  not propose updates; that is a major ownership decision.
- Use `terraform_data` when a plain value needs resource-like replacement triggers.

## Safe experiment

1. Apply the local `random_id` example.
2. Change the release version and save a plan.
3. Inspect replacement order in human and JSON plan output.
4. Add `prevent_destroy` and observe the rejected replacement.
5. Restore the configuration and destroy the local resource.

## Failure laboratory

Design a resource name that cannot coexist, then explain why
`create_before_destroy` cannot satisfy the remote uniqueness constraint. Use a
local mock or written plan; do not create paid cloud resources.

## Retrieval questions

1. What does `create_before_destroy` guarantee, and what does it not guarantee?
2. Why can it affect dependencies?
3. Why can removing a block bypass `prevent_destroy`?
4. When does `ignore_changes` still consider an argument?
5. What may appear in `replace_triggered_by`?

## Teach-back prompt

Review a proposed database replacement and explain lifecycle ordering, coexistence,
data migration, traffic cutover, validation, rollback, and recovery separately.

## Official sources

- [`lifecycle` reference](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)
- [Resource behavior](https://developer.hashicorp.com/terraform/language/resources)
- [`terraform_data`](https://developer.hashicorp.com/terraform/language/resources/terraform-data)
- [Plan JSON representation](https://developer.hashicorp.com/terraform/internals/json-format)

## Website storyboard

Create a replacement timeline with uniqueness, quota, health, and dependency
toggles. The learner sees why ordering alone cannot promise zero downtime.
