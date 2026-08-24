# 06.04 Implicit vs. Explicit Dependencies (`depends_on`) ⛓️🔗

> **"Overusing `depends_on` serializes your execution graph, destroys parallelism, and slows down your pipeline. Master when it is strictly necessary vs when attribute interpolation is superior."**

---

## 1. Implicit Dependencies (The Golden Standard)

Terraform Core automatically detects dependencies whenever one resource references an exported attribute of another:

```hcl
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public" {
  # IMPLICIT DEPENDENCY CREATED HERE:
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"
}
```

- Core parses `aws_vpc.main.id` and creates a directed edge in the DAG: `aws_subnet.public` $\rightarrow$ `aws_vpc.main`.
- You **NEVER** need to write `depends_on = [aws_vpc.main]` when an attribute reference is already present.

---

## 2. When `depends_on` is Strictly Required (Hidden Side-Effects)

`depends_on` should only be used when a resource depends on a side-effect or asynchronous state that has **no direct attribute reference in HCL**.

### Real-World Production Example: IAM Role Policy Attachments
An Amazon EKS Cluster requires an IAM Role with the `AmazonEKSClusterPolicy` attached.

```hcl
resource "aws_iam_role" "eks_cluster_role" {
  name = "prod-eks-cluster-role"
  assume_role_policy = data.aws_iam_policy_document.eks_assume.json
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster_role.name
}

resource "aws_eks_cluster" "cluster" {
  name     = "prod-eks-cluster"
  role_arn = aws_iam_role.eks_cluster_role.arn # Only references the Role, NOT the attachment!

  vpc_config {
    subnet_ids = aws_subnet.public[*].id
  }

  # MANDATORY EXPLICIT DEPENDENCY:
  # Without this, AWS EKS API calls fail with "AccessDenied" because the policy attachment
  # was not completed before EKS cluster provisioning was triggered!
  depends_on = [
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]
}
```

```mermaid
flowchart TD
    Role["aws_iam_role.eks_cluster_role"]
    Attachment["aws_iam_role_policy_attachment.eks_cluster_policy"]
    EKS["aws_eks_cluster.cluster"]

    Attachment -->|references role.name| Role
    EKS -->|references role.arn| Role
    EKS -.->|depends_on (Explicit Edge)| Attachment
```

---

## 3. Destruction Ordering Mechanics

Terraform uses the DAG in **reverse topological order** during `terraform destroy`:
- A parent resource is never destroyed while child resources depending on it still exist.
- When `depends_on = [A]` is declared on resource `B`, during destruction `B` is guaranteed to be deleted **before** `A` is torn down.
