# Lab 02: Module contracts and operation graph

## Purpose

Observe module address namespaces, reference-driven dependencies, graph output,
and native Terraform tests in a local-only topology.

## Learning outcomes

- trace inputs and outputs across child-module boundaries;
- predict graph edges from references rather than file order;
- inspect module-qualified state addresses;
- run `.tftest.hcl` assertions;
- distinguish a DOT graph from a stable internal execution API.

## Cost and safety boundary

This lab creates random values and local files only. Provider installation may use
the network. Graphviz is optional for manual study and required by `verify.sh` to
render the PNG; no cloud credentials or paid resources are used.

## Prerequisites

- Terraform and the `dot` command from Graphviz;
- network access for first initialization;
- write permission in this directory.

## Predict before running

Draw the network module, compute module, and independent cluster-name branch.
Predict which compute expressions create edges to network outputs.

## Procedure

```bash
terraform init
terraform validate
terraform test
terraform graph > dag_graph.dot
dot -Tpng dag_graph.dot -o dag_graph.png
terraform apply
terraform state list
terraform destroy
```

## Expected evidence

- native tests pass their plan and apply assertions;
- graph output contains module relationships and internal nodes;
- state addresses include `module.network` and `module.compute` namespaces;
- the independent random-pet branch does not require network output values.

## Failure experiment

Temporarily set `node_count = 0`. Predict which validation fails and whether any
resource operation begins. Restore the value afterward.

## Cleanup

```bash
terraform destroy -auto-approve
rm -f dag_graph.dot dag_graph.png
```

## Automated verification

```bash
./verify.sh
```

## Official sources

- [Module configuration](https://developer.hashicorp.com/terraform/language/modules/configuration)
- [Dependency graph](https://developer.hashicorp.com/terraform/internals/graph)
- [`terraform graph`](https://developer.hashicorp.com/terraform/cli/commands/graph)
- [Terraform tests](https://developer.hashicorp.com/terraform/language/tests)

## Friction Hunter storyboard

Let learners connect module output ports to input ports and reveal the resulting
address hierarchy and dependency graph.
