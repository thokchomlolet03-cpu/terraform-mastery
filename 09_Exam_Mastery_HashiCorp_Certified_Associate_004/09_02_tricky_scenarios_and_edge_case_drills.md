# 09.02 Contrast drills for Associate 004

> Most wrong answers come from confusing neighboring concepts; learn the boundary, predict the result, and verify it.

## Why this matters

Associate questions present plausible alternatives. Memorizing a command name is not enough when the choices differ by lifecycle phase, source precedence, state effect, module scope, or HCP Terraform boundary.

## Learning outcomes

After this lesson, you should be able to:

- resolve common command and configuration contrasts;
- identify when a statement is conditional rather than absolute;
- predict state and infrastructure effects separately;
- reject outdated backend and secrets claims;
- explain the evidence behind each answer.

## Analogy: adjacent switches in a control room

Two switches can look similar while controlling different circuits. Operators label them by input, effect, and evidence rather than remembering only their color.

### Where the analogy breaks

Terraform behavior depends on configuration, provider schema, backend, CLI version, and current state. Some exam answers are about general semantics, not one universal cloud outcome.

## First-principles classification

### Inputs

- the command or configuration construct;
- configuration, variable sources, prior state, and observed remote objects;
- backend/provider capabilities and relevant flags.

### Constraints

Do not infer an apply outcome without a plan. `sensitive` controls display but does not by itself encrypt storage. A rename changes an address but actual deletion may be blocked or fail. `for_each` is useful for stable keys, not universally superior.

### Transformation

Separate each scenario into source precedence, evaluation phase, planned action, state effect, remote effect, and evidence. Then select the answer that matches all applicable dimensions.

### Outputs

A correct response includes the answer, the governing rule, conditions, and one way to verify it safely.

## Contrast model

```mermaid
flowchart TD
    Q["Scenario"] --> P["Which phase?"]
    P --> I["Which inputs and precedence?"]
    I --> A["Which planned action?"]
    A --> S["State effect"]
    A --> R["Remote effect"]
    S --> E["Evidence"]
    R --> E
```

## Drill set

### Variable precedence

Given a default, `TF_VAR_port`, `terraform.tfvars`, `staging.auto.tfvars`, and `-var='port=5000'`, the CLI argument wins. If multiple `-var` or `-var-file` arguments set the same value, order on the command line matters. HCP Terraform variable precedence has its own documented model; do not assume it is identical to local CLI use.

### Detailed exit codes

For `terraform plan -detailed-exitcode`: `0` means success with no changes, `1` means error, and `2` means success with a non-empty diff. Without that flag, a successful plan normally exits `0` even when it proposes changes.

### Normal plan versus refresh-only

A normal plan refreshes by default and compares refreshed values with configuration, often proposing to restore managed drift. A refresh-only plan proposes recording detected remote changes in state and output values without proposing changes to remote objects. Review it before applying.

### Address rename

Renaming `aws_instance.web` to `aws_instance.frontend` makes Terraform see an old address removed and a new address added. A `moved` block tells Terraform they represent the same object. Verify the resulting plan; never promise “zero downtime” merely because the syntax is correct.

### Provider lock file across platforms

The lock file records selected versions and checksums. Use `terraform providers lock -platform=...` when a team needs checksum coverage for specific target platforms. Do not hand-edit checksums.

### S3 state locking

Current Terraform supports S3 lock files with `use_lockfile = true`. DynamoDB-based locking is deprecated. Older exam materials and systems may mention DynamoDB, but current operational guidance should identify its deprecation.

### Sensitive values

`sensitive = true` redacts normal CLI/UI presentation. Sensitive values can still be stored in state and plan files. Security depends on avoiding persistence where possible and protecting backends/artifacts; ephemeral and write-only features apply only where supported.

## Safe experiment

1. Use a temporary local root with a variable and `terraform_data`.
2. test variable sources and `-detailed-exitcode` while recording results.
3. Create drift in a local-file lab and compare normal and refresh-only plans.
4. Rename an address with and without a `moved` block, but apply only the safe path.
5. Destroy and remove state and plans.

## Failure laboratory

Write one absolute statement for each drill, such as “refresh-only changes infrastructure.” Disprove it with official documentation or safe evidence, then rewrite it with the correct condition and scope.

## Retrieval questions

1. What changes the meaning of exit code `2`?
2. What does refresh-only propose to change?
3. Why must a moved-block result still be reviewed?
4. What does `sensitive` not guarantee?
5. What is the current S3 locking mechanism for new configurations?

## Teach-back challenge

Answer each drill aloud using phase, input, plan, state, remote effect, and evidence. Have a peer interrupt whenever you use “always” or “never” without a documented invariant.

## Official sources

- [Variable values and precedence](https://developer.hashicorp.com/terraform/language/parameterize#assign-values-to-input-variables)
- [`terraform plan`](https://developer.hashicorp.com/terraform/cli/commands/plan)
- [Refresh-only mode](https://developer.hashicorp.com/terraform/cli/commands/refresh)
- [S3 backend](https://developer.hashicorp.com/terraform/language/backend/s3)
- [Sensitive data](https://developer.hashicorp.com/terraform/language/manage-sensitive-data)

## Friction Hunter storyboard

Present two near-identical controls for every contrast. The learner predicts state and remote effects separately, reveals evidence, and rewrites any over-absolute explanation.
