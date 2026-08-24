# 07.02 Declarative refactoring with `moved` blocks

> A `moved` block tells Terraform to reinterpret an existing address as a new
> address before planning, making a refactor repeatable across workspaces.

## Why this matters

Renaming a resource or moving it into a module looks like delete-and-create unless
Terraform also knows the old-to-new address relationship. Recording that relation
in configuration lets code review and every environment see the same migration.

## Learning outcomes

After this lesson, you should be able to:

- write moves for resources, instances, and module addresses;
- predict a plan with and without the move;
- migrate between `count` and `for_each` identities deliberately;
- explain compatibility implications of deleting historical moves;
- distinguish address continuity from availability guarantees.

## Analogy: postal forwarding after an office move

A forwarding record maps an old office address to a new one so correspondence
continues during transition. Teams that update later can still follow the path.

### Where the analogy breaks

A moved block changes Terraform's address interpretation, not the remote object or
its API configuration. If the new resource declaration changes provider type or
arguments incompatibly, the plan may still update or replace the object.

## First-principles reconstruction

### Inputs

- a source address that may exist in state;
- a compatible destination address declared by the new configuration;
- the correct instance mapping for `count` or `for_each` changes;
- all supported upgrade paths for module consumers and workspaces.

### Constraints

Each existing object can map to only one destination. Source and destination kinds
must be compatible. A workspace that already completed a move normally treats the
block as a no-op. Removing old moves can break consumers that upgrade from an older
version without passing through intermediate releases.

### Transformation

Before planning the destination, Terraform checks state for the source address and
renames the object to the destination address in its working state. It then plans
the destination configuration normally.

### Outputs

A correct pure refactor plan reports the address move without remote create/delete.
Any additional provider-planned change must be reviewed separately. “No remote
replacement” is demonstrated by the plan; it is not guaranteed by the word moved.

## Execution model

```mermaid
flowchart LR
    O["Old configuration + state address"] --> C["New configuration"]
    C --> M["moved: old address → new address"]
    O --> M
    M --> P["Plan destination with existing binding"]
    P --> Q{"Additional argument/provider change?"}
    Q -->|No| N["Address-only migration"]
    Q -->|Yes| R["Review update or replacement separately"]
```

## Worked example

```hcl
resource "local_file" "member" {
  filename = "${path.module}/ada.txt"
  content  = "Ada"
}

moved {
  from = local_file.user
  to   = local_file.member
}
```

Instance identity migration must be explicit:

```hcl
moved {
  from = local_file.user[0]
  to   = local_file.user["ada"]
}
```

For published modules, retain moved blocks as compatibility history unless the
release policy intentionally makes a breaking change and documents the required
migration path.

## Safe experiment

1. Apply a local resource under its old address.
2. Rename it without a moved block and save the destructive plan as evidence.
3. Add the moved block and create a new plan.
4. Confirm the remote path and content are unchanged and actions are address-only.
5. Apply, plan again, and verify idempotence.
6. Destroy the local object.

## Failure laboratory

Map two old instances to the same destination or use an incompatible destination.
Capture the diagnostic and explain which identity invariant it protects. Restore
the valid mapping.

## Retrieval questions

1. When does Terraform consult the `from` address?
2. Why does a moved block work across multiple workspaces?
3. Can a moved block prevent all provider-planned changes?
4. How do you migrate numeric indices to domain keys?
5. Why might a module retain old moved blocks?

## Teach-back prompt

Design a root-to-child-module refactor and prove, from plans for old and already
migrated state, that the change is compatible.

## Official sources

- [Refactor with `moved` blocks](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring)
- [`moved` block reference](https://developer.hashicorp.com/terraform/language/block/moved)
- [Refactor state](https://developer.hashicorp.com/terraform/language/state/refactor)
- [Module compatibility promises](https://developer.hashicorp.com/terraform/language/modules/develop/refactoring#remove-a-moved-block)

## Website storyboard

Animate old and new addresses around one unchanged remote object. A version slider
shows how retained move chains support workspaces upgrading at different times.
