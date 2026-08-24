# 04.04 Data transformation and disciplined error handling

> Normalize data once, derive stable keyed collections, and let the rest of the
> module use a predictable shape.

## Why this matters

Complex infrastructure is often a data-modeling problem. Nested input can be
clear at the module boundary but unsuitable for `for_each`. Transformation is
powerful, yet unstable keys or widespread `try()` calls can hide errors and cause
address churn.

## Learning outcomes

After this lesson, you should be able to:

- choose collection and structural types intentionally;
- transform nested values with `for` expressions and `flatten`;
- generate combinations with `setproduct` when the domain requires them;
- derive stable, collision-free keys for `for_each`;
- confine `try` and `can` to normalization and validation.

## Analogy: an intake desk and a standardized work queue

An intake desk accepts several documented forms, verifies them, and converts them
into one standard work item. Downstream teams operate on that normalized format
instead of repeatedly guessing which form arrived.

### Where the analogy breaks

Terraform types can contain unknown, null, and sensitive values with propagation
rules. Transformations also influence resource identity when their results become
`for_each` keys. `try` catches only dynamic evaluation errors; it cannot repair an
undeclared reference or invalid syntax.

## First-principles reconstruction

### Inputs

- typed variables, decoded JSON/YAML, provider values, and local values;
- collection operators and pure functions;
- a domain rule defining uniqueness and identity;
- explicit defaults for optional attributes.

### Constraints

Maps have string keys and uniform element types; objects have named attributes
with independently constrained types. Lists are ordered and uniform; tuples have a
fixed sequence of element types. `for_each` ultimately needs a known map or set of
strings with non-sensitive identity values.

### Transformation

Use a normalization local to convert accepted input shapes into one predictable
object. Use nested `for` expressions plus `flatten` for parent/child structures,
or `setproduct` for genuine Cartesian combinations. Convert the result to a map
whose key is derived from immutable domain identity and cannot collide.

### Outputs

Downstream configuration receives one typed, documented shape. Instance addresses
remain stable across non-identity attribute changes. Invalid or ambiguous input
fails close to the module boundary with an actionable message.

## Execution model

```mermaid
flowchart LR
    R["Raw typed or decoded input"] --> N["Normalize once"]
    N --> V["Validate invariants"]
    V --> X["Transform: for / flatten / setproduct"]
    X --> K["Stable collision-free key map"]
    K --> F["for_each instances"]
```

## Worked example

```hcl
variable "services" {
  type = map(object({
    regions = set(string)
    port    = number
    labels  = optional(map(string), {})
  }))
}

locals {
  service_regions = flatten([
    for service_name, service in var.services : [
      for region in service.regions : {
        key          = "${service_name}::${region}"
        service_name = service_name
        region       = region
        port         = service.port
        labels       = service.labels
      }
    ]
  ])

  service_region_map = {
    for item in local.service_regions : item.key => item
  }
}
```

The key combines two domain identities. Changing `port` or `labels` does not
change the address. If either name may contain `::`, validate or encode components
so two different pairs cannot generate the same key.

Use `setproduct` only when every combination is intended:

```hcl
locals {
  environment_region_pairs = setproduct(
    ["test", "production"],
    ["eu-west", "me-central"],
  )
}
```

Normalize uncertain decoded data in one place:

```hcl
locals {
  raw = jsondecode(var.service_json)
  normalized = {
    name   = tostring(local.raw.name)
    labels = try(tomap(local.raw.labels), {})
  }
}
```

Use `can()` mainly for compact validation tests. Use `try()` for simple dynamic
attribute access or type conversion during normalization. Do not scatter fallbacks
through resource blocks, where they can conceal malformed input.

## Safe experiment

1. Evaluate the examples in `terraform console` with two services and two regions.
2. Predict the flattened list and final map keys before printing them.
3. Change a non-key attribute and confirm the key set remains unchanged.
4. Introduce a potential key collision and add validation that rejects it.
5. Test a missing optional `labels` attribute and inspect the normalized result.

## Failure laboratory

Attempt `try(local.not_declared, "fallback")`. Observe that a statically invalid
reference is not caught. Replace it with a valid object missing an optional dynamic
attribute, then observe the intended fallback behavior.

## Retrieval questions

1. How do `map` and `object` differ?
2. When should you use `flatten` versus `setproduct`?
3. Which attributes should influence a `for_each` key?
4. What kinds of errors can `try` not catch?
5. Why should normalization be concentrated in local values?

## Teach-back prompt

Take a nested service/region input, derive its instance keys on paper, identify a
collision risk, and explain how normalization keeps resource blocks simple.

## Official sources

- [Type constraints](https://developer.hashicorp.com/terraform/language/expressions/type-constraints)
- [`for` expressions](https://developer.hashicorp.com/terraform/language/expressions/for)
- [`flatten` function](https://developer.hashicorp.com/terraform/language/functions/flatten)
- [`setproduct` function](https://developer.hashicorp.com/terraform/language/functions/setproduct)
- [`try` function](https://developer.hashicorp.com/terraform/language/functions/try)
- [`can` function](https://developer.hashicorp.com/terraform/language/functions/can)

## Website storyboard

Create a transformation pipeline that shows nested input becoming a flat list and
then a keyed map. Let learners mutate attributes and see whether addresses remain
stable or collide.
