# Lab 01: Core workflow and provider trace

## Purpose

Observe initialization, validation, planning, apply, state inspection, and destroy
with local-only providers.

## Learning outcomes

- classify artifacts created by `terraform init`;
- distinguish validation and planning from apply effects;
- observe provider lifecycle trace events without treating log wording as an API;
- inspect state through supported Terraform commands;
- verify cleanup of the managed local file.

## Cost and safety boundary

This lab creates one JSON file, random state, and Terraform working artifacts on
the local machine. It calls the Terraform Registry during first initialization but
uses no cloud account and creates no paid resources. Debug logs and saved plans can
contain sensitive data; do not publish them.

## Prerequisites

- Terraform compatible with `required_version`;
- network access for the first provider installation;
- write permission in this directory.

## Predict before running

Draw the sequence `init → validate → plan → apply → inspect → destroy`. Predict
which step first creates `server_manifest.json` and which files should remain after
destroy.

## Procedure

```bash
terraform init
terraform validate
terraform plan -out=lab01.tfplan
terraform show lab01.tfplan
TF_LOG=DEBUG TF_LOG_PATH=lab01-debug.log terraform apply lab01.tfplan
terraform state list
terraform show -json
terraform destroy
```

Delete the sensitive saved plan and debug log after inspection.

## Expected evidence

- `.terraform/` contains installed provider packages and working metadata;
- `.terraform.lock.hcl` records provider selections and checksums;
- the plan proposes the local file but does not create it;
- apply creates `server_manifest.json` and state binds its Terraform address;
- destroy removes the managed file.

## Failure experiment

Add an unsupported argument to `local_file.server_manifest`. Predict and observe
the validation diagnostic, then restore the configuration.

## Cleanup

```bash
terraform destroy -auto-approve
rm -f lab01.tfplan lab01-debug.log
```

The explicit `rm` targets only disposable artifacts named by this lab.

## Automated verification

```bash
./verify.sh
```

The verifier initializes, validates, applies, asserts the file and output, destroys,
and asserts removal.

## Official sources

- [Terraform CLI workflow](https://developer.hashicorp.com/terraform/cli/run)
- [`terraform init`](https://developer.hashicorp.com/terraform/cli/commands/init)
- [Dependency lock file](https://developer.hashicorp.com/terraform/language/files/dependency-lock)
- [Debugging Terraform](https://developer.hashicorp.com/terraform/internals/debugging)

## Friction Hunter storyboard

Show artifacts appearing along the command timeline. A trace overlay maps observed
provider events to Core/provider responsibilities while warning that logs can change.
