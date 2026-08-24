# 03.01 How Terraform creates a plan

> A plan is a provider-informed proposal built from configuration, prior state,
> refreshed object data, schemas, and values that may still be unknown.

## Why this matters

Calling Terraform a “three-way merge” is memorable but incomplete. Terraform does
not compare three uniform documents with a fixed truth table. Providers interpret
resource semantics, some values are unknown until apply, lifecycle rules can alter
actions, and different planning modes have different goals.

## Learning outcomes

After this lesson, you should be able to:

- distinguish configuration, prior state, refreshed state, and proposed new state;
- explain what normal, destroy, and refresh-only planning modes intend to do;
- identify known and unknown values in a plan;
- distinguish a speculative plan from a saved plan intended for apply;
- explain why a plan can become stale.

## Analogy: revising a building plan after an inspection

An architect has a requested design, the last recorded building plan, and a fresh
inspection report. Specialists use all three to propose work. Some final details,
such as a newly assigned serial number, cannot be known until construction.

### Where the analogy breaks

There is no universal comparison table that maps every difference to an HTTP verb.
Each provider defines schema and planning behavior for its resource types. A read
can normalize values, a provider can mark a change as replacement, lifecycle rules
can affect ordering, and remote data can change after the inspection.

## First-principles reconstruction

### Inputs

- current configuration and input values;
- prior Terraform state;
- provider schemas and provider planning logic;
- current remote-object data read during refresh, unless refresh is disabled;
- lifecycle rules, command options, and the selected planning mode.

### Constraints

Terraform must preserve dependencies and type rules. Values produced only by
remote creation or update remain unknown during planning. Refresh is an
observation step, not a guarantee that reality stays unchanged afterward.

### Transformation

In normal mode, Terraform reads managed remote objects, updates its working view,
compares the current configuration with prior state, asks providers to plan
resource changes, and assembles actions that should move managed objects toward
the configuration. Destroy mode proposes removal. Refresh-only mode proposes
state and root-output updates without proposing changes to remote objects.

### Outputs

A plan contains proposed actions, before/after values, unknown-value markers,
diagnostics, dependencies, and plan options. `terraform plan` alone does not apply
the proposed infrastructure changes.

## Execution model

```mermaid
flowchart LR
    C["Configuration + inputs"] --> P["Planning"]
    S["Prior state"] --> R["Refresh managed objects"]
    API["Current remote data"] --> R
    R --> P
    PS["Provider schemas + planning"] --> P
    O["Lifecycle + plan options"] --> P
    P --> N["Proposed new state"]
    P --> A["Create / update / replace / delete / no-op actions"]
    P --> U["Unknown values resolved later"]
```

## Worked example

```hcl
resource "random_id" "release" {
  byte_length = 4
}

resource "local_file" "release" {
  filename = "${path.module}/release-${random_id.release.hex}.txt"
  content  = "release ${random_id.release.hex}"
}
```

Before the first apply, `random_id.release.hex` is unknown. Terraform can still
plan the dependency and the file creation, but it cannot display the final
filename. Unknown does not mean erroneous; it means deferred until the producing
operation returns a value.

## Safe experiment

1. Use Lab 02 and predict which values will be unknown on the first plan.
2. Run `terraform plan -out=learning.tfplan`.
3. Inspect it with `terraform show` and `terraform show -json`.
4. Apply only the saved plan and compare the resolved values with your prediction.
5. Run a second plan and explain the no-change result.
6. Destroy the lab's local artifacts.

## Failure laboratory

Create a saved plan, then change its configuration before attempting to apply it.
Observe Terraform's protection against applying a plan whose configuration no
longer matches. Restore the lab afterward. Do not perform this experiment against
shared or production state.

## Retrieval questions

1. Why is planning more than comparing configuration directly with a cloud API?
2. What is the difference between refreshed state and prior state?
3. Why can a valid plan contain unknown values?
4. How does refresh-only mode differ from normal mode?
5. Why should automation apply a reviewed saved plan rather than create a new one?

## Teach-back prompt

Explain the inputs and output of normal planning without using the phrase
“three-way merge.” Then identify two reasons a speculative plan can become stale.

## Official sources

- [`terraform plan`](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Terraform CLI workflow](https://developer.hashicorp.com/terraform/cli/run)
- [Resource instance change lifecycle](https://developer.hashicorp.com/terraform/plugin/framework/resources/plan-modification)
- [Plan representation and unknown values](https://developer.hashicorp.com/terraform/internals/json-format)

## Website storyboard

Build a planning workbench with five input cards. Readers toggle refresh and
planning modes, then predict actions and unknown values before revealing the plan.
