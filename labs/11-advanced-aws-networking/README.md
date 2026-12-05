# Lab 11 — Advanced AWS Networking with Terraform

## Overview

Build and manage reusable AWS network infrastructure with Terraform. This lab uses one reusable VPC module for separate Dev and QA environments, then connects those VPCs with VPC peering. The peering connection and its four routes are managed from a dedicated Terraform environment.

**Region:** `us-east-1`  
**IaC:** Terraform  
**AWS provider:** `hashicorp/aws ~> 5.0`  
**Terraform version constraint:** `>= 1.5.0`  
**Deployment:** AWS CloudShell, local Terraform state

> **Sandbox note:** The infrastructure described below was deployed in a learning sandbox. Resource IDs are specific to that account and region; do not reuse them in another AWS account.

## Learning objectives

- Build a reusable Terraform module for an AWS VPC.
- Deploy separate Dev and QA networks using environment-specific inputs.
- Create public and private subnets across Availability Zones.
- Configure Internet Gateway routing and private route tables.
- Manage route entries independently with `aws_route` resources.
- Configure Security Group SSH ingress from multiple CIDRs.
- Connect non-overlapping VPCs using VPC peering.
- Manage peering routes in both directions.
- Import existing AWS resources into Terraform state.
- Use `terraform_remote_state` with local state files.
- Reconcile Terraform configuration with deployed infrastructure.
- Keep Terraform state and sensitive files out of Git.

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
│   │   ├── terraform.tfvars.example
│   │   └── .terraform.lock.hcl
│   ├── qa/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   ├── terraform.tfvars.example
│   │   └── .terraform.lock.hcl
│   └── peering/
│       ├── main.tf
│       ├── variables.tf
│       └── .terraform.lock.hcl
└── wiki/
    └── Lab-11-Advanced-AWS-Networking.md
```

Terraform working directories also contain local `.terraform/` data and state/plan files. Those runtime files are intentionally excluded from Git.

## Architecture

### Network allocation

| Component | Dev | QA |
|---|---|---|
| VPC CIDR | `10.10.0.0/16` | `10.20.0.0/16` |
| Public subnet 1 | `10.10.1.0/24` | `10.20.1.0/24` |
| Public subnet 2 | `10.10.2.0/24` | `10.20.2.0/24` |
| Private subnet 1 | `10.10.11.0/24` | `10.20.11.0/24` |
| Private subnet 2 | `10.10.12.0/24` | `10.20.12.0/24` |
| Availability Zones | `us-east-1a`, `us-east-1b` | `us-east-1a`, `us-east-1b` |

The CIDR ranges do not overlap, which is required for this VPC peering design.

### VPC components

Each environment contains:

- One VPC.
- Two public subnets and two private subnets.
- One Internet Gateway.
- One public route table and one private route table.
- Four subnet-to-route-table associations.
- One Security Group.

VPC DNS support is enabled. DNS hostnames are disabled in the deployed configuration.

### Routing design

**Public route table**

- VPC-local route.
- `0.0.0.0/0` routed to the Internet Gateway.
- A standalone `aws_route.public_default` resource manages the default route.

**Private route table**

- VPC-local route only.
- No NAT Gateway and no default Internet route are configured.
- Private workloads do not have outbound Internet access through this route table.

**VPC peering routes**

The peering environment manages one route in each of the four route tables:

| Route table | Destination | Target |
|---|---|---|
| Dev public | `10.20.0.0/16` | VPC peering connection |
| Dev private | `10.20.0.0/16` | VPC peering connection |
| QA public | `10.10.0.0/16` | VPC peering connection |
| QA private | `10.10.0.0/16` | VPC peering connection |

VPC peering is not transitive. This lab does not configure a transit gateway or shared-services routing.

**Route ownership is intentional:** VPC default routes and peering routes are managed as standalone `aws_route` resources. Do not add inline `route` blocks to the same route tables; mixing inline route blocks with standalone route resources can cause Terraform to remove routes managed elsewhere.

### Security Group design

The module accepts a list of SSH source CIDRs:

- Dev management placeholder: `127.0.0.1/32`.
- QA management placeholder: `127.0.0.1/32`.
- Dev also allows SSH from QA VPC CIDR `10.20.0.0/16`.
- QA also allows SSH from Dev VPC CIDR `10.10.0.0/16`.

The loopback CIDR is a placeholder, **not a usable source for remote SSH administration**. Replace it only with an approved management CIDR when permitted by the lab requirements and security policy.

The Security Groups also have an outbound allow-all IPv4 rule (`0.0.0.0/0`). Review egress permissions before using this pattern in production. Security Groups are stateful; network ACLs and host firewalls must also permit the intended traffic.

## Deployed AWS resources

The following IDs were verified in the lab account in `us-east-1`.

### Dev

| Resource | ID / value |
|---|---|
| VPC | `vpc-02d1c833740910042` |
| VPC CIDR | `10.10.0.0/16` |
| Internet Gateway | `igw-0c06873656e135044` |
| Public route table | `rtb-065f02203e9866c0d` |
| Private route table | `rtb-0a3eb2f7f0dbecd3d` |
| Public subnet 1 | `subnet-007b69313f3507179` |
| Public subnet 2 | `subnet-01c4d77859d835a38` |
| Private subnet 1 | `subnet-0664879230060e4ee` |
| Private subnet 2 | `subnet-021de7b8b6c331ea4` |
| Security Group | `sg-0970d3fccbdd828d2` |

### QA

| Resource | ID / value |
|---|---|
| VPC | `vpc-09c04752d014705a7` |
| VPC CIDR | `10.20.0.0/16` |
| Internet Gateway | `igw-0fe1d60c91c53162e` |
| Public route table | `rtb-0f0ebfedb96c581c6` |
| Private route table | `rtb-0a7dfd197d10138b8` |
| Public subnet 1 | `subnet-02a33119056b0cc5f` |
| Public subnet 2 | `subnet-03aec8844cc0b24d6` |
| Private subnet 1 | `subnet-09e3c93a6d1a80654` |
| Private subnet 2 | `subnet-05c8a4990f2104eeb` |
| Security Group | `sg-043a0fd8c86eaa632` |

### Peering

| Resource | ID / value |
|---|---|
| VPC peering connection | `pcx-09193c8ddbdfc9083` |
| State | `active` |
| Requester VPC | Dev — `10.10.0.0/16` |
| Accepter VPC | QA — `10.20.0.0/16` |

The peering connection is managed by `environments/peering` and has Terraform lifecycle protection with `prevent_destroy = true`.

## Prerequisites

- AWS CLI configured with credentials for the intended sandbox/account.
- Terraform installed (the lab used Terraform v1.17.3).
- Git.
- Permissions to inspect and manage VPC, subnet, route table, Internet Gateway, Security Group, and VPC peering resources.
- Basic knowledge of AWS VPC routing and Security Groups.

Confirm the active identity and region before making changes:

```bash
aws sts get-caller-identity
aws configure get region
terraform version
export AWS_DEFAULT_REGION=us-east-1
export AWS_PAGER=""
```

## Terraform workflow

Run Terraform from the relevant environment directory. Review every plan before applying.

### Dev environment

```bash
cd labs/11-advanced-aws-networking/environments/dev
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

Apply only after reviewing the plan and confirming the target account and region:

```bash
terraform apply
```

### QA environment

```bash
cd labs/11-advanced-aws-networking/environments/qa
terraform init
terraform fmt -recursive
terraform validate
terraform plan
```

Apply only after reviewing the plan:

```bash
terraform apply
```

### Peering environment

The peering configuration reads the Dev and QA outputs through local Terraform state:

```hcl
data "terraform_remote_state" "dev" {
  backend = "local"
  config = {
    path = "../dev/terraform.tfstate"
  }
}
```

The QA state is referenced in the same way. Initialize and validate the peering environment after both environment state files exist:

```bash
cd labs/11-advanced-aws-networking/environments/peering
terraform init
terraform validate
terraform plan
```

The Dev and QA state files must be present at the configured paths and must represent the deployed infrastructure. Keep the state files backed up and available when operating the peering environment.

## Importing and reconciling existing resources

This lab included importing resources that had already been created in AWS. Import associates an existing AWS object with a Terraform resource address; it does not create the object.

Useful commands:

```bash
terraform state list
terraform state show <resource-address>
terraform plan
```

The peering connection and its four routes were also imported into the dedicated peering state before Terraform was allowed to manage them. Example import IDs:

```bash
terraform import aws_vpc_peering_connection.dev_to_qa pcx-09193c8ddbdfc9083

terraform import aws_route.dev_public_to_qa 'rtb-065f02203e9866c0d_10.20.0.0/16'
terraform import aws_route.dev_private_to_qa 'rtb-0a3eb2f7f0dbecd3d_10.20.0.0/16'
terraform import aws_route.qa_public_to_dev 'rtb-0f0ebfedb96c581c6_10.10.0.0/16'
terraform import aws_route.qa_private_to_dev 'rtb-0a7dfd197d10138b8_10.10.0.0/16'
```

These IDs are for this lab deployment only. Use the IDs from the target account when repeating the exercise.

## Validation and troubleshooting

### Verify VPCs and subnets

```bash
aws ec2 describe-vpcs --filters Name=tag:Project,Values=Lab-11
aws ec2 describe-subnets --filters Name=vpc-id,Values=<vpc-id>
```

### Verify peering state

```bash
aws ec2 describe-vpc-peering-connections \
  --vpc-peering-connection-ids pcx-09193c8ddbdfc9083
```

Confirm the peering status is `active`.

### Verify all four route tables

```bash
aws ec2 describe-route-tables \
  --route-table-ids \
  rtb-065f02203e9866c0d \
  rtb-0a3eb2f7f0dbecd3d \
  rtb-0f0ebfedb96c581c6 \
  rtb-0a7dfd197d10138b8 \
  --query 'RouteTables[*].[RouteTableId,Routes[*].[DestinationCidrBlock,GatewayId,VpcPeeringConnectionId,State]]' \
  --output json
```

Check that each peering route has the correct remote VPC CIDR, the expected peering connection ID, and state `active`. Also verify that public default routes target the appropriate Internet Gateway.

### Verify SSH ingress rules

```bash
aws ec2 describe-security-group-rules \
  --filters Name=group-id,Values=sg-0970d3fccbdd828d2,sg-043a0fd8c86eaa632 \
  --query 'SecurityGroupRules[?IsEgress==`false`].[GroupId,IpProtocol,FromPort,ToPort,CidrIpv4,SecurityGroupRuleId]' \
  --output table
```

Confirm TCP/22 is permitted from the opposite VPC CIDR on each Security Group. The loopback placeholder is not a real remote management source.

### Terraform drift checks

Run `terraform plan` independently in Dev, QA, and peering directories. A clean plan should report:

```text
No changes. Your infrastructure matches the configuration.
```

Do not assume a successful `terraform validate` means the deployed AWS resources match the configuration; use `terraform plan` and AWS CLI inspection as well.

## Sandbox limitations and test status

The infrastructure deployment and Terraform reconciliation completed, but the sandbox IAM policy prevented two additional exercises:

1. **EC2 connectivity test:** no EC2 instances were launched. The current IAM identity's `ec2:RunInstances` permission was evaluated as `implicitDeny`. Therefore, end-to-end SSH connectivity between Dev and QA has **not** been tested.
2. **Remote S3 backend:** the sandbox identity cannot create/configure the S3 bucket or write Terraform state objects. The S3 permissions required for backend setup were evaluated as `implicitDeny`. Remote state was not configured.

The lab uses local Terraform state. The CloudShell filesystem is not durable storage; retain secure backups outside the ephemeral session before ending it. Never commit state files to Git.

To complete those exercises, use an approved account with EC2 launch permissions and an administrator-provisioned S3 backend (including versioning, encryption, and public-access blocking).

## Security, state, and cost notes

- Do not commit `terraform.tfstate`, `terraform.tfstate.backup`, saved plan files, `.tfvars` files containing account-specific values, credentials, or private keys.
- Commit `.terraform.lock.hcl` so provider selections remain reproducible.
- Local state files are required by the peering environment's `terraform_remote_state` data sources. Do not delete or move them while using that configuration.
- The peering connection has `prevent_destroy`; removing it requires deliberate lifecycle/configuration handling. Review dependencies and routes before any teardown.
- No NAT Gateway or EC2 instances were created in this exercise. Review AWS pricing before adding billable resources.
- The loopback SSH source is a placeholder. Do not expose SSH to `0.0.0.0/0`.
- Verify account, region, state path, and Terraform plan before every apply or destroy.

## Completion checklist

- [x] Reusable VPC module created.
- [x] Dev VPC deployed and verified.
- [x] QA VPC deployed and verified.
- [x] Public and private subnets created in two Availability Zones per VPC.
- [x] Internet Gateways and route tables created.
- [x] Public default routes managed as standalone Terraform resources.
- [x] Security Groups configured with management and peer SSH CIDRs.
- [x] Dev-to-QA VPC peering connection created and active.
- [x] Four peering routes created and verified active.
- [x] Existing peering connection and routes imported into Terraform state.
- [x] Dev, QA, and peering Terraform configurations validated.
- [x] Dev, QA, and peering plans verified with no changes after reconciliation.
- [x] Terraform state files excluded from Git.
- [x] Lab changes committed and pushed to GitHub.
- [ ] Launch test EC2 instances and verify end-to-end connectivity (blocked by sandbox IAM).
- [ ] Configure and test an S3 remote backend (blocked by sandbox IAM).
- [ ] Replace the loopback SSH placeholder with an approved management CIDR if remote administration is required.
- [ ] Perform any additional application-level connectivity tests.

## Learning outcomes

This lab demonstrates how to structure reusable Terraform modules, deploy isolated environments, connect VPCs, import pre-existing infrastructure, and avoid conflicting route ownership. It also highlights why state management, IAM boundaries, route validation, and security-group scope matter in real cloud-network operations.

## Related material

- [Repository root](https://github.com/maheshi-netlab/network-cloud-devops-labs)
- [Lab 09 — Terraform Fundamentals](../09-terraform-fundamentals/README.md)
- [Lab 10 — Advanced Terraform](../10-terraform-advanced/README.md)
- [Lab 11 Wiki page source](wiki/Lab-11-Advanced-AWS-Networking.md)
