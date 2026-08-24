# 11.02 Building and testing a custom Go provider

> Build the smallest correct provider vertically—from server entrypoint to one resource lifecycle—then add validation, import, tests, logging, and release engineering.

## Why this matters

A provider that compiles can still lose identity, mishandle unknown values, hide API errors, leak secrets, or return state inconsistent with the plan. The learning target is not code volume; it is a defensible lifecycle contract with evidence.

## Learning outcomes

After this lesson, you should be able to:

- scaffold a provider with pinned Go dependencies;
- implement one resource's schema and lifecycle;
- use development overrides without editing personal CLI settings;
- test create, read, update, replacement, deletion, and cleanup;
- distinguish a learning simulation from a production provider.

## Analogy: building a vertical slice of a restaurant

Before expanding the menu, prove that one order can travel from waiter to kitchen to receipt, including errors and cancellation. A complete narrow path teaches more than many disconnected stubs.

### Where the analogy breaks

Terraform repeats refresh and planning operations, values can be null or unknown, state outlives the provider process, and real APIs are only partly transactional.

## First-principles reconstruction

### Inputs

- supported Go and Terraform versions;
- a tagged Plugin Framework dependency;
- provider address and resource schema;
- API client semantics, identity, errors, and test fixtures.

### Constraints

Use the official scaffolding repository for a production starting point. Pin tagged Framework releases and review their changelog when upgrading. `dev_overrides` bypasses normal version/checksum selection for ordinary commands and is temporary development tooling—not a distribution method.

### Transformation

Serve a provider factory, register a resource, decode Framework models, call a client, translate diagnostics, and set state. Add plan modifiers only when the remote API truly requires replacement. Build unit tests for pure logic and acceptance tests for protocol-plus-API behavior.

### Outputs

A development binary, isolated test configuration, lifecycle evidence, cleanup evidence, and a list of missing production capabilities.

## Development loop

```mermaid
flowchart LR
    S["Schema and lifecycle code"] --> G["go test"]
    G --> B["Build provider binary"]
    B --> O["Temporary dev override"]
    O --> P["Plan and inspect"]
    P --> A["Apply lifecycle assertions"]
    A --> D["Destroy and verify cleanup"]
    D --> S
```

## Worked example

```go
var _ provider.Provider = &exampleProvider{}
var _ resource.Resource = &exampleResource{}

func (r *exampleResource) Create(
    ctx context.Context,
    req resource.CreateRequest,
    resp *resource.CreateResponse,
) {
    var plan exampleModel
    resp.Diagnostics.Append(req.Plan.Get(ctx, &plan)...)
    if resp.Diagnostics.HasError() {
        return
    }

    // Call the domain client, then record all applied values.
    resp.Diagnostics.Append(resp.State.Set(ctx, &plan)...)
}
```

For local development, build a correctly named executable into a dedicated directory and point a temporary `*.tfrc` file at it via `TF_CLI_CONFIG_FILE`. Do not overwrite `~/.terraformrc`. With a development override, ordinary commands use the local binary; `terraform init` still tries normal provider selection and is not required for this lab.

The included dummy provider has no external API. Its random ID and status exist only in state, so it cannot model remote disappearance, retries, authentication, eventual consistency, import, or crash recovery. Those are explicit next steps, not accomplishments to claim from this lab.

## Safe experiment

1. Run `cd lab_custom_go_provider && ./verify.sh`.
2. Observe compile-time checks and the isolated CLI configuration.
3. Confirm create returns `srv-` plus eight hexadecimal characters.
4. Confirm a name change preserves identity and an instance-size change plans replacement.
5. Confirm destroy and temporary-file cleanup.

## Failure laboratory

Remove `RequiresReplace` from `instance_size`, rerun the replacement assertion, and inspect the failure. Restore it, then explain why the plan modifier must represent real API immutability rather than a teaching preference.

## Retrieval questions

1. Why pin a tagged Framework dependency?
2. What does a development override bypass?
3. Why should Create read from the plan?
4. Which behaviors require a real API acceptance test?
5. What evidence distinguishes an update from replacement?

## Teach-back challenge

Review the dummy provider as if it were proposed for production. Identify what is correct, what is simulated, and what must be added for API clients, authentication, import, timeouts, retries, logging, acceptance tests, documentation, signing, and distribution.

## Official sources

- [Plugin Framework getting started](https://developer.hashicorp.com/terraform/plugin/framework/getting-started)
- [Official provider scaffolding framework](https://github.com/hashicorp/terraform-provider-scaffolding-framework)
- [Terraform CLI development overrides](https://developer.hashicorp.com/terraform/cli/config/config-file#development-overrides-for-provider-developers)
- [Plugin Framework repository and releases](https://github.com/hashicorp/terraform-plugin-framework)

## Friction Hunter storyboard

Create an interactive provider workbench where learners change one lifecycle method, predict the plan/state transition, run assertions, and classify which claims need mocks versus a real API.
