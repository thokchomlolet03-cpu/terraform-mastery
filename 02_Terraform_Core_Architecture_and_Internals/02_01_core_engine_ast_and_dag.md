# 02.01 Terraform Core Engine: AST Parsing & Directed Acyclic Graph (DAG) 🧠⚡

> **"Terraform is not a linear script interpreter. It is a graph execution engine written in Go that compiles HCL text into an Abstract Syntax Tree, computes a Directed Acyclic Graph, and executes nodes concurrently via topological sorting."**

---

## 1. The Core Problem: Why Linear Execution Breaks at Scale

When managing hundreds of interdependent cloud resources, a linear top-to-bottom interpreter suffers from severe architectural flaws:

1. **Catastrophic Latency**: If each cloud API call takes 30 seconds to provision (e.g., an RDS cluster or an EKS node group), 50 independent resources executed sequentially would take **25 minutes**.
2. **Fragile Explicit Ordering**: If the engineer writes `resource "aws_instance" "web"` on line 1 and `resource "aws_subnet" "main"` on line 50, a naive interpreter would fail immediately because the subnet does not yet exist.
3. **Deadlocks and Cycles**: Without mathematical graph analysis, circular dependencies between resources crash the provisioning process midway, leaving orphaned infrastructure.

To solve this, Terraform decouples **configuration declaration** from **execution ordering** using Graph Theory.

---

## 2. The Internal Compilation Pipeline: From HCL to Executable Graph

When you execute `terraform plan` or `terraform apply`, Terraform Core processes your files through four discrete compilation phases:

```mermaid
flowchart TD
    A["1. HCL Source Files (*.tf)"] --> B["2. Lexer & Parser (HCL2 Engine in Go)"]
    B --> C["3. Abstract Syntax Tree (AST) & Config Object"]
    C --> D["4. Dependency Reference Scanner (Attribute Cross-References)"]
    D --> E["5. Directed Acyclic Graph (DAG) Construction"]
    E --> F["6. Cycle Detection & Graph Reduction (Transitive Reduction)"]
    F --> G["7. Topological Sort & Concurrent Thread Pool Execution"]
```

---

## 3. Phase 1 & 2: Parsing & The Abstract Syntax Tree (AST)

Terraform Core uses HashiCorp's `hcl/v2` parser in Go:
1. **Lexical Analysis (Tokenization)**: Converts raw UTF-8 text characters into a stream of tokens (`TOKEN_BLOCK_TYPE`, `TOKEN_IDENTIFIER`, `TOKEN_STRING`, `TOKEN_EQUAL`, `TOKEN_O_BRACE`).
2. **AST Generation**: Builds an in-memory Abstract Syntax Tree representing the hierarchical structure of blocks, labels, and expression trees:

```
Source HCL:
resource "aws_instance" "web" {
  subnet_id = aws_subnet.app.id
  ami       = "ami-12345"
}

Generated AST Node:
BlockNode (Type: "resource", Labels: ["aws_instance", "web"])
 ├── AttributeNode (Key: "subnet_id", Value: ScopeTraversalExpr [aws_subnet, app, id])
 └── AttributeNode (Key: "ami", Value: LiteralValueExpr ["ami-12345"])
```

During this parsing phase, Terraform does not yet evaluate expressions (like `aws_subnet.app.id`) because the value of `id` is computed dynamically by the remote cloud API later during execution.

---

## 4. Phase 3 & 4: Constructing the Directed Acyclic Graph (DAG)

Once the AST is built, Terraform constructs a **Directed Acyclic Graph (DAG)**:

$$\mathcal{G} = (\mathcal{V}, \mathcal{E})$$

- $\mathcal{V}$ (Vertices / Nodes): Represent resources, providers, variables, outputs, and modules.
- $\mathcal{E}$ (Edges / Directed Arrows): Represent dependencies ($A \rightarrow B$ means *"$A$ depends on $B$, so $B$ must be evaluated before $A$"*).

### How Dependencies are Inferred (Implicit vs. Explicit):

```mermaid
flowchart RL
    subgraph Implicit Dependency via Attribute Reference
        VPC["aws_vpc.main"]
        Subnet["aws_subnet.app<br/>(vpc_id = aws_vpc.main.id)"]
        Instance["aws_instance.web<br/>(subnet_id = aws_subnet.app.id)"]

        Subnet --> VPC
        Instance --> Subnet
    end
```

1. **Implicit Dependencies (Automatic)**: When `aws_instance.web` references `aws_subnet.app.id`, the AST scanner detects the cross-reference and automatically adds an edge from `aws_instance.web` to `aws_subnet.app`.
2. **Explicit Dependencies (`depends_on`)**: Used when a dependency exists due to a side-effect that is invisible in attribute references (e.g., an IAM Role Policy attachment must propagate before an EKS cluster initializes).

---

## 5. Phase 5: Topological Sorting & Graph Traversal Algorithm ⚡

To determine the exact sequence of concurrent execution, Terraform uses **Kahn's Algorithm** for topological sorting:

```
Topological Sort Steps:
1. Identify all nodes with In-Degree = 0 (nodes with zero dependencies).
2. Dispatch those nodes concurrently to the worker pool (default concurrency: 10 threads).
3. When a node completes:
   - Record its computed attributes (e.g., allocated subnet-id="subnet-08123").
   - Remove the completed node and its outgoing edges from the graph.
4. Repeat Step 1 with newly freed nodes until all nodes in the DAG are processed.
```

### Visualizing Parallel Execution:

```mermaid
flowchart TD
    subgraph In-Degree = 0 (Executed in Parallel at Step 1)
        NodeVPC["aws_vpc.primary"]
        NodeS3["aws_s3_bucket.logs"]
        NodeKMS["aws_kms_key.encryption"]
    end

    subgraph Step 2 (Unblocked after VPC completes)
        NodeSubnet1["aws_subnet.public_1"]
        NodeSubnet2["aws_subnet.public_2"]
    end

    subgraph Step 3 (Unblocked after Subnets & KMS complete)
        NodeRDS["aws_db_instance.db"]
        NodeEC2["aws_instance.web"]
    end

    NodeVPC --> NodeSubnet1
    NodeVPC --> NodeSubnet2
    NodeSubnet1 --> NodeEC2
    NodeSubnet2 --> NodeRDS
    NodeKMS --> NodeRDS
    NodeS3 --> NodeEC2
```

Notice that `aws_s3_bucket.logs` and `aws_vpc.primary` run **simultaneously on separate Go goroutines**.

---

## 6. Graph Failure Modes: Cycles & Deadlocks 🛑

If two resources depend on each other directly or cyclically:

```mermaid
flowchart LR
    A["aws_security_group.app"] -->|references| B["aws_security_group.db"]
    B -->|references| A
```

```
Error: Cycle: aws_security_group.app, aws_security_group.db
```

### The Mechanism of Failure:
When the topological sorting algorithm runs, it detects that the sub-graph has **no nodes with In-Degree = 0**. The algorithm terminates immediately because a valid topological ordering is mathematically impossible.

### Production Solution:
Break the cycle by extracting the circular attribute into a standalone child resource:
- Replace inline security group rules with standalone `aws_security_group_rule` resources that attach to the parent security groups asynchronously.

---

## 7. Inspecting Your DAG in the Terminal 🔍

You can output the raw Graphviz Dot notation of your Terraform DAG:

```bash
# Output DOT syntax
terraform graph

# Render directly to a visual PNG image
terraform graph | dot -Tpng -o graph.png
```

Understanding this graph engine is the foundation for mastering how Terraform provisions thousands of resources safely at maximum concurrency.
