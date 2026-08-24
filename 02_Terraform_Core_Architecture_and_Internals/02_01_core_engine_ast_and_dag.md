# 02.01 From configuration to an operation graph

> Terraform uses references and provider schemas to build a graph for the current
> operation; file order is not execution order.

## Why this matters

Most mistakes about Terraform ordering begin with reading `.tf` files as a shell
script. Terraform combines the configuration files in a module, evaluates
expressions in context, expands resource instances, and constructs a graph for a
particular operation. Understanding that model explains concurrency, unknown
values, cycle errors, and why moving a block within a file normally changes
nothing.

## Learning outcomes

After this lesson, you should be able to:

- distinguish source syntax, configuration objects, resource instances, and graph nodes;
- infer dependencies from expression references;
- explain the narrow purpose of `depends_on`;
- read a graph without assuming every node is a remote resource;
- diagnose a simple dependency cycle.

## Analogy: a construction dependency board

A project manager may schedule painting only after the wall exists, while ordering
unrelated furniture at the same time. The written order of tasks on the board does
not determine the work order; prerequisites do.

### Where the analogy breaks

Terraform does not maintain one permanent project board. It builds and transforms
graphs for specific operations. Graph nodes can represent provider configuration,
resource-instance operations, expansion, outputs, and other internal work—not
only visible infrastructure objects. Exact node types and transformations are
implementation details and can change between Terraform versions.

## First-principles reconstruction

### Inputs

- all configuration files in the current module and referenced child modules;
- variable values and workspace context;
- provider schemas and provider configurations;
- prior state and, depending on the command and options, refreshed remote data;
- the requested operation, such as validate, plan, apply, or destroy.

### Constraints

An expression that reads another object's attribute cannot be evaluated before
the producing operation makes that value available. Provider configuration must
be ready before provider-managed operations. A valid execution order cannot exist
when required dependencies form an unbreakable cycle.

### Transformation

Terraform loads and decodes configuration, evaluates what it can, creates
operation-specific nodes, adds dependency edges, validates that the graph has no
cycles, and walks ready nodes with bounded parallelism. The official internals
documentation describes the graph-building stages; it does not promise a public
API for a particular topological-sort algorithm.

### Outputs

The result depends on the command: diagnostics, a proposed plan, applied remote
operations and new state, or a DOT representation from `terraform graph`.

## Execution model

```mermaid
flowchart LR
    S["HCL source files"] --> C["Decoded configuration"]
    P["Provider schemas"] --> C
    V["Variables and state"] --> I["Instances and known/unknown values"]
    C --> I
    I --> G["Operation-specific graph"]
    G --> X{"Cycle?"}
    X -->|Yes| E["Diagnostic: no valid ordering"]
    X -->|No| W["Walk ready nodes with bounded parallelism"]
```

## Worked example

```hcl
resource "local_file" "message" {
  filename = "${path.module}/message.txt"
  content  = "hello"
}

output "message_path" {
  value = local_file.message.filename
}
```

The output expression creates a dependency because it reads an attribute of
`local_file.message`. Placing the `output` block first would not reverse that
dependency.

Use `depends_on` only for a dependency Terraform cannot infer from expressions.
Broad explicit dependencies can make more values unknown during planning and can
reduce safe concurrency.

## Safe experiment

Use Lab 02; it creates local files and random values rather than paid cloud
resources.

1. Draw the expected dependency graph from the references.
2. Run `terraform init` and `terraform graph`.
3. Render the DOT output with Graphviz if installed.
4. Compare your drawing with the output, noting internal nodes Terraform adds.
5. Move a block to a different position and confirm that references, not file
   order, preserve the meaningful dependency.
6. Run `terraform test` and clean up local artifacts.

## Failure laboratory

Create two local values or resources with mutual references. Predict the earliest
command that can report the cycle, run it, and record the complete dependency path
from the diagnostic. Restore the valid configuration afterward.

## Retrieval questions

1. Why is “Terraform executes top to bottom” incorrect?
2. What information creates an implicit dependency?
3. Why can excessive `depends_on` make a plan less precise?
4. Why should internal graph node types not become a module interface?
5. What makes a dependency cycle impossible to schedule?

## Teach-back prompt

Explain how three resources can be declared in one order, planned in dependency
order, and partially operated in parallel. Then explain what evidence you would
inspect rather than guessing.

## Official sources

- [Terraform dependency graph internals](https://developer.hashicorp.com/terraform/internals/graph)
- [References to named values](https://developer.hashicorp.com/terraform/language/expressions/references)
- [`depends_on` meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on)
- [`terraform graph`](https://developer.hashicorp.com/terraform/cli/commands/graph)

## Website storyboard

Let the learner rearrange HCL blocks and predict whether the graph changes. A
second control adds and removes expression references so the dependency arrows,
unknown values, and ready-node set change for the correct reason.
