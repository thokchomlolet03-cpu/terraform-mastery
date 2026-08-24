# 08.05 Native tests and layered analysis

> Test the cheapest reliable property first, then add higher-fidelity evidence only where provider behavior or real infrastructure matters.

## Why this matters

Formatting, validation, native tests, policy, and integration tests answer different questions. Treating them as interchangeable leaves gaps; running every test against real cloud resources wastes time and creates cost and cleanup risk.

## Learning outcomes

After this lesson, you should be able to:

- distinguish syntax, schema, contract, plan, mock, and live integration checks;
- write `terraform test` runs with meaningful assertions;
- explain the limits of mocked providers;
- design dedicated test accounts and cleanup evidence;
- order checks for fast, useful feedback.

## Analogy: testing a bridge before traffic

Engineers inspect drawings, simulate loads, test materials, and finally perform controlled field tests. Each layer catches a different defect at a different cost.

### Where the analogy breaks

Provider schemas and cloud APIs evolve, mocks generate synthetic computed data, and a Terraform test may create real billable infrastructure. Test success is versioned evidence, not a permanent certification.

## First-principles reconstruction

### Inputs

- configuration and dependency lock file;
- invariants expressed as observable assertions;
- real or mocked provider schemas;
- isolated credentials, quotas, budget, and cleanup controls for live tests.

### Constraints

`terraform validate` checks configuration consistency, not remote API behavior. A `command = plan` run may still call provider data sources unless mocked. Mock values do not reproduce provider logic or real API constraints. Apply-mode tests can incur cost, and automatic cleanup can fail.

### Transformation

Run deterministic static gates first, native contract and plan tests next, mock tests for graph/interface behavior, and a small set of live integration tests in disposable environments last.

### Outputs

CI reports which invariant was tested, against which Terraform/provider/tool version, at what fidelity, and whether cleanup succeeded.

## Evidence ladder

```mermaid
flowchart TD
    F["fmt"] --> V["validate"]
    V --> L["lint and static security analysis"]
    L --> N["Native plan assertions"]
    N --> M["Mock-provider tests"]
    M --> I["Isolated live integration tests"]
    I --> E["Cleanup and cost evidence"]
```

## Worked example

```hcl
mock_provider "aws" {}

run "uses_required_tags" {
  command = plan

  variables {
    owner       = "platform"
    environment = "test"
  }

  assert {
    condition     = aws_s3_bucket.example.tags["Owner"] == "platform"
    error_message = "The module must propagate its Owner tag."
  }
}
```

This can prove configuration wiring. It cannot prove that AWS accepts a policy, that an endpoint is reachable, or that generated identifiers have real AWS formats. Those require provider-specific or live tests.

## Safe experiment

1. Run `terraform test` in Lab 02.
2. Read each assertion and predict whether it checks input validation, graph wiring, or provider behavior.
3. Add a deliberately false assertion and observe the diagnostic.
4. Restore it and run the suite again.
5. Confirm teardown and repository cleanliness.

## Failure laboratory

Use a mocked computed string as if it were a real ARN and write an assertion for ARN syntax. Observe why generated mock data is not trustworthy for that contract; supply an explicit override or move the check to an appropriate integration test.

## Retrieval questions

1. What does `terraform validate` not verify?
2. Can a plan-mode test call a real API?
3. What can a mock-provider test prove?
4. Why must test cleanup be monitored?
5. How should CI order checks?

## Teach-back prompt

Build an evidence ladder for a shared module and justify which risks belong to formatting, validation, native tests, mocks, policy, and live integration.

## Official sources

- [`terraform test` command](https://developer.hashicorp.com/terraform/cli/commands/test)
- [Terraform test language](https://developer.hashicorp.com/terraform/language/tests)
- [Provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking)
- [`terraform validate`](https://developer.hashicorp.com/terraform/cli/commands/validate)

## Website storyboard

Display a test-evidence ladder. Selecting a claim highlights the cheapest layer that can actually prove it and warns when a mock or static check is insufficient.
