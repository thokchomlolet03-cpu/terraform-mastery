# 03.01 The 3-Way Reconciliation Algorithm & State Delta Matrix 📐🔄

> **"A common misconception is that Terraform compares your code directly against the cloud. In reality, Terraform executes a strict 3-Way Merge Algorithm across Desired State, Prior State, and Live Reality."**

---

## 1. The Three State Vectors

During `terraform plan` and `terraform apply`, Terraform Core manages three distinct vectors of information:

```
┌────────────────────────────────────────────────────────────────────────┐
│ Vector 1: Desired State (D)                                            │
│ Defined in local/VCS *.tf configuration files (What you want).         │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │
┌───────────────────────────────────▼────────────────────────────────────┐
│ Vector 2: Prior State (P)                                              │
│ Recorded in terraform.tfstate during the last successful run.          │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │
┌───────────────────────────────────▼────────────────────────────────────┐
│ Vector 3: Real-World State (R)                                         │
│ Live infrastructure fetched via read-only HTTP GET calls during refresh│
└────────────────────────────────────────────────────────────────────────┘
```

---

## 2. The Complete Mathematical Delta Matrix

Terraform evaluates the intersection of $(D, P, R)$ to determine the exact action to plan and execute:

```mermaid
flowchart TD
    subgraph Three-Way Merge Engine
        D["Desired State (D)"]
        P["Prior State (P)"]
        R["Live Reality (R)"]
    end

    D & P & R --> MatchEngine["Reconciliation & Delta Matrix Engine"]
    MatchEngine --> Decision{"Evaluate (D, P, R) State"}

    Decision -- "D=Present, P=Absent, R=Absent" --> ActCreate["Action: Create (HTTP POST)"]
    Decision -- "D=Present, P=Present, R=Present (Matched)" --> ActNoop["Action: No-Op (0 Delta)"]
    Decision -- "D=Present, P=Present, R=Present (Drift)" --> ActUpdate["Action: Update in-place (HTTP PATCH)"]
    Decision -- "D=Present, P=Present, R=Present (Immutable Change)" --> ActRecreate["Action: Destroy then Create (-/+)"]
    Decision -- "D=Absent, P=Present, R=Present" --> ActDelete["Action: Destroy (HTTP DELETE)"]
    Decision -- "D=Present, P=Present, R=Absent (Out-of-band deleted)" --> ActRecreate2["Action: Create (Self-Heal missing resource)"]
```

### The Truth Table of Actions:

| Desired ($D$) | Prior ($P$) | Reality ($R$) | Condition / Scenario | Terraform Diff Symbol | API Action Executed |
| :--- | :--- | :--- | :--- | :---: | :--- |
| **Present** | **Absent** | **Absent** | Brand-new resource declared in code. | `+` (Create) | `Create()` $\rightarrow$ `HTTP POST` |
| **Present** | **Present** | **Present** | Code matches live cloud attributes. | ` ` (No change) | No action (Idempotent 0-delta). |
| **Present** | **Present** | **Present** | Mutable attribute changed in code or cloud. | `~` (Update in-place) | `Update()` $\rightarrow$ `HTTP PUT`/`PATCH` |
| **Present** | **Present** | **Present** | **Immutable attribute changed** (`ForceNew = true`). | `-+` or `+/-` (Replace) | `Delete()` $\rightarrow$ `HTTP DELETE` followed by `Create()` $\rightarrow$ `HTTP POST` |
| **Absent** | **Present** | **Present** | Resource block removed from `.tf` file. | `-` (Destroy) | `Delete()` $\rightarrow$ `HTTP DELETE` |
| **Present** | **Present** | **Absent** | Resource was deleted manually in cloud console. | `+` (Recreate) | `Create()` $\rightarrow$ `HTTP POST` (Self-healing drift) |
| **Absent** | **Present** | **Absent** | Resource removed in code AND deleted in cloud. | `-` (Purge from state) | No cloud API call; removes entry from `.tfstate`. |

---

## 3. The Lifecycle of `terraform plan`

When you type `terraform plan`:

```mermaid
sequenceDiagram
    autonumber
    actor Engineer as Engineer
    participant Core as Terraform Core
    participant Backend as Remote State (S3)
    participant Plugin as AWS Provider Plugin
    participant Cloud as AWS Cloud Control Plane

    Engineer->>Core: terraform plan
    Core->>Backend: Acquire state lock & Read terraform.tfstate (Vector P)
    Backend-->>Core: Returns JSON State
    
    rect rgb(240, 248, 255)
        Note over Core,Cloud: Phase 1: Refresh (Querying Reality)
        loop For each resource in State (P)
            Core->>Plugin: gRPC ReadResource(id="i-08123")
            Plugin->>Cloud: HTTPS GET /DescribeInstances?InstanceId=i-08123
            Cloud-->>Plugin: HTTP 200 OK {status: "running", tags: {...}}
            Plugin-->>Core: Live Attributes (Vector R)
        end
    end

    rect rgb(255, 250, 240)
        Note over Core: Phase 2: Diff Calculation
        Core->>Core: Parse *.tf files (Vector D)
        Core->>Core: Compute Delta Matrix: Δ = Compare(D, P, R)
        Core->>Core: Build DAG of planned actions
    end

    Core-->>Engineer: Output Execution Plan (e.g. "Plan: 1 to add, 1 to change, 0 to destroy")
    Core->>Backend: Release state lock
```

---

## 4. Standard Plan vs. Refresh-Only Plan

Terraform provides two distinct plan behaviors:

### 1. Standard Plan (`terraform plan`):
- Reads live reality ($R$).
- Compares against desired code ($D$).
- **Goal**: Proposes modifying cloud infrastructure to match your `.tf` code.

### 2. Refresh-Only Plan (`terraform plan -refresh-only`):
- Reads live reality ($R$).
- Compares against prior state ($P$).
- **Goal**: Proposes updating your `terraform.tfstate` database to match reality **without modifying any real cloud infrastructure**.
- Used when external drift occurred and you want your state file to accurately reflect what exists before planning changes.
