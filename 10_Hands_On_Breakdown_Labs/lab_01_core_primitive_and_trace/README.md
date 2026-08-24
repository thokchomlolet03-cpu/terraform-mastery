# Lab 01: Core Primitives & Low-Level Engine Tracing 🔬⚡

## 🎯 Lab Objectives
1. Execute the core workflow: `init` $\rightarrow$ `validate` $\rightarrow$ `plan` $\rightarrow$ `apply` $\rightarrow$ `destroy`.
2. Inspect the low-level gRPC sub-processes and JSON payloads using `TF_LOG=TRACE`.
3. Dissect `.terraform.lock.hcl` cryptographic checksums (`h1:` hashes).
4. Inspect the generated `terraform.tfstate` database and verify the mapping between logical HCL addresses and allocated IDs.

---

## 🛠️ Step-by-Step Execution Guide

### Step 1: Initialize Providers & Inspect Lockfile
```bash
terraform init
```
- Open `.terraform.lock.hcl`. Observe the `h1:` and `zh:` hashes. Notice how Terraform pins the exact provider byte-stream.
- Inspect the `.terraform/providers/` directory to see the extracted Go plugin executables on disk.

### Step 2: Validate Syntax Locally (Offline)
```bash
terraform validate
```
- Core forks the local provider binary as an OS child process, queries its schema over gRPC IPC, and validates the AST in memory with zero network calls.

### Step 3: Trace Low-Level Engine IPC Calls During Plan
```bash
TF_LOG=TRACE terraform plan
```
- Read the terminal output. Look for lines containing:
  - `[TRACE] GRPCProvider: GetProviderSchema`
  - `[TRACE] GRPCProvider: PlanResourceChange`
  - `[DEBUG] plugin: starting plugin: path=...`

### Step 4: Apply and Inspect the State Database
```bash
terraform apply -auto-approve
```
- Open `terraform.tfstate` in an editor.
- Note the `serial`, `lineage`, and `resources[0].instances[0].attributes.id` mapping.
- Inspect the generated physical file: `cat server_manifest.json`.

### Step 5: Automated Verification
Run the included verification script:
```bash
chmod +x verify.sh
./verify.sh
```
