# Security notes

Terraform state can contain resource IDs, configuration values, and secrets even
when an output is marked `sensitive`. Do not commit `terraform.tfstate`, backup
state, `.terraform/`, generated lab artifacts, or locally built provider binaries.
The root `.gitignore` excludes these files.

The executable labs use the local backend only to make their behavior observable
without cloud credentials. That backend is appropriate for a single-machine lab,
not collaborative or production infrastructure. Use an encrypted remote backend
with locking, access control, backups, and audit logging for real environments.

The GCP example creates a public HTTP endpoint and deliberately creates no SSH
firewall rule unless `ssh_source_ranges` is set to specific trusted CIDRs. Review
your billing account, quotas, enabled APIs, egress, and provider pricing before
applying any cloud configuration.
