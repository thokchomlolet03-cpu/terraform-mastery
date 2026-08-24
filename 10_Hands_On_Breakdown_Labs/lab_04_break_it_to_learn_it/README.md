# Lab 04: Break It to Learn It (Intentional Failure Engineering) 💥🔬

## 🎯 Lab Objectives
1. **Drift Injection & Reconciliation**: Simulate out-of-band modifications and observe `terraform plan -refresh-only` vs standard `terraform plan`.
2. **ForceNew Replacement Traps**: Observe immutable argument changes (`-/+`) and understand why `create_before_destroy = true` prevents downtime.
3. **Declarative Refactoring with `moved {}` Blocks**: Rename resources in HCL without destroying running infrastructure.
4. **Declarative `import {}` Blocks**: Bring unmanaged existing infrastructure into Terraform state without manual recreating.

---

## 🛠️ Step-by-Step Breakdown Experiments

### Experiment 1: State Drift Simulation
1. Run `terraform apply` to create `app_config.json`.
2. Manually edit `app_config.json` outside Terraform (simulating an engineer tweaking a setting in the AWS Console).
3. Run `terraform plan -refresh-only` $\rightarrow$ Notice how Terraform plans to update the state file to reflect reality without touching the disk/cloud.
4. Run standard `terraform plan` $\rightarrow$ Notice how Terraform plans to overwrite your manual change back to the declared HCL target.

### Experiment 2: Declarative `moved` Blocks
1. Rename a resource address in code from `local_file.legacy_manifest` to `local_file.production_manifest`.
2. With the `moved {}` block present, Terraform detects the migration and performs an in-place state address update with **0 deletions and 0 creations**.

### Experiment 3: Declarative `import` Blocks
1. Create a raw unmanaged file on disk: `echo "EXTERNAL_LEGACY_CONTENT_DATA" > unmanaged_legacy_file.txt`.
2. With the `import {}` block declared, run `terraform plan`.
3. Notice that Terraform plans to import the file into state with zero destructive recreation!

---

## 🧪 Automated Test Harness
Run the end-to-end breakdown verification:
```bash
chmod +x verify.sh
./verify.sh
```
