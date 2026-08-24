# 08.06 Provider aliases and multi-stack orchestration

> Provider aliases choose API configurations inside one graph; orchestration coordinates separate graphs. Neither mechanism creates availability by itself.

## Why this matters

Multi-region systems cross identity, region, state, and failure boundaries. Confusing provider selection with stack orchestration can place resources in the wrong account, create hidden coupling, or turn disaster recovery into an untested diagram.

## Learning outcomes

After this lesson, you should be able to:

- configure and pass provider aliases explicitly;
- distinguish provider requirements from provider configurations;
- decide whether regions belong in one state or separate states;
- compare native Terraform, HCP Terraform, and third-party orchestration;
- design dependency contracts and recovery tests without circular stacks.

## Analogy: passports and itineraries

A provider configuration is a passport plus destination: it determines which authority receives a request. An orchestrator is the itinerary that sequences multiple trips.

### Where the analogy breaks

Cloud resources can replicate asynchronously and have provider-specific dependencies. A single Terraform graph may span regions, while separate states require external sequencing and cannot share ordinary expression dependencies.

## First-principles reconstruction

### Inputs

- accounts, projects, subscriptions, regions, and execution identities;
- recovery objectives and correlated-failure assumptions;
- resource ownership and dependency direction;
- operational tooling and support constraints.

### Constraints

Aliased provider configurations are not inherited automatically by child modules. Child modules declare `configuration_aliases`; callers map actual provider configurations. Separate roots have separate locks and plans. Third-party wrappers add their own language, upgrade cycle, and failure modes.

### Transformation

Choose the state boundary first. Within one root, define explicit provider configurations and pass aliases. Across roots, publish minimal contracts and use a pipeline or supported orchestrator to order changes. Exercise failover independently of deployment.

### Outputs

The architecture records where each resource is managed, which identity and provider configuration reaches it, how contracts are published, and how deployment, rollback, and regional recovery are tested.

## Boundary model

```mermaid
flowchart LR
    R["Root module and state"] --> P1["aws.primary"]
    R --> P2["aws.recovery"]
    R --> C["Published contract"]
    C --> R2["Separate consumer root and state"]
    O["Pipeline / orchestrator"] --> R
    O --> R2
```

## Worked example

```hcl
provider "aws" {
  region = "us-east-1"
}

provider "aws" {
  alias  = "recovery"
  region = "us-west-2"
}

module "replication" {
  source = "./modules/replication"

  providers = {
    aws.primary  = aws
    aws.recovery = aws.recovery
  }
}
```

The child module declares `configuration_aliases = [aws.primary, aws.recovery]` and places `provider = aws.primary` or `provider = aws.recovery` on resources. A shared child module generally declares its minimum compatible provider version; the root controls final selection.

Terragrunt and Terramate can reduce repetition and coordinate roots, but they are ecosystem tools, not Terraform language features. Evaluate them against simpler alternatives: generated configuration, repository templates, HCP Terraform projects/workspaces/stacks where applicable, or an explicit CI dependency graph. Pin wrapper versions and test their behavior like any other dependency.

For an S3 backend, current Terraform supports `use_lockfile = true`; DynamoDB-based locking is deprecated. Do not copy older wrapper examples that create new DynamoDB lock tables without a migration reason.

## Safe experiment

1. Build a local module that declares two aliases of the `local` provider.
2. Pass both configurations explicitly from a root module.
3. Predict which directory receives each file, apply, and inspect state addresses.
4. Remove one provider mapping and observe validation.
5. Restore the mapping and destroy all files.

## Failure laboratory

Define only aliased provider blocks and omit an explicit default while a resource expects the default. Explain Terraform's implied empty configuration and the resulting diagnostic or misconfiguration risk. Add a deliberate default and revalidate.

## Retrieval questions

1. What does a provider alias select?
2. Why must child modules declare `configuration_aliases`?
3. When might two regions require separate state?
4. What new risks does an orchestration wrapper add?
5. What replaced the recommended new-use DynamoDB locking pattern for S3?

## Teach-back challenge

Design a two-region system and defend its state boundaries, provider mappings, identities, contracts, orchestration, recovery objectives, and failover evidence.

## Official sources

- [Provider configuration](https://developer.hashicorp.com/terraform/language/providers/configuration)
- [Providers within modules](https://developer.hashicorp.com/terraform/language/modules/develop/providers)
- [`providers` module meta-argument](https://developer.hashicorp.com/terraform/language/meta-arguments/module-providers)
- [S3 backend locking](https://developer.hashicorp.com/terraform/language/backend/s3)

## Friction Hunter storyboard

Use a region-and-state canvas. Learners connect aliases, roots, identities, and contracts; the view flags implicit defaults, circular dependencies, broad state access, and untested recovery paths.
