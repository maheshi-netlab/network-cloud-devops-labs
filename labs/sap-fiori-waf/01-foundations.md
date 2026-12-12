# 01 – WAF Foundations and Decision Engines

## 1. What a WAF does

A Web Application Firewall evaluates HTTP(S) requests against protocol checks, managed attack signatures and customer-defined rules. Depending on the architecture, TLS is terminated at the WAF or an associated edge/load-balancing component so the HTTP request can be inspected.

A simplified request path:

```text
Browser
  |
  | HTTPS
  v
TLS termination / WAF
  |
  +--> Normalize and parse URL, headers, cookies, query and supported body formats
  |
  +--> Evaluate managed signatures and custom policy
  |
  +--> ALLOW / BLOCK / CHALLENGE / other configured action
  |
  v
Load balancer / reverse proxy / SAP Web Dispatcher
  |
  v
SAP ICM / Gateway / ABAP application
```

If the WAF blocks a request before forwarding it, the corresponding SAP backend request may not exist. This is why a browser-visible 403 can have no matching SAP Gateway error. Confirm this with WAF logs and the network path; absence of an SAP log alone is not proof.

## 2. Why false positives happen

A WAF uses generic attack patterns. SAP Fiori sends legitimate but sometimes complex traffic:
- OData query expressions can resemble SQL syntax.
- OData V2 batch requests can contain nested multipart/mixed HTTP parts.
- Real business text may include quotes, angle brackets, dashes or HTML-like fragments.
- JSON and multipart bodies require correct parsing.
- SSO cookies and headers can be large.
- Uploads and batch calls can exceed default inspection windows.
- Strict method or content-type allowlists can reject legitimate operations.

The WAF generally does not understand the business meaning of a Sales Order filter or attachment operation. The application owner must confirm whether the request is legitimate.

## 3. Cloud decision models

### Azure Application Gateway WAF

The supplied guide describes the managed-rule anomaly-scoring model: matching rules contribute severity-based scores, and the final transaction can be blocked when the configured threshold is reached. Some threat-intelligence/CVE rules may use direct blocking behaviour. Therefore:
- Inspect all events associated with the same TransactionId.
- Do not assume the first matching rule is the only cause.
- Validate the exact DRS/CRS version and scoring behaviour in the deployed policy.

### AWS WAF

AWS evaluates Web ACL rules by priority. Rule actions include Allow, Block, Count, CAPTCHA and Challenge, subject to product capabilities and configuration. Count is non-terminating and can allow later rules to evaluate; managed rules can attach labels that later custom rules can inspect.
- Identify the terminating rule.
- Inspect non-terminating matches and labels too.
- Understand that a terminating Allow can bypass later rules in that Web ACL.

### Google Cloud Armor

Cloud Armor security policy rules are evaluated by priority, with the first applicable terminating action deciding the outcome. Preconfigured WAF expressions can be used with sensitivity and rule exclusions/opt-outs where supported.
- Review rule priority and preview/enforcement state.
- Inspect the matched preconfigured expression and field.
- Ensure a tuned path-specific rule does not leave other paths unprotected.

## 4. Comparison

| Topic | Azure WAF | AWS WAF | GCP Cloud Armor |
|---|---|---|---|
| Core model in supplied guide | Anomaly scoring, with some direct-block exceptions | Per-rule actions; terminating match | Priority-based first applicable terminating rule |
| Useful tuning evidence | TransactionId and all contributing rule events | Terminating rule, match details and labels | Enforced policy, priority and preconfigured expression IDs |
| Non-blocking validation | Detection mode / rule configuration as supported | Count action | Preview mode |
| Key risk | Removing one match may not remove total score | Broad terminating Allow bypasses later controls | Incorrect priority ordering changes which rule decides |

## 5. Request inspection stages

1. **TLS termination:** request becomes available for HTTP inspection.
2. **Normalization:** URL encoding and supported transformations are applied to reduce evasion.
3. **Parsing:** headers, cookies, query arguments and supported body formats are interpreted.
4. **Signature evaluation:** SQLi, XSS, protocol and custom rules inspect the request.
5. **Decision:** request is forwarded or blocked according to policy.

Parsing and normalization are security-sensitive. Malformed or ambiguous traffic may be rejected as protocol evasion; do not automatically treat every parser block as a false positive.

## 6. Key terms

- **False positive:** legitimate request incorrectly identified as malicious.
- **False negative:** malicious request not detected.
- **Managed rule:** provider-maintained security detection.
- **Custom rule:** customer-authored condition/action.
- **Terminating action:** action that stops further Web ACL/policy evaluation.
- **Anomaly score:** accumulated severity score used by supported Azure managed-rule configurations.
- **Label:** metadata attached to a request by an AWS WAF rule and usable by later rules.
- **Preview/Count/Detection:** mechanisms to observe matches without immediately enforcing a block, subject to platform semantics.

## 7. Troubleshooting questions

When a request is blocked, ask:
1. Which component generated the response?
2. Which policy and ruleset version evaluated it?
3. Which rule(s) matched?
4. Which request field was inspected?
5. Was the field parsed or transformed?
6. Is the traffic pattern expected for this SAP endpoint?
7. What security control would be weakened by an exception?

## Lab exercise

Use a non-production endpoint and sanitized requests:
- Send a normal GET.
- Send a legitimate OData filter.
- Send a controlled test string that triggers a managed test signature.
- Compare Azure transaction events, AWS labels/terminating rule and GCP priority evaluation.
- Record the outcome without disabling production protection.

Never use destructive payloads or test against systems without authorization.
