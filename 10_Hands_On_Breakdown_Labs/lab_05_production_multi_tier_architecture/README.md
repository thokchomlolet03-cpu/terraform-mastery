# Lab 05: Production Multi-Tier Enterprise Architecture 🏰🏗️

## 🎯 Lab Objectives
1. Implement a real-world enterprise **Blast Radius Isolation** pattern across 4 decoupled tiers:
   - `00_bootstrap/`: Root encryption and global configuration parameters.
   - `10_networking/`: Decoupled VPCs, private/public subnets, and routing parameters.
   - `20_database/`: High-risk stateful database layer with input validation constraints.
   - `30_compute/`: Stateless auto-scaling compute layer with lifecycle preconditions.
2. Demonstrate clean cross-stack decoupled parameter sharing without monolithic state coupling.
3. Validate lifecycle preconditions and guardrail rules.

---

## 🛠️ Step-by-Step Multi-Tier Pipeline Execution

To provision the stacks in sequence:

```bash
# Tier 0: Bootstrap
cd 00_bootstrap && terraform init && terraform apply -auto-approve && cd ..

# Tier 1: Networking
cd 10_networking && terraform init && terraform apply -auto-approve && cd ..

# Tier 2: Database
cd 20_database && terraform init && terraform apply -auto-approve && cd ..

# Tier 3: Compute
cd 30_compute && terraform init && terraform apply -auto-approve && cd ..
```

---

## 🧪 Master Test Suite (`verify_all.sh`)

To execute and verify all 5 labs across the entire repository in one shot:
```bash
chmod +x verify_all.sh
./verify_all.sh
```
