# 07.01 Supported state inspection and mutation

> Use Terraform's supported state interfaces, preserve the one-to-one binding
> invariant, and treat every mutation as an audited migration.

## Why this matters

State commands can rename or remove Terraform's management bindings without
changing the corresponding remote object. That makes them useful and dangerous:
an incorrect address can leave an object unmanaged or make the next plan propose a
duplicate.

## Learning outcomes

After this lesson, you should be able to:

- distinguish read-only inspection from binding mutation;
- use `state list` and `state show` safely;
- explain the effects of `state mv` and `state rm`;
- preserve backups, locking, ownership, and post-change evidence;
- prefer configuration-driven alternatives when a migration should be repeatable.

## Analogy: editing a museum catalog

Renaming a catalog entry does not move the artifact. Removing an entry does not
destroy the artifact; it only stops the catalog from tracking it.

### Where the analogy breaks

Terraform state participates directly in future plans. A missing binding can lead
Terraform to propose another object. Remote-state operations also involve backend
locking, credentials, and sensitive data that a paper catalog analogy ignores.

## First-principles reconstruction

### Inputs

- exact resource-instance addresses, including module and instance keys;
- latest locked backend state and a protected backup;
- matching configuration before and after the operation;
- provider import identity if ownership will be transferred.

### Constraints

One remote object must not be bound to two Terraform addresses. An address's source
and destination resource types must be compatible for a move. Shell quoting must
preserve addresses containing string keys. State contains sensitive data.

### Transformation

- `state list` enumerates tracked addresses.
- `state show ADDRESS` renders one instance for human inspection.
- `state mv SOURCE DESTINATION` changes a binding address.
- `state rm ADDRESS` removes a binding without requesting remote deletion.
- `state pull` and `state push` expose raw snapshots and belong to controlled
  recovery workflows, not routine refactoring.

### Outputs

A successful mutation changes Terraform's operational memory. Required evidence is
a before/after address inventory, protected backup, mutation log, and fresh full
plan showing the intended result.

## Execution model

```mermaid
flowchart LR
    I["Inspect exact address"] --> B["Backup and lock state"]
    B --> M{"Mutation needed?"}
    M -->|Rename binding| MV["state mv"]
    M -->|Stop management| RM["state rm or removed block"]
    MV --> P["Fresh full plan"]
    RM --> P
    P --> V{"No unintended create/delete?"}
    V -->|No| R["Restore or repair from evidence"]
    V -->|Yes| A["Record migration"]
```

## Worked example

```bash
terraform state list
terraform state show 'local_file.user["ada"]'
terraform state mv \
  'local_file.user["ada"]' \
  'local_file.member["ada"]'
terraform plan
```

The configuration must already declare the destination and no longer declare the
source. For a version-controlled refactor within one configuration, a `moved`
block is usually preferable because every workspace can apply the migration.

## Safe experiment

1. Apply two local files in a disposable configuration.
2. Record addresses and take a state backup.
3. Rename one configuration block and use `state mv` in this local-only state.
4. Confirm a no-change plan.
5. Run `state rm` on the other binding and observe—but do not apply—the proposed
   recreation while its configuration remains.
6. Restore/import as needed, then destroy both files.

## Failure laboratory

Attempt a dry run or plan for an address with an incorrect `for_each` key. Compare
the diagnostic with the exact state list and write a shell-quoting rule that would
prevent the mistake.

## Retrieval questions

1. Which state commands are read-only?
2. What remote action does `state rm` request?
3. Why can leaving configuration after `state rm` create risk?
4. When is a `moved` block preferable to `state mv`?
5. What proves a state mutation was successful?

## Teach-back prompt

Explain a binding rename and a management handoff, including invariants, backups,
locking, configuration changes, plan evidence, and rollback.

## Official sources

- [`terraform state`](https://developer.hashicorp.com/terraform/cli/commands/state)
- [`terraform state mv`](https://developer.hashicorp.com/terraform/cli/commands/state/mv)
- [`terraform state rm`](https://developer.hashicorp.com/terraform/cli/commands/state/rm)
- [Resource address reference](https://developer.hashicorp.com/terraform/cli/state/resource-addressing)

## Website storyboard

Use a catalog visualization where learners rename or remove bindings and predict
the next plan while remote objects remain visible separately.
