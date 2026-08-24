# 05.03 Drift, refresh, and reconciliation decisions

> Refresh observes managed objects; a plan then shows whether configuration will
> restore, accept, ignore, replace, or otherwise respond to the observed difference.

## Why this matters

Not every external change is unwanted drift. Autoscaling, provider-computed
attributes, incident actions, and shared ownership may be intentional. Terraform
can detect differences, but humans must decide whether configuration or the remote
system represents the desired outcome.

## Learning outcomes

After this lesson, you should be able to:

- distinguish observed difference from undesired drift;
- explain refresh during normal planning;
- use refresh-only mode for an intentional state update;
- evaluate restore, codify, import, ignore, or transfer-ownership responses;
- explain the risks of `-refresh=false` and routine resource targeting.

## Analogy: inventory reconciliation after a night shift

A morning manager compares the approved inventory plan, last night's ledger, and
a physical count. A difference may be theft, spoilage, or an authorized emergency
transfer. Counting detects the difference; policy decides the response.

### Where the analogy breaks

Provider reads can normalize values, omit inaccessible details, or return computed
attributes. Remote systems may change between refresh and apply. Terraform manages
only its recorded objects and does not discover every unbound object automatically.

## First-principles reconstruction

### Inputs

- configuration intent and lifecycle rules;
- prior state bindings and attributes;
- provider reads of current managed objects;
- ownership policy and evidence for out-of-band changes;
- planning mode and refresh options.

### Constraints

Normal planning refreshes managed objects by default. `-refresh=false` trades
freshness for fewer reads and can produce an incomplete or incorrect plan.
Refresh-only mode proposes state/output changes but does not rewrite configuration.

### Transformation

Terraform reads each managed object as needed, updates its working state, and asks
providers to plan against configuration. Operators classify each difference and
choose a response: restore configuration, codify the accepted change, import or
move ownership, use narrowly justified `ignore_changes`, or remove management.

### Outputs

A normal plan proposes remote actions to align managed objects with configuration.
A refresh-only plan proposes state and root-output updates to match remote objects
without proposing remote-object mutations. Applying refresh-only may still leave a
future normal plan if configuration does not express the accepted outcome.

## Execution model

```mermaid
flowchart TD
    O["Observed difference after refresh"] --> I{"Was it intended?"}
    I -->|No| R["Review plan to restore configuration"]
    I -->|Yes| W{"Who should own the value?"}
    W -->|Terraform| C["Update configuration, then plan"]
    W -->|External system| B["Redesign boundary or narrow ignore_changes"]
    W -->|State record only| RO["Review and apply refresh-only"]
    C --> P["Normal reviewed apply"]
```

## Worked example

For a locally managed file:

1. Apply `content = "approved"`.
2. Manually change the file to `emergency`.
3. Run `terraform plan` and observe the proposed response.
4. Decide whether `approved` or `emergency` is desired.
5. If accepting `emergency`, update configuration first and plan again.

This keeps configuration as the reviewed expression of intent. Refresh-only is
appropriate when the goal is specifically to update state and outputs to an
intentional external change, with the consequence understood.

## Safe experiment

1. Use a local-only resource from Lab 04.
2. Predict its plan after an out-of-band edit and after out-of-band deletion.
3. Run normal and refresh-only plans without applying either.
4. Compare their intended outcomes.
5. Restore through configuration and run the verifier.

## Failure laboratory

Run a plan with `-refresh=false` after changing the local object. Compare it with a
normal plan and identify the stale assumptions. Do not combine this exercise with
`-target` or use either option against shared infrastructure.

## Retrieval questions

1. Why is every external difference not automatically undesired drift?
2. What does normal planning refresh by default?
3. What does refresh-only mode change, and what does it not change?
4. Why can the next normal plan differ after refresh-only apply?
5. When is ownership redesign better than `ignore_changes`?

## Teach-back prompt

Given a manual incident change, explain how you would preserve evidence, decide
ownership, update configuration or state, and prevent an accidental reversal.

## Official sources

- [`terraform plan` planning modes](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Refresh-only tutorial](https://developer.hashicorp.com/terraform/tutorials/state/refresh)
- [`ignore_changes`](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle#ignore_changes)
- [Resource targeting caveats](https://developer.hashicorp.com/terraform/cli/commands/plan#resource-targeting)

## Website storyboard

Present an incident-change decision tree. Learners choose restore, codify, accept
state, share ownership, or remove ownership and see the next normal plan.
