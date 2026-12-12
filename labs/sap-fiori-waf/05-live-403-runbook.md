# 05 – Live HTTP 403 Troubleshooting Runbook

## 1. Purpose

Use this runbook when a SAP Fiori user reports a failed operation with HTTP 403. The objective is to determine whether the response came from the WAF, load balancer/proxy or SAP application, identify the exact rule and request field, and apply the narrowest safe remediation.

## 2. Required incident details

Collect:
- Environment (DEV/SIT/QA/UAT/PROD).
- SAP system/client and application name.
- Business operation (Launchpad load, search, save, batch, upload, login).
- Approximate local time and UTC time.
- User impact and number of users.
- Request URL/path, method and status.
- Browser and network path (office, VPN, SASE, partner).
- Recent WAF/application/network changes.

Do not collect passwords, Authorization values, cookies, SAML assertions, OAuth tokens or unredacted sensitive payloads.

## 3. Step-by-step browser capture

1. Open Chrome DevTools with F12.
2. Select **Network**.
3. Enable **Preserve log**.
4. Reproduce the failing action once.
5. Filter for status 403.
6. Select the failing Fetch/XHR/document request.
7. Record General, Request Headers, Response Headers, Payload and Timing.
8. Export a HAR only if required and sanitize it before sharing.

Record at minimum:
- UTC timestamp.
- Request URL and method.
- Status and response body characteristics.
- Content-Type and Content-Length.
- Host, Origin and Referer when present.
- User-Agent.
- Request/correlation/trace headers.
- Response headers identifying the edge platform.

Redact Cookie and Authorization values.

## 4. Confirm which component generated the 403

Do not assume every 403 is a WAF block.

| Evidence | Likely interpretation |
|---|---|
| Generic cloud WAF block page or provider-specific tracking reference | WAF candidate |
| WAF log shows Block/DENY for matching request | Strong WAF evidence |
| SAP/OData error payload or CSRF-related response | Application/Gateway candidate |
| Matching SAP Gateway/ICM log entry | Request likely reached SAP |
| No SAP log entry | Consistent with pre-backend block, but not conclusive alone |

Check:
- WAF event.
- Load balancer/reverse proxy logs.
- SAP Gateway `/IWFND/ERROR_LOG` where applicable.
- SAP ICM/Web Dispatcher traces at the relevant time.
- Application authorization and CSRF behaviour.

## 5. Correlate the request

Use the strongest available key:
1. Provider tracking/correlation ID, if present and logged.
2. Exact UTC timestamp.
3. Client IP as observed by the WAF.
4. URI and method.
5. A narrow time window (start with approximately two minutes).

Example correlation headers mentioned in the source guide:
- CloudFront: `x-amz-cf-id`.
- ALB: `x-amzn-trace-id` may help trace the request path.
- Azure Front Door: `x-azure-ref`.
- GCP: timestamp/client IP and available trace context.

Not every header is guaranteed to appear in WAF logs. Use the platform's actual log schema.

## 6. Find the rule match

Record:
- Policy/Web ACL/security policy name.
- Ruleset/provider managed group and version.
- Rule ID/name and action.
- Matched field (query arg, body, cookie, header, URI).
- Matched value (sanitized).
- Transaction ID / request ID.
- Anomaly score and contributing events, where applicable.
- Inspection/oversize details.

For Azure anomaly scoring, inspect all events sharing the same TransactionId. For AWS, inspect terminating rule and labels/non-terminating matches. For GCP, inspect priority, enforced policy and preconfigured expression IDs.

## 7. Determine whether it is a false positive

Ask the application owner:
- Is this URI and method expected?
- Is this request format valid for this SAP version/service?
- Is the matched query/body/header value legitimate?
- Is the same request successful in UAT with equivalent enforcement?
- Did a recent application release change the payload?
- Is the endpoint a batch, upload, authentication or WebSocket path?

Do not decide that a request is legitimate solely because a user says it is needed.

## 8. Select remediation

Preferred order:
1. Correct malformed or unexpected application request.
2. Correct proxy/header/TLS/routing configuration.
3. Tune request-size or parser settings to documented business requirements.
4. Create the narrowest supported rule/field/path exclusion.
5. Use a controlled rule override/label pattern where native field exclusions are unavailable.
6. Consider broader exceptions only with explicit security risk acceptance.

Never disable all SQLi/XSS protection as a first response.

## 9. Retest and close

Test:
- Original legitimate operation.
- Other normal Fiori operations.
- Negative security test cases.
- Unauthenticated/unauthorized access.
- Oversized and malformed request cases where relevant.

Success criteria:
- Business operation works.
- WAF logs show the intended action.
- Unrelated protections still detect/block test attacks.
- SAP backend logs show expected processing.
- Exception is documented with owner, approver and review date.

## 10. Incident flow

```mermaid
flowchart TD
 A[User reports Fiori 403] --> B[Capture request in DevTools]
 B --> C{WAF event matches?}
 C -- No --> D[Check LB, proxy, SAP Gateway, auth and CSRF]
 C -- Yes --> E[Identify rule, field and policy]
 E --> F{Is request legitimate?}
 F -- No --> G[Keep block; investigate security event]
 F -- Yes --> H[Check app format and size requirements]
 H --> I[Choose narrowest remediation]
 I --> J[Security approval and change]
 J --> K[Retest positive and negative cases]
 K --> L[Monitor and close with evidence]
```

## 11. Escalation ownership

| Team | Required action |
|---|---|
| Service desk / NOC | Capture timestamp, operation and sanitized browser evidence |
| WAF/cloud security | Identify policy, rule, match and decision |
| Network | Validate source IP, NAT, proxy, DNS and route |
| SAP Basis | Check Web Dispatcher, ICM, Gateway, authentication |
| ABAP/UI5 owner | Validate request semantics and application behaviour |
| Security approver | Accept risk and approve exception |
| Change owner | Implement, monitor and roll back if required |
