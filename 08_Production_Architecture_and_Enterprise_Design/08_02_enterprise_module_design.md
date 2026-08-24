# 08.02 Reusable module contracts and evolution

> A reusable module is a versioned infrastructure contract: opinionated enough to create a useful architectural concept and small enough to compose.

## Why this matters

Shared modules can multiply good controls—or multiply breaking changes. Enterprise quality comes from clear abstractions, typed interfaces, compatibility rules, tests, examples, ownership, and an upgrade path.

## Learning outcomes

After this lesson, you should be able to:

- decide when a module adds a useful abstraction;
- structure a distributable module using HashiCorp conventions;
- design narrow inputs and intentional outputs;
- distinguish root-module and shared-module version constraints;
- evolve resource addresses and interfaces safely.

## Analogy: a well-designed appliance

An appliance exposes a small control panel while hiding internal components. Its connector and operating limits form a contract; internal parts may change without forcing every user to rebuild the room.

### Where the analogy breaks

Terraform callers can observe state addresses, provider behavior, and output values. Changes inside a module may still alter or replace real infrastructure, so semantic version labels do not prove runtime compatibility.

## First-principles reconstruction

### Inputs

- a repeated architectural capability;
- caller use cases and variation points;
- provider and Terraform feature requirements;
- security defaults and compatibility expectations.

### Constraints

Avoid thin wrappers that merely rename one resource's arguments. Keep module trees relatively flat. Child modules declare provider requirements but receive provider configurations from the caller. Every input and output needs a useful description.

### Transformation

Model one coherent concept, expose required variation, validate invariants, publish only useful outputs, include runnable examples and tests, then release an immutable version with migration notes.

### Outputs

A consumer gets a documented module package, predictable dependency constraints, test evidence, and a deliberate upgrade path.

## Contract model

```mermaid
flowchart LR
    U["Caller intent"] --> I["Typed inputs and validation"]
    I --> M["Opinionated module"]
    M --> P["Provider resources"]
    P --> O["Stable outputs"]
    O --> U
    V["Version + changelog"] --> M
    T["Tests + examples"] --> M
```

## Recommended structure

```text
terraform-aws-service/
├── README.md
├── LICENSE
├── main.tf
├── variables.tf
├── outputs.tf
├── versions.tf
├── examples/
└── modules/          # optional nested modules
```

Only the root module is required, but this shape works with registry tooling. A shared module should generally set a minimum compatible provider version such as `>= 5.0`; the consuming root module owns the upper bound and lock-file selection. Registry modules support a `version` constraint. Git sources use a `ref`; pin it to an immutable tag or commit rather than a moving branch.

## Worked example

```hcl
variable "environment" {
  type        = string
  description = "Deployment environment used in names and tags."

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "environment must be dev, stage, or prod."
  }
}

output "service_endpoint" {
  description = "Private endpoint consumed by application stacks."
  value       = aws_lb.this.dns_name
}
```

If an internal resource address changes, ship a `moved` block when the relationship is unambiguous. If an input or output must change incompatibly, release a major version and publish a staged migration.

## Safe experiment

1. Create a local-only child module around `terraform_data` and `local_file` that represents a service manifest, not a single resource wrapper.
2. Add typed inputs, validations, outputs, an example, and a plan-mode native test.
3. Rename an internal resource using a `moved` block.
4. Confirm the upgrade produces no create/delete actions.
5. Destroy the example resources.

## Failure laboratory

Remove an output used by the example, run validation, and record the failure. Design a deprecation window that adds the replacement output before deleting the old one.

## Retrieval questions

1. What makes a module an abstraction rather than a wrapper?
2. Who should control the final provider version selection?
3. How does a Git module pin differ from a registry version constraint?
4. When does an internal rename require a `moved` block?
5. Which evidence should accompany a module release?

## Teach-back prompt

Present a module API review covering purpose, inputs, outputs, provider ownership, versioning, tests, compatibility, and a safe migration from one major version to the next.

## Official sources

- [Creating modules](https://developer.hashicorp.com/terraform/language/modules/develop)
- [Standard module structure](https://developer.hashicorp.com/terraform/language/modules/develop/structure)
- [Module composition](https://developer.hashicorp.com/terraform/language/modules/develop/composition)
- [Providers within modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers)

## Website storyboard

Show a module as a contract box. Learners can change inputs, internal addresses, outputs, and versions, then see which changes are compatible and which require migration.
