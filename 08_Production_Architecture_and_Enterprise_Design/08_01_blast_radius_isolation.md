# 08.01 Blast-radius isolation and stack boundaries

> Split state where ownership, lifecycle, privilege, or failure domains differ—not merely because a directory has become large.

## Why this matters

A state boundary is an operational boundary. It changes who can plan and apply, what is locked together, which failures can interfere, and how stacks exchange data. Too little separation creates contention and broad privileges; too much creates dependency sprawl and coordination work.

## Learning outcomes

After this lesson, you should be able to:

- select state boundaries using explicit decision criteria;
- distinguish a module boundary from a state boundary;
- design a versioned cross-stack contract;
- explain the security trade-off of `terraform_remote_state`;
- sequence changes without creating circular ownership.

## Analogy: watertight compartments

A ship contains flooding by dividing the hull into compartments. Each door reduces the area one leak can affect, but too many doors slow movement and require coordination.

### Where the analogy breaks

Terraform stacks are not physically isolated. They can share cloud accounts, APIs, quotas, identities, and downstream contracts. Separate state limits Terraform's direct transaction and lock scope; it does not automatically isolate the cloud platform.

## First-principles reconstruction

### Inputs

- resource ownership and team boundaries;
- change frequency and release cadence;
- privilege requirements and sensitive-data exposure;
- dependency direction, recovery targets, and provider/API limits.

### Constraints

Each remote object should have one owning resource address. A stack can make one atomic plan only across objects in its own state. Cross-stack values are eventually coordinated contracts, not expression edges in one graph.

### Transformation

Group resources that must change together. Split groups when independent lifecycle, access, risk, or recovery is more valuable than atomic planning. Publish the smallest stable interface needed by consumers.

### Outputs

The design produces root modules with separate state, named owners, narrow execution identities, directional contracts, and a documented deployment and recovery order.

## Decision model

```mermaid
flowchart TD
    R["Candidate resources"] --> T{"Must change atomically?"}
    T -->|Yes| S["Keep in one state"]
    T -->|No| B{"Different owner, privilege, lifecycle, or recovery domain?"}
    B -->|No| S
    B -->|Yes| X["Split state"]
    X --> C["Publish a minimal contract"]
    C --> D["Authorize consumer only to contract"]
    D --> O["Document order and failure handling"]
```

## Worked example

An organization might separate `network-prod`, `data-prod`, and `app-prod` because they have different privileges, owners, and change rates. The network stack publishes subnet IDs into an approved configuration store. The app stack reads only those keys.

`terraform_remote_state` is convenient, but a reader authorized to fetch outputs can access the full snapshot through the backend. Do not use it where state contains data the consumer must not read. HCP Terraform users should consider `tfe_outputs`; other platforms can publish DNS records, parameter-store values, or provider-specific discovery data.

## Safe experiment

1. Use Lab 05's local tier roots and contract files.
2. Predict which tier fails when a required upstream contract is absent.
3. Apply tiers in order and inspect only the published JSON contracts.
4. Compare this with placing all resources in one root module.
5. Destroy in reverse order and confirm no state or contract artifacts remain.

## Failure laboratory

Rename an upstream contract key without changing its consumer. Observe the consumer failure, then design a compatible migration: publish both versions, update consumers, and remove the old key only after evidence shows no readers remain.

## Retrieval questions

1. Which four signals justify a state boundary?
2. What atomic capability is lost after a split?
3. Why is a module boundary not necessarily a state boundary?
4. What access does a remote-state consumer effectively require?
5. How do you prevent a cross-stack contract cycle?

## Teach-back prompt

Defend a three-stack production design. Name its owners, privileges, lifecycle, contracts, sequencing, failure modes, and the evidence that each boundary reduces risk.

## Official sources

- [Remote state](https://developer.hashicorp.com/terraform/language/state/remote)
- [`terraform_remote_state` and alternatives](https://developer.hashicorp.com/terraform/language/state/remote-state-data)
- [S3 backend locking and recovery guidance](https://developer.hashicorp.com/terraform/language/backend/s3)
- [Module composition](https://developer.hashicorp.com/terraform/language/modules/develop/composition)

## Website storyboard

Let learners move resources between state compartments. Show lock scope, execution identity, contract edges, and the failure radius for each proposed layout.
