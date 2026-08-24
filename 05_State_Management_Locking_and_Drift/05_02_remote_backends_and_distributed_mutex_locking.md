# 05.02 Remote backends and state locking

> A backend defines state storage and, when supported, locking behavior; locking
> serializes writers but does not make an apply transactionally reversible.

## Why this matters

Team workflows need durable storage, access control, recovery, and protection from
simultaneous writers. Backend capabilities differ and evolve. An architecture
built around obsolete locking details can become both expensive and misleading.

## Learning outcomes

After this lesson, you should be able to:

- distinguish remote storage, state locking, versioning, and encryption;
- verify whether a selected backend supports locking;
- configure current S3 lockfile-based locking;
- explain why DynamoDB locking is now a migration concern, not the default design;
- apply a safe `force-unlock` decision process.

## Analogy: a library's single editing key

Many people may read a catalog, but only the holder of an editing key may publish
the next edition. Archive versions support recovery if the new edition is damaged.

### Where the analogy breaks

Terraform locks cover state operations supported by the backend, not all remote
cloud actions by every actor. A process can create infrastructure and fail before
finishing. Object versioning does not automatically choose the correct snapshot,
and force-unlocking an active writer can create competing writers.

## First-principles reconstruction

### Inputs

- backend type, configuration, credentials, and state location;
- backend-specific locking capability and settings;
- access policies, encryption, audit logging, and recovery controls;
- a Terraform operation that may write state.

### Constraints

Not every backend supports locking. Terraform automatically locks for operations
that can write state when the backend supports it. Disabling locking is unsafe when
another writer may run. Backend credentials must not be hardcoded in configuration
or passed in ways that persist them to `.terraform/` or plan artifacts.

### Transformation

Terraform acquires the backend lock, reads the latest state, performs the planned
work, writes updated state as operations complete, and releases the lock. A second
writer must wait or fail according to command options and backend behavior.

### Outputs

The backend stores the authoritative snapshot and lock metadata. Versioning or
platform history can retain recoverable revisions. Logs should identify the actor,
state location, operation, and time without exposing credentials or state content.

## Execution model

```mermaid
sequenceDiagram
    participant A as Runner A
    participant B as Lock-capable backend
    participant C as Runner B
    A->>B: Acquire state lock
    B-->>A: Lock granted
    C->>B: Acquire state lock
    B-->>C: Wait or fail with lock information
    A->>B: Read and write state safely
    A->>B: Release lock
    C->>B: Retry acquisition
```

## Worked example

Current Terraform supports S3 lockfile-based state locking:

```hcl
terraform {
  backend "s3" {
    bucket       = "example-terraform-state"
    key          = "network/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
```

The S3 backend documentation recommends bucket versioning for recovery. Grant
least-privilege permissions to the state object and, when `use_lockfile` is true,
the corresponding `.tflock` object. DynamoDB-based S3 locking is deprecated; use
it only as documented during a compatibility migration from older Terraform
versions.

## Safe experiment

Use Lab 03's local-state concurrency simulation to observe contention without
creating cloud resources.

1. Read its scripts and predict which process holds the lock.
2. Start the provided long-running operation.
3. Run a second operation and capture the lock diagnostic.
4. Let the first process finish naturally.
5. Confirm the next operation succeeds and inspect state with Terraform commands.

## Failure laboratory

Review a lock diagnostic and write a force-unlock checklist. The minimum gate is:
identify the state path, lock ID, owner, operation, and runner; prove the holder is
no longer active; preserve logs; obtain the required approval; then use the exact
lock ID. Do not execute `force-unlock` merely because a run is slow.

## Retrieval questions

1. Which backend property prevents concurrent state writers?
2. Why are encryption, versioning, and locking separate controls?
3. What is the current recommended S3 locking option?
4. Why does a state lock not make apply atomic?
5. What evidence is required before force-unlocking?

## Teach-back prompt

Design a backend control set for a team and explain storage, locking, encryption,
access, audit, recovery, and credential handling as separate decisions.

## Official sources

- [State locking](https://developer.hashicorp.com/terraform/language/state/locking)
- [S3 backend and lockfile](https://developer.hashicorp.com/terraform/language/backend/s3)
- [Backend configuration](https://developer.hashicorp.com/terraform/language/backend)
- [`terraform force-unlock`](https://developer.hashicorp.com/terraform/cli/commands/force-unlock)

## Website storyboard

Simulate two runners competing for one state. Controls toggle locking, versioning,
and an unsafe force-unlock so learners can distinguish each failure mode.
