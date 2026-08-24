# Lab 03: Local state-lock contention

## Purpose

Observe two Terraform processes competing for one local-backend state lock and
separate that evidence from remote-backend locking architecture.

## Learning outcomes

- identify the lock holder and rejected contender;
- explain why state locking serializes writers;
- use `-lock-timeout` deliberately;
- distinguish a local process lock from distributed backend locking;
- state the evidence required before force-unlock.

## Cost and safety boundary

This lab uses local providers, a four-second delay, local state, and two log files.
It creates no cloud resources. It must not be used to test `force-unlock`, and it
does not prove S3, HCP Terraform, GCS, or another backend's locking implementation.

## Prerequisites

- Terraform and a POSIX-compatible shell;
- network access for first provider installation;
- no other Terraform process using this lab directory.

## Predict before running

Predict which process exits non-zero, what lock evidence it reports, and whether
the successful process leaves a valid state binding.

## Procedure

```bash
terraform init
./test_race_condition.sh
terraform state list
```

## Expected evidence

- process 1 holds the lock during a forced slow replacement or creation;
- process 2 exits non-zero with `Error acquiring the state lock`;
- only the successful writer updates state;
- a later operation succeeds after normal lock release.

## Failure experiment

Change the second process to use a short positive `-lock-timeout`. Predict whether
it still fails or waits long enough to succeed. Restore the zero-timeout test.

## Cleanup

```bash
terraform destroy -auto-approve
rm -f proc1.log proc2.log lock_test_output.json
```

## Automated verification

```bash
./verify.sh
```

## Official sources

- [State locking](https://developer.hashicorp.com/terraform/language/state/locking)
- [S3 backend locking](https://developer.hashicorp.com/terraform/language/backend/s3#state-locking)
- [`-lock-timeout`](https://developer.hashicorp.com/terraform/cli/commands/apply)

## Friction Hunter storyboard

Animate two runners approaching one state lock. A backend selector explains which
observations are local and which capabilities must be verified per backend.
