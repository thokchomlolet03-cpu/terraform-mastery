# 12.04 Cost-aware Google Cloud Terraform planning

> Encode known eligibility constraints, keep billable features off by default, and still verify official pricing and the plan before every real apply.

## Why this matters

An `e2-micro` VM can fit the Compute Engine Free Tier while attached resources still generate charges. The legacy example enabled an external IPv4 address that currently has a separate hourly price, exposed HTTP publicly, and claimed guaranteed zero charges.

## Learning outcomes

After this lesson, you should be able to:

- describe current Compute Engine Free Tier eligibility at a high level;
- identify adjacent billable resources such as external IPv4 and transfer;
- use variable validation and private defaults as guardrails;
- test the configuration with a mocked provider without credentials;
- perform a cost and security review before an authorized apply.

## Analogy: a discounted airline ticket

The base seat may qualify for a discount, while baggage, seat selection, transfers, and itinerary changes are separate charges. Eligibility must be checked at purchase time.

### Where the analogy breaks

Cloud meters run continuously and can change through API operations, drift, traffic, or policy. Terraform guardrails cover only configuration paths they explicitly model.

## First-principles reconstruction

### Inputs

- project/billing eligibility and current Free Tier documentation;
- region, machine hours, disk type/size, IP, transfer, image, and attached services;
- Terraform plan and current provider schema;
- security/access requirements and destruction plan.

### Constraints

Current documentation lists eligible `e2-micro` usage across `us-west1`, `us-central1`, and `us-east1`, 30 GB-months of standard persistent disk, and limited outbound transfer. Eligibility is aggregated and subject to account/billing conditions. External IPv4 addresses on VMs have a separate hourly price with only a very small monthly free allowance.

### Transformation

Validate eligible regions, fix the machine/disk shape, omit external IPv4 and ingress rules by default, generate a plan, inspect every resource and meter, obtain approval, monitor, and destroy when finished.

### Outputs

The default configuration produces a private plan candidate—not infrastructure and not a cost guarantee. A real apply requires dated pricing evidence, billing controls, identity, approval, monitoring, and cleanup.

## Cost boundary

```mermaid
flowchart LR
    H["Eligible VM hours"] --> E["Free Tier evaluation"]
    D["Disk GB-months"] --> E
    X["External IPv4 hours"] --> B["Separate billing meter"]
    T["Outbound transfer"] --> E
    A["Attached services"] --> B
    E --> C["Estimated credit/charge"]
    B --> C
```

## Configuration strategy

The included `terraform_gcp_free_tier` root:

- restricts the region list and pairs zone with region;
- fixes the VM to `e2-micro` and a 30 GB `pd-standard` boot disk;
- defaults `enable_public_ipv4` to `false`;
- creates HTTP and SSH rules only from explicit source ranges;
- rejects world-open SSH;
- labels resources as learning and “verify before apply”;
- constrains the Google provider to the reviewed 7.x line and records the selected
  build in `.terraform.lock.hcl`.

These are guardrails, not proofs of future price or eligibility.

## Safe experiment

1. Run `terraform init` and `terraform test` in the example directory.
2. Confirm the mocked default plan has no access configuration or firewall rules.
3. Run `terraform plan` only with authorized Google credentials if needed.
4. Inspect the JSON plan and price every resource before apply.
5. Do not apply as part of this curriculum validation.

## Failure laboratory

Enable public IPv4 and public HTTP in a mocked test. Observe the additional plan shape, then look up the current external IPv4 meter and document the security and cost review required before approval.

## Retrieval questions

1. Which VM shape and regions are currently listed?
2. Why can an eligible VM still generate a bill?
3. What does the example omit by default?
4. What can mocked tests prove?
5. What evidence is required before apply?

## Teach-back prompt

Review the example as a change approver. Explain every meter, security exposure, guardrail, blind spot, monitoring control, and cleanup step without using “free” as a guarantee.

## Official sources

- [Google Cloud Free Tier](https://docs.cloud.google.com/free/docs/free-cloud-features)
- [External IP address pricing](https://cloud.google.com/vpc/network-pricing#ipaddress)
- [Google provider documentation](https://registry.terraform.io/providers/hashicorp/google/latest/docs)
- [Google Cloud pricing calculator](https://cloud.google.com/products/calculator)
- [Terraform provider mocking](https://developer.hashicorp.com/terraform/language/tests/mocking)

## Friction Hunter storyboard

Overlay a Terraform plan with cost meters. Public IP, disk, transfer, and optional services change from gray to billable colors as learners enable them, while pricing evidence shows its verification date.
