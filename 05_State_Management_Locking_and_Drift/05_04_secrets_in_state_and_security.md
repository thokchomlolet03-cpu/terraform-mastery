# 05.04 Secrets in State & Security Hardening Architecture 🔐🛡️

> **"Marking a variable as `sensitive = true` in Terraform only hides it from your terminal stdout/stderr display. It does NOT encrypt it in the `.tfstate` file. The state file contains every attribute returned by cloud APIs in plaintext JSON."**

---

## 1. The Core Vulnerability: Plaintext Secrets in `.tfstate`

When you generate or provision resources with passwords, private keys, or API tokens:

```hcl
resource "random_password" "db_password" {
  length  = 32
  special = true
}

resource "aws_db_instance" "db" {
  allocated_storage = 20
  engine            = "postgres"
  instance_class    = "db.t4g.micro"
  username          = "dbadmin"
  password          = random_password.db_password.result # Sensitive argument
}
```

When `terraform apply` finishes, open `terraform.tfstate`:

```json
{
  "type": "aws_db_instance",
  "name": "db",
  "instances": [
    {
      "attributes": {
        "username": "dbadmin",
        "password": "SuperSecretGeneratedPassword!2026",
        "id": "terraform-202608240325419871"
      }
    }
  ]
}
```

**The Reality**: Anyone with read access to the S3 bucket or local directory holding `terraform.tfstate` possesses every database password, TLS private key, and master secret in your infrastructure.

---

## 2. The Four Pillars of Production State Security

```mermaid
flowchart TD
    A["Pillar 1: S3/GCS Server-Side Encryption (KMS)"] --> E["Zero-Plaintext Security Architecture"]
    B["Pillar 2: IAM Least-Privilege & Bucket Policy Locking"] --> E
    C["Pillar 3: External Secret Store Integration (AWS Secrets Mgr / Vault)"] --> E
    D["Pillar 4: Short-Lived OIDC Ephemeral Credentials"] --> E
```

### Pillar 1: Encryption at Rest & in Transit
- State backends must enforce `AES-256` or customer-managed `AWS KMS` keys with strict key usage policies.
- Enforce TLS 1.3 for all state network transit (`aws:SecureTransport = "true"` in S3 bucket policy).

### Pillar 2: Strict IAM Least-Privilege
- No human engineer should have direct read access to the production S3 state bucket.
- Only the automated CI/CD IAM Execution Role has permissions to read/write the state object.

### Pillar 3: External Secret Management (HashiCorp Vault / AWS Secrets Manager)
Instead of generating passwords in Terraform and storing them in `.tfstate`:
1. Use **HashiCorp Vault** or **AWS Secrets Manager** to generate dynamic, automatically rotating database credentials.
2. Store only the ARN/reference of the secret in Terraform code.

### Pillar 4: Ephemeral OpenID Connect (OIDC) Authentication
Never store long-lived `AWS_ACCESS_KEY_ID` and `AWS_SECRET_ACCESS_KEY` in GitHub Actions or CI/CD runners:
- Configure GitHub Actions / GitLab CI to exchange short-lived JWT tokens with AWS STS via **OIDC**.
- AWS STS assumes a temporary IAM role valid for 15 minutes, generating zero static credentials.

---

## 3. The `sensitive` Attribute: What It Actually Does

```hcl
variable "db_password" {
  type      = string
  sensitive = true # Engine redaction flag
}

output "database_url" {
  value     = "postgres://${var.db_password}@${aws_db_instance.db.endpoint}"
  sensitive = true # Must be marked sensitive if referencing sensitive inputs
}
```

- **In CLI Output**: Prints `<sensitive>` instead of the plaintext value to prevent accidental leakage into build logs or terminal screen captures.
- **In State Database**: Still written in **plaintext JSON** inside `terraform.tfstate`.
