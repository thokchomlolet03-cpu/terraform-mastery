# 03.03 Graph walking and bounded concurrency

> Terraform can operate independent graph nodes concurrently while dependency
> edges and the `-parallelism` limit bound what is ready and active.

## Why this matters

Parallelism can reduce run time, but increasing it blindly can amplify API
throttling, quota pressure, eventual-consistency failures, and blast radius.
Internal goroutine and channel details are useful when developing Terraform Core,
but users should reason from the documented graph and concurrency controls.

## Learning outcomes

After this lesson, you should be able to:

- identify ready, running, blocked, completed, and failed graph nodes;
- explain the difference between dependency ordering and concurrency limits;
- use `-parallelism` as a diagnostic or operational control;
- distinguish Terraform concurrency from provider retry behavior;
- explain why lowering parallelism cannot repair a missing dependency.

## Analogy: airport runways and departure clearances

Many aircraft may be ready, but runway capacity limits simultaneous departures.
An aircraft waiting for passengers is dependency-blocked; adding another runway
does not make those passengers arrive sooner.

### Where the analogy breaks

Terraform's graph changes by operation, and remote APIs have their own independent
concurrency, retry, and consistency behavior. `-parallelism` limits concurrent
operations during graph walking; it does not configure a provider's internal SDK,
remote service limits, or application traffic.

## First-principles reconstruction

### Inputs

- an acyclic operation graph;
- completed prerequisite nodes and newly available values;
- the `-parallelism` limit, which defaults to 10 for applicable CLI operations;
- provider and remote API behavior;
- cancellation and failure diagnostics.

### Constraints

A node cannot begin until its dependencies permit it. At most the configured
number of graph operations may run concurrently. Providers and remote services can
impose stricter effective limits. Some failures stop dependent work while already
completed operations remain real.

### Transformation

Terraform walks the graph, starts ready nodes within the concurrency bound,
records results, and makes dependent nodes eligible as prerequisites complete.
The exact scheduling and Go synchronization implementation are not public
configuration contracts and should not be the basis of module design.

### Outputs

The run produces ordered diagnostics, remote side effects during apply, and state
updates for completed operations. A failed apply is not a transaction rollback;
the next plan must inspect what succeeded and what remains.

## Execution model

```mermaid
stateDiagram-v2
    [*] --> Blocked
    Blocked --> Ready: dependencies satisfied
    Ready --> Running: concurrency slot available
    Running --> Complete: operation succeeds
    Running --> Failed: operation fails
    Complete --> [*]
    Failed --> [*]
```

For a graph `A → C`, `B → C`, and independent `D`, nodes A, B, and D may start
together if three slots are available. C becomes ready only after both A and B
complete. With `-parallelism=1`, the same dependencies hold but ready operations
run one at a time.

## Worked example

```bash
terraform plan -parallelism=1
terraform plan -parallelism=3
```

Compare traces or elapsed time only in a safe lab. Do not infer correctness from
speed. If results change because of an undeclared side-effect dependency, model
that dependency or redesign the ownership boundary.

## Safe experiment

1. Use Lab 01 or Lab 02 and draw its independent branches.
2. Run a normal plan with `TF_LOG=DEBUG`, redacting logs before sharing.
3. Repeat with `-parallelism=1`.
4. Compare operation overlap while confirming the proposed result is equivalent.
5. Unset `TF_LOG` and run the lab tests.

## Failure laboratory

Introduce a failure in one branch that has another independent branch. Predict
which nodes are blocked, which may already complete, and what the next plan will
show. Use only local resources and clean up after recording the evidence.

## Retrieval questions

1. What is the difference between a blocked node and a ready node?
2. What exactly does `-parallelism` limit?
3. Why can lowering parallelism reduce symptoms without fixing dependency design?
4. Who owns retries for a throttled API request?
5. Why must a failed apply be followed by a fresh plan?

## Teach-back prompt

Given a four-node graph and a parallelism limit of two, narrate the possible
execution order and explain which parts Terraform does not guarantee publicly.

## Official sources

- [Terraform dependency graph](https://developer.hashicorp.com/terraform/internals/graph)
- [`terraform plan` options](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [`terraform apply` options](https://developer.hashicorp.com/terraform/cli/commands/apply)
- [Resources and partial state behavior](https://developer.hashicorp.com/terraform/language/resources)

## Website storyboard

Create a graph scheduler with a parallelism slider. Color nodes by state and let
learners inject latency or failure to see dependencies and partial completion.
