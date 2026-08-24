# Module 11 lab: custom Go provider lifecycle

## Purpose

Build a local Terraform Plugin Framework provider and verify its create, update, replacement-plan, and delete behavior without cloud credentials.

## Learning outcomes

- Trace a Protocol v6 provider from server to resource lifecycle.
- Verify state returned by Create and Update.
- Use `RequiresReplace` to express an immutable field.
- Isolate development overrides from personal Terraform settings.
- Distinguish simulated state behavior from a real remote API.

## Cost and safety boundary

The provider makes no network or cloud API calls. It stores a simulated object only in local Terraform state. The verifier creates a temporary CLI configuration and removes it; it never edits `~/.terraformrc`.

## Prerequisites

- Terraform CLI 1.0 or later for Protocol v6
- Go 1.25 or later for the pinned Plugin Framework release
- Bash, `grep`, and network access only if Go modules are not cached

## Predict before running

Predict the method and result for initial creation, a `name` change, an `instance_size` change, refresh, and destroy. Decide which output proves identity preservation.

## Procedure

```bash
cd 11_Peak_Mastery_Custom_Provider_Development/lab_custom_go_provider
./verify.sh
```

The harness runs Go tests, builds `bin/terraform-provider-dummy`, creates a temporary `dev_overrides` configuration, and executes the lifecycle scenarios.

## Expected evidence

- The ID matches `^srv-[0-9a-f]{8}$`.
- Create returns `RUNNING`.
- Updating `name` preserves the ID and returns `UPDATED_IN_PLACE`.
- Changing `instance_size` plans delete/create replacement actions.
- Destroy completes and the trap handles early-failure cleanup.

## Failure experiment

Temporarily remove `stringplanmodifier.RequiresReplace()` from `instance_size`. The replacement assertion should fail. Restore the modifier and explain why replacement belongs in provider planning semantics.

## Cleanup

The verifier destroys its simulated resource and deletes saved plan/JSON files. Its exit trap attempts destroy after an early failure and always deletes the temporary CLI configuration. The ignored `bin/` build output may be deleted manually.

## Automated verification

```bash
./verify.sh
```

Success requires build, create, output, update, replacement-plan, destroy, and cleanup assertions—not merely zero exit codes.

## Official sources

- [Provider servers](https://developer.hashicorp.com/terraform/plugin/framework/provider-servers)
- [Resource lifecycle](https://developer.hashicorp.com/terraform/plugin/framework/resources)
- [Development overrides](https://developer.hashicorp.com/terraform/cli/config/config-file#development-overrides-for-provider-developers)
- [Acceptance testing](https://developer.hashicorp.com/terraform/plugin/testing/acceptance-tests)

## Friction Hunter storyboard

Show Core and the Go process side by side. Each run highlights the invoked lifecycle method, the request's plan/prior-state fields, the returned diagnostics, and the resulting state.
