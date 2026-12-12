# 03 – WAF Policy Architecture: Endpoint Tiers and Environments

## 1. Design principle

Avoid a single flat policy that treats static resources, OData writes, batch requests, file uploads, WebSockets and authentication callbacks identically. Segment policies by application path and traffic purpose where the cloud platform supports safe policy association.

The six-tier model below is a conceptual design. Confirm actual SAP paths and routing before implementation.

## 2. Six SAP Fiori traffic tiers

| Tier | Example path | WAF posture | Compensating/application controls |
|---|---|---|---|
| 1. Static UI5/Launchpad | `/sap/bc/ui5_ui5/*`, `/sap/public/*` | Strict generic inspection; normally GET/HEAD; small body limits | Caching, asset integrity, origin protection |
| 2. OData read/write | `/sap/opu/odata/*`, `/sap/opu/odata4/*` | Keep SQLi/XSS; tune confirmed OData syntax; JSON parsing where supported | SSO/session, CSRF, SAP authorization |
| 3. $batch | Service-specific `/$batch` | Permit only required V2 multipart or V4 JSON format; explicit size/oversize policy | Authenticated session, method restriction, rate controls, ICM cap |
| 4. Uploads | Service-specific attachment paths | Business-sized limit; deliberate body-inspection strategy | Authentication, rate limits, MIME/extension validation, malware scanning/VSI |
| 5. Real-time | Often `/sap/bc/apc/*` | Permit required WebSocket handshake; validate proxy support | Authenticated handshake, connection controls |
| 6. Auth/redirects | SAML/OAuth/login callbacks | Strict generic inspection and rate controls; narrowly tune confirmed conflicts | IdP MFA, assertion/token validation, lockout and anomaly monitoring |

Do not copy the example paths blindly. Obtain the endpoint list from SAP and confirm the exact methods and payloads.

## 3. Production vs Non-Production

Separate policies (or clearly separated policy scopes) reduce the risk that test tuning affects Production.

| Control | DEV | SIT/QA | UAT/Pre-Prod | Production |
|---|---|---|---|---|
| Managed rules | Enabled; preview/count for new tuning | Production-like testing | Enforced, production-equivalent | Enforced |
| Custom rules | Controlled developer needs | Integration-specific | Near-production | Approved only |
| IP access | Restricted developer networks | Approved test/integration sources | Business tester networks | Approved corporate/partner paths |
| Rate limits | Test-calibrated | Integration-calibrated | Representative load | Measured business baseline |
| Exclusions | Temporary, reviewed | Narrow and documented | Same as proposed production | Minimal, approved, reviewed |
| Logging | Detailed test evidence | Integration evidence | Release acceptance | Continuous monitoring and alerting |
| Change control | Team process | Test evidence | Release approval | Formal change and rollback |

Non-Production is not a reason to disable WAF protection. UAT and Pre-Production should test the enforcement posture intended for Production.

## 4. Environment policy promotion

1. Create or tune the rule in DEV.
2. Run positive and negative security tests.
3. Capture false-positive evidence.
4. Validate in SIT/QA with integration traffic.
5. Run business workflows in UAT.
6. Compare policy versions and environment-specific values.
7. Obtain SAP application and security approval.
8. Deploy to Production through change control.
9. Monitor blocks and business errors.
10. Roll back if acceptance criteria fail.

Promote policy logic, not environment-specific secrets, IPs, hostnames or thresholds without review.

## 5. IP allowlisting and trusted proxies

Use source-IP restrictions as access controls, not as a replacement for WAF inspection.

Safer pattern:
- Block sources outside approved CIDRs where the application is intended to be private/restricted.
- Let approved sources continue through managed SQLi/XSS, bot and rate controls.
- Identify the actual TCP peer and trusted proxy chain.
- Trust forwarded IP headers only when set/overwritten by known proxies.
- Prevent direct-to-origin access that bypasses the WAF.
- Maintain IPv4 and IPv6 ranges where applicable.
- Automate review of changing SASE egress CIDRs with change control.

A top-priority terminating Allow for corporate IPs can bypass later AWS WAF rules. Review equivalent terminating actions and policy ordering on other platforms.

## 6. Platform design notes

### Azure Application Gateway / Front Door
- Use separate WAF policies and path associations where supported by the deployed architecture.
- Application Gateway path-based policy association can be used to scope policy behaviour to URL path rules.
- Azure exclusion semantics are attribute-based; do not assume a native exclusion is path-scoped inside one policy.
- Front Door custom Allow actions can affect subsequent managed-rule evaluation; verify action semantics.

### AWS WAF
- Use Web ACL rule priorities and managed rule action overrides.
- Use Count and labels for controlled tuning.
- Use scope-down statements to constrain where a managed rule group runs.
- Avoid broad terminating Allow exceptions.

### GCP Cloud Armor
- Use priority and CEL expressions to scope application paths.
- Use preview mode to validate changes.
- Use supported preconfigured WAF sensitivity and field exclusions.
- Ensure tuned rules are followed by general protections for all other paths.

## 7. Production baseline

- Managed SQLi/XSS and relevant protocol protections enabled.
- No broad rule-group bypass for convenience.
- Authentication and authorization enforced at the application.
- CSRF protection retained for state-changing operations.
- Body and upload limits aligned across WAF, proxy and SAP.
- Rate limits based on measured traffic, considering corporate NAT.
- Logging and alerting enabled.
- Exceptions documented, approved and reviewed.
- Direct backend access restricted.
