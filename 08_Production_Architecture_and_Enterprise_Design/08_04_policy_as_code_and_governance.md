# 08.04 Policy as Code (Sentinel / OPA) & Enterprise Governance 🛡️📜

> **"Code review cannot catch every security violation. Policy as Code enforces automated, programmatic guardrails before `terraform apply` is permitted to execute."**

---

## 1. What is Policy as Code?

Policy as Code (PaC) executes automated policy checks against the generated `terraform plan` JSON output **before** any mutating API calls are sent to the cloud.

```mermaid
flowchart LR
    A["terraform plan -out=tfplan"] --> B["terraform show -json tfplan > plan.json"]
    B --> C["Policy Engine<br/>(HashiCorp Sentinel or OPA / Rego)"]
    C --> D{"Policy Passes?"}
    D -- Yes --> E["terraform apply (Provision Infrastructure)"]
    D -- No --> F["HALT Execution & Report Security Violations"]
```

---

## 2. Real-World Policy as Code Rules

Enterprise organizations enforce rules such as:
1. **No Public Storage**: Reject any S3 bucket or Google Cloud Storage bucket with public read/write ACLs.
2. **Mandatory Encryption**: Reject any RDS instance or EBS volume that does not declare KMS encryption.
3. **Mandatory Cost-Center Tags**: Reject any resource missing `tags.Environment` or `tags.Owner`.
4. **Instance Size Whitelist**: In non-production environments, reject any EC2 instance larger than `t3.large`.

---

## 3. Example Policy Engine Implementations

### HashiCorp Sentinel (HCP Terraform):
```sentinel
import "tfplan/v2" as tfplan

# Enforce encryption on all AWS EBS volumes
ebs_volumes = filter tfplan.resource_changes as _, rc {
    rc.type is "aws_ebs_volume" and
    (rc.change.actions contains "create" or rc.change.actions contains "update")
}

main = rule {
    all ebs_volumes as _, volume {
        volume.change.after.encrypted is true
    }
}
```

### Open Policy Agent (OPA / Rego):
```rego
package terraform.analysis

default allow = false

# Allow only if all S3 buckets block public access
allow {
    count(violation) == 0
}

violation[msg] {
    some resource in input.resource_changes
    resource.type == "aws_s3_bucket"
    resource.change.after.acl == "public-read"
    msg := sprintf("S3 Bucket '%v' violates security policy: Public ACL is forbidden!", [resource.name])
}
```

---

## 4. HCP Terraform Hierarchy (Organization > Project > Workspace)

In HCP Terraform (Terraform Cloud/Enterprise):
- **Organization**: The top-level enterprise boundary (e.g. `AcmeCorp`).
- **Projects**: Logical groupings of stacks (e.g. `Payments-Platform`, `Core-Networking`).
- **Workspaces**: The actual unit of execution containing code, state, variables, and VCS webhooks (e.g. `payments-prod-us-east-1`).
- **Dynamic Provider Credentials**: Authenticates directly with AWS/GCP/Azure via OIDC, eliminating static API secret keys.
