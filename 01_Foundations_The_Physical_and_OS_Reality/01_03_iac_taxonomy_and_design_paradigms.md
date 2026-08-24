# 01.03 Choosing the right automation boundary

> Compare tools by the state they own and the lifecycle they control, not by
> whether they all use configuration files.

## Why this matters

“Terraform versus Ansible” is usually the wrong question. The useful design
question is: **which system owns which objects and reconciles which lifecycle?**

## Learning outcomes

- Classify tools by ownership, execution model, and lifecycle.
- Separate infrastructure provisioning, image creation, and application delivery.
- Explain mutable and immutable strategies without treating either as absolute.
- Select Terraform only when its state and provider model fit the problem.

## Analogy: layers of a theatre production

- A contractor creates the theatre: infrastructure provisioning.
- A workshop builds reusable sets: artifact or image creation.
- A stage crew configures the venue: configuration management.
- A stage manager coordinates scenes: workload orchestration.
- A script repository records approved intent: version control and GitOps.

One team can perform several roles, but confused ownership creates conflicting
work.

### Where the analogy breaks

Software layers overlap. Terraform providers can configure SaaS or Kubernetes
objects, and configuration tools can create cloud resources. These categories
describe primary ownership models, not hard technical laws.

## First-principles classification

### 1. What objects does the system own?

Cloud networks, IAM policies, images, OS packages, workloads, DNS records, and
database migrations have different lifecycles.

### 2. What memory does it keep?

Terraform maps addresses to remote objects through state. Other systems may query
reality directly, store desired state in a control plane, or keep no ownership
record.

### 3. Who initiates reconciliation?

- **Push:** an operator or CI runner starts an operation.
- **Pull:** an agent or controller repeatedly observes and reconciles desired state.

Terraform CLI normally uses triggered runs. Kubernetes controllers are a classic
continuous reconciliation model.

### 4. How are changes introduced?

- **Mutable:** alter an existing object when supported.
- **Immutable:** create a replacement, shift use, and retire the prior object.

Terraform supports both. Provider behavior and the target API determine whether a
change updates in place or requires replacement.

## Responsibility map

```mermaid
flowchart TD
    V[Version-controlled intent] --> B[Build artifacts or images]
    V --> T[Terraform provisions infrastructure]
    B --> T
    T --> O[Workload orchestrator deploys applications]
    T --> C[Configuration system manages guest settings]
    O --> M[Runtime monitoring and reconciliation]
    C --> M
```

The arrows are dependencies, not a mandatory product stack.

## Decision table

| Need | Likely primary mechanism | Why |
| --- | --- | --- |
| Provision a VPC and managed database | Terraform provider | Durable remote objects with dependencies |
| Build a hardened VM image | Image build pipeline | Produces a versioned artifact |
| Install packages inside long-lived VMs | Configuration management | Owns guest configuration |
| Continuously maintain application replicas | Runtime controller | Reconciles workloads continuously |
| Release a new application revision | Delivery pipeline | Owns application rollout |
| Run a one-time data migration | Purpose-built imperative job | Ordered business operation |

## Declarative does not mean safe

A declarative configuration can request deletion, public access, or an expensive
fleet. Safety comes from reviewed plans, policy, validation, restricted
credentials, tests, and small blast radii—not syntax alone.

## Mutable versus immutable

```mermaid
stateDiagram-v2
    [*] --> Version1
    Version1 --> PatchedVersion1: mutable update
    Version1 --> Version2: create replacement
    Version2 --> TrafficShifted: validate and shift
    TrafficShifted --> Version1Retired: retire old version
```

Neither is universally correct. Databases often need managed in-place evolution;
stateless application instances are frequently safer to replace.

## Safe experiment

Choose five objects from a familiar system. For each, record its desired-state
owner, current-state source, trigger model, update behavior, and rollback method.
Mark any object with two competing owners; it is a likely source of drift.

## Failure laboratory

Imagine Terraform and a deployment script both set a Cloud Run service's image and
scaling fields. Walk through alternating runs. Assign one authoritative owner for
service configuration and one controlled mechanism for releasing an image.

## Retrieval questions

1. Why is object ownership more useful than product labels?
2. Does Terraform guarantee immutable infrastructure?
3. How does a triggered run differ from continuous reconciliation?
4. When is an imperative job more appropriate than Terraform?
5. What failure occurs when two systems own the same field?

## Teach-back prompt

Explain the layers using the theatre analogy. Then classify one real system and
identify any overlapping ownership.

## Official sources

- [What is Terraform?](https://developer.hashicorp.com/terraform/intro)
- [Terraform language](https://developer.hashicorp.com/terraform/language)
- [Resource behavior](https://developer.hashicorp.com/terraform/language/resources/behavior)
- [Terraform workflow](https://developer.hashicorp.com/terraform/cli/run)

## Website storyboard

Build a draggable ownership map. Readers place objects into provisioning, image,
configuration, runtime, or migration layers. Warn when two tools own the same
field.
