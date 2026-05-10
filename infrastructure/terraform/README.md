# Infrastructure — Terraform

This directory will hold the Infrastructure-as-Code definitions for VastuSetu's AWS resources.

## Status

**Phase 1 (current):** Module skeletons only. Real resources are NOT yet defined here.

Production Terraform requires AWS account decisions (account IDs, VPC CIDRs, IAM trust policies, KMS key ARNs) that should be made by your DevOps team — I won't fabricate values that look plausible but would result in misconfigured infra.

## Planned modules

| Module | AWS resources |
|---|---|
| `modules/vpc` | VPC, subnets (public/private/data), NAT gateways, route tables |
| `modules/aurora` | Aurora MySQL 8.0 cluster (dev/staging/prod sizes), parameter groups, secrets |
| `modules/ecs-fargate` | ECS cluster, task definitions per gateway, ALB, target groups |
| `modules/ecr` | ECR repositories (one per gateway), lifecycle policies |
| `modules/elasticache` | Redis cluster (single-AZ dev, multi-AZ prod) |
| `modules/msk` | Managed Kafka (Amazon MSK) |
| `modules/opensearch` | Managed OpenSearch domain for property search |
| `modules/s3` | Buckets: kyc-documents (encrypted), property-photos, exports |
| `modules/iam` | Service roles, OIDC providers for GitHub Actions |
| `modules/cloudwatch` | Log groups, metric filters, alarms |
| `modules/secrets` | Secrets Manager entries (Razorpay, APISetu, etc.) |

## Environments

- `envs/dev/`     — single AZ, smallest instances, no MFA delete
- `envs/staging/` — multi-AZ, prod-size instances, full security
- `envs/prod/`    — multi-AZ, large instances, MFA delete on critical buckets, KMS CMK

## Getting started (when DevOps is ready to fill in)

```bash
cd envs/dev
terraform init -backend-config=backend.hcl
terraform plan -var-file=terraform.tfvars
terraform apply
```

State should be stored in S3 with DynamoDB lock table. Each environment gets its own state file.

## What's missing (intentionally)

- Real CIDR blocks, instance types, or AZ choices
- KMS key ARNs (must be created out-of-band first)
- Domain names / Route53 hosted zone IDs
- IAM trust policies for cross-account access
- Cost estimates

These will need to be decided by the DevOps owner before this becomes deployable.
