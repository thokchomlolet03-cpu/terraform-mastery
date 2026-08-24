# 02.02 Terraform Core and provider plugins

> Terraform Core coordinates the run; provider plugins supply schemas and
> resource-specific behavior through a versioned protocol.

## Why this matters

Terraform can manage many APIs without embedding every product SDK in the CLI.
This boundary also explains why `terraform init` installs providers, why provider
versions affect plans, and why a provider crash is different from a Terraform
language error.

## Learning outcomes

After this lesson, you should be able to:

- assign responsibilities to Terraform Core and to a provider;
- distinguish provider installation, startup, configuration, planning, and apply;
- explain why provider schemas are needed before planning resource changes;
- interpret provider logs without treating the transport as a public interface;
- describe how the dependency lock file constrains provider selection.

## Analogy: an architect and licensed specialists

An architect coordinates a building plan but asks electrical and structural
specialists for domain rules and operations. Each specialist works through an
agreed contract, so the architect does not need to contain every specialty.

### Where the analogy breaks

Provider plugins are executable programs, not independent decision-makers. Core
still owns the overall configuration, dependency graph, run lifecycle, and state
coordination. The plugin protocol and its compatibility guarantees matter; socket
paths, process-launch mechanics, logs, and other transport details are not stable
module-facing contracts.

## First-principles reconstruction

### Inputs

- `required_providers` source addresses and version constraints;
- the dependency lock file's selected versions and checksums;
- provider configuration and credentials;
- Terraform configuration, prior state, and proposed values;
- a protocol version supported by Core and the provider.

### Constraints

Core cannot validate provider-specific attributes or plan provider-managed
objects without the provider schema and planning behavior. The provider cannot
choose the entire run order because it sees operations through the protocol
boundary rather than owning the full Terraform graph.

### Transformation

`terraform init` resolves and installs suitable provider packages. Commands that
need a provider start its executable and negotiate a supported protocol. Core asks
for schemas, validates configuration, and sends operation requests. During apply,
the provider translates an approved resource change into calls to its target API
and returns the resulting state and diagnostics.

### Outputs

Provider responses include schemas, planned values, applied state, and
diagnostics. Core combines these with the rest of the graph and persists state at
appropriate checkpoints.

## Execution model

```mermaid
sequenceDiagram
    participant Operator
    participant Core as Terraform Core
    participant Provider as Provider plugin
    participant API as Target API
    Operator->>Core: terraform plan
    Core->>Provider: Start and negotiate protocol
    Core->>Provider: Get schemas and validate configuration
    Core->>Provider: Read/plan provider-managed objects
    Provider->>API: Read when the operation requires remote data
    API-->>Provider: Current object data
    Provider-->>Core: Planned values and diagnostics
    Core-->>Operator: Proposed plan
    Note over API: Proposed changes are not applied by plan
```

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

resource "local_file" "example" {
  filename = "${path.module}/example.txt"
  content  = "provider boundary"
}
```

Core understands the generic `resource` construct. The local provider defines the
`local_file` schema and implements how that resource is planned, created, read,
updated, and deleted.

## Safe experiment

1. In Lab 01, move `.terraform/` to a temporary backup only when no Terraform
   process is running and no local artifact is needed.
2. Run `terraform init` and observe the installed provider path and lockfile.
3. Run `terraform providers schema -json` and identify one required, optional,
   computed, and sensitive attribute if the schema contains each kind.
4. Run a plan with `TF_LOG=DEBUG`; capture only the provider lifecycle lines and
   redact paths or environment data before sharing.
5. Unset `TF_LOG`, remove the temporary backup if it is no longer needed, and run
   the verifier.

## Failure laboratory

Change the required provider constraint to a version range incompatible with the
locked selection. Predict whether normal initialization or `init -upgrade` can
resolve it. Read the diagnostic, then restore the original constraint and lockfile.

## Retrieval questions

1. What does Core know that an individual provider does not?
2. Why is a provider schema needed during validation and planning?
3. What is the difference between installing and configuring a provider?
4. Why should lessons avoid depending on an exact socket path or log message?
5. When can `plan` still cause remote read requests without applying changes?

## Teach-back prompt

Trace one resource from `required_providers` through initialization, planning, and
apply. Identify the owner of each decision and the evidence you can inspect.

## Official sources

- [Terraform Core architecture](https://github.com/hashicorp/terraform/blob/main/docs/architecture.md)
- [Terraform plugin protocol](https://developer.hashicorp.com/terraform/plugin/terraform-plugin-protocol)
- [Provider requirements](https://developer.hashicorp.com/terraform/language/providers/requirements)
- [`terraform providers schema`](https://developer.hashicorp.com/terraform/cli/commands/providers/schema)

## Website storyboard

Use a split-screen sequence: Core on the left, one provider in the center, and a
target API on the right. A command selector reveals which messages and remote
effects are possible during `init`, `validate`, `plan`, and `apply`.
