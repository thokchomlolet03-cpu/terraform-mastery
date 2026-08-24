# 06.03 Non-Atomic Failures, Partial Commits & Tainted Resources 💥🩹

> **"Unlike SQL transactions with `ROLLBACK`, Terraform applies are NON-ATOMIC. If an apply fails on resource 5 of 10, Terraform does NOT roll back resources 1 through 4."**

---

## 1. The Non-Atomic Execution Reality

In relational databases (like PostgreSQL), executing:
```sql
BEGIN TRANSACTION;
INSERT INTO accounts ...;
INSERT INTO balances ...; -- Crashes here!
ROLLBACK; -- Everything reverts cleanly
```

**Terraform cannot do this.** Why?
1. **Physical Resource Costs**: Cloud APIs charge for resources the millisecond they are provisioned.
2. **Partial Reality**: If Terraform created a VPC, Subnet, and Internet Gateway, but the EC2 instance failed due to an invalid SSH key, deleting the VPC and Subnet would be dangerous and wasteful.

```mermaid
flowchart TD
    subgraph Apply Execution (10 Resources Planned)
        R1["1. aws_vpc.main ──► Created & Written to .tfstate ✅"]
        R2["2. aws_subnet.public ──► Created & Written to .tfstate ✅"]
        R3["3. aws_security_group.web ──► Created & Written to .tfstate ✅"]
        R4["4. aws_db_instance.db ──► FAILED (Timeout / Bad Password) ❌"]
        R5["5. aws_instance.app ──► CANCELLED / Skipped ⏹️"]
    end

    R1 --> R2 --> R3 --> R4 --> R5
```

### What Terraform Does on Failure:
1. Resources 1–3 are **immediately committed and saved to `terraform.tfstate`**.
2. Resource 4 is recorded in state as partially created or marked **tainted**.
3. Resources 5–10 are cancelled.
4. The CLI returns exit code `1`.

---

## 2. Tainted Resources: How Terraform Recovers

When a resource creates successfully at the cloud layer, but fails during subsequent post-provisioning (e.g. provisioner script fails or timeout expires):

- Terraform marks the resource as **tainted** in the state file.
- On the subsequent `terraform apply`, Terraform plans to **destroy the tainted resource and recreate a fresh one from scratch**.

---

## 3. Legacy `terraform taint` vs. Modern `terraform apply -replace`

### Historical Approach (Terraform < 0.15.2):
```bash
# Modifies the state file to mark resource as tainted:
terraform taint aws_instance.web
terraform apply
```

### Modern Production Standard (Terraform 0.15.2+):
Instead of mutating the state file directly, use the `-replace` flag during planning/applying:
```bash
terraform plan -replace="aws_instance.web"
terraform apply -replace="aws_instance.web"
```

This is safer because it avoids modifying state in memory before seeing the proposed plan.
