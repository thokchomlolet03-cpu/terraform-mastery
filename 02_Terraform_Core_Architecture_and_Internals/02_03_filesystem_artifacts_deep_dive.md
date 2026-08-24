# 02.03 Filesystem Artifacts Deep-Dive: `.terraform/`, Lockfiles & State 💾

> **"Running Terraform commands leaves deterministic physical artifacts on your local storage drive. Understanding the cryptographic, binary, and relational schema of these three artifacts is essential for production security and state integrity."**

---

## 1. The Three Critical Disk Artifacts

When working with Terraform in any directory, three primary artifacts are read from and written to the filesystem:

```
Your Project Root:
├── main.tf
├── .terraform/                  ──► 1. Plugin Binary Cache & Backend Config
├── .terraform.lock.hcl          ──► 2. Cryptographic Dependency Lockfile
└── terraform.tfstate            ──► 3. Logical-to-Physical JSON State Database
```

---

## 2. Artifact 1: The `.terraform/` Cache Directory

Created automatically when you run `terraform init`.

```
.terraform/
├── environment                  # Active workspace name (e.g. "default" or "production")
├── terraform.tfstate            # Local record of backend configuration (e.g. S3 bucket name, region)
└── providers/                   # Downloaded Go binary plugins
    └── registry.terraform.io/
        └── hashicorp/
            └── aws/
                └── 5.35.0/
                    └── darwin_arm64/
                        └── terraform-provider-aws_v5.35.0_x5  <-- Executable Go Binary (~450MB)
```

### Key Engineering Rules:
- **Never commit `.terraform/` to Git**: It contains architecture-specific compiled binaries (`darwin_arm64`, `linux_amd64`) and local backend cache.
- **Global Plugin Caching**: To avoid downloading gigabytes of provider binaries for every project directory, configure a shared global cache in your `~/.terraformrc` (Unix) or `%APPDATA%/terraform.rc` (Windows):
  ```hcl
  plugin_cache_dir = "$HOME/.terraform.d/plugin-cache"
  ```

---

## 3. Artifact 2: `.terraform.lock.hcl` (Dependency Lockfile & Cryptographic Pinning)

Introduced in Terraform 0.14, `.terraform.lock.hcl` protects against **dependency poisoning and supply-chain attacks**.

```hcl
# .terraform.lock.hcl
provider "registry.terraform.io/hashicorp/aws" {
  version     = "5.35.0"
  constraints = "~> 5.30"
  hashes = [
    "h1:fU7XpQe8Jz1wKx...",       # Official HashiCorp zip checksum
    "zh:3a91b2c4e5d6f789...",     # Platform-specific zip archive hash
    "zh:7c8d9e0f1a2b3c4d..."
  ]
}
```

### The `h1:` Cryptographic Hash Scheme:
- `h1:` represents **Hash Scheme 1** (SHA-256 HMAC of the unzipped binary directory contents).
- It ensures that the exact byte-stream executed on your CI/CD runner is bit-for-bit identical to what was vetted and tested on the developer's laptop.
- **Always commit `.terraform.lock.hcl` to Git**: This guarantees deterministic compilation across all machines in your organization.
- **Updating Providers**: If you change version constraints in code, you must explicitly run `terraform init -upgrade` to recalculate hashes.

---

## 4. Artifact 3: `terraform.tfstate` (The JSON Address Book)

The `.tfstate` file is a local or remote JSON database that maps your human-readable HCL logical addresses to physical cloud vendor IDs.

### Anatomical Breakdown of `.tfstate` JSON:

```json
{
  "version": 4,
  "terraform_version": "1.7.4",
  "serial": 18,
  "lineage": "c8a1e945-31b2-4d7a-8f92-019284716281",
  "outputs": {
    "vpc_id": {
      "value": "vpc-0891a2b3c4d5e",
      "type": "string"
    }
  },
  "resources": [
    {
      "mode": "managed",
      "type": "aws_subnet",
      "name": "public_1",
      "provider": "provider[\"registry.terraform.io/hashicorp/aws\"]",
      "instances": [
        {
          "schema_version": 1,
          "attributes": {
            "id": "subnet-09f1a2b3c4d5",
            "cidr_block": "10.0.1.0/24",
            "vpc_id": "vpc-0891a2b3c4d5e",
            "tags": {
              "Environment": "Production",
              "Name": "Public-Subnet-1"
            }
          },
          "sensitive_attributes": [],
          "private": "eyJlMmJmYjczMC1lY2FhLTExZTYtOGY4OC0zNDM2M2JjN2M0YzAiOnsiY3JlYXRlIjo2MDAwMDAwMDAwMDAsImRlbGV0ZSI6MTIwMDAwMDAwMDAwMH19",
          "dependencies": [
            "aws_vpc.main"
          ]
        }
      ]
    }
  ],
  "check_results": null
}
```

### Critical Fields Explained:
1. **`serial` (Monotonic Counter)**: Increments by 1 on every successful state write. If a client attempts to push state with `serial: 17` when the backend already has `serial: 18`, Terraform rejects the write to prevent state overwrites.
2. **`lineage` (UUID)**: A unique identifier created when the state database is first initialized. Prevents accidentally overwriting the state of Stack A with the state of Stack B.
3. **`resources[].instances[].attributes.id`**: The physical ID returned by the cloud API (`subnet-09f1a2b3c4d5`).
4. **`resources[].instances[].dependencies`**: Records upstream dependencies to ensure accurate reverse ordering during destruction.

---

## 5. Summary Comparison of Disk Artifacts

| Artifact | File Format | Commit to Git? | Role & Security Mechanism |
| :--- | :--- | :--- | :--- |
| **`.terraform/`** | Directory / Binaries | ❌ **NEVER** | Local provider plugin binary cache and local backend configuration. |
| **`.terraform.lock.hcl`** | HCL Configuration | ✅ **MANDATORY** | Cryptographic hash pinning (`h1:`) preventing supply-chain attacks. |
| **`terraform.tfstate`** | Structured JSON | ❌ **NEVER in Git** | Address book mapping logical HCL names to physical cloud IDs. Stored in encrypted remote object storage (S3/GCS) with locking. |
