# SAP Fiori WAF Theory & Troubleshooting Knowledge Base

A practical, theory-first knowledge base for diagnosing and operating Web Application Firewalls protecting SAP Fiori and SAP Gateway workloads on **Azure, AWS and Google Cloud**.

> **Scope and source:** This knowledge base is based on the 12-page *SAP Fiori WAF Knowledge Transfer Guide* supplied for this project, then organized into reusable learning notes and operational runbooks. Cloud limits, rule IDs, CLI syntax, log schemas and product behaviours are version-sensitive. Treat examples as reference patterns, verify them against the deployed SKU/ruleset and current vendor documentation, and test in non-production before production use.

## Learning outcomes

By the end, an engineer should be able to:
- Explain Azure anomaly scoring, AWS terminating rule actions/labels and GCP priority-based evaluation.
- Distinguish inspection window, maximum request-body size, file-upload limit and oversize handling.
- Explain why OData V2/V4, `$filter`, `$batch`, binary uploads, WebSockets and SAML callbacks can trigger false positives.
- Design endpoint-specific WAF policies without broad security bypasses.
- Trace a live HTTP 403 from Chrome DevTools to cloud WAF logs and the SAP backend.
- Propose narrow exceptions with documented compensating controls.
- Operate separate Production and Non-Production WAF policies with change control.

## Contents

| Document | Topics |
|---|---|
| [01 – WAF foundations and decision engines](01-foundations.md) | Request inspection pipeline, Azure/AWS/GCP evaluation models, false-positive theory |
| [02 – SAP Fiori traffic patterns](02-sap-traffic-patterns.md) | UI5, OData, `$filter`, `$batch`, uploads, WebSockets, SAML/SSO |
| [03 – Policy architecture](03-policy-architecture.md) | Six endpoint tiers, Production vs Non-Production, exclusions, IP restrictions |
| [04 – Body size and upload controls](04-body-size-and-uploads.md) | Inspection windows, size enforcement, upload limits, oversize handling |
| [05 – Live 403 troubleshooting runbook](05-live-403-runbook.md) | Browser-to-WAF-to-SAP investigation and decision tree |
| [06 – Cloud logging and correlation](06-logging-and-correlation.md) | AWS Logs Insights/Athena, Azure KQL, GCP Cloud Logging |
| [07 – Exceptions, controls and operations](07-exceptions-and-operations.md) | AWS labels/regex, compensating controls, RACI, change/rollback |
| [Templates](templates/) | Incident record, WAF exception register, test matrix |

## Recommended learning sequence

1. Read 01 and 02 to understand the protocol and application behaviour.
2. Read 03 and 04 to understand policy design and body-size pitfalls.
3. Practise the 403 runbook in 05 using a test request.
4. Use 06 to correlate events in your cloud logging platform.
5. Use 07 and the templates for controlled operational changes.

## Important safety rules

- Never disable an entire SQLi/XSS rule group merely to resolve one false positive.
- Never use a broad top-priority AWS Allow rule for a trusted corporate IP if it would terminate evaluation and bypass later protections.
- Do not trust client-supplied `X-Forwarded-For` without a trusted-proxy design.
- Do not assume that a file-upload allowance means the entire file body is inspected for malware.
- Redact Authorization headers, cookies, SAML assertions, tokens, personal data and sensitive request bodies from tickets and shared HAR files.
- Do not run sample CLI commands against Production without validating the exact resource, rule priority, SKU, API version and current syntax.

## Suggested repository workflow

Work on branch `feature/sap-fiori-waf-knowledge-base`. Review the documents, add sanitized evidence from labs, then open a Pull Request to `main`. Keep real hostnames, IPs, tokens, customer identifiers and production payloads out of this public repository.

## Source document

The supplied PDF is titled *WAF Theory & Operations for SAP Fiori – Knowledge Transfer Guide* (12 pages). This repository is a structured learning companion, not a replacement for current Azure, AWS, GCP or SAP product documentation.
