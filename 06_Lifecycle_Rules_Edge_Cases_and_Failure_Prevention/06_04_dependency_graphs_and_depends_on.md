# 06.04 Implicit and explicit dependency design

> Prefer expression references because they carry data and ordering; add
> `depends_on` only for a real behavioral dependency Terraform cannot infer.

## Why this matters

Dependencies determine ordering, unknown-value propagation, replacement effects,
and destruction behavior. Missing edges cause races. Unnecessary broad edges make
plans more conservative and can delay work or increase unknown values.

## Learning outcomes

After this lesson, you should be able to:

- derive implicit dependencies from expression references;
- identify a genuine hidden behavioral dependency;
- scope `depends_on` to the narrowest suitable object;
- explain conservative planning caused by explicit dependencies;
- test ordering without assuming delay equals readiness.

## Analogy: a recipe ingredient versus a waiting instruction

If dough uses baked potatoes, the ingredient reference naturally implies potatoes
must be ready first. A separate instruction “wait for the oven inspection” adds an
ordering relationship even though no inspection value appears in the dough.

### Where the analogy breaks

Terraform completion means a provider operation returned successfully, not that
every external eventual-consistency or application-health condition is satisfied.
An explicit edge cannot replace a proper readiness API, provider waiter, health
check, or architectural boundary.

## First-principles reconstruction

### Inputs

- references in resource, module, data, and output expressions;
- provider-planned values and unknowns;
- side-effect dependencies not represented by data flow;
- the operation-specific graph.

### Constraints

`depends_on` must contain references known before Terraform constructs resource
relationships. It should be a last resort for hidden dependencies. Module-level
dependencies can affect many internal nodes and produce conservative plans.

### Transformation

Terraform adds implicit edges when one object references another's values. An
explicit `depends_on` adds ordering and completion dependencies without passing a
value. The graph walker uses those edges for planning and operations, including
appropriate reverse relationships during destruction.

### Outputs

Correct dependencies produce a graph whose ordering matches ownership and data
flow. The plan may show more values as unknown when broad dependencies prevent
Terraform from evaluating objects earlier.

## Execution model

```mermaid
flowchart TD
    A["Resource A produces value"] -->|expression reference| B["Resource B consumes value"]
    S["Side-effect operation"] -.->|narrow depends_on| C["Consumer with hidden dependency"]
    H["External readiness"] --> Q{"Provider/API exposes readiness?"}
    Q -->|Yes| R["Model/read readiness"]
    Q -->|No| D["Redesign boundary; edge alone may be insufficient"]
```

## Worked example

```hcl
resource "local_file" "source" {
  filename = "${path.module}/source.txt"
  content  = "ready"
}

resource "local_file" "copy" {
  filename = "${path.module}/copy.txt"
  content  = local_file.source.content
}
```

The reference passes a value and creates the dependency. Adding
`depends_on = [local_file.source]` would be redundant.

A justified explicit dependency might represent an access-policy attachment that
must exist before an API accepts creation, even though the created object consumes
only the role identifier. Document the hidden behavior and link the authoritative
provider/API requirement beside the edge.

## Safe experiment

1. Use Lab 02 and draw dependencies from references.
2. Run `terraform graph` and compare it with the drawing.
3. Add one redundant resource-level `depends_on` and inspect whether the meaningful
   graph or plan precision changes.
4. Add an overly broad module dependency in a temporary branch and observe its
   conservative effect; restore immediately.
5. Run the lab tests.

## Failure laboratory

Model an external readiness requirement using only an artificial delay. Explain
why the design can still fail under slower conditions, then replace it with an
observable readiness condition or a clearer ownership boundary.

## Retrieval questions

1. How does an expression reference create a dependency?
2. What makes a dependency “hidden”?
3. Why can module-level `depends_on` reduce plan precision?
4. Does successful resource creation prove application readiness?
5. What evidence should accompany an explicit dependency?

## Teach-back prompt

Review a graph containing one implicit, one justified explicit, one redundant, and
one missing dependency. Defend which edges to keep, remove, or redesign.

## Official sources

- [`depends_on` reference](https://developer.hashicorp.com/terraform/language/meta-arguments/depends_on)
- [References to named values](https://developer.hashicorp.com/terraform/language/expressions/references)
- [Dependency graph internals](https://developer.hashicorp.com/terraform/internals/graph)
- [Module composition](https://developer.hashicorp.com/terraform/language/modules/develop/composition)

## Website storyboard

Create a graph editor where learners add data references, explicit edges, delays,
or readiness checks and observe ordering, unknown values, and failure modes.
