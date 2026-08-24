#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

rewritten_lessons=(
  "01_Foundations_The_Physical_and_OS_Reality/01_01_automation_first_principles.md"
  "01_Foundations_The_Physical_and_OS_Reality/01_02_cloud_control_plane_mechanics.md"
  "01_Foundations_The_Physical_and_OS_Reality/01_03_iac_taxonomy_and_design_paradigms.md"
  "02_Terraform_Core_Architecture_and_Internals/02_01_core_engine_ast_and_dag.md"
  "02_Terraform_Core_Architecture_and_Internals/02_02_grpc_plugin_system_and_ipc.md"
  "02_Terraform_Core_Architecture_and_Internals/02_03_filesystem_artifacts_deep_dive.md"
  "03_The_Reconciliation_Engine_and_State_Machine/03_01_three_way_merge_algorithm.md"
  "03_The_Reconciliation_Engine_and_State_Machine/03_02_provider_crud_contract.md"
  "03_The_Reconciliation_Engine_and_State_Machine/03_03_dag_parallel_execution_and_concurrency.md"
  "04_HCL_Language_Grammar_and_Expressions/04_01_hcl_grammar_blocks_and_schema.md"
  "04_HCL_Language_Grammar_and_Expressions/04_02_meta_arguments_and_dynamic_blocks.md"
  "04_HCL_Language_Grammar_and_Expressions/04_03_variable_precedence_and_validation.md"
  "04_HCL_Language_Grammar_and_Expressions/04_04_advanced_data_structures_matrix_and_safe_eval.md"
  "05_State_Management_Locking_and_Drift/05_01_state_file_internals.md"
  "05_State_Management_Locking_and_Drift/05_02_remote_backends_and_distributed_mutex_locking.md"
  "05_State_Management_Locking_and_Drift/05_03_state_drift_and_refresh_mechanics.md"
  "05_State_Management_Locking_and_Drift/05_04_secrets_in_state_and_security.md"
  "06_Lifecycle_Rules_Edge_Cases_and_Failure_Prevention/06_01_lifecycle_meta_arguments.md"
  "06_Lifecycle_Rules_Edge_Cases_and_Failure_Prevention/06_02_the_destruct_and_recreate_trap.md"
  "06_Lifecycle_Rules_Edge_Cases_and_Failure_Prevention/06_03_non_atomic_failures_and_tainted_resources.md"
  "06_Lifecycle_Rules_Edge_Cases_and_Failure_Prevention/06_04_dependency_graphs_and_depends_on.md"
  "07_State_Manipulation_and_Safe_Refactoring/07_01_cli_state_operations.md"
  "07_State_Manipulation_and_Safe_Refactoring/07_02_declarative_moved_blocks.md"
  "07_State_Manipulation_and_Safe_Refactoring/07_03_importing_unmanaged_infrastructure.md"
  "07_State_Manipulation_and_Safe_Refactoring/07_04_emergency_state_surgery_and_disaster_recovery.md"
  "08_Production_Architecture_and_Enterprise_Design/08_01_blast_radius_isolation.md"
  "08_Production_Architecture_and_Enterprise_Design/08_02_enterprise_module_design.md"
  "08_Production_Architecture_and_Enterprise_Design/08_03_ci_cd_zero_laptop_pipeline.md"
  "08_Production_Architecture_and_Enterprise_Design/08_04_policy_as_code_and_governance.md"
  "08_Production_Architecture_and_Enterprise_Design/08_05_native_testing_and_static_analysis.md"
  "08_Production_Architecture_and_Enterprise_Design/08_06_multi_region_cross_state_and_terragrunt.md"
  "09_Exam_Mastery_HashiCorp_Certified_Associate_004/09_01_exam_mechanics_vs_syntax.md"
  "09_Exam_Mastery_HashiCorp_Certified_Associate_004/09_02_tricky_scenarios_and_edge_case_drills.md"
  "09_Exam_Mastery_HashiCorp_Certified_Associate_004/09_03_comprehensive_practice_and_validation_questions.md"
  "11_Peak_Mastery_Custom_Provider_Development/11_01_plugin_framework_architecture.md"
  "11_Peak_Mastery_Custom_Provider_Development/11_02_writing_a_custom_go_provider.md"
  "12_Zero_Cost_Cloud_Architecture_and_Global_Access/12_01_gcp_zero_cost_hosting_analysis.md"
  "12_Zero_Cost_Cloud_Architecture_and_Global_Access/12_02_firebase_hosting_deployment_guide.md"
  "12_Zero_Cost_Cloud_Architecture_and_Global_Access/12_03_cloud_shell_access_anywhere_workbook.md"
  "12_Zero_Cost_Cloud_Architecture_and_Global_Access/12_04_meta_engineering_terraform_gcp_free_tier.md"
)

required_patterns=(
  '^## Why this matters$'
  '^## Learning outcomes$'
  '^## Analogy(: .+)?$'
  '^### Where the analogy breaks$'
  '^## First-principles (reconstruction|model|classification)$'
  '^## Safe experiment$'
  '^## Retrieval questions$'
  '^## Teach-back (prompt|challenge)$'
  '^## Official sources$'
  '^## (Website|Friction Hunter) storyboard$'
)

for relative_path in "${rewritten_lessons[@]}"; do
  lesson="${ROOT_DIR}/${relative_path}"
  [[ -f "${lesson}" ]] || {
    echo "Missing rewritten lesson: ${relative_path}" >&2
    exit 1
  }

  for pattern in "${required_patterns[@]}"; do
    grep -Eq "${pattern}" "${lesson}" || {
      echo "${relative_path}: missing required heading matching '${pattern}'" >&2
      exit 1
    }
  done

  grep -Fq '```mermaid' "${lesson}" || {
    echo "${relative_path}: missing a Mermaid visual model" >&2
    exit 1
  }

  grep -Eq 'https://(developer\.hashicorp\.com|github\.com/hashicorp)/' "${lesson}" || {
    echo "${relative_path}: missing an official HashiCorp source" >&2
    exit 1
  }
done

echo "Curriculum content check passed (${#rewritten_lessons[@]} rewritten lessons)."

lab_readmes=(
  "10_Hands_On_Breakdown_Labs/lab_01_core_primitive_and_trace/README.md"
  "10_Hands_On_Breakdown_Labs/lab_02_modular_dag_and_graph_visualization/README.md"
  "10_Hands_On_Breakdown_Labs/lab_03_remote_state_and_concurrency_locking/README.md"
  "10_Hands_On_Breakdown_Labs/lab_04_break_it_to_learn_it/README.md"
  "10_Hands_On_Breakdown_Labs/lab_05_production_multi_tier_architecture/README.md"
  "11_Peak_Mastery_Custom_Provider_Development/lab_custom_go_provider/README.md"
  "12_Zero_Cost_Cloud_Architecture_and_Global_Access/terraform_gcp_free_tier/README.md"
)

lab_sections=(
  "## Purpose"
  "## Learning outcomes"
  "## Cost and safety boundary"
  "## Prerequisites"
  "## Predict before running"
  "## Procedure"
  "## Expected evidence"
  "## Failure experiment"
  "## Cleanup"
  "## Automated verification"
  "## Official sources"
  "## Friction Hunter storyboard"
)

for relative_path in "${lab_readmes[@]}"; do
  lab="${ROOT_DIR}/${relative_path}"
  for section in "${lab_sections[@]}"; do
    grep -Fqx "${section}" "${lab}" || {
      echo "${relative_path}: missing section '${section}'" >&2
      exit 1
    }
  done
  grep -Eq 'https://developer\.hashicorp\.com/' "${lab}" || {
    echo "${relative_path}: missing an official HashiCorp source" >&2
    exit 1
  }
done

echo "Lab documentation check passed (${#lab_readmes[@]} executable labs)."
