# 04.01 HCL Grammar Anatomy, Schema Handshakes & Core Blocks 📐

> **"HashiCorp Configuration Language (HCL) is not JSON or YAML. It is a strictly typed, declarative configuration language designed specifically for deterministic graph evaluation."**

---

## 1. The HCL Structural Anatomy

Every Terraform file (`.tf`) is composed of four fundamental structural primitives:

```hcl
# 1. Block Type   2. Label 1 (Type)   3. Label 2 (Identifier)
resource          "aws_instance"      "web_server" {
  
  # 4. Argument Key   5. Argument Value (Expression)
  ami                 = "ami-0c55b159cbfafe1f0"
  instance_type       = "t3.micro"
  
  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

```
┌────────────────────────────────────────────────────────────────────────┐
│ Block Type: Defines the role within the engine (resource, provider...) │
├────────────────────────────────────────────────────────────────────────┤
│ Block Label 1: The resource type registered in the Provider Schema     │
├────────────────────────────────────────────────────────────────────────┤
│ Block Label 2: The local logical address in the DAG (web_server)       │
├────────────────────────────────────────────────────────────────────────┤
│ Arguments: Key-Value assignments mapping to Provider API parameters    │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 2. The 6 Foundational Block Types

Terraform defines 6 primary block types (+ `locals` and `module`):

```mermaid
flowchart TD
    subgraph Core Configuration
        B1["terraform {}<br/>(Engine settings, required versions, backend)"]
        B2["provider {}<br/>(Authentication credentials, target region)"]
    end

    subgraph Data & Resources
        B3["resource {}<br/>(Managed infrastructure: CRUD lifecycle)"]
        B4["data {}<br/>(Read-only queries to external infrastructure)"]
    end

    subgraph Parameters & I/O
        B5["variable {}<br/>(Parameterized inputs passed into root/module)"]
        B6["output {}<br/>(Extracted return values written to state)"]
        B7["locals {}<br/>(Internal intermediate evaluated expressions)"]
        B8["module {}<br/>(Calls to external reusable child packages)"]
    end
```

### Detailed Breakdown of the 6 Foundational Blocks:

| Block Type | Primary Purpose | API Network Interaction |
| :--- | :--- | :--- |
| **`terraform {}`** | Configures minimum CLI versions, required provider version constraints, and backend storage settings. | None (Local execution setup). |
| **`provider {}`** | Configures cloud credentials (e.g. AWS profile, GCP credentials JSON), endpoint URLs, and default tags. | Authenticates with the remote cloud API. |
| **`resource {}`** | Declares target infrastructure that Terraform is responsible for managing across its entire lifecycle. | Dispatches `Create()`, `Update()`, `Delete()` API calls. |
| **`data {}`** | Queries infrastructure created outside Terraform or by another stack (read-only lookup). | Dispatches `Read()` (`HTTP GET`) only. |
| **`variable {}`** | Exposes input parameters to customize deployments per environment (dev/prod). | None (Engine input evaluation). |
| **`output {}`** | Exposes computed attributes (e.g. allocated public IP or RDS endpoint) to the CLI or parent modules. | None (Extracts values from `.tfstate`). |

---

## 3. Schema Handshake: How Core Validates Code Locally 🤝

When you write an invalid argument (e.g., `invalid_attribute = 123` inside an `aws_instance` block), how does Terraform catch it without calling AWS?

```mermaid
sequenceDiagram
    autonumber
    participant Core as Terraform Core
    participant Plugin as AWS Provider Binary

    Core->>Plugin: gRPC Call: GetProviderSchema()
    Plugin-->>Core: Returns Schema: { aws_instance: { ami: string (Required), ... } }
    Core->>Core: Validates AST against Provider Schema
    Note over Core: "invalid_attribute" is not in schema!<br/>Execution halts instantly with local error.
```

- Every provider binary ships with a compiled schema defining every argument's type constraint, required/optional status, and whether changing it requires recreation (`ForceNew`).
- This makes `terraform validate` virtually instantaneous and functional completely offline.
