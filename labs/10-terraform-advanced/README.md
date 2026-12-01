# Lab 10 – Advanced Terraform

## Overview
Advanced Terraform state management using AWS S3 remote backend.

## Learning Objectives
- Configure S3 remote backend.
- Enable encryption and versioning.
- Migrate local state to S3.
- Understand native S3 state locking.
- Create Dev and QA workspaces.
- Verify independent workspace states.
- Create and validate state backups.
- Inspect historical S3 state versions.

## Environment
| Component | Configuration |
|---|---|
| Cloud | AWS |
| Region | us-east-1 |
| Terraform | 1.17.2 |
| Backend | Amazon S3 |
| Encryption | AES256 |
| Versioning | Enabled |
| Locking | Native S3 lockfile |

## Workspace Results
| Resource | Default | Dev | QA |
|---|---|---|---|
| lab_id | c3qwtqdt | jzgssfqm | ivxqjnbv |
| environment_id | Not created | eofxrn | 4y52r5 |

## Exercises Completed
1. Local Terraform state fundamentals.
2. Secure S3 backend creation.
3. Local-to-remote state migration.
4. Native S3 state locking configuration.
5. Dev and QA workspace creation.
6. Remote workspace state verification.
7. Manual state backups.
8. SHA-256 integrity verification.
9. S3 versioning and historical state inspection.

## Important Commands
- terraform init
- terraform init -migrate-state
- terraform fmt
- terraform validate
- terraform plan
- terraform apply
- terraform state list
- terraform state pull
- terraform workspace list
- terraform workspace show
- terraform workspace select
- terraform output

## Security Best Practices
- Enable S3 versioning and encryption.
- Block public access.
- Use least-privilege IAM permissions.
- Never commit Terraform state files or backups.
- Keep .terraform.lock.hcl in Git.
- Protect credentials and sensitive variables.
- Avoid manual state modifications.
- Use separate cloud accounts or backend configurations for stronger production isolation.

## Completion Checklist
- [x] Local state fundamentals
- [x] Secure S3 backend
- [x] State migration
- [x] Native S3 locking configuration
- [x] Dev and QA workspaces
- [x] Remote state verification
- [x] State backups
- [x] SHA-256 verification
- [x] S3 versioning
- [x] Historical state inspection
- [x] Git security checks

## Cleanup
Do not delete the S3 backend bucket while Terraform still depends on it. Destroy workspace resources and preserve required backups before removing backend infrastructure.
