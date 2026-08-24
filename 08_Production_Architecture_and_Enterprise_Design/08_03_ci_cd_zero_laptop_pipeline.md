# 08.03 Governed Terraform delivery pipelines

> Production automation should turn an approved revision into a controlled run with short-lived identity, policy gates, serialized state access, and durable evidence.

## Why this matters

Moving `terraform apply` off a laptop is only one control. A runner can still apply the wrong revision, reuse excessive credentials, expose a plan, bypass approval, or act on stale state. The whole chain must preserve identity, artifact, environment, and authorization.

## Learning outcomes

After this lesson, you should be able to:

- distinguish speculative, saved, and normal plan-and-apply runs;
- design a trustworthy pull-request and merge workflow;
- explain why a pull-request plan usually must not be applied after merge;
- use short-lived workload identity and protected environments;
- define evidence, concurrency, and recovery controls.

## Analogy: an airport departure process

Code review is the ticket check, policy is security screening, the saved plan is a manifest for one flight, approval opens the gate, and the execution identity authorizes the aircraft—not the passenger's personal keys.

### Where the analogy breaks

Infrastructure can drift while approval is pending, providers make external API calls, and a saved plan can contain sensitive data. A pipeline is a distributed security system, not a single checkpoint.

## First-principles reconstruction

### Inputs

- an immutable commit or configuration version;
- pinned Terraform/provider dependencies;
- backend configuration and current state;
- short-lived execution identity, policy, approval, and change metadata.

### Constraints

A speculative plan is for review and cannot itself authorize an apply. A pull-request plan usually represents a different revision than the post-merge commit. Saved plans are opaque, sensitive artifacts and become stale if their state lineage changes.

### Transformation

On a pull request, format, validate, test, scan, and create a speculative plan. After merge, create a new plan from the protected revision. Run policy and human gates against that exact run, then apply that saved plan in the same governed context.

### Outputs

The system records source revision, tool versions, plan, approvals, policy results, actor/workload identity, apply result, state version, and incident path.

## Run model

```mermaid
sequenceDiagram
    actor D as Developer
    participant V as Protected VCS
    participant R as Trusted runner
    participant G as Policy and approval
    participant C as Cloud and state
    D->>V: Pull request
    V->>R: Test + speculative plan
    R-->>V: Review evidence
    D->>V: Approved merge
    V->>R: Immutable merged revision
    R->>C: Read state with short-lived identity
    R->>R: Create saved plan
    R->>G: Evaluate exact run
    G-->>R: Authorized
    R->>C: Apply saved plan
    R-->>V: Durable result and provenance
```

## Worked example

```bash
terraform fmt -check -recursive
terraform init -input=false
terraform validate
terraform test
terraform plan -input=false -out=tfplan
# policy and approval inspect this run
terraform apply -input=false tfplan
```

Keep `tfplan` within the protected job or artifact boundary, restrict downloads, set retention, and never publish raw plan JSON to an untrusted pull request. Use OIDC or another workload federation mechanism rather than long-lived cloud secrets. Serialize applies per state while allowing safe checks to run concurrently.

## Safe experiment

1. Use a local-file root in a temporary directory.
2. Record its commit-like source checksum and create a saved plan.
3. Change configuration before applying and explain why applying the old artifact would not represent the new source.
4. Discard it, create a new saved plan, apply, and capture evidence.
5. Destroy and remove the plan artifact.

## Failure laboratory

Create a saved plan, perform a separate apply that changes its state, then attempt the old plan. Observe stale-plan protection. Write the pipeline rule that ensures replanning occurs after a changed state or merged revision.

## Retrieval questions

1. Why is a pull-request plan generally not the merge apply artifact?
2. What makes a saved plan sensitive?
3. Which identity should reach the cloud control plane?
4. What must be serialized per state?
5. Which evidence connects source, approval, and apply?

## Teach-back challenge

Threat-model a Terraform pipeline from untrusted pull request to production apply. Explain revision binding, identity, secrets, state locking, approval, policy, evidence, and recovery.

## Official sources

- [`terraform plan`](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [`terraform apply`](https://developer.hashicorp.com/terraform/cli/commands/apply)
- [HCP Terraform remote saved plans](https://developer.hashicorp.com/terraform/enterprise/workspaces/run/cli)
- [Manage sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)

## Friction Hunter storyboard

Animate two tracks: an untrusted speculative run and a protected post-merge saved-plan run. Learners must attach the correct revision, identity, approval, and artifact before apply unlocks.
