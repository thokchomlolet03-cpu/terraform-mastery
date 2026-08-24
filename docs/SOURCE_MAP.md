# Official Source Map

Use this map to research and verify each module. Official HashiCorp documentation
and source repositories are primary; third-party articles may clarify a topic but
must not establish a technical claim.

Pin version-sensitive claims to the Terraform version used by the lesson. The
local validation baseline is reported by `terraform version` and should be
recorded in experiment notes.

| Module | Primary sources | Questions the sources must answer |
| --- | --- | --- |
| 01 — Foundations | [Terraform overview](https://developer.hashicorp.com/terraform/intro), [Core architecture](https://github.com/hashicorp/terraform/blob/main/docs/architecture.md), [Providers](https://developer.hashicorp.com/terraform/language/providers) | Which component owns configuration, planning, provider operations, and remote API effects? |
| 02 — Core architecture | [Core architecture](https://github.com/hashicorp/terraform/blob/main/docs/architecture.md), [Plugin protocol](https://developer.hashicorp.com/terraform/plugin/terraform-plugin-protocol), [Dependency graph](https://developer.hashicorp.com/terraform/internals/graph), [`init`](https://developer.hashicorp.com/terraform/cli/commands/init) | How are configurations loaded, providers started, dependencies ordered, and artifacts installed? |
| 03 — Planning and execution | [CLI workflow](https://developer.hashicorp.com/terraform/cli/run), [`plan`](https://developer.hashicorp.com/terraform/cli/commands/plan), [`apply`](https://developer.hashicorp.com/terraform/cli/commands/apply), [Resource instance change lifecycle](https://developer.hashicorp.com/terraform/plugin/framework/resources/plan-modification) | Which values are known, unknown, refreshed, proposed, and applied at each stage? |
| 04 — Terraform language | [Language documentation](https://developer.hashicorp.com/terraform/language), [Expressions](https://developer.hashicorp.com/terraform/language/expressions), [Type constraints](https://developer.hashicorp.com/terraform/language/expressions/type-constraints), [Meta-arguments](https://developer.hashicorp.com/terraform/language/meta-arguments) | How are blocks decoded, expressions evaluated, types checked, and instances expanded? |
| 05 — State and backends | [State](https://developer.hashicorp.com/terraform/language/state), [Backends](https://developer.hashicorp.com/terraform/language/backend), [State locking](https://developer.hashicorp.com/terraform/language/state/locking), [Sensitive data in state](https://developer.hashicorp.com/terraform/language/state/sensitive-data) | What does state record, where is it stored, how is concurrent mutation controlled, and what data is exposed? |
| 06 — Lifecycle and failure | [Lifecycle](https://developer.hashicorp.com/terraform/language/meta-arguments/lifecycle), [Resource behavior](https://developer.hashicorp.com/terraform/language/resources/behavior), [`-replace` planning option](https://developer.hashicorp.com/terraform/cli/commands/plan#replace-address) | Why does an object update or replace, how can ordering change, and what remains after partial failure? |
| 07 — Refactoring and import | [`state`](https://developer.hashicorp.com/terraform/cli/commands/state), [`moved`](https://developer.hashicorp.com/terraform/language/block/moved), [Import blocks](https://developer.hashicorp.com/terraform/language/import), [Import workflow](https://developer.hashicorp.com/terraform/cli/import) | How can addresses and ownership change without recreating infrastructure? |
| 08 — Production design | [Modules](https://developer.hashicorp.com/terraform/language/modules), [Style guide](https://developer.hashicorp.com/terraform/language/style), [Tests](https://developer.hashicorp.com/terraform/language/tests), [HCP Terraform workflows](https://developer.hashicorp.com/terraform/cloud-docs/run) | How should teams isolate changes, design interfaces, test modules, govern runs, and recover? |
| 09 — Associate exam | [Associate 004 review](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-review-004), [Study guide](https://developer.hashicorp.com/terraform/tutorials/certification-004), [Sample questions](https://developer.hashicorp.com/terraform/tutorials/certification-004/associate-questions-004) | Which objectives are assessed and which operational distinctions must be recalled accurately? |
| 10 — Labs | Sources from the module being tested plus the exact provider documentation selected by the lab | Does the observation reproduce the lesson claim without paid or destructive effects? |
| 11 — Provider development | [Plugin Framework](https://developer.hashicorp.com/terraform/plugin/framework), [Resources](https://developer.hashicorp.com/terraform/plugin/framework/resources), [Testing](https://developer.hashicorp.com/terraform/plugin/testing) | How does a provider expose schema, validate configuration, plan changes, apply operations, and read state? |
| 12 — Hosting and cloud examples | [Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs), [Google Cloud free program](https://cloud.google.com/free/docs/free-cloud-features), [Firebase pricing](https://firebase.google.com/pricing) | Which limits, prices, regions, and product requirements are current? |

## Citation rule

Each rewritten lesson must end with an **Official sources** section. A source must
support the nearby claim; a generic product homepage is not enough. Pricing,
certification objectives, provider behavior, and cloud quotas must be rechecked
before publication because they change over time.
