# Lab 11 — Advanced AWS Networking with Terraform Modules

## Purpose

This lab builds a reusable AWS VPC module and uses it to define separate Dev and QA network environments. It focuses on multi-AZ subnet design, public and private routing, Security Group configuration, Terraform module reuse, importing existing resources, and reviewing infrastructure drift safely.

## Learning objectives

- Build a reusable Terraform module for AWS VPC networking.
- Create public and private subnets across two Availability Zones.
- Understand Internet Gateway routing and private route-table behavior.
- Associate subnets with the intended route tables.
- Define and review Security Group ingress and egress rules.
- Reuse the module for Dev and QA with different CIDR ranges.
- Import existing AWS resources into Terraform state.
- Read a Terraform plan and distinguish in-place updates from replacements and deletions.

## Environment

| Setting | Value |
|---|---|
| Cloud | AWS |
| Region | `us-east-1` |
| IaC | Terraform |
| Provider | `hashicorp/aws ~> 5.0` |
| Environments | Dev and QA |
| Availability Zones | `us-east-1a`, `us-east-1b` |
| NAT Gateway | Not included in the current design |
| EC2 workloads | Not included in the current design |

## Network addressing

| Network | Dev CIDR | QA CIDR |
|---|---|---|
| VPC | `10.10.0.0/16` | `10.20.0.0/16` |
| Public subnet 1 | `10.10.1.0/24` | `10.20.1.0/24` |
| Public subnet 2 | `10.10.2.0/24` | `10.20.2.0/24` |
| Private subnet 1 | `10.10.11.0/24` | `10.20.11.0/24` |
| Private subnet 2 | `10.10.12.0/24` | `10.20.12.0/24` |

## Logical architecture

Each environment uses the same reusable module with different input variables.

```text
                         AWS Region: us-east-1
                    +-----------------------------+
                    |         Dev VPC             |
                    |        10.10.0.0/16         |
                    |                             |
Internet <--------> | Internet Gateway            |
                    |          ^                  |
                    |          |                  |
                    |   Public Route Table        |
                    |   0.0.0.0/0 -> IGW          |
                    |      /          \           |
                    | Public-1      Public-2       |
                    | 10.10.1/24    10.10.2/24     |
                    |                             |
                    |   Private Route Table       |
                    |   VPC-local route only      |
                    |      /          \           |
                    | Private-1     Private-2      |
                    | 10.10.11/24   10.10.12/24    |
                    +-----------------------------+

                    +-----------------------------+
                    |          QA VPC             |
                    |        10.20.0.0/16         |
                    | Same module; QA CIDRs       |
                    +-----------------------------+
```

The private route table has no NAT or Internet Gateway default route. Private subnets therefore do not have outbound Internet access through this design.

## Resource inventory

Each VPC module instance defines:

| Resource | Quantity |
|---|---:|
| VPC | 1 |
| Internet Gateway | 1 |
| Public subnets | 2 |
| Private subnets | 2 |
| Public route table | 1 |
| Private route table | 1 |
| Route-table associations | 4 |
| Security Group | 1 |
| **Total managed resources** | **13** |

The count refers to the module's managed resources for one environment; it excludes the Availability Zone data source.

## Terraform module structure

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

## Routing behavior

### Public route table

The public route table has:

- A VPC-local route for intra-VPC communication.
- A default route `0.0.0.0/0` pointing to the Internet Gateway.
- Associations to both public subnets.

The Dev public subnets have public IPv4 auto-assignment enabled.

### Private route table

The private route table has:

- A VPC-local route.
- Associations to both private subnets.
- No default route to an Internet Gateway or NAT Gateway.

A private subnet does not become Internet-connected merely because it has a route table. Its route table must contain a suitable route, and the network interface, security controls, and return path must also permit the traffic.

## Security Group behavior

The imported Dev Security Group was verified to have:

- Inbound TCP/22 from `127.0.0.1/32`.
- Outbound all protocols to `0.0.0.0/0`.

The loopback source CIDR is intentionally restrictive but is not a practical remote SSH management source. Use only an approved management CIDR if the lab is extended to include remote administration. Review broad egress rules against the intended security policy.

## Dev environment: import instead of duplicate creation

The Dev network resources already existed in the AWS sandbox. They were imported into Terraform state so Terraform could manage the existing infrastructure instead of attempting to create duplicates.

The following 13 resource addresses were imported:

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

Terraform state verification returned these 13 managed resources, plus the Availability Zone data source.

**Import is not apply.** Import registers the existing resource in state and refreshes its attributes. It does not create or modify the AWS resource.

## Post-import plan findings

The Dev post-import `terraform plan` reported:

```text
Plan: 0 to add, 9 to change, 0 to destroy.
```

All nine proposed changes were in-place updates:

1. Add tags to the Internet Gateway.
2. Add tags to the public route table.
3. Add tags to the private route table.
4. Add tags to the Security Group and add a description to its SSH ingress rule.
5. Add tags to public subnet 1.
6. Add tags to public subnet 2.
7. Add tags to private subnet 1.
8. Add tags to private subnet 2.
9. Add tags to the VPC and enable DNS hostnames.

The VPC currently has DNS support enabled and DNS hostnames disabled. The Terraform configuration requests DNS hostnames enabled, so the plan shows `enable_dns_hostnames = false -> true`.

AWS CLI inspection confirmed the SSH ingress source and the all-protocol IPv4 egress rule. The plan did not propose changing the SSH source CIDR or egress permissions.

### Current execution status

The lab was paused after reviewing the plan. **No Terraform apply was run.** The DNS hostname difference has not yet been accepted or changed. The imported Dev resources remain in Terraform state, while the nine proposed in-place changes remain unapplied.

Do not describe the infrastructure as fully reconciled or deployed by Terraform until the DNS decision is made, the plan is reviewed again, and an apply is explicitly approved and verified.

## Recommended next steps

1. Decide whether the Dev VPC should enable DNS hostnames or preserve the current AWS setting.
2. Make the Terraform configuration match the approved desired state.
3. Run `terraform fmt -recursive`, `terraform validate`, and `terraform plan`.
4. Review every proposed action and confirm there are no unintended replacements or deletions.
5. Apply only after explicit approval.
6. Verify the VPC attributes, subnet associations, route tables, and Security Group with AWS CLI.
7. Initialize and validate the QA environment separately.
8. Plan QA independently before creating resources.
9. Keep Terraform state, plan files, credentials, private keys, and sandbox-specific inventory files out of Git.

## Useful commands

Run from the relevant environment directory:

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform state list
terraform plan
```

Read-only AWS verification examples:

```bash
aws ec2 describe-vpc-attribute \
  --vpc-id "$VPC_ID" \
  --attribute enableDnsHostnames

aws ec2 describe-route-tables \
  --filters "Name=vpc-id,Values=$VPC_ID" \
  --output table

aws ec2 describe-security-groups \
  --group-ids "$SG_ID" \
  --output json
```

## Cost and safety considerations

- NAT Gateways are omitted to avoid unnecessary lab cost.
- No EC2 instances are included in the current scope.
- Confirm AWS account and region before running Terraform.
- Do not apply a plan simply because it shows zero additions and zero destructions; inspect all in-place changes.
- Keep the private route table private unless an explicit egress design is added.
- The SSH loopback CIDR is not suitable for normal remote administration.
- Exclude local state, saved plans, credentials, and temporary sandbox resource inventories from Git.

## Related labs

- [Lab 09 — Terraform Fundamentals](https://github.com/maheshi-netlab/network-cloud-devops-labs/tree/main/labs/09-terraform-fundamentals)
- [Lab 10 — Advanced Terraform](https://github.com/maheshi-netlab/network-cloud-devops-labs/tree/main/labs/10-terraform-advanced)
- [Lab 11 README](../README.md)
