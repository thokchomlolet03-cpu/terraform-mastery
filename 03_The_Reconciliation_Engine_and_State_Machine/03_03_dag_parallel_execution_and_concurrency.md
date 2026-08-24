# 03.03 DAG Parallel Execution & Concurrency Mechanics ⚡🧵

> **"Terraform provisions infrastructure concurrently using Go goroutines and channel synchronization. Tuning and understanding this concurrency model prevents cloud API rate-limiting and starvation deadlocks."**

---

## 1. The Worker Pool Architecture (`-parallelism=N`)

Terraform Core executes graph nodes using a concurrent worker pool:

```
┌────────────────────────────────────────────────────────────────────────┐
│ Terraform Core Worker Pool (Default: -parallelism=10)                  │
│                                                                        │
│  Goroutine 1: [aws_vpc.primary]         ──► Active (gRPC Create)       │
│  Goroutine 2: [aws_s3_bucket.logs]      ──► Active (gRPC Create)       │
│  Goroutine 3: [aws_kms_key.master]      ──► Active (gRPC Create)       │
│  Goroutine 4: [aws_iam_role.app]        ──► Active (gRPC Create)       │
│  Goroutine 5-10: (Idle, waiting on dependency channel signals)        │
└────────────────────────────────────────────────────────────────────────┘
```

- By default, Terraform spins up **10 concurrent worker goroutines**.
- You can tune this via the CLI flag:
  ```bash
  terraform apply -parallelism=20   # Increase concurrency for large independent stacks
  terraform apply -parallelism=3    # Decrease concurrency to avoid cloud API rate limits
  ```

---

## 2. Channel Blocking & Synchronization Mechanics

How do child nodes wait for parent nodes without burning CPU cycles?

```mermaid
sequenceDiagram
    autonumber
    participant GoroutineVPC as Goroutine 1 (aws_vpc.main)
    participant Channel as Go Sync Channel (vpc.id)
    participant GoroutineSubnet as Goroutine 2 (aws_subnet.app)

    Note over GoroutineSubnet: Goroutine 2 starts evaluation.<br/>Detects reference to aws_vpc.main.id!
    GoroutineSubnet->>Channel: Block on <-channel (Wait for ID)
    Note over GoroutineSubnet: Goroutine 2 yields thread (Zero CPU consumed)

    GoroutineVPC->>GoroutineVPC: Completes HTTP POST to Cloud API
    Note over GoroutineVPC: Received physical ID: "vpc-01823ab"
    GoroutineVPC->>Channel: Send vpc.id -> channel (Unblock)
    Channel-->>GoroutineSubnet: Channel receives "vpc-01823ab"
    Note over GoroutineSubnet: Goroutine 2 wakes up & executes Create()
```

1. Terraform uses native Go synchronization channels (`chan struct{}`).
2. Dependent nodes block on channel reads until all upstream nodes complete and populate their exported attribute tables.
3. This guarantees optimal performance with zero busy-waiting.

---

## 3. Rate-Limiting & Cloud Control Plane Throttling 🛑

When managing hundreds of resources, high concurrency can overwhelm cloud API endpoints:

```
Error: RequestLimitExceeded: Request rate limit exceeded
  status code: 503, request id: 18a2b3c4-5d6e-7f8a
```

### Why It Happens:
Cloud providers (AWS, GCP, Azure) enforce strict Token Bucket rate limits on their control planes (e.g., AWS EC2 allows $\sim 100$ mutating calls per second per account). When 10 or 20 parallel threads spam the API simultaneously, requests get throttled.

### How Providers Handle Throttling:
Well-engineered provider plugins implement **Exponential Backoff and Jitter**:

$$t_{\text{wait}} = \min(t_{\text{max}}, t_{\text{base}} \times 2^{\text{retry}}) \pm \text{jitter}$$

If the provider exhausts its maximum retries, the Terraform run fails. In enterprise environments with high resource density, lowering `-parallelism=5` stabilizes runs.
