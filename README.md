# Terraform AWS EKS Platform

Production-shaped Terraform for an AWS platform: VPC with private subnets, EKS with managed node
groups, IRSA-ready OIDC, remote state with locking, and environment separation (dev/prod).
This mirrors the patterns I run in production (EKS + Terraform + GitOps).

## Architecture
```
VPC (10.0.0.0/16)
├── Public subnets (ALB, NAT)
├── Private subnets (EKS nodes, 3 AZs)
└── EKS cluster
    ├── Managed node group (autoscaling, spot-ready)
    ├── OIDC provider (IRSA for pods)
    └── Add-ons: vpc-cni, coredns, kube-proxy, EBS CSI
State: S3 (versioned, encrypted) + DynamoDB lock table
```

## Usage
```bash
cd envs/dev
terraform init        # configures S3 backend
terraform plan
terraform apply
aws eks update-kubeconfig --name <cluster> --region ap-south-1
```

## Design decisions
- **Remote state + locking** from day one; state never lives on a laptop
- **Private nodes only**; egress via NAT; control plane endpoint private+public restricted
- **IRSA** so pods get least-privilege AWS roles — no node-wide credentials
- **Modules**: `modules/vpc`, `modules/eks` — environments differ only by variables
- **Cost guardrails**: spot-capable node groups, right-sized defaults, tag-based cost allocation

## What I learned
In production this shape held 99.9% uptime across 20+ applications while cutting AWS cost ~30% —
mostly from right-sizing nodes, spot for stateless workloads, and killing idle resources with tags + budgets.

— Purushottam Borase · github.com/purushottam-borase
