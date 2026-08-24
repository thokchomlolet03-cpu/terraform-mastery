# 03.02 The Provider Plugin CRUD Contract & The ForceNew Flag 🔌⚙️

> **"Every Terraform provider is an implementation of a standard Go interface. Understanding the CRUD contract reveals why certain attribute modifications trigger catastrophic unplanned destruction."**

---

## 1. The Standardized Go CRUD Interface

Regardless of whether a provider manages AWS, Azure, Datadog, or GitHub, the plugin author implements a standard Go resource contract (historically `schema.Resource` or the modern `terraform-plugin-framework`):

```go
// Simplified conceptual representation of the Provider Resource Contract
type Resource interface {
    // Read: Queries the remote API to fetch current state
    Read(ctx context.Context, req ReadRequest, resp *ReadResponse)
    
    // Create: Sends HTTP POST/PUT to provision a new cloud resource
    Create(ctx context.Context, req CreateRequest, resp *CreateResponse)
    
    // Update: Sends HTTP PUT/PATCH to modify existing mutable attributes
    Update(ctx context.Context, req UpdateRequest, resp *UpdateRequest)
    
    // Delete: Sends HTTP DELETE to destroy the resource
    Delete(ctx context.Context, req DeleteRequest, resp *DeleteResponse)
}
```

```mermaid
flowchart LR
    subgraph Terraform Core
        PlanEngine["Plan & Apply Engine"]
    end

    subgraph Provider Plugin Interface
        Read["Read() ──► HTTP GET"]
        Create["Create() ──► HTTP POST"]
        Update["Update() ──► HTTP PATCH"]
        Delete["Delete() ──► HTTP DELETE"]
    end

    subgraph Cloud Control Plane
        API["Cloud REST API"]
    end

    PlanEngine -->|Refresh / Plan| Read
    PlanEngine -->|Add Resource| Create
    PlanEngine -->|Modify Mutable| Update
    PlanEngine -->|Remove / Replace| Delete

    Read --> API
    Create --> API
    Update --> API
    Delete --> API
```

---

## 2. Schema Mutability: Mutable Attributes vs. `ForceNew = true`

In cloud architecture, not all attributes can be updated in-place on a running resource.

### Example 1: Mutable Attributes (Safe In-Place Update)
- Adding or editing a **Tag** (`tags = { Environment = "Production" }`).
- Modifying a Security Group description.
- **Provider Behavior**: The plugin's `Update()` function is called. It sends an `HTTP PATCH` or `HTTP POST /CreateTags`. The physical resource ID (`i-08123`) is preserved.

### Example 2: Immutable Attributes (`ForceNew = true` Trap ⚠️)
- Changing an EC2 Instance's **AMI ID** (`ami = "ami-new"`).
- Changing an AWS Subnet's **CIDR Block** (`cidr_block = "10.0.2.0/24"`).
- Changing an RDS Database's storage encryption KMS key.
- **Physical Reason**: Cloud hypervisors cannot swap the root volume image or change the underlying network fabric of a live running VM without rebuilding it.
- **Schema Flag**: In the provider's Go code, the schema explicitly sets:
  ```go
  "ami": {
      Type:     schema.TypeString,
      Required: true,
      ForceNew: true, // <--- CRITICAL ENGINE FLAG
  }
  ```

---

## 3. What Happens When `ForceNew` is Triggered?

When Terraform Core detects that an attribute with `ForceNew = true` has changed:

```mermaid
sequenceDiagram
    autonumber
    participant Core as Terraform Core
    participant Plugin as Provider Plugin
    participant Cloud as Cloud API

    Note over Core: Attribute 'ami' changed on aws_instance.web.<br/>Schema has ForceNew = true!
    Note over Core: By default, Terraform uses Destroy-then-Create!
    
    rect rgb(255, 230, 230)
        Core->>Plugin: Delete(id="i-08123")
        Plugin->>Cloud: HTTP DELETE /instances/i-08123
        Cloud-->>Plugin: Instance Terminated (DOWNTIME BEGINS)
        Plugin-->>Core: Deleted successfully
    end

    rect rgb(230, 255, 230)
        Core->>Plugin: Create(new config)
        Plugin->>Cloud: HTTP POST /instances
        Cloud-->>Plugin: New Instance Active (id="i-09999")
        Plugin-->>Core: Created successfully
    end
```

### The Production Outage Risk:
By default, Terraform executes **Destroy-then-Create**:
1. It deletes the live running database or server (`HTTP DELETE`).
2. If the subsequent `Create()` call fails (e.g., cloud capacity shortage, quota limit exceeded, or bad subnet configuration), **your production environment is left completely dead with no running instance.**

### The Solution: Zero-Downtime Lifecycle
We use the `create_before_destroy` lifecycle meta-argument (detailed in Module 06) to force Terraform to reverse the sequence:
1. Spin up the new replacement resource.
2. Wait for it to become healthy.
3. Tear down the old resource.
