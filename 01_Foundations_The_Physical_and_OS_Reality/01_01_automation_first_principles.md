# 01.01 Automation as repeatable execution

> Automation is a repeatable decision and action performed by software when a
> person, schedule, or event supplies a trigger.

## Why this matters

Terraform is often introduced as a sequence of commands. That encourages command
memorization without understanding what a run needs or why it can fail. This
lesson builds the smallest accurate model of automation before adding providers,
state, or cloud infrastructure.

## Learning outcomes

After this lesson, you should be able to:

- distinguish a trigger, process, input, side effect, and result;
- explain why repeatability requires explicit inputs and observable outputs;
- place Terraform CLI between an operator or CI runner and provider APIs;
- identify deterministic and externally variable parts of a Terraform run.

## Analogy: a restaurant order ticket

A diner describes a desired meal. A waiter records it as a ticket. The kitchen
interprets the ticket, performs work in a valid order, and reports what was served.

| Restaurant | Automation system |
| --- | --- |
| Diner's request | Desired outcome |
| Order ticket | Machine-readable input |
| Kitchen procedure | Program logic |
| Appliances and cooks | External systems and APIs |
| Completed plate | Side effect and result |
| Receipt | Execution record |

The ticket is not the meal. A Terraform configuration is also not infrastructure;
it is an input to a program that may request changes.

### Where the analogy breaks

A kitchen follows a mostly imperative recipe. Terraform configuration is mostly
declarative: it describes objects and relationships. Terraform Core, together
with providers, determines the actions required for a particular operation.

## First-principles reconstruction

Any useful automation requires five things.

### 1. Trigger

A human command, Git push, API call, or schedule starts a process. Hardware timers,
network interrupts, operating-system schedulers, and process creation support
these triggers, but they are platform layers rather than Terraform concepts.

### 2. Inputs

Terraform may need configuration, variable values, credentials, provider schemas,
and prior state. Hidden inputs make a run difficult to reproduce.

### 3. Decision logic

Terraform loads configuration, validates it against provider schemas, constructs
an operation-specific graph, reads managed objects when appropriate, and proposes
changes.

### 4. Effectors

Terraform Core does not implement every cloud resource. Provider plugins translate
Terraform operations into calls to remote APIs or local facilities.

### 5. Observability

Exit codes, plans, diagnostics, logs, state updates, and API responses make the
outcome visible. Without observable results, repetition is repeated hope.

## Execution model

```mermaid
flowchart LR
    T[Human, CI event, or schedule] --> P[Start Terraform process]
    P --> I[Load configuration and inputs]
    I --> D[Validate and plan operation]
    D --> C{Approval or policy gate}
    C -->|Rejected| X[Exit without intended changes]
    C -->|Approved| R[Provider performs operations]
    R --> O[Record results and update state]
```

This separates **starting Terraform** from **changing infrastructure**.
`terraform validate` and `terraform plan` do not execute the proposed
infrastructure changes. `terraform apply` executes an approved plan.

## Determinism and external reality

Terraform can parse identical text consistently, but an entire run depends on
external facts:

- Terraform and provider versions;
- variables, environment, credentials, and permissions;
- prior state;
- remote objects and API behavior;
- time, quotas, eventual consistency, and concurrent actors.

Reproducibility therefore requires controlled versions and inputs, protected
state, and a reviewed plan close to apply time.

## Safe experiment

Use Lab 01, which relies on local providers and creates no paid cloud resources.

1. Read its configuration without running Terraform.
2. Predict which files and values will be created.
3. Run `terraform init` and identify the local artifacts it adds.
4. Run `terraform plan` and explain why the plan is not yet an effect.
5. Run the lab verifier.
6. Destroy any local resources the lab created.

## Failure laboratory

Temporarily provide an invalid variable value. Predict whether the failure occurs
during parsing, validation, initialization, planning, or apply. Restore the value
after observing the diagnostic.

## Retrieval questions

1. Why is a Terraform configuration not infrastructure?
2. Which external inputs can make two runs behave differently?
3. What is the boundary between Terraform Core and a provider?
4. Why does a successful process start not imply a successful change?
5. What evidence would you preserve to reproduce a failed run?

## Teach-back prompt

Explain a Terraform run using the restaurant ticket analogy, then name two ways
the analogy is incomplete.

## Official sources

- [Terraform workflow for provisioning infrastructure](https://developer.hashicorp.com/terraform/cli/run)
- [Terraform Core architecture summary](https://github.com/hashicorp/terraform/blob/main/docs/architecture.md)
- [Providers](https://developer.hashicorp.com/terraform/language/providers)

## Website storyboard

Animate a trigger entering a five-stage pipeline. Let readers pause at each stage
to reveal inputs, outputs, and possible failures. The approval gate should show
that a plan can exist without being applied.
