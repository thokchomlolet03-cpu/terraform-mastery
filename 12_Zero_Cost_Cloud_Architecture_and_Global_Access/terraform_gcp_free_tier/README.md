# Module 12 lab: cost-aware Google Cloud plan

## Purpose

Study a guarded Compute Engine configuration and verify its default plan with a mocked provider. This lab does not promise a zero bill and its automated checks do not apply real infrastructure.

## Learning outcomes

- Inspect Free Tier eligibility separately from adjacent billing meters.
- Verify that public IPv4 and ingress are disabled by default.
- Exercise region and CIDR validations.
- Review an opt-in public plan without applying it.
- Define evidence required before a real cloud change.

## Cost and safety boundary

`terraform test` uses a mocked Google provider and needs no credentials. `terraform validate` does not create resources. A real `terraform plan` can call Google APIs; a real `apply` can create billable resources and is outside automated curriculum validation.

## Prerequisites

- Terraform CLI compatible with the pinned provider
- Network access for the first `terraform init`
- Google credentials only for an explicitly authorized real plan/apply
- Current official pricing and billing-console access before any apply

## Predict before running

Predict the number of VM access configurations and firewall resources in the default mocked plan. Then predict what changes when public IPv4 and an HTTP source range are enabled.

## Procedure

```bash
terraform init
terraform validate
terraform test
```

Do not run `terraform apply` merely to complete this lab.

## Expected evidence

- Default plan: one `e2-micro` VM with a 30 GB `pd-standard` disk.
- Default plan: no external IPv4 `access_config`.
- Default plan: no HTTP or SSH firewall resource.
- Invalid region and world-open SSH inputs are rejected.
- Opt-in public test shows one access configuration and one HTTP rule.

## Failure experiment

Run the mocked opt-in test and enumerate the extra cost/security reviews it triggers. Look up current external IPv4 pricing; do not apply the plan.

## Cleanup

Mock tests maintain isolated in-memory state and attempt teardown. If you independently perform a real apply, you own immediate `terraform destroy`, state retention, billing verification, and checking for resources Terraform did not manage.

## Automated verification

```bash
terraform test
```

Repository-wide validation runs this test without credentials. Real applies are intentionally excluded.

## Official sources

- [Google Cloud Free Tier](https://docs.cloud.google.com/free/docs/free-cloud-features)
- [VPC and external IP pricing](https://cloud.google.com/vpc/network-pricing)
- [Google provider](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [Terraform provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking)

## Friction Hunter storyboard

Display the default and public opt-in plans side by side. Highlight each new attack surface and billing meter, then require dated evidence before an apply control appears.
