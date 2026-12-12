# Network, Cloud & DevOps Engineering Labs

A hands-on learning repository for building practical skills in **network engineering, network security, cloud networking, DevOps, and automation**.

The labs use networking and security scenarios to develop skills progressively—from Linux, Git, and Bash to JSON, Python, REST APIs, API-driven security automation, Infrastructure as Code, and cloud automation.

## Learning goals

- Automate network and security tasks with Bash and Python.
- Work with JSON and YAML configuration data.
- Understand and consume REST APIs using curl and Python Requests.
- Analyze firewall policies and validate IP addresses and CIDR networks.
- Generate security reports and application logs.
- Test automation code with Python unit tests.
- Build repeatable infrastructure with Terraform.
- Use Git, GitHub, and GitHub Actions for source control and CI/CD.
- Develop practical AWS, Microsoft Azure, and Google Cloud (GCP) networking and security skills.
- Apply testing, troubleshooting, and DevSecOps practices.

## Learning roadmap

Lab status reflects work completed and verified through **Lab 11**. Future topics are planned learning milestones.

| Lab | Focus | Status |
|---|---|---|
| 01 | Linux and Git fundamentals | Completed |
| 02 | Advanced Git and GitHub: branches, pull requests, reviews, and merge conflicts | Completed |
| 03 | GitHub Actions and CI/CD fundamentals | Completed |
| 04 | Bash automation, ShellCheck, and script quality | Completed |
| 05 | JSON fundamentals and firewall service validation | Completed |
| 06 | Python fundamentals and firewall configuration validation | Completed |
| 07 | REST API fundamentals, HTTP methods, headers, status codes, and authentication concepts | Completed |
| 08 | Python REST API security automation, firewall policy analysis, reporting, logging, unit testing, and CI integration | Completed |
| 09 | Terraform fundamentals, AWS networking, reusable modules, and state migration | Completed |
| 10 | Advanced Terraform: remote state, S3 backend, state locking, workspaces, and state recovery | Completed |
| 11 | Advanced AWS networking: reusable VPC modules, Dev/QA environments, VPC peering, and route management | Completed |
| 12 | AWS Transit Gateway with Terraform: hub-and-spoke networking and centralized routing | Next |
| 13 | Advanced CI/CD and infrastructure automation | Planned |
| 14 | Docker and Kubernetes | Planned |
| 15 | Ansible automation | Planned |
| 16 | DevSecOps, monitoring, and security validation | Planned |
| 17 | Network and cloud security automation capstone | Planned |

## Lab progress

### Lab 01 — Linux and Git fundamentals

**Topics**
- Linux commands and filesystem navigation.
- Git configuration and repository workflow.
- Bash scripting.
- Network configuration validation.

**Practical work:** Created a Bash script to validate required network configuration values, including DNS resolvers and SSH management settings.

### Lab 02 — Advanced Git and GitHub

**Topics**
- Feature branches and branching workflows.
- Pull requests and code reviews.
- Merge and conflict resolution.
- GitHub Wiki documentation.

**Practical work:** Practiced collaborative firewall configuration changes, resolved a simulated merge conflict while preserving the intended configuration, and documented the resolution.

### Lab 03 — GitHub Actions and CI/CD

**Topics**
- Workflow triggers for pushes and pull requests.
- GitHub-hosted runners.
- Checkout and script execution steps.
- Exit codes and automated validation.
- CI failure analysis and recovery.

**Practical work:** Added a GitHub Actions workflow to run the network configuration validation script. Tested both successful and intentionally failing configurations, then restored a passing configuration.

### Lab 04 — Bash automation and ShellCheck

**Topics**
- Bash scripting and validation logic.
- ShellCheck static analysis.
- Bash syntax checking with `bash -n`.
- Relative path handling.
- Positive and negative testing.

**Practical work:** Improved the network validation script so it locates its configuration file relative to the script rather than depending on the current working directory. Tested it from the repository and from `/tmp`.

### Lab 05 — JSON fundamentals

**Topics**
- JSON objects, arrays, strings, numbers, and Boolean values.
- Reading JSON with Python's `json` module.
- Accessing nested configuration values.
- Validating required firewall services.

**Practical work:** Created a JSON firewall configuration and Python scripts to read configuration data and validate required services such as SSH, HTTPS, and DNS.

### Lab 06 — Python fundamentals

**Topics**
- Python variables and data types.
- Conditional statements and loops.
- Functions and reusable code.
- Exception handling.
- JSON file processing.
- IP address validation with Python's `ipaddress` module.

**Practical work:** Built a firewall configuration validator that checks required fields, management IP addresses, and required services. Tested valid and invalid configurations, missing files, and malformed JSON.

### Lab 07 — REST API fundamentals

**Topics**
- REST API concepts and HTTP request/response flow.
- HTTP methods: GET, POST, PUT, PATCH, and DELETE.
- HTTP status codes, including 200, 201, and 404.
- HTTP headers, including Accept and Content-Type.
- Python Requests basics.
- Bearer token authentication concepts.
- API response parsing and error handling.

**Practical work:** Used curl and Python Requests with the JSONPlaceholder test API to retrieve and inspect JSON responses, send simulated API operations, and handle HTTP status codes.

### Lab 08 — Python REST API automation for network security

**Topics**
- Python Requests and REST API integration.
- Custom HTTP headers and authentication header construction.
- JSON response inspection and validation.
- Firewall policy analysis using local JSON data.
- Management IP and source/destination CIDR validation.
- Detection of enabled Telnet allow rules.
- Security report generation.
- Python logging and exception handling.
- Unit testing with `unittest`.
- GitHub Actions integration.

**Practical work:** Built an integrated security analyzer that checks connectivity to a test API, reads mock firewall policies from JSON, classifies policy findings, and generates reports and logs. Added unit tests and extended the GitHub Actions workflow to run the Python tests.

**Architecture note:** The API connectivity check uses JSONPlaceholder, and firewall policies are read from a local mock JSON file. This lab is not a live Palo Alto firewall API integration. The Bearer token example demonstrates request-header construction; JSONPlaceholder does not enforce token authentication.

**Verification:** Three firewall analyzer unit tests passed locally. The GitHub Actions run for commit `45d4dc0` completed successfully, including the network configuration validation and Python unit tests. The run displayed a Node.js 20 deprecation warning for the action versions in use; it did not fail the workflow.

### Lab 09 — Terraform fundamentals and AWS network infrastructure

**Topics**
- Terraform purpose, workflow, and HCL configuration.
- AWS provider configuration and version constraints.
- Input variables, local values, outputs, and resource dependencies.
- Terraform plan, apply, state inspection, and validation.
- AWS VPC, public/private subnets, internet gateway, route tables, routes, and associations.
- EC2 deployment and security group rules.
- Reusable Terraform modules and module inputs/outputs.
- Terraform state migration using `moved` blocks.
- Safe infrastructure cleanup using a saved destroy plan.

**Practical work:** Deployed a network lab in AWS `us-east-1` with a VPC (`10.10.0.0/16`), public and private subnets, an internet gateway, route tables, a security group, and an EC2 instance. Refactored the network resources into a reusable `modules/network` module while preserving existing infrastructure and state addresses with `moved` blocks.

**Validation:** Ran `terraform init`, `terraform validate`, and `terraform plan`. The module migration completed with zero resources added, changed, or destroyed, and a subsequent plan reported no changes.

**Cleanup:** Created and reviewed a saved `terraform plan -destroy` plan before applying it. Terraform reported **11 resources destroyed**. Final verification confirmed an empty Terraform state, the EC2 instance in the `terminated` state, and the VPC no longer existing. The Terraform source code remains in GitHub; state files, local variable files, and plan files are excluded from version control.

**Repository source:** [Lab 09 — Terraform fundamentals](https://github.com/maheshi-netlab/network-cloud-devops-labs/tree/main/labs/09-terraform-fundamentals)

### Lab 10 — Advanced Terraform: remote state and workspaces

**Topics**
- Remote Terraform state using an Amazon S3 backend.
- S3 bucket versioning, server-side encryption, and public-access blocking.
- Native S3 state locking with `use_lockfile = true`.
- Migration from local state to remote state.
- Terraform workspaces for separate state instances.
- State backup, historical version retrieval, and recovery concepts.
- Git hygiene for Terraform state, lockfiles, and local backup artifacts.

**Practical work:** Created a dedicated S3 state bucket in AWS `us-east-1`, enabled versioning and AES256 encryption, blocked public access, and migrated the existing local Terraform state to S3. Configured native S3 lockfile support and created `dev` and `qa` workspaces with separate generated environment identifiers.

**Validation:** Verified workspace-specific resources and outputs, inspected the S3 objects for the default, dev, and qa states, downloaded workspace state backups, and retrieved an earlier version of the QA state without overwriting the live state. Native S3 locking was configured, although a concurrent lock-conflict scenario was not conclusively demonstrated.

**Security notes:** Terraform state and local state backups are excluded from Git. The S3 backend bucket is specific to the temporary lab environment and should not be reused in another sandbox. The lab source uses a partial backend configuration so learners can supply their own bucket during backend initialization.

**Repository source:** [Lab 10 — Advanced Terraform](https://github.com/maheshi-netlab/network-cloud-devops-labs/tree/main/labs/10-terraform-advanced)

### Lab 11 — Advanced AWS networking with Terraform modules and VPC peering

**Topics**
- Reusable Terraform VPC module consumed by separate Dev and QA environments.
- Public/private subnet design across two Availability Zones.
- Internet Gateway routing and separate route-table management.
- SSH Security Group ingress from management placeholder and peer VPC CIDRs.
- VPC peering between non-overlapping Dev (`10.10.0.0/16`) and QA (`10.20.0.0/16`) networks.
- Four cross-VPC routes covering both public and private route tables.
- Importing existing peering resources into a dedicated Terraform state.
- Local `terraform_remote_state` references between Dev, QA, and peering environments.
- Git hygiene, provider lockfiles, plan review, and infrastructure reconciliation.

**Practical work:** Deployed and verified the Dev and QA VPCs in AWS `us-east-1`, then created active VPC peering connection `pcx-09193c8ddbdfc9083`. Added and verified routes in both directions in all four route tables. Updated the VPC module to manage the public default route as a standalone `aws_route` resource, avoiding conflicts between inline route blocks and separately managed peering routes. Updated the module to accept multiple SSH source CIDRs.

**Terraform validation:** Dev, QA, and peering configurations were initialized and validated. Existing peering connection and four peering routes were imported into the dedicated peering state. The public default routes were also imported into their Dev and QA states after route ownership was refactored. Final Terraform plans for Dev, QA, and peering reported no changes.

**AWS verification:** AWS CLI confirmed the Dev and QA VPCs, subnets, Internet Gateways, route tables, Security Groups, active peering connection, four active peering routes, and expected TCP/22 peer-CIDR ingress rules.

**Sandbox limitations:** EC2 instance launch was blocked by the sandbox IAM policy, so end-to-end SSH connectivity was not tested. S3 bucket creation and state writes were also blocked, so this lab uses local Terraform state rather than a remote S3 backend. Local state backups were kept outside the Git repository; CloudShell storage is ephemeral and should not be treated as durable backup.

**Security note:** `127.0.0.1/32` remains a deliberately restrictive management placeholder and is not a usable remote SSH source. Replace it only with an approved management CIDR where authorized. No EC2 instances or NAT Gateways were launched in this lab.

**Documentation:** [Lab 11 — Advanced AWS Networking](https://github.com/maheshi-netlab/network-cloud-devops-labs/blob/main/labs/11-advanced-aws-networking/README.md)

**Repository milestone:** Lab 11 code and documentation were committed and pushed. The Lab 11 README and repository home page reflect the verified deployment and the remaining sandbox-restricted tests.



### SAP Fiori WAF Theory & Troubleshooting Knowledge Base

A theory-first operational knowledge base for protecting SAP Fiori / SAP Gateway workloads with Azure WAF, AWS WAF and Google Cloud Armor. Covers WAF decision engines, OData and Fiori traffic patterns, policy tiers, body-size and upload handling, Production vs Non-Production, live 403 troubleshooting, cloud log queries, scoped exceptions and compensating controls.

**Documentation:** [SAP Fiori WAF Knowledge Base](labs/sap-fiori-waf/README.md)

## Repository layout

The repository includes the following lab and automation assets (not every file is shown):

```text
network-cloud-devops-labs/
├── .github/
│   └── workflows/
│       └── network-security-validation.yml
├── config/
│   └── network.conf
├── scripts/
│   └── validate_network_config.sh
├── labs/
│   ├── 02-advanced-git/
│   ├── 05-json-fundamentals/
│   ├── 06-python-fundamentals/
│   ├── 08-python-rest-api-automation/
│   ├── 09-terraform-fundamentals/
│       ├── modules/
│       │   └── network/
│       │       ├── main.tf
│       │       ├── variables.tf
│       │       ├── outputs.tf
│       │       ├── subnets.tf
│       │       ├── internet-gateway.tf
│       │       ├── route-tables.tf
│       │       └── route-associations.tf
│       ├── ec2.tf
│       ├── locals.tf
│       ├── main.tf
│       ├── moved.tf
│       ├── outputs.tf
│       ├── providers.tf
│       ├── security-groups.tf
│       └── variables.tf
│   └── 10-terraform-advanced/
│       ├── backend.tf
│       ├── main.tf
│       └── README.md
└── README.md
```

Terraform working directories, state files, local `.tfvars` files, and saved plan files are excluded from Git by `.gitignore`.

## Technology areas

| Area | Tools and concepts |
|---|---|
| Operating systems | Linux, openSUSE, Windows |
| Scripting and programming | Bash, Python |
| Data formats | JSON, YAML |
| Version control | Git, GitHub |
| CI/CD | GitHub Actions |
| API tooling | curl, Python Requests, REST APIs, Postman concepts |
| Network validation | IP addresses, CIDR networks, firewall policy checks |
| Testing and quality | ShellCheck, bash syntax checks, Python unittest |
| Reporting and observability | Python logging, text reports |
| Infrastructure as Code | Terraform, HCL, modules, state |
| Cloud | AWS, Microsoft Azure, Google Cloud Platform (GCP) |
| Containers and orchestration | Docker, Kubernetes |
| Configuration management | Ansible |
| Security | Network security, cloud security, DevSecOps |

## How each lab is practiced

Each exercise follows a repeatable learning cycle:

1. Understand the concept.
2. Perform one hands-on task.
3. Validate the result.
4. Troubleshoot errors and understand the cause.
5. Document the outcome.
6. Commit and push completed work to GitHub.
7. Verify automated checks when a CI workflow applies.

**Practice environments**
- Windows with Visual Studio Code.
- Linux using KodeKloud sandbox environments.
- AWS CloudShell for AWS and Terraform exercises.
- Google Cloud Platform (GCP) and Microsoft Azure environments for multi-cloud networking labs when available.
- GitHub repository and GitHub Actions.

The learning pace is intentionally incremental: one concept and exercise at a time, with validation before moving forward.

## Next milestone — Lab 12: AWS Transit Gateway with Terraform

Lab 12 will extend the Dev/QA VPC networking from Lab 11 into a hub-and-spoke design. The objective is to understand centralized connectivity between multiple VPCs and how Transit Gateway route tables control traffic between attachments.

Planned topics include:

- Transit Gateway concepts, attachments, and the hub-and-spoke model.
- Attach Dev, QA, and a Shared Services VPC to a Transit Gateway.
- Understand Transit Gateway route-table associations and propagation.
- Configure routes for controlled inter-VPC communication.
- Compare VPC peering with Transit Gateway, including scalability and transitivity.
- Trace packet flow and troubleshoot missing routes, attachment states, and security rules.
- Build the infrastructure with reusable Terraform resources and validate plans before applying.

The lab will be subject to the permissions and resource availability of the selected AWS sandbox. Do not assume Transit Gateway creation is permitted until IAM access is verified.

## Capstone direction

**Cloud Network Security Automation and Troubleshooting Assistant**

The planned capstone will bring together Python, JSON, REST APIs, Bash, cloud networking, and security automation. Possible capabilities include:

- Parsing network and security diagnostic outputs.
- Validating DNS and connectivity configuration.
- Organizing routing, firewall, and VPN troubleshooting evidence.
- Integrating with supported cloud and security platform APIs.
- Producing structured troubleshooting reports.
- Running automated checks through CI/CD pipelines.

## Repository

[GitHub — maheshi-netlab/network-cloud-devops-labs](https://github.com/maheshi-netlab/network-cloud-devops-labs)

[Lab 08 — Python REST API Automation](https://github.com/maheshi-netlab/network-cloud-devops-labs/tree/main/labs/08-python-rest-api-automation)

[Lab 09 — Terraform Fundamentals](https://github.com/maheshi-netlab/network-cloud-devops-labs/tree/main/labs/09-terraform-fundamentals)

[Lab 10 — Advanced Terraform](https://github.com/maheshi-netlab/network-cloud-devops-labs/tree/main/labs/10-terraform-advanced)

---

*Learning by building, testing, troubleshooting, documenting, and continuously improving practical engineering skills.*
