# 06.02 Reading and governing replacement plans

> Replacement is a planned delete-and-create pair whose order and impact must be
> evaluated from the plan, provider documentation, and system architecture.

## Why this matters

Resource replacement is sometimes harmless and sometimes catastrophic. A static
list of supposedly immutable cloud arguments becomes stale as providers and APIs
change. A durable skill is detecting replacement mechanically and evaluating the
specific object's data, dependencies, traffic, recovery, and ownership.

## Learning outcomes

After this lesson, you should be able to:

- recognize create, update, delete, and both replacement orderings;
- inspect machine-readable plan actions;
- identify the provider-planned attribute that requires replacement;
- assess stateful and stateless replacement differently;
- define approval evidence for destructive production plans.

## Analogy: replacing a bridge span

An engineering plan may replace one span. The notation alone does not reveal
whether traffic can use a temporary span, whether utilities cross it, or whether
the old structure contains irreplaceable historical material.

### Where the analogy breaks

Terraform plan symbols are UI summaries, not direct HTTP calls. A provider may use
multiple API requests, polling, and intermediate objects. Replacement can be
requested by provider planning, `-replace`, `replace_triggered_by`, or lifecycle
conditions rather than a single legacy `ForceNew` flag.

## First-principles reconstruction

### Inputs

- a saved non-speculative plan;
- provider version and resource documentation;
- plan JSON action arrays and before/after values;
- dependency, data, traffic, quota, and recovery architecture;
- environment-specific approval policy.

### Constraints

Replacement creates a new remote identity and removes an old one, but ordering can
differ. Sensitive plan data must be protected. Search text is insufficient as a
policy gate because output wording can change and not every impact appears as
“forces replacement.”

### Transformation

Terraform and the provider determine the action. Reviewers identify every delete
and replacement, classify criticality, verify coexistence and recovery, and approve
the exact saved plan. Automation should evaluate the documented JSON plan format
rather than screen-scraping terminal text.

### Outputs

In JSON plan output, common action arrays include:

| Actions | Meaning |
| --- | --- |
| `["create"]` | Create |
| `["update"]` | Update in place |
| `["delete"]` | Delete |
| `["delete", "create"]` | Replace: destroy then create |
| `["create", "delete"]` | Replace: create then destroy |
| `["no-op"]` | No operation |

## Execution model

```mermaid
flowchart LR
    S["Saved plan"] --> J["terraform show -json"]
    J --> D["Enumerate delete and replace actions"]
    D --> C["Classify state, traffic, dependencies, quota"]
    C --> E{"Evidence sufficient?"}
    E -->|No| X["Reject or redesign"]
    E -->|Yes| A["Approve exact plan artifact"]
```

## Worked example

```bash
terraform plan -out=tfplan
terraform show tfplan
terraform show -json tfplan > tfplan.json
```

Treat both artifacts as sensitive. A production gate should enumerate addresses
whose `change.actions` include `delete`, then require stronger approval for stateful
or externally consumed resources.

Review questions:

- Can old and new objects coexist under naming and quota rules?
- Where does durable data live, and is recovery tested?
- Which dependents will receive a new identity or endpoint?
- How is traffic shifted and health verified?
- What happens if creation succeeds but cutover or deletion fails?

## Safe experiment

1. Use a local `random_id` keeper change to create a replacement plan.
2. Save the plan and inspect its JSON action array.
3. Toggle `create_before_destroy` and compare ordering.
4. Add a dependent local file and inspect unknown values and dependencies.
5. Destroy all local resources.

## Failure laboratory

Write a deliberately incomplete approval rule that searches only for
`forces replacement`. Test it against JSON action arrays and explain which deletes
or replacement sources it misses. Replace it with structured evaluation.

## Retrieval questions

1. What do the two replacement action orderings mean?
2. Why are plan symbols not HTTP verb guarantees?
3. Which mechanisms can request replacement?
4. Why is plan JSON better for an automated policy gate?
5. What additional evidence is needed for a stateful replacement?

## Teach-back prompt

Present a replacement plan to a change board, separating Terraform actions,
provider behavior, service impact, data recovery, and rollback evidence.

## Official sources

- [`terraform plan`](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [`terraform show`](https://developer.hashicorp.com/terraform/cli/commands/show)
- [JSON change representation](https://developer.hashicorp.com/terraform/internals/json-format#change-representation)
- [Lifecycle replacement ordering](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle#create_before_destroy)

## Website storyboard

Build a plan-review console that highlights action arrays and asks learners to
approve or reject based on statefulness, coexistence, traffic, and recovery facts.
