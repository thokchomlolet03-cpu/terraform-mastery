# 06.03 Partial apply, degraded objects, and recovery

> Terraform apply is not a transactional rollback boundary; preserve evidence,
> inspect recorded and remote results, then create a fresh recovery plan.

## Why this matters

An apply can succeed for some graph nodes and fail for another. Automatically
destroying completed infrastructure could cause more damage, so Terraform records
results where possible and returns diagnostics. Recovery starts with observation,
not immediately rerunning or forcing replacement.

## Learning outcomes

After this lesson, you should be able to:

- explain why apply is non-atomic;
- distinguish a failed operation, partial state, and a tainted object;
- preserve run evidence and identify completed side effects;
- use `-replace` through a reviewed plan when replacement is justified;
- avoid legacy state mutation with `terraform taint`.

## Analogy: interrupted warehouse construction

If construction stops after the floor and walls are complete, the building does
not vanish. Recovery begins by inspecting the site and records, then planning the
remaining work or safe removal.

### Where the analogy breaks

Terraform graph branches may operate concurrently rather than in a numbered
sequence. Providers decide what state and diagnostics to return after partial
operations. Terraform may mark an object tainted in specific failure situations,
but not every failure produces a tainted instance.

## First-principles reconstruction

### Inputs

- an approved plan and apply logs;
- latest backend state and lock history;
- provider diagnostics and remote audit events;
- observed identities and conditions of affected objects;
- the original configuration, versions, inputs, and credentials.

### Constraints

Already completed remote effects remain unless explicitly changed. State writes
occur as Terraform records successful or partial results, subject to backend and
failure conditions. A stale original plan is not recovery evidence after reality
has changed.

### Transformation

On failure, Terraform stops or cancels work it cannot continue, records available
results, and exits non-zero. The operator freezes concurrent runs, preserves
artifacts, inventories state and remote reality, fixes the cause, creates a fresh
full plan, and chooses completion, replacement, import, or controlled removal.

### Outputs

Recovery produces a reviewed new plan and an incident record. It must explain what
succeeded, failed, remains unmanaged or degraded, and how state matches remote
reality after remediation.

## Execution model

```mermaid
flowchart TD
    F["Apply fails"] --> Z["Stop concurrent runs and preserve evidence"]
    Z --> I["Inspect state, remote objects, logs, and locks"]
    I --> C["Correct root cause"]
    C --> P["Create fresh full plan"]
    P --> D{"Recovery action"}
    D -->|Continue| A["Apply remaining changes"]
    D -->|Replace| R["Reviewed -replace plan"]
    D -->|Repair binding| M["Import/move/remove with backup"]
```

## Worked example

Prefer an explicit replacement request in a plan:

```bash
terraform plan -replace='local_file.example' -out=recovery.tfplan
terraform show recovery.tfplan
terraform apply recovery.tfplan
```

`terraform taint` is deprecated because it modifies state before the replacement
plan is reviewed. `-replace` expresses the intent during planning and can be
preserved in the exact plan artifact.

## Safe experiment

Use Lab 04's local-only failure scenario.

1. Predict which independent and dependent nodes can complete.
2. Run the intentional failing apply.
3. Preserve output and inspect `terraform state list` plus local artifacts.
4. Fix the configured cause and create a fresh plan.
5. Apply recovery, verify, and destroy the lab.

## Failure laboratory

After the intentional failure, compare the original plan with a newly generated
plan. List every reason the original artifact is no longer an accurate recovery
proposal.

## Retrieval questions

1. Why does Terraform not roll back all completed operations automatically?
2. Does every failed resource become tainted?
3. What evidence should be frozen after an apply failure?
4. Why is a fresh plan required?
5. Why is `-replace` preferred over `terraform taint`?

## Teach-back prompt

Lead a five-minute partial-apply incident review covering containment, evidence,
state, remote reality, root cause, recovery choice, and post-recovery verification.

## Official sources

- [Resource behavior](https://developer.hashicorp.com/terraform/language/resources)
- [`-replace` planning option](https://developer.hashicorp.com/terraform/cli/commands/plan#replace-address)
- [`terraform taint` deprecation](https://developer.hashicorp.com/terraform/cli/commands/taint)
- [State inspection](https://developer.hashicorp.com/terraform/cli/commands/state)

## Website storyboard

Simulate three graph branches where one fails. Learners inventory completed,
blocked, failed, and uncertain effects before they may generate a recovery plan.
