# 07 – Exceptions, Compensating Controls and WAF Operations

## 1. Exclusion hierarchy

Use the narrowest exception that resolves a proven false positive.

1. Disable a rule globally – broadest and highest risk.
2. Disable a rule for a URI/path scope.
3. Exclude a specific request variable for a specific rule.
4. Exclude a specific variable for a specific rule on a specific path – preferred where supported.

Not all cloud WAFs support the same exclusion scope. Use platform-native mechanisms and document any workaround.

## 2. Platform-specific exclusion concepts

### Azure
The supplied guide describes exclusions based on request attributes such as headers, cookies, query arguments and body arguments, with supported operators and scopes. It notes that native exclusions are not inherently path-scoped inside a single policy. Application Gateway path-based WAF policy associations may provide path-level separation. Verify exact SKU and policy association support.

### AWS
Managed rule groups do not provide the same native field-level exclusion model described for Azure. A common controlled pattern is:
1. Override a noisy managed rule to Count.
2. Confirm the rule's label and match behaviour.
3. Add a later custom rule using label plus strict URI/other conditions.
4. Block the labeled request unless it matches the narrowly approved exception.
5. Ensure requests outside the exception retain appropriate protection.

AWS regex syntax is constrained. The supplied guide describes a Rust/RE2-style subset and recommends path normalization/URL decoding transformations. Verify current WAF regex support and WCU implications. Avoid assuming lookarounds or backreferences are supported.

### GCP
Cloud Armor CEL expressions can scope rules by request path and supported request fields. Preconfigured WAF expressions support sensitivity and rule opt-outs/exclusions where available. Because evaluation is priority-based, ensure a tuned rule is followed by general protections for other paths.

## 3. Why broad Allow rules are dangerous

A terminating Allow can stop later rules from evaluating. In AWS WAF, a top-priority corporate-IP Allow may bypass later managed SQLi/XSS, bot and rate controls. Prefer a non-terminating access restriction pattern: block unapproved sources and let approved sources continue through managed inspection.

## 4. Compensating controls

Every exception or relaxed inspection setting removes some detection coverage. Record what replaces it.

| Exception scenario | Potential compensating controls |
|---|---|
| OData query field excluded from one SQLi rule | Other managed rules, SAP input validation, Gateway authorization, CSRF |
| Multipart batch parser tuning | Authenticated session, method restriction, request-size cap, rate controls |
| Large binary upload / reduced deep inspection | Authentication, upload size cap, MIME/extension validation, SAP VSI or approved malware scanning, storage controls |
| SAML callback field exclusion | IdP MFA, SAP SP signature/issuer/audience/validity checks, rate limits, anomaly alerts |
| Corporate IP access | Managed inspection retained, source validation, origin restriction, identity authorization |

Compensating controls must be real, configured and tested—not merely listed in a change ticket.

## 5. Exception approval process

1. WAF engineer captures rule ID, matched field/value and request evidence.
2. SAP application owner confirms business legitimacy.
3. SAP Basis/ABAP/UI5 team validates protocol and backend behaviour.
4. Security owner reviews residual risk and compensating controls.
5. Change owner implements the approved exception.
6. QA/UAT performs positive and negative tests.
7. Operations monitors after deployment.
8. Exception is reviewed or removed by its expiry date.

## 6. Exception register template

Use `templates/waf-exception-register.csv`. Required fields include:
- Environment and application.
- URI/path and method.
- Cloud policy/Web ACL and ruleset version.
- Rule ID/name and matched field.
- Business justification and evidence reference.
- Exact exclusion scope.
- Compensating controls.
- Application owner and security approver.
- Change ID, implementation date and expiry/review date.
- Test results and rollback method.

## 7. Production operations checklist

### Architecture
- [ ] Production and Non-Production policy scopes separated.
- [ ] SAP endpoint inventory maintained.
- [ ] TLS termination and trusted proxy chain documented.
- [ ] Direct origin access restricted.

### Security
- [ ] Relevant managed protections enabled.
- [ ] Production enforcement mode verified.
- [ ] IP allowlists reviewed and IPv4/IPv6 considered.
- [ ] Rate limits based on measured traffic and NAT effects.
- [ ] Upload and body limits aligned with SAP.

### False-positive management
- [ ] Exact rule and matched field identified.
- [ ] Application owner confirms request legitimacy.
- [ ] Narrowest supported exception selected.
- [ ] Compensating controls verified.
- [ ] Approval and expiry/review date recorded.

### Operations
- [ ] WAF logs and alerts enabled.
- [ ] Policy changes audited.
- [ ] Configuration stored as code where practical.
- [ ] Rollback tested and documented.
- [ ] UAT regression evidence retained.

## 8. Change and rollback plan

Before a Production change:
- Export/record current policy configuration.
- Record exact resource, policy and rule identifiers.
- Capture current policy version/ETag/lock token where relevant.
- Define success criteria and monitoring window.
- Obtain application and security approval.
- Prepare a tested rollback to the previous configuration.

After change:
- Test the intended business transaction.
- Test unrelated Fiori functions.
- Test negative security cases.
- Verify WAF logs and SAP backend evidence.
- Revert if security controls or business functionality behave unexpectedly.

## 9. Responsibility model

| Activity | Primary owner |
|---|---|
| WAF rule identification | Cloud/WAF security |
| Request/business legitimacy | SAP application owner |
| Gateway, ICM, Web Dispatcher | SAP Basis |
| Custom UI5/OData logic | ABAP/UI5 development |
| NAT, proxy, DNS and routing | Network team |
| Risk acceptance | Customer security owner |
| Policy implementation | WAF operations |
| Regression testing | SAP QA/UAT |
| Incident coordination | SOC/operations |

The exact accountability must be confirmed in the organization's RACI and service contract.
