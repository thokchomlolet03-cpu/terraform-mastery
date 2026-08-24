# Curriculum Rewrite Register

This register prevents legacy notes from being presented as reviewed teaching
material. “Rewritten” means the lesson follows `LESSON_TEMPLATE.md`, cites official
sources, bounds its analogy, includes a visual model, and has a safe experiment.

| Module | Status | Next review gate |
| --- | --- | --- |
| 01 — Automation and control-plane foundations | Rewritten | Run content check and learner teach-back |
| 02 — Core architecture and internals | Rewritten | Run graph and provider-boundary teach-backs |
| 03 — Planning, reconciliation, and execution | Legacy — review required | Replace the mathematical “three-way merge” metaphor with documented planning stages |
| 04 — Language and expressions | Legacy — review required | Verify language terminology, types, expansion, and validation behavior |
| 05 — State, locking, and drift | Legacy — review required | Make backend-specific behavior explicit and update locking guidance |
| 06 — Lifecycle and failures | Legacy — review required | Verify replacement, deposed objects, partial apply, and `taint` guidance |
| 07 — Refactoring and import | Legacy — review required | Prefer declarative migration and add recovery prerequisites |
| 08 — Production design | Legacy — review required | Separate Terraform language guidance from HCP Terraform and third-party tooling |
| 09 — Associate 004 | Legacy — review required | Align every exercise to the current official objective set |
| 10 — Executable labs | Existing validation suite | Add explicit cost, cleanup, expected-output, and failure assertions per lab |
| 11 — Provider development | Existing code lab; prose review required | Verify Framework APIs against pinned Go dependencies |
| 12 — Cloud hosting examples | Time-sensitive — verify before use | Recheck prices, quotas, regions, and product availability |

## Migration order

Rewrite in dependency order: 03 → 04 → 05 → 06 → 07 → 10 → 08 → 11 → 09.
Treat Module 12 independently because pricing and product limits require a fresh
verification immediately before use or publication.
