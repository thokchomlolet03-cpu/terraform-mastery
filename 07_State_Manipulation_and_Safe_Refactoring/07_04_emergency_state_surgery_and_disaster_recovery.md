# 07.04 State incident recovery without speculative surgery

> Prefer backend recovery and supported binding operations; raw state push is an
> exceptional last resort that requires isolation, backups, review, and escalation.

## Why this matters

Editing serials, lineages, provider-private bytes, or resource arrays by hand is
not a standard disaster-recovery skill. It can bypass safeguards and create a
snapshot Terraform or a provider cannot interpret. Recovery should minimize
unverified mutation and preserve a path back.

## Learning outcomes

After this lesson, you should be able to:

- triage lock, access, backend, binding, provider, and corruption incidents;
- choose backend version restore, import/move/remove, or support escalation;
- explain the safety checks performed by `state push`;
- define the exceptional approval gate for `state push -force`;
- verify recovery with state, plan, remote, and audit evidence.

## Analogy: restoring a database from a trusted backup

Operators first stop writers, preserve logs, identify a known-good backup, and
test restoration. They do not begin by hex-editing the production database.

### Where the analogy breaks

Terraform state is coupled to configuration, provider schemas, remote identities,
and backend lineage. A syntactically valid JSON file can still be semantically
wrong. A no-error refresh-only plan can update state but does not prove ownership,
configuration intent, or absence of unintended future changes.

## First-principles reconstruction

### Inputs

- incident timeline, logs, lock information, and actor inventory;
- immutable copies of current and historical backend state;
- exact configuration, Terraform version, provider locks, and credentials;
- remote-object inventory and audit logs;
- backend recovery features and vendor support paths.

### Constraints

No other writer may run during recovery. State and backups are sensitive. The
`state push` command checks lineage and serial to reduce accidental overwrite;
`-force` disables those protections. Raw state format and provider-private data are
not supported hand-editing interfaces.

### Transformation

Classify the incident before acting:

1. Active/stale lock → verify holder and use normal unlock or tightly governed
   force-unlock.
2. Access/backend outage → restore service; do not mutate state.
3. Wrong/missing binding → use moved, removed, import, or supported state commands.
4. Bad snapshot → restore a verified backend version where possible.
5. Suspected format/provider corruption → preserve evidence and escalate to
   HashiCorp/provider/backend support before raw mutation.

### Outputs

Recovery is complete only when exclusive writing is restored, state parses,
bindings match remote identities, a fresh full plan contains only expected actions,
and backend/audit controls show no competing writes.

## Execution model

```mermaid
flowchart TD
    I["State incident"] --> F["Freeze writers and preserve evidence"]
    F --> C{"Classify cause"}
    C -->|Lock/access| L["Restore lock or backend service"]
    C -->|Binding| B["Moved/removed/import/state command"]
    C -->|Snapshot| V["Restore verified backend version"]
    C -->|Unknown corruption| S["Escalate with immutable evidence"]
    L --> P["Fresh full plan + remote inventory"]
    B --> P
    V --> P
    S --> P
```

## Worked example

A conservative response to accidental `state rm` is usually:

1. stop all runs;
2. preserve the current state and audit trail;
3. confirm the remote object's identity;
4. restore the binding with an import block;
5. review the full plan for any changes;
6. apply and verify one-to-one ownership.

Do not edit a resource object back into raw JSON.

## Safe experiment

In a disposable local-state directory only:

1. Apply one local resource and copy its state as a protected lab backup.
2. Remove its binding with a supported command.
3. Restore it using an import block.
4. Confirm a no-change or explicitly expected plan.
5. Compare the restored binding with the backup, then destroy the lab.

## Failure laboratory

Read the `state push` documentation and write an approval record for a hypothetical
`-force` request. It must prove why lineage/serial checks are wrong, why safer
recovery paths fail, who has isolated writers, which immutable backup exists, and
how rollback will be tested. Do not run the command.

## Retrieval questions

1. Why is syntactically valid state not necessarily correct state?
2. What safety checks does `state push` normally perform?
3. Which recovery paths precede raw state mutation?
4. What evidence is required before `-force` could be considered?
5. Why is a refresh-only plan insufficient as the only recovery test?

## Teach-back prompt

Lead a state incident tabletop from detection through containment, classification,
recovery selection, approval, execution, validation, and post-incident controls.

## Official sources

- [Refactor Terraform state](https://developer.hashicorp.com/terraform/language/state/refactor)
- [Remove a resource from state](https://developer.hashicorp.com/terraform/language/state/remove)
- [`terraform state push`](https://developer.hashicorp.com/terraform/cli/commands/state/push)
- [State locking and force-unlock](https://developer.hashicorp.com/terraform/language/state/locking)

## Website storyboard

Create an incident triage simulator. Raw state push stays locked unless learners
exhaust safer paths and provide isolation, backup, approval, and rollback evidence.
