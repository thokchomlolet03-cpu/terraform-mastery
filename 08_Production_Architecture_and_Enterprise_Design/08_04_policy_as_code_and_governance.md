# 08.04 Policy as code and layered governance

> Governance converts organizational intent into scoped, testable decisions at multiple control points; a plan policy is one layer, not the whole system.

## Why this matters

Reviewers cannot consistently detect every prohibited region, missing tag, excessive privilege, or cost risk. Automated policy improves repeatability, but poor policies create false confidence, broad exceptions, and blocked delivery. Enterprise governance needs ownership, enforcement semantics, testing, evidence, and an exception lifecycle.

## Learning outcomes

After this lesson, you should be able to:

- select pre-plan, post-plan, pre-apply, and post-apply controls;
- distinguish advisory and mandatory enforcement;
- explain where Sentinel, OPA, and HCP run tasks fit;
- write policy requirements with unknown values in mind;
- design governed exceptions and policy tests.

## Analogy: building codes and inspections

A code defines acceptable outcomes, plan review catches design violations, site inspection checks execution, and a documented variance grants a narrow, time-limited exception.

### Where the analogy breaks

Terraform plans contain unknown and sensitive values, providers can behave differently at apply time, and policy engines differ in inputs and semantics. A passed plan policy is not proof that the deployed system remains compliant.

## First-principles reconstruction

### Inputs

- authoritative control statements and risk owners;
- configuration, plan, cost, identity, and external security data;
- enforcement scope and lifecycle stage;
- approved exception metadata.

### Constraints

Rules must handle create, update, delete, no-op, replacement, unknown, and absent values. Tool and HCP Terraform features vary by edition and execution mode. Enforcement must fail predictably when required policy services are unavailable.

### Transformation

Translate one control into machine-testable conditions, choose the earliest reliable stage, test allow/deny/unknown/exception cases, canary in advisory mode, then promote to mandatory with an owned remediation path.

### Outputs

Every run yields a decision, reason, policy version, evaluated evidence, scope, exception reference, and owner. Post-apply monitoring detects drift outside Terraform's run.

## Governance model

```mermaid
flowchart LR
    C["Configuration"] --> PRE["Pre-plan controls"]
    PRE --> P["Terraform plan"]
    P --> POST["Post-plan policy"]
    POST --> A["Approval / pre-apply gate"]
    A --> APPLY["Apply"]
    APPLY --> OBS["Post-apply evidence and drift monitoring"]
    E["Scoped exception"] --> POST
    E --> A
```

## Worked example

A requirement such as “production storage must be encrypted” is incomplete. Define covered resource types, acceptable encryption mechanisms, treatment of unknown values, delete actions, legacy resources, exception owner, expiry, and remediation link. Test at least:

- compliant creation;
- noncompliant creation;
- update that disables encryption;
- deletion;
- unknown planned value;
- valid and expired exceptions.

HCP Terraform policy sets can scope Terraform, Sentinel, or OPA policies to workspaces/projects. Enforcement and available inputs differ: for example, policy evaluations and policy checks are distinct. Run tasks integrate external tools at pre-plan, post-plan, pre-apply, or post-apply stages and can be advisory or mandatory.

## Safe experiment

1. Produce JSON from a local saved plan containing `terraform_data` objects.
2. Write a small read-only policy script that requires an `owner` input.
3. Test compliant, missing, unknown, delete, and exception fixtures.
4. Record machine-readable decisions without exposing the full plan.
5. Remove all temporary plans and state.

## Failure laboratory

Implement a policy that checks only create actions. Feed it an update that removes the protected property. Explain the bypass, add the missing action case, and preserve the regression fixture.

## Retrieval questions

1. Why is “policy passed” not equivalent to “system compliant”?
2. Which values and actions complicate plan policy?
3. When should a run task be pre-plan versus post-plan?
4. What makes an exception governable?
5. Which evidence must a policy decision retain?

## Teach-back challenge

Design enforcement for one security requirement from control statement through policy tests, rollout, exception, apply evidence, and post-deployment monitoring.

## Official sources

- [Manage HCP Terraform policy sets](https://developer.hashicorp.com/terraform/cloud-docs/workspaces/policy-enforcement/manage-policy-sets)
- [Policy enforcement results and stages](https://developer.hashicorp.com/terraform/enterprise/workspaces/policy-enforcement/view-results)
- [HCP Terraform run tasks](https://developer.hashicorp.com/terraform/cloud-docs/workspaces/settings/run-tasks)
- [Terraform plan representation for Sentinel](https://developer.hashicorp.com/sentinel/docs/features/terraform/tfplan-v2)

## Friction Hunter storyboard

Create a governance timeline where a learner places each control at a run stage, chooses enforcement, and tests bypasses caused by deletes, updates, unknowns, and expired exceptions.
