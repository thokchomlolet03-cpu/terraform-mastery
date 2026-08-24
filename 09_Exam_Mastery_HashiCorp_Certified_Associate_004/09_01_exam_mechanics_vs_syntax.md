# 09.01 Exam Mastery: Deconstructing the Associate (004) Exam 🎯📝

> **"The HashiCorp Certified: Terraform Associate (004) exam does not test syntax memorization. It tests whether you understand operational risk, lifecycle safety, state integrity, and failure recovery in multi-engineer teams."**

---

## 1. The Core Exam Objectives & Architectural Weighting

The official 004 exam is divided into 9 core objectives. Below is the first-principles breakdown of what the exam is truly evaluating:

```
┌────────────────────────────────────────────────────────────────────────┐
│ DOMAIN 1: Understand Infrastructure as Code (IaC) Concepts (10%)       │
│  - Declarative vs Imperative execution models                          │
│  - Idempotency & state reconciliation                                  │
│  - Push vs Pull communication topologies                               │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 2: Understand the Purpose of Terraform (vs others) (10%)        │
│  - Day 0 (Provisioning) vs Day 1 (Config Mgmt) vs Day 2 (Runtime)      │
│  - Multi-cloud abstraction vs single-provider domain                   │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 3: Understand Terraform Basics (15%)                            │
│  - Provider installation, plugin cache, and .terraform.lock.hcl        │
│  - State locking and distributed backends                              │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 4: Use Terraform Outside the Core Workflow (10%)                │
│  - CLI state commands (list, show, mv, rm, pull)                       │
│  - Declarative import {} and moved {} blocks                           │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 5: Interact with Terraform Modules (15%)                        │
│  - Module sources (local, git, registry), scoping, inputs, and outputs │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 6: Use the Core Terraform Workflow (20%)                        │
│  - init -> validate -> plan -> apply -> destroy execution sequence    │
│  - Speculative plans (-out=tfplan) and exit codes                      │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 7: Implement and Maintain State (15%)                           │
│  - Drift detection (-refresh-only), backend storage, sensitive data    │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 8: Read, Generate, and Modify Configuration (15%)               │
│  - Variable precedence, count vs for_each, dynamic blocks, functions   │
│  - Preconditions, postconditions, and check blocks                     │
├────────────────────────────────────────────────────────────────────────┤
│ DOMAIN 9: Understand HCP Terraform Capabilities (10%)                  │
│  - Sentinel / OPA Policy as Code, Workspaces, VCS triggers, OIDC       │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 2. The Mental Model for Answering Exam Questions

When facing an exam question:
1. **Identify the Phase**: Is the question about `init` (downloading binaries/locking), `validate` (offline AST check), `plan` (reading reality + diffing), or `apply` (executing mutating HTTP calls)?
2. **Identify the State Impact**: Will the proposed action cause a `ForceNew` destruction, state lock collision, or drift mismatch?
3. **Eliminate Imperative Shortcuts**: If an answer suggests manually hacking `terraform.tfstate` or SSH-ing into servers to tweak settings, it is almost certainly wrong.
