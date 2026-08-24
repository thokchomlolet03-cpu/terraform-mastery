# tests/unit.tftest.hcl
# Native Terraform 1.6+ Test Suite

variables {
  network_cidr = "10.200.0.0/16"
  node_count   = 4
}

# 1. Unit Test (Plan Phase: Tests inputs & static configuration)
run "verify_inputs_during_plan" {
  command = plan

  assert {
    condition     = var.node_count == 4
    error_message = "The node count variable did not match the test input."
  }

  assert {
    condition     = var.network_cidr == "10.200.0.0/16"
    error_message = "Network CIDR must match variable value."
  }
}

# 2. Integration Test (Apply Phase: Tests computed outputs & dynamic provider IDs)
run "verify_cluster_topology_apply" {
  command = apply

  assert {
    condition     = output.vpc_id != ""
    error_message = "The VPC ID output must not be empty after apply."
  }

  assert {
    condition     = length(output.compute_instances) == 4
    error_message = "Compute module must output exactly 4 instances."
  }
}
