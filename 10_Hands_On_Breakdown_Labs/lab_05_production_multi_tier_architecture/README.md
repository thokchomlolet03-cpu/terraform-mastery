# Lab 05: Multi-stack boundary simulation

## Purpose

Model four independently initialized Terraform roots with explicit published data
contracts and reverse-order cleanup.

## Learning outcomes

- distinguish a child module from a separate root/state boundary;
- order bootstrap, networking, database, and compute roots explicitly;
- inspect values published between stacks;
- test input validation and lifecycle preconditions;
- evaluate the limits of file-based integration.

## Cost and safety boundary

This is a local simulation, not a production cloud architecture. It creates random
identifiers, JSON contract files, four local states, and one application manifest.
It uses no cloud credentials or paid resources. The shared directory is a teaching
substitute, not a recommended secret store or cross-stack production mechanism.

## Prerequisites

- Terraform and a POSIX-compatible shell;
- network access for first provider installation;
- write access across the lab directory.

## Predict before running

Draw the four roots and the exact JSON files passed between them. Predict which
root fails if `network.json` or `database.json` is absent.

## Procedure

```bash
./verify_all.sh
```

The master verifier runs Labs 01–04, then initializes and applies the four Lab 05
roots in order and destroys them in reverse order.

## Expected evidence

- every root has its own state and provider installation;
- `bootstrap.json`, `network.json`, and `database.json` form explicit contracts;
- compute reads network and database outputs without direct state coupling;
- validation rejects an invalid database class;
- cleanup removes managed files and disposable shared contracts.

## Failure experiment

In a disposable copy, run compute before database and classify the missing-contract
diagnostic. Then restore the correct pipeline order.

## Cleanup

Destroy roots in reverse dependency order: compute, database, networking,
bootstrap. Remove only the three named shared JSON files and the empty directory.
`verify_all.sh` performs this sequence automatically, including on interruption.

## Automated verification

```bash
./verify_all.sh
```

## Official sources

- [Refactor state and identify boundaries](https://developer.hashicorp.com/terraform/language/state/refactor)
- [Module composition](https://developer.hashicorp.com/terraform/language/modules/develop/composition)
- [Remote state data source](https://developer.hashicorp.com/terraform/language/state/remote-state-data)
- [Input validation](https://developer.hashicorp.com/terraform/language/validate)

## Friction Hunter storyboard

Display four isolated state boxes connected by narrow, labeled contracts. Learners
remove or widen a contract and observe coupling and failure propagation.
