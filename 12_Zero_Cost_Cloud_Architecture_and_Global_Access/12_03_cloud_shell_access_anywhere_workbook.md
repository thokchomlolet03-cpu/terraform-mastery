# 12.03 Reproducible browser-based labs with Cloud Shell

> Cloud Shell is a convenient temporary workstation, not a permanent enterprise runner or a promise that every required tool version is preinstalled.

## Why this matters

Browser access can remove local setup friction, but sessions, quotas, home storage, tool versions, credentials, and network access still constrain reproducibility. A useful workbook begins with preflight checks and keeps cloud mutations out of local-only labs.

## Learning outcomes

After this lesson, you should be able to:

- explain Cloud Shell's session, quota, and storage boundaries;
- perform a tool/version preflight before running labs;
- separate local-only tests from real Google Cloud operations;
- protect credentials and clean generated artifacts;
- choose CI or a managed workstation when Cloud Shell is the wrong boundary.

## Analogy: a library study desk

The desk is ready to use and your locker holds a limited set of materials, but the desk can close, tools may change, and it is not your permanent laboratory.

### Where the analogy breaks

Cloud Shell is authenticated to a Google account and can reach real APIs. Commands that seem like exercises can mutate billable projects if credentials and project selection are active.

## First-principles reconstruction

### Inputs

- repository URL and exact revision;
- required Terraform, Go, Graphviz, shell, and package-manager versions;
- Cloud Shell quota/storage state and active Google Cloud identity/project;
- classification of each command as local-only or cloud-mutating.

### Constraints

The current default weekly quota is 50 hours. Cloud Shell supplies 5 GB of persistent home storage, which may be recycled after inactivity with notice. Preinstalled tool versions change. The Module 11 Framework currently requires Go 1.25 or later.

### Transformation

Clone a pinned revision, inspect instructions, verify versions and disk space, run repository validation, execute local-only labs, capture evidence, and clean generated state/build artifacts.

### Outputs

A run record states revision, tool versions, identity/project, checks executed, results, cleanup, and any environment deviation.

## Preflight model

```mermaid
flowchart TD
    S["Start Cloud Shell"] --> I["Check identity and active project"]
    I --> R["Clone and pin revision"]
    R --> V["Verify tool versions and disk"]
    V --> C{"Command local-only?"}
    C -->|Yes| T["Run tests"]
    C -->|No| A["Require explicit cost and change approval"]
    T --> E["Capture evidence and cleanup"]
    A --> E
```

## Worked procedure

```bash
git clone YOUR_REPOSITORY_URL terraform-mastery
cd terraform-mastery
git rev-parse HEAD

terraform version
go version
dot -V
df -h .
gcloud auth list
gcloud config get-value project

make validate
make labs
make provider
```

Do not assume `sudo apt-get` changes are durable. If a required tool is missing, use its official installation method in user-owned storage, pin a version, and record it. Do not run the Module 12 Google provider apply merely because Cloud Shell already has credentials.

## Safe experiment

1. Start Cloud Shell and inspect quota, disk, identity, project, and versions.
2. Clone a known revision.
3. Run `make validate`; then run the local-only labs and provider harness.
4. Confirm no cloud resources were created by inspecting the scripts and active project activity.
5. Clean build/state artifacts and record the result.

## Failure laboratory

Temporarily place an incompatible tool earlier in `PATH` or detect a version below the documented minimum. Observe the failure, fix the environment without changing system-wide configuration, and add a preflight rule.

## Retrieval questions

1. What is Cloud Shell's current weekly default quota?
2. What persists, and what may be recycled?
3. Why inspect the active project before running Terraform?
4. Which repository targets are local-only?
5. When should you choose CI or Cloud Workstations instead?

## Teach-back challenge

Onboard another learner into Cloud Shell and demonstrate revision pinning, tool preflight, identity boundaries, local-only execution, evidence, cleanup, and escalation for cloud-mutating commands.

## Official sources

- [Cloud Shell overview](https://cloud.google.com/shell/docs)
- [Cloud Shell quotas and limits](https://docs.cloud.google.com/shell/docs/quotas-limits)
- [Cloud Shell how-to guides](https://cloud.google.com/shell/docs/how-to)
- [Terraform Google provider authentication](https://registry.terraform.io/providers/hashicorp/google/latest/docs/guides/provider_reference)
- [Install and version Terraform](https://developer.hashicorp.com/terraform/install)

## Friction Hunter storyboard

Build a browser-lab preflight panel showing revision, versions, disk, identity, project, quota, and a red/green classification for local-only versus cloud-mutating commands.
