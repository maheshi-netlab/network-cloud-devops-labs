# Lab 11 — Advanced AWS Networking with Terraform Modules

## Overview

Build and manage reusable AWS network infrastructure with Terraform. This lab extends the Terraform fundamentals and state-management practices from Labs 09 and 10 by organizing a VPC design into a reusable module and separating configuration for Dev and QA environments.

**Cloud region:** `us-east-1`  
**IaC tool:** Terraform  
**AWS provider:** `hashicorp/aws` `~> 5.0`  
**Deployment model:** Reusable VPC module with environment-specific inputs

## Learning objectives

By completing this lab, you will learn to:

- Design a reusable Terraform module for an AWS VPC.
- Create public and private subnets across multiple Availability Zones.
- Configure an Internet Gateway and public routing.
- Configure private route tables without adding an Internet or NAT default route.
- Associate subnets with the correct route tables.
- Define a Security Group and understand its ingress and egress behavior.
- Reuse the same module for separate Dev and QA environments.
- Import existing AWS resources into Terraform state.
- Reconcile Terraform configuration with real infrastructure using `terraform plan`.
- Review in-place changes and avoid unintended replacement or deletion.

## Architecture

The module is designed to create one VPC per environment.

| Component | Dev | QA |
|---|---|---|
| VPC CIDR | `10.10.0.0/16` | `10.20.0.0/16` |
| Public subnet 1 | `10.10.1.0/24` | `10.20.1.0/24` |
| Public subnet 2 | `10.10.2.0/24` | `10.20.2.0/24` |
| Private subnet 1 | `10.10.11.0/24` | `10.20.11.0/24` |
| Private subnet 2 | `10.10.12.0/24` | `10.20.12.0/24` |
| Availability Zones | `us-east-1a`, `us-east-1b` | `us-east-1a`, `us-east-1b` |

Each VPC contains:

- One VPC.
- Two public subnets and two private subnets.
- One Internet Gateway.
- One public route table with a default route to the Internet Gateway.
- One private route table with the VPC-local route only.
- Four subnet-to-route-table associations.
- One Security Group.

### Routing design

**Public subnets**

The public route table contains the VPC-local route and:

```text
0.0.0.0/0 -> Internet Gateway
```

Public subnet auto-assign public IPv4 mapping is enabled in the Dev environment.

**Private subnets**

The private route table contains the VPC-local route only. No NAT Gateway and no default route to the Internet are configured in this lab version. Private workloads therefore do not receive outbound Internet access through this route table.

### Security Group

The example SSH ingress rule is restricted to `127.0.0.1/32` on TCP/22. This is a deliberately restrictive placeholder and is **not a usable source for ordinary remote SSH administration**. Replace it with an approved management CIDR only when the lab requirements and security policy permit it.

The current Dev Security Group also has an outbound allow-all IPv4 rule (`0.0.0.0/0`). Review egress permissions before using this pattern in a production environment.

## Repository structure

```text
labs/11-advanced-aws-networking/
├── README.md
├── modules/
│   └── vpc/
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── terraform.tfvars.example
│   └── qa/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── terraform.tfvars.example
└── docs/
    └── architecture.md
```

The Dev environment also used a temporary local inventory file named `dev-resource-ids.env` during import. It contains sandbox-specific resource IDs and should not be committed.

## Prerequisites

- AWS sandbox or account with permissions to inspect and manage the required VPC resources.
- AWS CLI configured with credentials for the intended account.
- Terraform installed.
- Git.
- Basic understanding of VPCs, subnets, route tables, and Security Groups.
- An isolated lab account or environment where resource creation and modification are permitted.

Confirm the active AWS identity and region before running Terraform:

```bash
aws sts get-caller-identity
aws configure get region
terraform version
```

Use the intended region consistently:

```bash
export AWS_DEFAULT_REGION=us-east-1
```

## Terraform workflow

Run Terraform from the environment directory, not from the module directory.

### Dev

```bash
cd labs/11-advanced-aws-networking/environments/dev
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

### QA

```bash
cd labs/11-advanced-aws-networking/environments/qa
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

The QA environment is configured as a separate module consumer. Its initialization, validation, and deployment have not been recorded as completed in this lab session.

## Importing existing Dev infrastructure

The Dev VPC resources were created manually in the AWS sandbox before the Terraform import workflow. Rather than creating duplicates, the existing resources were imported into Terraform state.

The imported inventory contains 13 managed resources:

| Resource type | Quantity |
|---|---:|
| VPC | 1 |
| Internet Gateway | 1 |
| Public subnets | 2 |
| Private subnets | 2 |
| Route tables | 2 |
| Route-table associations | 4 |
| Security Group | 1 |
| **Total** | **13** |

The imports covered these Terraform addresses:

```text
module.vpc.aws_vpc.this
module.vpc.aws_internet_gateway.this
module.vpc.aws_subnet.public[0]
module.vpc.aws_subnet.public[1]
module.vpc.aws_subnet.private[0]
module.vpc.aws_subnet.private[1]
module.vpc.aws_route_table.public
module.vpc.aws_route_table.private
module.vpc.aws_route_table_association.public[0]
module.vpc.aws_route_table_association.public[1]
module.vpc.aws_route_table_association.private[0]
module.vpc.aws_route_table_association.private[1]
module.vpc.aws_security_group.this
```

Terraform import records existing infrastructure in state; it does not create or modify the imported AWS resources. Import commands must use the actual IDs from the target environment. Do not copy sandbox IDs from another account.

After import, verify the state:

```bash
terraform state list
```

Then inspect the proposed reconciliation:

```bash
terraform plan
```

## Dev reconciliation result and current status

The imported Dev state was verified with `terraform state list`. The post-import plan completed and reported:

```text
Plan: 0 to add, 9 to change, 0 to destroy.
```

The nine proposed in-place updates were:

- Add the configured tags to the Internet Gateway.
- Add the configured tags to both route tables.
- Add the configured tags to the Security Group and add a description to its SSH rule.
- Add the configured tags to all four subnets.
- Enable DNS hostnames on the VPC (`false -> true`) and add the configured VPC tags.

The plan did not propose creating, replacing, or destroying resources. The existing SSH source CIDR and the Security Group's allow-all IPv4 egress rule were confirmed by AWS CLI inspection.

**Important: the nine in-place changes have not been applied.** The VPC currently reports `enableDnsHostnames = false`, while the Terraform configuration requests `true`. The lab was paused before choosing whether to accept that DNS-hostname change. No `terraform apply` was run.

The current Dev environment is therefore in an **imported and plan-reviewed, but not fully reconciled** state.

## Safety and cost notes

- No NAT Gateway is included in the current design. NAT Gateways incur ongoing hourly and data-processing charges.
- Do not run `terraform apply` until every proposed change has been reviewed.
- A plan showing `0 to destroy` is useful, but still inspect all in-place changes.
- Do not commit Terraform state, saved plan files, credentials, private keys, or sandbox-specific environment files.
- Keep `.tfvars` files containing account-specific or sensitive values out of Git; commit only safe example files.
- The Dev VPC DNS-hostname setting is a known configuration difference and must be deliberately resolved before applying.
- The SSH rule source `127.0.0.1/32` is a placeholder, not a practical remote-management CIDR.
- Check the AWS account, region, and active workspace before every plan or apply.

## Completion checklist

- [x] Reusable VPC module authored.
- [x] Dev environment configuration authored.
- [x] QA environment configuration authored.
- [x] Dev Terraform formatting and validation completed before import.
- [x] Existing Dev VPC imported into Terraform state.
- [x] Existing Dev Internet Gateway imported.
- [x] Four Dev subnets imported.
- [x] Two Dev route tables imported.
- [x] Four route-table associations imported.
- [x] Dev Security Group imported.
- [x] Terraform state verified with 13 managed resources.
- [x] Post-import plan reviewed: zero additions and zero destructions.
- [ ] Decide whether to enable VPC DNS hostnames or preserve the current AWS setting.
- [ ] Reconcile the final Dev plan and apply only after explicit review.
- [ ] Initialize and validate the QA environment.
- [ ] Plan and test QA independently.
- [ ] Perform any required connectivity checks.
- [ ] Review cost and clean up lab infrastructure when finished.

## Learning outcomes

This lab demonstrates an important Infrastructure as Code workflow: when infrastructure already exists, import it into Terraform state, compare actual settings with the desired configuration, understand drift, and only then decide whether to change the infrastructure. Terraform should become the source of truth without accidentally replacing or deleting working resources.

## Related material

- [Repository root](https://github.com/maheshi-netlab/network-cloud-devops-labs)
- [Lab 09 — Terraform Fundamentals](../09-terraform-fundamentals/README.md)
- [Lab 10 — Advanced Terraform](../10-terraform-advanced/README.md)
- [Lab 11 Wiki page source](wiki/Lab-11-Advanced-AWS-Networking.md)
