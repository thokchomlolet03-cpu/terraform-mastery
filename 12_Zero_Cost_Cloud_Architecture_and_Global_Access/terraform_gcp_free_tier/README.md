# Module 12: GCP Always-Free Tier Terraform Stack ☁️🆓

## 🎯 Architecture Purpose
This directory contains a cost-conscious Terraform example that provisions an `e2-micro` Compute Engine virtual machine, custom VPC network, and firewall rules in an Always-Free-eligible region. It does not guarantee a $0 bill: billing-account eligibility, quotas, egress, IP-address usage, enabled services, and provider pricing still apply.

---

## 🔒 Free-Tier Safeguard Rules Embedded in Code

1. **`machine_type = "e2-micro"`**: Exactly 1 `e2-micro` instance per billing account is free across regions `us-central1`, `us-east1`, or `us-west1`.
2. **`region` validation**: Enforces that only supported free-tier regions can be targeted.
3. **`type = "pd-standard"` & `size = 30`**: Uses Standard Persistent Disk capped at 30 GB (SSD or Balanced disks will incur charges).
4. **`network_tier = "STANDARD"`**: Uses Standard network routing.
5. **No SSH by default**: HTTP is public for the hosting demonstration; an SSH rule is created only when `ssh_source_ranges` contains trusted CIDRs, and `0.0.0.0/0` is rejected.

---

## 🛠️ Usage Instructions

### 1. Initialize
```bash
terraform init
```

### 2. Validate
```bash
terraform validate
```

### 3. Plan & Apply
```bash
terraform plan -var="gcp_project_id=YOUR_PROJECT_ID"
terraform apply -var="gcp_project_id=YOUR_PROJECT_ID"
```

To enable SSH for a trusted network, pass a specific CIDR (never a public-wide
rule):

```bash
terraform apply \
  -var="gcp_project_id=YOUR_PROJECT_ID" \
  -var='ssh_source_ranges=["203.0.113.10/32"]'
```
