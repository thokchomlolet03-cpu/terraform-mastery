# Lab 02: Modular Architecture & DAG Graph Visualization 🌲📊

## 🎯 Lab Objectives
1. Construct a modular Terraform architecture with clean input/output contracts.
2. Observe how child modules encapsulate state addresses (e.g. `module.network.random_id.vpc_id`).
3. Generate the raw Graphviz DOT representation of Terraform's dependency graph.
4. Render a visual PNG diagram of the Directed Acyclic Graph (DAG) using `dot`.

---

## 🛠️ Step-by-Step Execution Guide

### Step 1: Initialize & Validate
```bash
terraform init
terraform validate
```

### Step 2: Generate the DAG Graph Diagram
Run the `terraform graph` pipeline into Graphviz:
```bash
terraform graph | dot -Tpng -o dag_graph.png
```
- Open `dag_graph.png`.
- Notice how `random_pet.cluster_name` is on an independent parallel branch.
- Notice how `module.compute` has directed edges pointing to `module.network`.

### Step 3: Apply and Inspect Hierarchical State
```bash
terraform apply -auto-approve
```
- Inspect state: `terraform state list`.
- Notice module namespace scoping:
  ```text
  module.compute.local_file.compute_topology
  module.compute.random_id.instance_ids[0]
  module.compute.random_id.instance_ids[1]
  module.compute.random_id.instance_ids[2]
  module.network.random_id.subnet_ids[0]
  module.network.random_id.subnet_ids[1]
  module.network.random_id.vpc_id
  random_pet.cluster_name
  ```

### Step 4: Run Automated Verification
```bash
chmod +x verify.sh
./verify.sh
```
