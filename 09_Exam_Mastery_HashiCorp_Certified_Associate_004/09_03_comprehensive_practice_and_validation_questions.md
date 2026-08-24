# 09.03 Comprehensive Associate (004) First-Principles Practice Questions 🧠📋

> **"Test your deep first-principles mastery. Each question tests low-level mechanics, state safety, and lifecycle behaviors rather than superficial trivia."**

---

### Question 1: Provider Plugin IPC & Validation
**Q**: When you execute `terraform validate` on a machine with no internet connection and no AWS credentials configured, why does the validation succeed?
- **A)** Terraform Core connects to AWS using cached credentials in `~/.aws/credentials`.
- **B)** `terraform validate` skips schema checking and only validates JSON formatting.
- **C)** Terraform Core forks the downloaded provider plugin binary as a local OS child process and requests its schema over gRPC IPC, validating the AST locally in memory.
- **D)** `terraform validate` makes asynchronous calls to the HashiCorp Registry API.

> **Correct Answer: C**  
> **First-Principles Reason**: The provider plugin on disk exports its schema over gRPC (`GetProviderSchema`). Core receives all argument types, required fields, and constraints locally over a Unix domain socket without network overhead.

---

### Question 2: S3 + DynamoDB State Locking Mechanics
**Q**: What mechanism does Terraform use to prevent two engineers from running `terraform apply` at the exact same millisecond against an S3 backend with DynamoDB locking?
- **A)** S3 bucket object versioning.
- **B)** A conditional `PutItem` API call in DynamoDB asserting that the `LockID` attribute does not already exist, acquiring an atomic distributed mutex.
- **C)** An OS-level file lock using `flock()` on the local machine.
- **D)** A Git commit lock on the remote repository.

> **Correct Answer: B**  
> **First-Principles Reason**: DynamoDB provides atomic conditional writes (`attribute_not_exists(LockID)`). The second concurrent process receives a `ConditionalCheckFailedException` and halts immediately.

---

### Question 3: Non-Atomic Failure Behavior
**Q**: A Terraform plan contains 5 resources. During `terraform apply`, resources 1 and 2 succeed, but resource 3 fails with a database connection timeout. What is the state of the system?
- **A)** Terraform triggers an automatic rollback, destroying resources 1 and 2.
- **B)** Terraform aborts and leaves `terraform.tfstate` completely empty.
- **C)** Resources 1 and 2 are committed to `terraform.tfstate`, resource 3 is marked tainted/partially recorded, and resources 4 and 5 are not created.
- **D)** Terraform freezes until the engineer manually types `ROLLBACK`.

> **Correct Answer: C**  
> **First-Principles Reason**: Terraform is non-atomic. Completed resources are immediately committed to state to prevent orphaned cloud infrastructure.

---

### Question 4: Immutable Resource Replacement (`ForceNew`)
**Q**: In an existing production deployment, an engineer updates the `cidr_block` of an `aws_subnet` resource in HCL. What will `terraform plan` propose by default?
- **A)** An in-place update (`~`) using `HTTP PATCH`.
- **B)** A destructive Destroy-and-Recreate (`-/+`) plan, tearing down the existing subnet and all dependent instances before recreating it.
- **C)** An error stating that CIDR blocks cannot be changed.
- **D)** A refresh-only proposal.

> **Correct Answer: B**  
> **First-Principles Reason**: In cloud provider schemas, subnet CIDRs are immutable and marked `ForceNew: true`. Terraform's default lifecycle executes Destroy-then-Create.

---

### Question 5: Safe Zero-Downtime Refactoring
**Q**: You have a resource named `aws_instance.web` in production. You want to rename it to `aws_instance.frontend` in your `.tf` files. How do you prevent Terraform from destroying the running production VM on the next CI/CD run?
- **A)** Run `terraform refresh`.
- **B)** Add `lifecycle { ignore_changes = [name] }`.
- **C)** Add a declarative `moved { from = aws_instance.web; to = aws_instance.frontend }` block in your code.
- **D)** Delete the resource from the AWS Console and import it again.

> **Correct Answer: C**  
> **First-Principles Reason**: The `moved {}` block informs the Core state engine to re-index the state address from `web` to `frontend` in memory during planning, preserving the physical cloud instance without destruction.

---

### Question 6: The `sensitive` Attribute & State Plaintext
**Q**: A variable is declared with `sensitive = true` and passed as the master password to `aws_db_instance`. Which statement is TRUE?
- **A)** The password is encrypted with AES-256 inside `terraform.tfstate`.
- **B)** The password is redacted in CLI stdout/stderr outputs, but is stored in unencrypted plaintext JSON inside `terraform.tfstate`.
- **C)** The password is never written to disk.
- **D)** HashiCorp Vault is automatically provisioned to store the password.

> **Correct Answer: B**  
> **First-Principles Reason**: `sensitive = true` is a UI presentation filter only. State files store the raw attributes returned from API calls in plaintext JSON.

---

### Question 7: `count` vs `for_each` Addressing
**Q**: Why is `for_each` preferred over `count` when provisioning a set of independent resources?
- **A)** `count` is deprecated in Terraform 1.0+.
- **B)** `for_each` uses string keys (e.g. `[ "web" ]`), preventing unintended cascading renames and deletions when an element is removed from the middle of the collection.
- **C)** `for_each` runs 10x faster than `count`.
- **D)** `count` cannot be used with modules.

> **Correct Answer: B**  
> **First-Principles Reason**: `count` addresses resources by numeric index (`[0]`, `[1]`). Removing an item shifts all subsequent indices, triggering destructive recreations. `for_each` binds state to stable map keys.
