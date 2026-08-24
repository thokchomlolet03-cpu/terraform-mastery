# Terraform Mastery: Learn the Model, Then the Syntax

Terraform becomes easier when you can predict what it will do before you run it.
This curriculum develops that ability through official sources, carefully bounded
analogies, first-principles reasoning, visual execution models, safe experiments,
and retrieval practice.

This is a standalone educational project, not deployment infrastructure for the
Friction Hunter or Token Cosmos products. Its boundary and contribution rules are
defined in [docs/REPOSITORY_SCOPE.md](docs/REPOSITORY_SCOPE.md).

## Start here

1. Read the [learning method](docs/LEARNING_METHOD.md).
2. Follow the [study plan](STUDY_PLAN.md) in order.
3. Type and predict every example before running it.
4. Record evidence in the lesson's retrieval and teach-back sections.
5. Use [the source map](docs/SOURCE_MAP.md) when a claim needs verification.

The curriculum is being migrated lesson by lesson. The
[rewrite register](docs/REWRITE_STATUS.md) distinguishes source-reviewed lessons
from legacy notes so that draft material is never mistaken for verified guidance.

## The learning loop

```mermaid
flowchart LR
    A["Official source"] --> B["Bounded analogy"]
    B --> C["First principles"]
    C --> D["Visual model"]
    D --> E["Safe experiment"]
    E --> F["Recall and teach-back"]
    F --> A
```

An analogy is a temporary bridge, not evidence. Every lesson states where its
analogy stops matching Terraform, then tests the real behavior with a reproducible
experiment. See [the lesson template](docs/LESSON_TEMPLATE.md) for the required
structure.

---

## 🗺️ Master Curriculum & Repository Map

| Module | Title | Core Focus & Senior-Level Topics |
| :--- | :--- | :--- |
| **[01](01_Foundations_The_Physical_and_OS_Reality/)** | **[Automation & Control-Plane Foundations](01_Foundations_The_Physical_and_OS_Reality/01_01_automation_first_principles.md)** | Repeatable execution, cloud control planes, Terraform Core/provider boundaries, and choosing the correct automation model. |
| **[02](02_Terraform_Core_Architecture_and_Internals/)** | **[Terraform Core Architecture & Internals](02_Terraform_Core_Architecture_and_Internals/02_01_core_engine_ast_and_dag.md)** | Operation graphs, Core/provider responsibilities, versioned plugin protocol, and correct handling of local artifacts. |
| **[03](03_The_Reconciliation_Engine_and_State_Machine/)** | **[Planning, Provider Lifecycle & Execution](03_The_Reconciliation_Engine_and_State_Machine/03_01_three_way_merge_algorithm.md)** | Planning inputs and modes, unknown values, provider-managed lifecycle and replacement, graph walking, and bounded concurrency. |
| **[04](04_HCL_Language_Grammar_and_Expressions/)** | **[Terraform Language, Types & Expressions](04_HCL_Language_Grammar_and_Expressions/04_01_hcl_grammar_blocks_and_schema.md)** | Syntax versus schema, stable instance identity, `count`, `for_each`, dynamic blocks, input precedence, validation timing, transformations, and disciplined error handling. |
| **[05](05_State_Management_Locking_and_Drift/)** | **[State, Locking, Drift & Sensitive Data](05_State_Management_Locking_and_Drift/05_01_state_file_internals.md)** | State bindings, supported inspection, backend-specific locking, current S3 lockfiles, reconciliation decisions, and sensitive versus ephemeral data. |
| **[06](06_Lifecycle_Rules_Edge_Cases_and_Failure_Prevention/)** | **[Lifecycle Rules & Failure Recovery](06_Lifecycle_Rules_Edge_Cases_and_Failure_Prevention/06_01_lifecycle_meta_arguments.md)** | Lifecycle graph constraints, governed replacement, partial-apply recovery, explicit replacement requests, and narrow dependency modeling. |
| **[07](07_State_Manipulation_and_Safe_Refactoring/)** | **[State Operations & Safe Refactoring](07_State_Manipulation_and_Safe_Refactoring/07_01_cli_state_operations.md)** | Supported state inspection, declarative address moves, governed import and ownership transfer, and evidence-first state incident recovery. |
| **[08](08_Production_Architecture_and_Enterprise_Design/)** | **[Production Architecture & Enterprise Design](08_Production_Architecture_and_Enterprise_Design/08_01_blast_radius_isolation.md)** | Blast radius isolation, enterprise module design, zero-laptop CI/CD pipelines, Policy as Code, **Native Testing (`.tftest.hcl`)**, **Multi-Region provider aliases**, and **Terragrunt / Terramate**. |
| **[09](09_Exam_Mastery_HashiCorp_Certified_Associate_004/)** | **[Exam Mastery: HashiCorp Associate (004)](09_Exam_Mastery_HashiCorp_Certified_Associate_004/09_01_exam_mechanics_vs_syntax.md)** | Operational risk evaluation, high-weightage trap drills, and 30+ deep-dive first-principles questions. |
| **[10](10_Hands_On_Breakdown_Labs/)** | **[Hands-On Predict-and-Verify Labs](10_Hands_On_Breakdown_Labs/)** | Five local-only labs with explicit cost boundaries, predictions, observable evidence, failure experiments, cleanup traps, assertions, and native tests. |
| **[11](11_Peak_Mastery_Custom_Provider_Development/)** | **[Peak Mastery: Custom Provider Plugin Development](11_Peak_Mastery_Custom_Provider_Development/11_01_plugin_framework_architecture.md)** | Writing custom Go providers using `terraform-plugin-framework` (Protocol v6), `dev_overrides` in `~/.terraformrc`, and building a working Go provider executable. |
| **[12](12_Zero_Cost_Cloud_Architecture_and_Global_Access/)** | **[Zero-Cost Cloud Architecture & Global Access](12_Zero_Cost_Cloud_Architecture_and_Global_Access/12_01_gcp_zero_cost_hosting_analysis.md)** | **$0.00/month Google Cloud architecture**: Firebase Hosting (Spark Plan), avoiding the $18/mo Load Balancer trap, running in-browser labs via Google Cloud Shell, and GCP Always-Free Tier (`e2-micro`) Terraform stack. |

---

## 🔬 Hands-On Breakdown Lab Suite

Lab design and evidence requirements are defined in
[docs/LAB_TEMPLATE.md](docs/LAB_TEMPLATE.md).

The `10_Hands_On_Breakdown_Labs/`, `11_Peak_Mastery_Custom_Provider_Development/`, and `12_Zero_Cost_Cloud_Architecture_and_Global_Access/` directories contain self-contained, executable labs:

- **[Lab 01: Core Primitives & Engine Tracing](10_Hands_On_Breakdown_Labs/lab_01_core_primitive_and_trace/)**: Trace gRPC sub-processes and low-level JSON payloads using `TF_LOG=TRACE`. Inspect AST validation and lockfile cryptographic checksums (`h1:` hashes).
- **[Lab 02: Modular DAG, Graphviz & Native Testing](10_Hands_On_Breakdown_Labs/lab_02_modular_dag_and_graph_visualization/)**: Child modules, visual DAG rendering (`terraform graph | dot`), and native unit/integration tests with `.tftest.hcl`.
- **[Lab 03: Remote State & Distributed Mutex Concurrency Locking](10_Hands_On_Breakdown_Labs/lab_03_remote_state_and_concurrency_locking/)**: Simulate concurrent multi-engineer executions, trigger state lock collisions, inspect lock MD5 digests, and resolve lock deadlocks safely.
- **[Lab 04: Break It to Learn It (Intentional Failure Engineering)](10_Hands_On_Breakdown_Labs/lab_04_break_it_to_learn_it/)**: Inject real-world drift, trigger `ForceNew` destructive recreation traps, fix destructive plans using `create_before_destroy`, refactor resources with `moved {}` blocks, and import unmanaged resources.
- **[Lab 05: Production Multi-Tier Enterprise Architecture](10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture/)**: Implement a fully decoupled 4-tier stack (`00_bootstrap`, `10_networking`, `20_database`, `30_compute`) with blast radius isolation, input validation assertions, and zero-plaintext secrets design.
- **[Module 11 Lab: Custom Go Provider Plugin](11_Peak_Mastery_Custom_Provider_Development/lab_custom_go_provider/)**: Build and compile a custom Go provider binary implementing Protocol v6 and test it using `dev_overrides`.
- **[Module 12: GCP Always-Free Tier Terraform Stack](12_Zero_Cost_Cloud_Architecture_and_Global_Access/terraform_gcp_free_tier/)**: Pure HCL stack configuring `e2-micro`, custom VPC, and firewall rules adhering strictly to Google Cloud's free-tier limits.

---

## 🛠️ Master Verification

Run all format, Terraform configuration, native-test, Go, and shell-syntax
checks without applying cloud resources:

```bash
make validate
```

Run the top-level test runner:

```bash
# Verify All Core Labs (1-5):
cd 10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture
./verify_all.sh

# Verify Custom Go Provider Lab (Module 11):
cd 11_Peak_Mastery_Custom_Provider_Development/lab_custom_go_provider
./verify.sh

# Validate GCP Always-Free Tier Stack (Module 12):
cd 12_Zero_Cost_Cloud_Architecture_and_Global_Access/terraform_gcp_free_tier
terraform init -backend=false
terraform validate
```

## 🔐 Safety and repository hygiene

The labs create state and local artifacts while they run. Those files are
intentionally ignored because Terraform state can contain sensitive values. The
local backend is a teaching aid only; use an encrypted, access-controlled remote
backend with locking for shared or production infrastructure. See
[SECURITY.md](SECURITY.md) before running the GCP example.
