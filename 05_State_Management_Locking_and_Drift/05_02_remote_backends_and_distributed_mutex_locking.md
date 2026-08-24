# 05.02 Remote Backends & Distributed Mutex Concurrency Locking 🔒

> **"In a multi-engineer team, running Terraform with local state leads to immediate state corruption. Distributed Mutex Locking is the atomic safety mechanism that prevents race conditions and catastrophic split-brain state overwrites."**

---

## 1. The Race Condition: What Happens Without State Locking?

Imagine two engineers (or two automated CI/CD runners) running `terraform apply` simultaneously against the same un-locked state file:

```mermaid
sequenceDiagram
    autonumber
    actor Alice as Engineer Alice
    participant State as Remote S3 State File (Serial: 10)
    actor Bob as Engineer Bob

    Alice->>State: Reads State (Serial: 10)
    Bob->>State: Reads State (Serial: 10)
    
    Alice->>Alice: Applies changes (Creates RDS Database)
    Alice->>State: Writes State (Serial: 11) - Records RDS ID
    
    Bob->>Bob: Applies changes (Creates S3 Bucket)
    Bob->>State: Writes State (Serial: 11) - Overwrites Alice's Write!
    
    Note over State: CATASTROPHIC STATE CORRUPTION!<br/>Alice's RDS database exists in AWS but is deleted from State!<br/>Terraform now has orphaned, unmanaged production databases!
```

---

## 2. The Distributed Mutex Lock Solution (AWS S3 + DynamoDB)

To prevent this, Terraform integrates with distributed key-value stores (e.g., AWS DynamoDB, GCP Cloud Storage Object Locking, HCP Terraform) to enforce a **Distributed Mutex Lock**:

```mermaid
sequenceDiagram
    autonumber
    actor Alice as Engineer Alice
    participant Dynamo as DynamoDB (Lock Table)
    participant S3 as S3 State Bucket
    actor Bob as Engineer Bob

    Alice->>Dynamo: PutItem with Condition: attribute_not_exists(LockID)
    Dynamo-->>Alice: Lock Acquired! (MD5 Hash written to table)
    
    Bob->>Dynamo: PutItem with Condition: attribute_not_exists(LockID)
    Dynamo-->>Bob: ConditionalCheckFailedException (HTTP 400)
    Note over Bob: "Error: Error acquiring the state lock.<br/>Lock Info: ID=891ab2... Created by Alice."<br/>Bob's execution terminates immediately!
    
    Alice->>S3: Safely reads and writes new state (Serial: 11)
    Alice->>Dynamo: DeleteItem (Release Lock)
    Dynamo-->>Alice: Lock Released
```

---

## 3. The Lock Item Schema in DynamoDB

When a lock is acquired, Terraform writes a JSON payload into the DynamoDB lock item:

```json
{
  "LockID": "my-company-tfstate-bucket/production/app.tfstate-md5",
  "Info": {
    "ID": "e891b2c4-3a5f-4901-b210-91a2b3c4d5e6",
    "Operation": "OperationTypeApply",
    "Info": "",
    "Who": "alice@macbook-pro.local",
    "Version": "1.7.4",
    "Created": "2026-08-24T03:30:00.128471Z",
    "Path": "my-company-tfstate-bucket/production/app.tfstate"
  }
}
```

---

## 4. Production Backend Configuration: Standard Architecture

```hcl
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "prod-terraform-state-us-east-1-123456789012"
    key            = "networking/vpc.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-lock-table"
    encrypt        = true
  }
}
```

### Critical Security & Durability Checklist for S3 Backends:
1. **S3 Object Versioning**: Enabled (Allows rolling back state to any historical point if corrupted).
2. **S3 Bucket Encryption**: Enabled (`SSE-KMS` or `AES-256`).
3. **Block Public Access**: 100% enforced via S3 Bucket Policies.
4. **MFA Delete**: Recommended for production root state buckets.

---

## 5. Unlocking Deadlocked States (`force-unlock`)

If a CI/CD runner crashes or loses power midway through an apply, the lock item in DynamoDB may remain orphaned, blocking all future runs:

```
Error: Error acquiring the state lock
  Lock Info:
    ID:        e891b2c4-3a5f-4901-b210-91a2b3c4d5e6
    Path:      my-bucket/vpc.tfstate
    Operation: OperationTypeApply
    Who:       runner@github-actions
```

### Safe Remediation Procedure:
1. Verify that the process/runner associated with the lock is truly dead and not currently modifying cloud resources.
2. Force-release the lock using the specific lock UUID:
   ```bash
   terraform force-unlock e891b2c4-3a5f-4901-b210-91a2b3c4d5e6
   ```
