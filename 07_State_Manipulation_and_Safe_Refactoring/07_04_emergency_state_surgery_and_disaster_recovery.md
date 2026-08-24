# 07.04 Extreme State Surgery & Disaster Recovery (The Nuclear Option) 🚨💾

> **"Direct manual surgery on raw `terraform.tfstate` JSON is the absolute last resort in infrastructure engineering. When a backend splits, a pipeline corrupts a lineage UUID, or state lockouts freeze a deployment, you must know how to execute emergency state surgery without destroying your cloud assets."**

---

## 1. When is Direct State Surgery Justified?

Under 99.9% of circumstances, you should use standard CLI tools (`terraform state mv`, `terraform state rm`, declarative `moved {}` blocks).

Direct JSON surgery via `terraform state pull` / `push` is only justified during catastrophic edge cases:
1. **Lineage Collision / Split-Brain**: A backend migration accidentally created a new UUID `lineage`, rejecting all future state writes.
2. **Serial Counter Deadlock**: A failed pipeline wrote an out-of-order `serial` number higher than the backend, blocking all team members.
3. **Corrupted Provider Private Data**: A provider plugin crashed mid-write, leaving invalid base64 or corrupted binary private attributes that cause the AST engine to panic on startup.
4. **State Desynchronization Across Workspaces**: Merging two decoupled state files into one unified workspace.

---

## 2. The 5-Step Emergency Surgery Protocol 🛠️

```mermaid
flowchart TD
    A["Step 1: Emergency Snapshot<br/>(terraform state pull > state.json.bak)"] --> B["Step 2: Isolate State Lock<br/>(Acquire exclusive lock / halt CI/CD pipelines)"]
    B --> C["Step 3: Surgical JSON Modification<br/>(Edit serial, lineage, or remove corrupted nodes)"]
    C --> D["Step 4: Local Offline Schema & JSON Validation<br/>(jq '.' state.json && terraform validate)"]
    D --> E["Step 5: Atomic State Push Back to Remote Backend<br/>(terraform state push state.json)"]
```

---

## 3. Step-by-Step Surgical Execution

### Step 1: Export Raw State & Create Immutable Backups
```bash
# Pull live state from remote backend (S3/GCS/HCP) to local disk:
terraform state pull > emergency_backup_$(date +%s).json
cp emergency_backup_*.json working_state.json
```

### Step 2: Fix Serial Counter Collisions
Inside `working_state.json`:

```json
{
  "version": 4,
  "terraform_version": "1.7.4",
  "serial": 52, // <--- MUST BE INCREMENTED TO AT LEAST CURRENT_SERIAL + 1
  "lineage": "c8a1e945-31b2-4d7a-8f92-019284716281",
  "resources": [ ... ]
}
```

- If the remote backend rejects your push with a serial conflict, increment `"serial": 53`.

### Step 3: Repairing Corrupted Resource Nodes
If a specific resource is causing provider panics:
1. Locate the resource in the `"resources"` array:
```json
{
  "mode": "managed",
  "type": "aws_db_instance",
  "name": "corrupted_node",
  "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
  "instances": [ ... ]
}
```
2. Delete that specific JSON object from the `"resources"` array.
3. Ensure JSON syntax remains 100% valid (no trailing commas).

### Step 4: Validate JSON Schema Integrity
Never push unvalidated JSON to your state store:

```bash
# Verify JSON is syntactically sound:
jq empty working_state.json

# Check that version and lineage are intact:
jq '{version, terraform_version, serial, lineage, resource_count: (.resources | length)}' working_state.json
```

### Step 5: Push State to Remote Storage
```bash
# Pushes the modified state back to the remote backend:
terraform state push working_state.json
```

If the remote backend detects a lineage mismatch that you are intentionally repairing:
```bash
# Nuclear Force Flag (Bypasses lineage and serial safety checks):
terraform state push -force working_state.json
```

> [!CAUTION]
> **The `-force` flag is a destructive weapon.** If another engineer or CI runner pushed state 1 second ago, `terraform state push -force` will permanently overwrite their changes without warning. Always verify team lockouts before using `-force`.

---

## 4. Disaster Recovery Post-Surgery Verification

Immediately after pushing the repaired state:

```bash
# 1. Inspect state to ensure Core can parse it:
terraform state list

# 2. Run a read-only refresh plan to verify synchronization with live cloud reality:
terraform plan -refresh-only
```

If `terraform plan` succeeds with zero errors, your state database has been successfully resuscitated.
