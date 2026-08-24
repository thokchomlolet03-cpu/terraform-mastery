# 07.03 Importing existing objects into Terraform ownership

> Import creates a state binding to an existing object; matching configuration and
> a no-surprise follow-up plan are separate responsibilities.

## Why this matters

An import can succeed while the next plan proposes major changes because the
configuration does not match the provider's observed object. Safe adoption is an
ownership migration, not merely an import command.

## Learning outcomes

After this lesson, you should be able to:

- verify provider support and the correct import identity;
- write a configuration-driven `import` block;
- preserve the one-object-to-one-address invariant;
- treat generated configuration as a review starting point;
- prove adoption with an expected post-import plan.

## Analogy: registering an existing building

Registration links an existing building to a new official record. The record must
accurately describe the building, and the same building cannot be registered as
two independent properties.

### Where the analogy breaks

Providers define import identity and may import one or multiple state objects.
Import reads the remote API, and later planning can propose modifications if
configuration, defaults, or provider normalization differ. Not all resource types
support import.

## First-principles reconstruction

### Inputs

- confirmed organizational ownership and change authorization;
- exact provider version and resource import documentation;
- remote object identity in the provider's required format;
- a unique destination resource-instance address;
- configuration intended to manage the object after adoption.

### Constraints

Terraform expects one remote object per resource address and one address per
managed object. Credentials need read access for planning and appropriate future
write access. Generated configuration can include provider defaults or values that
need redesign and must not be accepted blindly.

### Transformation

Terraform evaluates the import block, asks the provider to import the remote
identity, refreshes imported state, and plans the destination resource
configuration. Apply records the binding. The import operation itself is an
ownership/state action, but other actions in the same plan can still modify remote
objects and must be reviewed.

### Outputs

A safe adoption produces version-controlled resource and import configuration,
reviewed state binding, a plan with only expected import/change actions, ownership
documentation, and a rollback or handback strategy.

## Execution model

```mermaid
flowchart LR
    O["Existing remote object"] --> ID["Provider-specific import identity"]
    C["Destination resource configuration"] --> I["import block"]
    ID --> I
    I --> P["Plan import plus configuration differences"]
    P --> R{"Expected actions only?"}
    R -->|No| F["Fix configuration/ownership"]
    R -->|Yes| A["Apply and verify binding"]
```

## Worked example

```hcl
resource "local_file" "adopted" {
  filename = "${path.module}/existing.txt"
  content  = "expected content"
}

import {
  to = local_file.adopted
  id = "${path.module}/existing.txt"
}
```

Use the exact import identity documented by the provider; this example is
illustrative and must be verified against the installed local provider.

When configuration does not yet exist, `terraform plan
-generate-config-out=generated.tf` can generate a starting point for supported
imports. The option and output require review; generated code is not an enterprise
module design or proof of a no-change plan.

## Safe experiment

1. Create a disposable local file outside Terraform.
2. Confirm the installed provider's import instructions.
3. Write the resource and import blocks.
4. Save and review the plan, including any content change.
5. Apply, run a second plan, and inspect the state binding.
6. Remove management or destroy the local object deliberately.

## Failure laboratory

Attempt to import the same object to a second address in a disposable state.
Observe or reason through the one-to-one violation, then remove the duplicate
configuration and restore a single owner.

## Retrieval questions

1. Who defines an object's import identity?
2. What does import change directly?
3. Why can the import plan still contain remote changes?
4. What does generated configuration not prove?
5. How do you verify exclusive Terraform ownership?

## Teach-back prompt

Present an adoption plan covering authorization, discovery, identity, config,
import, plan review, ownership cutover, verification, and rollback.

## Official sources

- [Import existing resources](https://developer.hashicorp.com/terraform/language/import)
- [`import` block reference](https://developer.hashicorp.com/terraform/language/block/import)
- [`terraform import`](https://developer.hashicorp.com/terraform/cli/commands/import)
- [Generate configuration](https://developer.hashicorp.com/terraform/language/import/generating-configuration)

## Website storyboard

Build an adoption checklist that will not unlock apply until identity, exclusive
ownership, configuration differences, and rollback evidence are supplied.
