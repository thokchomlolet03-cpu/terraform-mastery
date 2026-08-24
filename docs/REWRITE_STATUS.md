# Curriculum Rewrite Register

This register prevents legacy notes from being presented as reviewed teaching
material. “Rewritten” means the lesson follows `LESSON_TEMPLATE.md`, cites official
sources, bounds its analogy, includes a visual model, and has a safe experiment.

| Module | Status | Next review gate |
| --- | --- | --- |
| 01 — Automation and control-plane foundations | Rewritten | Run content check and learner teach-back |
| 02 — Core architecture and internals | Rewritten | Run graph and provider-boundary teach-backs |
| 03 — Planning, provider lifecycle, and execution | Rewritten | Complete unknown-value, replacement, and concurrency experiments |
| 04 — Language, identity, types, and expressions | Rewritten | Complete address-stability and validation-timing experiments |
| 05 — State, locking, drift, and sensitive data | Rewritten | Complete binding-loss, lock-contention, drift, and secret-flow exercises |
| 06 — Lifecycle, replacement, partial failure, and dependencies | Rewritten | Complete lifecycle, plan-governance, recovery, and graph exercises |
| 07 — State operations, refactoring, import, and recovery | Rewritten | Complete local address, move, import, and recovery exercises |
| 08 — Production design | Rewritten | Recheck HCP Terraform edition-specific features and third-party wrapper behavior before adoption |
| 09 — Associate 004 | Legacy — review required | Align every exercise to the current official objective set |
| 10 — Executable labs | Rewritten and asserted | Re-run `make labs` after changes to lessons, providers, or Terraform versions |
| 11 — Provider development | Rewritten and asserted | Review Framework changelog before dependency upgrades; add real API acceptance tests before production use |
| 12 — Cloud hosting examples | Time-sensitive — verify before use | Recheck prices, quotas, regions, and product availability |

## Migration order

Rewrite Module 09 against the current Associate 004 objectives.
Treat Module 12 independently because pricing and product limits require a fresh
verification immediately before use or publication.
