# Terraform Mastery: repository scope

Terraform Mastery is an independent learning curriculum. It is not production
infrastructure for Friction Hunter or The Token Cosmos.

## What belongs here

- First-principles Terraform explanations and study notes.
- Self-contained, deliberately safe labs.
- Custom provider learning exercises.
- Reproducible examples of cloud infrastructure patterns.

## What does not belong here

- Live product credentials, cloud state, or deployment configuration.
- Application source code for Friction Hunter or The Token Cosmos.
- Generated Terraform plans, state files, provider binaries, or dependency cache.

## Operating rules

1. Each executable lab must document its prerequisites, resources it can create,
   and cleanup procedure.
2. All labs must pass `make validate` before publication.
3. Production examples must use variables and documented remote-state guidance;
   never commit credentials or environment-specific state.
4. New curriculum material belongs in the numbered module that matches its
   learning objective. Do not add unnumbered topic folders at the repository root.

## Relationship to the product ecosystem

This curriculum can document infrastructure patterns used by the products, but it
does not deploy those products. Product infrastructure remains co-located with
the product it serves, such as `friction-hunter-engine/terraform/`.
