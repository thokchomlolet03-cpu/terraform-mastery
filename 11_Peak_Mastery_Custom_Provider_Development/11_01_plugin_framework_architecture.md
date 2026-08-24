# 11.01 Terraform Plugin Framework architecture

> Terraform Core owns planning and state coordination; a provider translates protocol requests into domain API operations and returns diagnostics and proposed state.

## Why this matters

Provider development reveals the boundary between Terraform's language engine and an external platform. That boundary explains computed values, unknowns, replacement, refresh, import, diagnostics, and why provider defects can produce incorrect plans or state.

## Learning outcomes

After this lesson, you should be able to:

- locate Core, protocol, framework, provider, client, and remote API responsibilities;
- explain provider and resource interface methods;
- trace configuration, plan, prior state, and response state through an operation;
- distinguish schema validation from remote API behavior;
- identify correctness obligations for Create, Read, Update, and Delete.

## Analogy: an interpreter at a negotiation

Core speaks Terraform's typed protocol; a cloud API speaks its own domain model. The provider interprets requests, makes domain calls, and translates results and errors back.

### Where the analogy breaks

The provider does more than translate words. It defines schemas, participates in planning, persists identity, normalizes values, handles unknowns, and can influence whether a change is in-place or replacement.

## First-principles reconstruction

### Inputs

- provider configuration and environment-derived credentials;
- resource configuration, proposed plan, and prior state;
- framework request types and provider/API client behavior.

### Constraints

Protocol v6 is the current recommended protocol and requires Terraform CLI 1.0 or later. Response data must obey the schema and planned-value consistency rules. Diagnostics must preserve actionable context without leaking secrets.

### Transformation

The provider server performs the plugin handshake and exposes protocol RPCs. The Framework maps them to `Provider` and `Resource` interfaces. Implementations decode typed data, call an API client, translate results, append diagnostics, and update or remove state.

### Outputs

Core receives schemas, diagnostics, planned behavior, refreshed values, and applied state. The remote system receives authenticated API operations from the provider client.

## Execution model

```mermaid
sequenceDiagram
    participant C as Terraform Core
    participant S as Provider server
    participant F as Framework interfaces
    participant A as API client
    participant R as Remote system
    C->>S: Protocol v6 RPC
    S->>F: Typed request
    F->>A: Domain operation
    A->>R: API request
    R-->>A: Result or error
    A-->>F: Domain response
    F-->>S: Diagnostics + state
    S-->>C: Protocol response
```

## Lifecycle contract

- `Metadata` supplies provider type and version metadata.
- `Schema` defines provider configuration; resource `Schema` defines configuration and state shape.
- `Configure` builds shared clients for resources and data sources.
- `Resources` and `DataSources` register constructor functions.
- `Create` reads the plan, creates one remote object, and records known applied values.
- `Read` refreshes state and removes the binding when the remote object no longer exists.
- `Update` applies mutable differences and writes the resulting state.
- `Delete` removes the remote object; successful deletion normally leaves no state.

## Safe experiment

1. Open the Module 11 lab's `main.go`.
2. Trace `dummy_server` from Terraform configuration through `Metadata`, `Schema`, and `Create` to output state.
3. Predict which method runs for a name change and which plan behavior an instance-size change has.
4. Run `./verify.sh` and compare the evidence.
5. Confirm state and plan artifacts are removed.

## Failure laboratory

Temporarily stop `Create` from setting the computed `id`. Run the lab and inspect the consistency or assertion failure. Restore the code and explain why a provider must return complete applied state.

## Retrieval questions

1. Which component owns the dependency graph?
2. Which component defines a resource's schema?
3. What data does Create read and write?
4. What should Read do when an object is gone?
5. Why are compile-time interface assertions useful?

## Teach-back prompt

Trace a replacement from configuration through planning, provider RPCs, external API operations, diagnostics, and the final state snapshot.

## Official sources

- [Plugin Framework provider servers](https://developer.hashicorp.com/terraform/plugin/framework/provider-servers)
- [Provider implementation](https://developer.hashicorp.com/terraform/plugin/framework/providers)
- [Create resources](https://developer.hashicorp.com/terraform/plugin/framework/resources/create)
- [Framework RPCs](https://developer.hashicorp.com/terraform/plugin/framework/internals/rpcs)

## Website storyboard

Animate a protocol request across Core, provider server, Framework method, API client, and remote system. Learners inspect configuration, plan, prior state, diagnostics, and response state at each boundary.
