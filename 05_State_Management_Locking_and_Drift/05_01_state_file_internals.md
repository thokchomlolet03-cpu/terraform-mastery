# 05.01 State as bindings and operational memory

> Configuration expresses intent, remote systems hold objects, and Terraform state
> records which resource instance is bound to which remote object plus the metadata
> needed to manage it.

## Why this matters

Treating state as a disposable cache risks duplicate objects or lost management.
Treating it as unquestionable cloud truth is also wrong: remote objects can drift,
and refresh can update Terraform's view. The useful model is operational memory
whose bindings must preserve a one-to-one relationship.

## Learning outcomes

After this lesson, you should be able to:

- explain the primary purpose of state bindings;
- distinguish configuration intent, prior state, and current remote data;
- explain Terraform's one-resource-instance-to-one-object expectation;
- inspect state through supported CLI and JSON interfaces;
- recover disposable working data without casually deleting authoritative state.

## Analogy: a property registry

A registry links a legal parcel reference to a physical property and records
metadata required to administer it. Losing the registry does not demolish the
building, but it does break the trusted link used for future administration.

### Where the analogy breaks

Terraform state is a versioned implementation format, not a legal authority or a
general asset inventory. It can be refreshed from providers, contains only what
Terraform and providers record, and may include sensitive values. Its raw JSON is
not a stable integration contract.

## First-principles reconstruction

### Inputs

- resource-instance addresses from configuration;
- remote-object identities returned or imported through providers;
- attributes, dependency metadata, outputs, and provider-specific private data;
- the selected workspace and backend.

### Constraints

Terraform expects each managed remote object to be bound to one resource instance.
Concurrent or manual mutations must not create competing snapshots. State format
can evolve, so direct parsing and editing create maintenance and corruption risk.

### Transformation

After successful lifecycle operations, Terraform records or updates bindings and
object data. Refresh reads managed objects through providers and updates the
working state used for planning. Supported state, import, moved, and removed
operations change bindings deliberately.

### Outputs

A state snapshot supports later planning, dependency behavior, outputs, and
resource-instance lookup. Local backends normally write `terraform.tfstate` and a
backup; remote backends store authoritative state remotely and may keep only
working metadata locally.

## Execution model

```mermaid
flowchart LR
    C["Configuration address"] --> B["State binding"]
    B --> I["Remote object identity"]
    API["Provider read of remote object"] --> W["Working state"]
    B --> W
    W --> P["Plan"]
    C --> P
    P --> A["Apply operations"]
    A --> B
```

## Worked example

```hcl
resource "local_file" "lesson" {
  filename = "${path.module}/state-lesson.txt"
  content  = "state binds this address to this local object"
}
```

After apply, inspect through supported interfaces:

```bash
terraform state list
terraform state show local_file.lesson
terraform show -json
terraform output -json
```

Use the JSON output formats documented for external consumption. Do not write
automation against undocumented fields from raw state snapshots when a supported
interface exists.

## Safe experiment

1. Apply the local-only example in a temporary directory.
2. Record its Terraform address and operating-system path.
3. Run `terraform state list` and `terraform state show`.
4. Change the file manually and run `terraform plan` to observe refresh and drift.
5. Apply or destroy the local object, then remove the temporary directory.

## Failure laboratory

Copy the directory without its state and run a plan. Observe that the existing
file alone does not recreate the missing binding. Do not apply the duplicate plan;
restore the original state and destroy normally.

## Retrieval questions

1. What is the primary purpose of Terraform state?
2. Why is state neither a disposable cache nor perfect remote truth?
3. What one-to-one invariant does Terraform expect?
4. Which commands provide supported inspection interfaces?
5. Why is direct raw-state editing dangerous?

## Teach-back prompt

Explain what remains in the remote system, what is lost operationally, and what
must be reconstructed when a valid state snapshot is lost.

## Official sources

- [Terraform state](https://developer.hashicorp.com/terraform/language/state)
- [Purpose of state](https://developer.hashicorp.com/terraform/language/state/purpose)
- [`terraform state`](https://developer.hashicorp.com/terraform/cli/commands/state)
- [JSON output format](https://developer.hashicorp.com/terraform/internals/json-format)

## Website storyboard

Animate a binding between configuration address and remote identity. Let learners
remove configuration, state, or the remote object and predict the next plan.
