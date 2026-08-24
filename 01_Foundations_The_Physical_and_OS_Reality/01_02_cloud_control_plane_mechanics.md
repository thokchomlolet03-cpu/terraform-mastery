# 01.02 From configuration to a cloud API

> Terraform Core decides *what operation is needed*; a provider decides *how to
> communicate with the target system*.

## Why this matters

A resource block is not a direct cloud API request. It participates in Terraform's
configuration model, provider schema, dependency graph, state mapping, and plan
before a provider may call a remote API.

## Learning outcomes

- Distinguish a cloud console, control plane, Terraform Core, and provider.
- Explain how provider schemas give meaning to resource arguments.
- Describe the plan-and-apply path without inventing provider internals.
- Explain why console and Terraform workflows can produce similar outcomes through
  different requests.

## Analogy: Terraform Core as a general contractor

A building owner provides a specification. A general contractor coordinates
specialists. An electrician knows the electrical interface; a plumber knows the
plumbing interface.

| Construction | Terraform |
| --- | --- |
| Building specification | Terraform configuration |
| General contractor | Terraform Core |
| Specialist contract | Provider schema and protocol |
| Electrician or plumber | Provider plugin |
| Permit office or utility | Remote control-plane API |
| Inspection record | Plan, diagnostics, and state |

### Where the analogy breaks

Terraform does not understand business intent. It evaluates configuration and
provider responses. A valid and successful configuration can still describe a bad
architecture.

## First-principles reconstruction

### The target system

A cloud control plane exposes authenticated operations through interfaces. The
browser console is one client. CLIs, SDKs, and Terraform providers are other
clients.

They do not necessarily send identical requests. A console may use private or
composite endpoints; a provider may use a public SDK and several API calls. The
accurate claim is that both request control-plane changes—not that their packets
are identical.

### The provider contract

Terraform loads a required provider and requests schema information. The schema
defines resource types, data sources, arguments, attributes, value types, and
behavior the provider communicates to Core.

Without a provider schema, this block has no complete operational meaning:

```hcl
resource "example_server" "web" {
  size = "small"
}
```

Terraform language identifies a resource block. Only the provider can define
whether `size` is valid and how the resource operations work.

## Plan request flow

```mermaid
sequenceDiagram
    participant U as Operator or CI
    participant C as Terraform Core
    participant S as State storage
    participant P as Provider plugin
    participant A as Remote API

    U->>C: terraform plan
    C->>C: Load configuration and variables
    C->>P: Start provider and request schema
    C->>S: Read prior state
    C->>P: Read or plan managed objects
    P->>A: Query remote objects as required
    A-->>P: Current API representation
    P-->>C: Typed values and diagnostics
    C->>C: Build and walk the plan graph
    C-->>U: Proposed actions and diagnostics
```

The exact protocol varies by version. The durable model is that Core coordinates
the operation and providers mediate target-specific behavior.

## Apply request flow

```mermaid
flowchart TD
    P[Reviewed plan] --> G[Apply graph]
    G --> N1[Ready operation A]
    G --> N2[Ready operation B]
    N1 --> PR1[Provider operation]
    N2 --> PR2[Provider operation]
    PR1 --> API[Remote control plane]
    PR2 --> API
    API --> RES[Provider returns object data]
    RES --> ST[Terraform records resulting state]
```

Independent vertices may run concurrently. Dependencies constrain ordering. API
acceptance may precede resource readiness, so providers often poll or retry.

## Worked example

```hcl
terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.0"
    }
  }
}

resource "local_file" "message" {
  filename = "${path.module}/generated/message.txt"
  content  = "Terraform reached a provider boundary."
}
```

Core understands the language and graph. The `local` provider defines
`local_file` and implements the filesystem operation.

## Safe experiment

1. Put the example in a temporary directory.
2. Predict what `terraform init` downloads.
3. Run `terraform providers schema -json` and locate `local_file`.
4. Run `terraform plan -out=tfplan`.
5. Compare `terraform show tfplan` with `terraform show -json tfplan`.
6. Apply the saved plan, inspect the file, and destroy the resource.

## Failure laboratory

Replace `content` with an unsupported argument name. Decide whether the target
system must be contacted before Terraform rejects it. Use the diagnostic to
identify the validation layer.

## Retrieval questions

1. Why can Core parse a block without knowing how to create its resource?
2. What does a provider schema contribute?
3. Why is “the console and Terraform send identical packets” unsafe?
4. Which component maps resource operations to a target API?
5. Why can API acceptance and resource readiness be different moments?

## Teach-back prompt

Use the contractor analogy to explain Core, providers, and the control plane, then
explain where the analogy fails.

## Official sources

- [Terraform language overview](https://developer.hashicorp.com/terraform/language)
- [Providers](https://developer.hashicorp.com/terraform/language/providers)
- [Terraform Core architecture summary](https://github.com/hashicorp/terraform/blob/main/docs/architecture.md)
- [How Terraform works with plugins](https://developer.hashicorp.com/terraform/plugin/how-terraform-works)

## Website storyboard

Create a two-mode sequence diagram for `plan` and `apply`. Selecting a participant
reveals the information it owns. A comparison view shows the console and Terraform
as different clients of a control plane.
