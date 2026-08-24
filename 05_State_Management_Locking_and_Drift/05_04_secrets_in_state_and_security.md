# 05.04 Sensitive, ephemeral, and protected state data

> `sensitive` controls disclosure in normal UI output; ephemeral values and
> provider-supported write-only arguments control persistence.

## Why this matters

Redaction is not encryption and does not remove a value from state or saved plans.
Terraform 1.10+ adds ephemeral values, and Terraform 1.11+ supports provider-defined
write-only arguments, but these features have context restrictions and do not
eliminate the need to protect state.

## Learning outcomes

After this lesson, you should be able to:

- distinguish redaction, omission, encryption, and access control;
- predict when a sensitive value persists in state or a saved plan;
- identify appropriate uses for ephemeral variables and resources;
- verify whether a provider supports a write-only argument;
- design state access, audit, retention, and incident controls.

## Analogy: sealed paper versus a temporary access badge

A sealed document hides its contents during ordinary handling but still contains
them. A temporary badge exists only for a session and is not filed afterward.

### Where the analogy breaks

Terraform can propagate sensitivity through expressions, and ephemeral values are
allowed only in specific contexts. A secret sent to a remote service may still be
stored by that service, provider logs, CI logs, or another resource. Omission from
Terraform state is only one boundary.

## First-principles reconstruction

### Inputs

- secret origin, lifetime, and consumers;
- Terraform and provider versions;
- provider schema support for ephemeral resources or write-only arguments;
- backend encryption and access controls;
- plan, state, log, cache, and artifact retention policies.

### Constraints

`sensitive = true` redacts values from normal Terraform CLI and HCP Terraform UI
output, but sensitive values remain in state and plan files. `terraform output
-raw` and `-json` can reveal sensitive outputs. Ephemeral values cannot be used in
ordinary persistent contexts because Terraform cannot reproduce them later.

### Transformation

Classify each secret. Prefer short-lived credentials for provider authentication.
When supported, pass temporary secrets through ephemeral variables/resources into
write-only provider arguments. For values that must persist in state, minimize
scope and protect the backend with encryption, least privilege, audit logs,
version retention, and controlled recovery.

### Outputs

The design should state whether each value is displayed, persisted in plans,
persisted in state, stored by a remote secret manager, logged, rotated, and
recoverable. “Hidden in plan output” is not an adequate security classification.

## Execution model

```mermaid
flowchart TD
    S["Secret value"] --> Q{"Must Terraform persist it?"}
    Q -->|No| E["Ephemeral value"]
    E --> W["Provider-supported write-only argument"]
    Q -->|Yes| R["Sensitive redaction"]
    R --> P["Protected state and plan storage"]
    W --> A["Audit remote destination and logs"]
    P --> A
```

## Worked example

For short-lived provider authentication:

```hcl
variable "api_token" {
  type      = string
  sensitive = true
  ephemeral = true
}

provider "example" {
  api_token = var.api_token
}
```

For managed-resource secrets, consult the exact provider resource schema and
documentation for a write-only argument, commonly named with `_wo`, plus its
version argument. Do not invent a write-only name for a resource that lacks one.

## Safe experiment

1. In a disposable local configuration, define a sensitive non-ephemeral variable
   and output.
2. Run a saved plan and confirm normal UI redaction.
3. Inspect the plan JSON in a private terminal and confirm why the artifact is
   sensitive; do not paste its contents into logs.
4. Repeat with an ephemeral provider-authentication variable in a compatible
   example and inspect the allowed reference contexts.
5. Delete all temporary plans and state securely according to local policy.

## Failure laboratory

Attempt to use an ephemeral variable in a normal root output. Observe the context
restriction. Then change the design so the value is consumed only by an allowed
ephemeral context.

## Retrieval questions

1. What does `sensitive = true` protect?
2. Where can a sensitive non-ephemeral value still appear?
3. What Terraform versions introduced ephemeral values and write-only arguments?
4. Who defines whether a managed resource has a write-only argument?
5. Which controls remain necessary even when ephemeral values are used?

## Teach-back prompt

Create a data-flow threat model for one credential from issuance through CI,
Terraform, provider, remote API, logs, state, rotation, and revocation.

## Official sources

- [Manage sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)
- [Sensitive data in state](https://developer.hashicorp.com/terraform/language/state/sensitive-data)
- [Ephemeral resources](https://developer.hashicorp.com/terraform/language/resources/ephemeral)
- [Write-only arguments](https://developer.hashicorp.com/terraform/plugin/framework/resources/write-only-arguments)

## Website storyboard

Build a secret-flow diagram with toggles for sensitive, ephemeral, and write-only.
Each storage and disclosure location lights up so learners can see the difference.
