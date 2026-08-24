# Lab 03: Local State Locking Concurrency Simulation 🔒🏃‍♂️

## 🎯 Lab Objectives
1. Understand state locking mechanics and how backends prevent simultaneous mutating writes.
2. Trigger an intentional race condition by launching two concurrent `terraform apply` processes at the exact same second.
3. Observe how the state mutex lock rejects the second process with an execution lock error.
4. Contrast this local-backend demonstration with a production remote backend.

> This lab uses Terraform's local backend so it can run without cloud
> credentials. It demonstrates local process locking, not a distributed mutex.
> In production, use an encrypted remote backend with native locking and do not
> run `terraform force-unlock` until the lock owner has been verified.

---

## 🛠️ Step-by-Step Execution Guide

### Step 1: Initialize
```bash
terraform init
```

### Step 2: Simulate Concurrency Collision
Run the included concurrency test script:
```bash
chmod +x test_race_condition.sh
./test_race_condition.sh
```

### What You Will Observe:
- **Process 1** acquires the state lock and starts the 4-second slow provisioning sleep.
- **Process 2** attempts to apply 1 second later against the same directory/state.
- **Process 2 is blocked & rejected** with:
  ```text
  Error: Error acquiring the state lock
  Lock Info:
    ID:        ...
    Operation: OperationTypeApply
    Who:       ...
  ```
- **Process 1 completes cleanly**, writing new state with incremented `serial`.

### Step 3: Run Automated Verification
```bash
chmod +x verify.sh
./verify.sh
```
