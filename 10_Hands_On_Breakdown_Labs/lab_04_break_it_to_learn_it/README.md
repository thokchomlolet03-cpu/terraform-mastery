# Lab 04: Drift, replacement, move, and import

## Purpose

Create controlled local failures and migrations, then prove recovery behavior with
plans, state addresses, and filesystem evidence.

## Learning outcomes

- compare normal and refresh-only plans after drift;
- inspect an explicit replacement plan and its ordering;
- execute a real declarative address move from prior state;
- execute a configuration-driven import in isolated state;
- generate a fresh plan after every state-changing experiment.

## Cost and safety boundary

All scenarios use local files, random values, or the built-in `terraform_data`
resource in disposable directories. No cloud account or paid resource is used.
The verifier mutates local files intentionally and cleans them on exit.

## Prerequisites

- Terraform and a POSIX-compatible shell;
- network access for first installation of local/random providers;
- write permission for this directory and the system temporary directory.

## Predict before running

For each scenario, write the expected plan actions and state addresses before
running: drift, forced replacement, old-to-new move, and import.

## Procedure

Run the automated verifier, then inspect its four labeled scenarios:

```bash
./verify.sh
```

The move and import scenarios execute inside temporary directories copied from
`fixtures/`, so they cannot alter the main lab state.

## Expected evidence

- refresh-only detects the external file change without proposing its restoration;
- normal apply restores configuration intent;
- a `-replace` plan contains create/delete actions;
- the moved fixture reports the old address moving to the new address and reaches a
  no-change plan after apply;
- the import fixture binds an existing built-in resource identity and reaches a
  stable subsequent plan.

## Failure experiment

Remove the moved block from the after fixture in a disposable copy. Compare its
create/delete plan with the address-only migration, then discard the copy.

## Cleanup

The verifier installs an exit trap. Manual cleanup is:

```bash
terraform destroy -auto-approve
rm -f app_config.json lab04-replace.tfplan
```

## Automated verification

```bash
./verify.sh
```

## Official sources

- [Refresh-only planning](https://developer.hashicorp.com/terraform/cli/commands/plan#refresh-only-mode)
- [`-replace`](https://developer.hashicorp.com/terraform/cli/commands/plan#replace-address)
- [`moved` block](https://developer.hashicorp.com/terraform/language/block/moved)
- [`import` block](https://developer.hashicorp.com/terraform/language/block/import)

## Friction Hunter storyboard

Present four break/fix stations. Learners must predict state and remote effects
before each station unlocks its command output.
