# 03.02 Provider resource lifecycle and replacement

> Providers implement resource lifecycle operations and planning rules; Terraform
> Core coordinates those operations without assuming a particular cloud API verb.

## Why this matters

The shortcut “CRUD equals POST, GET, PATCH, DELETE” fails across real APIs and
modern provider implementations. Some creates require many requests, updates may
be modeled as replacement, reads may normalize data, and a failed operation can
still leave a remote object that must be recorded or recovered.

## Learning outcomes

After this lesson, you should be able to:

- identify Core and provider responsibilities across a resource lifecycle;
- explain create, read, update, and delete as semantic operations rather than HTTP verbs;
- identify replacement in a plan before apply;
- explain how provider plan modification can require replacement;
- evaluate `create_before_destroy` without promising zero downtime.

## Analogy: replacing a passport

Some details can be corrected on an account, while changing a passport's identity
requires issuing a new document and invalidating the old one. The authority—not
the applicant—defines which changes require replacement.

### Where the analogy breaks

Provider behavior is code and schema, not a single government rulebook. A provider
can use SDKs, multiple API calls, polling, imports, private state, and plan
modifiers. Replacement order also depends on lifecycle configuration, dependency
edges, uniqueness constraints, quotas, and provider behavior.

## First-principles reconstruction

### Inputs

- configured and prior resource values;
- provider schema, validation, and plan-modification rules;
- current remote-object data;
- lifecycle meta-arguments and explicit replacement requests;
- target API permissions, quotas, and availability.

### Constraints

Terraform needs a stable resource identity in state. Some remote systems cannot
change an identity-defining property in place. Providers must return diagnostics
and the most accurate state they can after operations, including partial results.

### Transformation

Core sends lifecycle requests through the provider protocol. The provider validates
and plans provider-specific values, marks replacement when required, performs the
semantic create/read/update/delete operation, waits or polls when necessary, and
returns new state and diagnostics. Core schedules those operations in the wider
dependency graph.

### Outputs

A plan can show create (`+`), update in place (`~`), destroy (`-`), replacement,
or no change. Replacement can be destroy-then-create or create-then-destroy, but
the displayed plan—not a memorized default—must be reviewed.

## Execution model

```mermaid
flowchart TD
    D["Configuration difference"] --> PP["Provider planning rules"]
    PP --> Q{"In-place update supported?"}
    Q -->|Yes| U["Plan update"]
    Q -->|No| R["Plan replacement"]
    R --> L{"create_before_destroy feasible?"}
    L -->|Yes| C["Create candidate before old object removal"]
    L -->|No| X["Destroy then create, or plan failure"]
    C --> H["Dependencies and health checks still matter"]
```

## Worked example

```hcl
resource "random_id" "stable" {
  byte_length = 4

  keepers = {
    release = var.release
  }

  lifecycle {
    create_before_destroy = true
  }
}
```

Changing `var.release` causes the provider-managed value to be replaced. The plan
shows the replacement ordering. This local example demonstrates the mechanism,
but it does not prove an application will avoid downtime: traffic shifting,
health, names, quotas, and dependent resources remain system-design concerns.

## Safe experiment

1. Create the example in a temporary local-only Terraform directory.
2. Apply with one `release` value.
3. Change the value and predict the replacement symbols and order.
4. Run `terraform plan` and compare it with your prediction.
5. Remove `create_before_destroy`, plan again, and explain the difference.
6. Destroy the local resource.

## Failure laboratory

Add a precondition that rejects the new release value. Predict whether Terraform
will destroy the existing object first. Run the plan and observe that validation
can prevent the proposed replacement before apply. Restore the configuration.

## Retrieval questions

1. Why is a provider Create operation not synonymous with HTTP POST?
2. Who decides that a particular attribute change requires replacement?
3. What evidence tells you the planned replacement order?
4. Why does `create_before_destroy` not guarantee zero downtime?
5. What must a provider report after a partially successful operation?

## Teach-back prompt

Explain replacement to an application owner, separating Terraform behavior from
API constraints and from the wider availability architecture.

## Official sources

- [Provider Framework resources](https://developer.hashicorp.com/terraform/plugin/framework/resources)
- [Create resource operation](https://developer.hashicorp.com/terraform/plugin/framework/resources/create)
- [Plan modification and replacement](https://developer.hashicorp.com/terraform/plugin/framework/resources/plan-modification)
- [`lifecycle` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle)

## Website storyboard

Animate an attribute change entering provider planning. Let the learner choose an
in-place or replacement prediction, then reveal order, constraints, and potential
availability gaps.
