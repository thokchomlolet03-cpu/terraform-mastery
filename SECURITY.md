# Security notes

Terraform state can contain resource IDs, configuration values, and secrets even
when an output is marked `sensitive`. Do not commit `terraform.tfstate`, backup
state, `.terraform/`, generated lab artifacts, or locally built provider binaries.
The root `.gitignore` excludes these files.

The executable labs use the local backend only to make their behavior observable
without cloud credentials. That backend is appropriate for a single-machine lab,
not collaborative or production infrastructure. Use an encrypted remote backend
with locking, access control, backups, and audit logging for real environments.

The GCP example creates no external IPv4 address and no ingress firewall rules by
default. Public IPv4 and HTTP are explicit opt-ins; SSH rejects `0.0.0.0/0`.
External IPv4, transfer, attached services, quotas, and provider pricing can still
produce charges. `make validate` uses provider mocks and never performs a cloud
apply. Review current official pricing, billing eligibility, the complete plan,
identity, monitoring, and cleanup before any independently authorized apply.
