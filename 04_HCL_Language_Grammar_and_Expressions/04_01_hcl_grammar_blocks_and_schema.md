# 04.01 Terraform language: syntax, context, and schema

> HCL supplies arguments, blocks, and expressions; Terraform and its providers
> define what those constructs mean in each context.

## Why this matters

A file can be valid HCL but invalid Terraform, and a Terraform resource block can
be structurally valid while violating its provider schema. Separating syntax from
context makes diagnostics easier to classify and prevents memorizing an outdated
list of supposedly universal block types.

## Learning outcomes

After this lesson, you should be able to:

- distinguish HCL native syntax from the Terraform language;
- identify block types, labels, arguments, nested blocks, and expressions;
- distinguish Terraform Core schemas from provider-defined schemas;
- classify parsing, context, type, and provider-schema diagnostics;
- explain what `fmt`, `validate`, and `providers schema` each establish.

## Analogy: grammar and specialist forms

Grammar determines whether a sentence is structurally readable. A specialist
form then defines which fields exist, what each field means, and which values are
acceptable. Correct grammar does not make an invented field valid.

### Where the analogy breaks

Terraform expressions can reference values and create dependency edges; ordinary
forms do not. Some schemas come from Terraform Core and others from provider
plugins. Validation can also be deferred when a value is unknown until planning or
apply.

## First-principles reconstruction

### Inputs

- UTF-8 `.tf` files using Terraform's HCL-based native syntax;
- the Terraform version and its built-in block schemas;
- installed provider plugins and their schemas;
- expression contexts containing variables, locals, resources, and functions.

### Constraints

An argument has a name and an expression. A block has a type, zero or more labels,
and a body. The enclosing context decides which arguments and nested blocks are
legal. Resource-type arguments are defined by the selected provider version.

### Transformation

Terraform parses source syntax, decodes blocks according to their context, obtains
provider schemas where required, evaluates expressions as far as their values are
known, and emits diagnostics for invalid structure, references, types, or schema
content.

### Outputs

The result may be formatted source, diagnostics, a decoded configuration ready for
planning, or machine-readable provider schema data. None of these alone proves
that credentials, permissions, quotas, or remote behavior will succeed at apply.

## Execution model

```mermaid
flowchart LR
    T["Source text"] --> H{"Valid HCL syntax?"}
    H -->|No| P["Parse diagnostic"]
    H -->|Yes| C{"Allowed Terraform context?"}
    C -->|No| D["Decode/context diagnostic"]
    C -->|Yes| S{"Matches Core/provider schema?"}
    S -->|No| E["Schema/type diagnostic"]
    S -->|Yes| V["Configuration available to plan"]
```

## Worked example

```hcl
resource "local_file" "lesson" {
  filename = "${path.module}/lesson.txt"
  content  = upper("terraform language")
}
```

- `resource` is the block type.
- `local_file` and `lesson` are labels required by the resource-block schema.
- `filename` and `content` are arguments defined for `local_file` by the provider.
- `upper("terraform language")` is an expression returning a string.
- `${path.module}` is a reference evaluated in Terraform's expression context.

Top-level constructs evolve. Learn their individual contracts—such as
`terraform`, `provider`, `resource`, `data`, `variable`, `locals`, `output`,
`module`, `check`, `import`, `moved`, and `removed`—rather than asserting a fixed
number of “foundational blocks.”

## Safe experiment

1. In Lab 01, run `terraform fmt -check` and `terraform validate`.
2. Add a syntax error and classify the diagnostic; restore the file.
3. Add an unknown argument to a `local_file` resource and classify that diagnostic.
4. Run `terraform providers schema -json` and locate the real `local_file` schema.
5. Restore the lab and run its verifier.

## Failure laboratory

Place a valid-looking argument in the wrong block context. Predict whether parsing
or schema decoding rejects it. Record the diagnostic language, then restore the
configuration.

## Retrieval questions

1. How can valid HCL still be invalid Terraform configuration?
2. Who defines the arguments of `local_file`?
3. What is the difference between an argument and a resource attribute?
4. What does `terraform validate` not prove about remote infrastructure?
5. Why is a fixed count of Terraform block types a fragile teaching device?

## Teach-back prompt

Annotate one resource block and explain every token by syntax role, Terraform
context, schema owner, expression result, and possible dependency.

## Official sources

- [Terraform configuration syntax](https://developer.hashicorp.com/terraform/language/syntax/configuration)
- [Expressions](https://developer.hashicorp.com/terraform/language/expressions)
- [Resource block reference](https://developer.hashicorp.com/terraform/language/block/resource)
- [`terraform providers schema`](https://developer.hashicorp.com/terraform/cli/commands/providers/schema)

## Website storyboard

Create an interactive block annotator. Clicking source tokens highlights syntax,
context, schema ownership, expression type, and dependency role in separate colors.
