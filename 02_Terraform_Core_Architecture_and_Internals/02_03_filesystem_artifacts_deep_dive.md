# 02.03 Terraform's local artifacts

> Configuration, installed dependencies, dependency selections, plans, and state
> have different lifecycles and must not share one Git or security policy.

## Why this matters

A repository can be reproducible while still leaking secrets or committing
machine-specific files. Correct artifact classification prevents both mistakes.
It also makes CI caches, incident recovery, and provider upgrades easier to
reason about.

## Learning outcomes

After this lesson, you should be able to:

- distinguish configuration, `.terraform/`, `.terraform.lock.hcl`, plan files, and state;
- decide which artifacts belong in version control;
- explain what the lock file does and does not guarantee;
- identify why state and saved plans require sensitive-data controls;
- rebuild disposable artifacts without deleting authoritative state.

## Analogy: source recipe, pantry, receipt, and inventory ledger

Configuration is the recipe. `.terraform/` is a local pantry of installed tools
and working metadata. The dependency lock file is a receipt recording chosen
provider packages and checksums. State is an inventory ledger connecting
Terraform addresses to managed objects and recorded attributes.

### Where the analogy breaks

State is not merely a human-readable list, and its JSON representation is an
internal format rather than a public editing interface. A saved plan may contain
configuration, values, and sensitive data. The lock file verifies selected
provider packages against recorded checksums but does not prove that provider
source code is safe or make every execution environment identical.

## First-principles reconstruction

### Inputs

- checked-in `.tf` and `.tf.json` configuration;
- provider source addresses and version constraints;
- backend configuration and workspace selection;
- a prior lock file and prior state, if they exist;
- the current platform and Terraform version.

### Constraints

Installed packages can differ by operating system and CPU architecture. State can
contain credentials or sensitive values even when outputs are marked `sensitive`.
Backend working metadata may contain information that should not be published.

### Transformation

`terraform init` prepares the working directory, installs modules and providers,
and creates or updates dependency selections. Planning can create an opaque saved
plan. Apply updates authoritative state as operations complete. Backend choice
determines whether authoritative state is local or remote;
`.terraform/terraform.tfstate` can instead be local backend metadata and must not
be confused with managed-object state.

### Outputs

| Artifact | Typical policy | Reason |
| --- | --- | --- |
| Terraform configuration | Commit | Reviewed source input |
| `.terraform/` | Ignore; rebuild with `init` | Machine/work-directory-specific dependencies and metadata |
| `.terraform.lock.hcl` | Commit for normal root modules | Repeats provider selections and verifies packages with recorded checksums |
| `terraform.tfstate*` | Never commit | Authoritative operational data that can include secrets |
| Saved plan files | Never commit; protect and expire | Opaque execution artifact that can contain sensitive values |
| Crash logs and debug logs | Ignore and inspect before sharing | May include configuration or sensitive runtime data |

## Execution model

```mermaid
flowchart TD
    G["Git: configuration + dependency lock"] --> I["terraform init"]
    I --> D[".terraform/: installed dependencies + working metadata"]
    L["Authoritative state: protected local or remote backend"] --> P["terraform plan"]
    D --> P
    G --> P
    P --> S["Optional saved plan: sensitive, short-lived"]
    S --> A["terraform apply"]
    A --> L
```

## Worked example

After initialization, inspect selections without reverse-engineering binaries:

```bash
terraform version
terraform providers
terraform providers lock -platform=darwin_arm64 -platform=linux_amd64
git status --short
```

Review lockfile changes exactly as dependency changes. Do not edit state with a
text editor; use supported Terraform commands and take a protected backup before
state operations.

## Safe experiment

1. In a clean copy of Lab 01, record `git status --short`.
2. Run `terraform init` and classify every new path.
3. Run `terraform plan -out=learning.tfplan` and inspect it with
   `terraform show learning.tfplan`.
4. Confirm `.gitignore` excludes the plan and state artifacts.
5. Remove only the disposable saved plan, then run the lab verifier.

## Failure laboratory

Temporarily move `.terraform/` to a separate temporary directory and run
`terraform plan`. Observe the initialization diagnostic. Restore or rerun
`terraform init`; do not move or delete state as part of this exercise.

## Retrieval questions

1. Why is `.terraform/` reproducible but state may not be?
2. What does committing `.terraform.lock.hcl` improve?
3. What security property does the lock file not provide?
4. Why can a saved plan require controls similar to state?
5. How can `.terraform/terraform.tfstate` differ from root `terraform.tfstate`?

## Teach-back prompt

Given a directory containing `.tf`, `.terraform/`, a lock file, a saved plan, and
state, explain which artifacts you would commit, cache, encrypt, expire, or rebuild.

## Official sources

- [`terraform init`](https://developer.hashicorp.com/terraform/cli/commands/init)
- [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)
- [State](https://developer.hashicorp.com/terraform/language/state)
- [Sensitive data in state](https://developer.hashicorp.com/terraform/language/state/sensitive-data)
- [Saved plan security warning](https://developer.hashicorp.com/terraform/cli/commands/plan#plan-file)

## Website storyboard

Build an artifact-classification exercise. Learners drag files into commit, cache,
protect, expire, or rebuild columns and receive an explanation for each choice.
