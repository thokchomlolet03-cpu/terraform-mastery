# 04.03 Module inputs, type constraints, and validation

> A module interface is trustworthy when value origin, accepted shape, failure
> timing, and error behavior are explicit.

## Why this matters

Terraform can receive the same root input from several sources. It can also check
an input, an assumption before operating, a guarantee after reading or changing an
object, or a non-blocking health assertion. Mixing those mechanisms produces
surprising precedence and validation timing.

## Learning outcomes

After this lesson, you should be able to:

- resolve root-module variable precedence;
- distinguish root variable assignment from child-module arguments;
- design precise collection and structural type constraints;
- choose variable validation, precondition, postcondition, or `check`;
- predict whether a failed condition blocks or warns.

## Analogy: a typed contract with layered amendments

A contract defines accepted fields and rules. Later, authorized amendments can
override earlier defaults according to a published precedence order. Inspections
then check assumptions before work and guarantees after work.

### Where the analogy breaks

Terraform root-variable sources are merged by CLI rules, while child modules
receive arguments directly from their caller. Unknown values can defer some
conditions. A failed postcondition cannot roll back operations already completed,
and a failed `check` assertion reports a warning rather than blocking the run.

## First-principles reconstruction

### Inputs

For Terraform CLI root modules, precedence from highest to lowest is:

1. `-var` and `-var-file` options in command-line order, and HCP Terraform values;
2. `*.auto.tfvars` and `*.auto.tfvars.json` in lexical order;
3. `terraform.tfvars.json`;
4. `terraform.tfvars`;
5. `TF_VAR_name` environment variables;
6. the variable's `default` value.

Child modules receive values from arguments in their parent module block; they do
not independently load the root module's `.tfvars` files.

### Constraints

Type constraints convert compatible values and reject incompatible shapes.
Primitive types are `string`, `number`, and `bool`; collection types include
`list`, `set`, and `map`; structural types include `tuple` and `object`. Optional
object attributes can provide defaults at the interface boundary.

### Transformation

Terraform selects a root input by precedence, converts it to the declared type,
runs variable validations, evaluates preconditions when their information is
available, evaluates postconditions after planning/applying or reading, and runs
checks at the end of plan/apply.

### Outputs

- Variable validation and failed preconditions stop relevant operations.
- Failed postconditions stop downstream work but do not undo completed changes.
- Failed `check` assertions produce warnings and allow the operation to continue.
- Error messages should state the violated rule and how to correct it.

## Execution model

```mermaid
flowchart LR
    S["Select highest-precedence input"] --> T["Convert to declared type"]
    T --> V["Variable validation"]
    V --> P["Plan values"]
    P --> PRE["Preconditions when known"]
    PRE --> OP["Read or apply operation"]
    OP --> POST["Postconditions"]
    POST --> C["Non-blocking checks"]
```

## Worked example

```hcl
variable "service" {
  type = object({
    name     = string
    replicas = number
    labels   = optional(map(string), {})
  })

  validation {
    condition     = var.service.replicas >= 1 && var.service.replicas <= 10
    error_message = "service.replicas must be between 1 and 10, inclusive."
  }
}
```

The object type documents the complete input shape. The validation expresses a
domain rule that the number type alone cannot capture.

Choose the narrowest mechanism:

| Need | Mechanism |
| --- | --- |
| Reject a malformed module argument | Variable validation |
| Verify an assumption before a block operates | Precondition |
| Verify a guarantee produced by a resource/data source | Postcondition |
| Observe broader health without blocking the operation | `check` block |

## Safe experiment

1. Create a local configuration with a variable default.
2. Set conflicting values through `TF_VAR_`, `terraform.tfvars`, an auto file,
   and `-var`; predict the selected value before each plan.
3. Add the object constraint and test a compatible conversion and an invalid value.
4. Add a precondition and a local-only `check` assertion; compare error and warning.
5. Remove temporary files and environment variables.

## Failure laboratory

Set the same value in `a.auto.tfvars` and `z.auto.tfvars`. Predict which wins,
confirm the lexical-order rule, then delete both files. Never place secrets in this
experiment.

## Retrieval questions

1. Which root-variable source has the highest precedence in Terraform CLI?
2. How does a child module receive its variable values?
3. What is the difference between collection and structural types?
4. Which validation mechanism should represent an assumption versus a guarantee?
5. Which failed condition warns instead of blocking?

## Teach-back prompt

Diagnose a variable whose observed value differs from its default, then choose the
correct validation layer for input syntax, a resource prerequisite, a produced
guarantee, and an external health signal.

## Official sources

- [Input variables and precedence](https://developer.hashicorp.com/terraform/language/values/variables)
- [Type constraints](https://developer.hashicorp.com/terraform/language/expressions/type-constraints)
- [Validate configuration](https://developer.hashicorp.com/terraform/language/validate)
- [Custom conditions](https://developer.hashicorp.com/terraform/language/expressions/custom-conditions)

## Website storyboard

Build a precedence stack where learners add conflicting sources and reveal the
winner. Follow it with a validation timeline showing blocking errors and warnings.
