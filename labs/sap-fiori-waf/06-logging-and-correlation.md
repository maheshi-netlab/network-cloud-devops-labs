# 06 – WAF Logging and Correlation Queries

## 1. Logging principles

Enable WAF logs in Production and Non-Production. Restrict access and redact sensitive data. Logs can contain URLs, query parameters, cookies, tokens, user identifiers or request fragments.

Use UTC timestamps consistently. Confirm the actual diagnostic category, table, field names and destination in your deployment; provider schemas vary by SKU, mode and logging configuration.

## 2. AWS WAF – CloudWatch Logs Insights

Illustrative query from the supplied guide:

```sql
fields @timestamp,
       httpRequest.clientIp,
       httpRequest.httpMethod,
       httpRequest.uri,
       action,
       terminatingRuleId,
       terminatingRuleMatchDetails
| filter action = "BLOCK"
| filter httpRequest.uri like /\/sap\/opu\/odata/
| sort @timestamp desc
| limit 25
```

Use it to find recent blocked OData requests. Add a client IP filter only when the address is confirmed from the WAF log, not merely copied from an untrusted forwarded header.

Inspect:
- `terminatingRuleId`
- `terminatingRuleMatchDetails`
- `ruleGroupList` and labels where available
- `httpRequest` fields
- Web ACL and rule metrics

### AWS Athena for S3-archived logs

The source guide includes this pattern; table/column names depend on your Glue catalog and log schema:

```sql
SELECT
  from_unixtime(timestamp / 1000) AS event_time_utc,
  httprequest.clientip,
  httprequest.httpmethod,
  httprequest.uri,
  action,
  terminatingruleid,
  terminatingrulematchdetails
FROM waf_logs
WHERE action = 'BLOCK'
  AND httprequest.uri LIKE '%/sap/opu/odata%'
  AND timestamp >= to_unixtime(current_timestamp - interval '30' minute) * 1000
ORDER BY timestamp DESC
LIMIT 25;
```

## 3. Azure Application Gateway – Log Analytics KQL

The supplied guide uses the `AGWFirewallLogs` table. Confirm that this table is enabled and populated in the workspace.

```kusto
let targetUri = "/sap/opu/odata";
let targetIp = "203.0.113.10";
let blockedTxns =
    AGWFirewallLogs
    | where TimeGenerated > ago(30m)
    | where Action == "Blocked"
    | where RequestUri contains targetUri
    | where ClientIp == targetIp
    | distinct TransactionId;
AGWFirewallLogs
| where TimeGenerated > ago(30m)
| where TransactionId in (blockedTxns)
| project TimeGenerated, TransactionId, ClientIp, RequestUri,
          Action, RuleSetType, RuleId, Message, Details_Message, Details_Data
| order by TimeGenerated desc, TransactionId
```

Why retrieve all events for a TransactionId? Azure anomaly scoring may involve multiple rule matches contributing to the final block. Inspect the complete transaction, not only one event.

## 4. Azure Front Door – Log Analytics

The supplied guide uses the `AzureDiagnostics` schema:

```kusto
AzureDiagnostics
| where TimeGenerated > ago(30m)
| where Category == "FrontDoorWebApplicationFirewallLog"
| where trackingReference_s == "PASTE_X_AZURE_REF_HERE"
| project TimeGenerated, trackingReference_s, clientIP_s,
          requestUri_s, action_s, ruleName_s, details_msg_s, details_data_s
| order by TimeGenerated desc
```

Front Door and Application Gateway use different log categories/schemas. Do not assume the same KQL query works for both.

## 5. GCP Cloud Armor – Cloud Logging

Illustrative filter:

```text
resource.type="http_load_balancer"
httpRequest.status=403
httpRequest.requestUrl:"/sap/opu/odata"
jsonPayload.enforcedSecurityPolicy.outcome="DENY"
```

Optional client IP narrowing, if supported by the actual log entry:

```text
httpRequest.remoteIp="203.0.113.10"
```

Inspect the enforced security policy, rule priority, matched expression, preconfigured expression IDs, outcome and request metadata.

## 6. Correlation workflow

1. Capture exact browser UTC timestamp.
2. Capture provider tracking header if present.
3. Record URI and method.
4. Search WAF logs in a narrow time window.
5. Confirm source IP as observed by the WAF.
6. Retrieve all related rule events/transaction records.
7. Compare with load balancer, proxy and SAP logs.
8. Save sanitized evidence in the incident record.

## 7. Log security

- Never store raw Authorization, Cookie, SAMLResponse or OAuth tokens in shared tickets.
- Avoid logging complete sensitive request bodies unless explicitly approved and protected.
- Use least-privilege access to log workspaces/buckets.
- Define retention according to legal, regulatory and operational needs.
- Monitor log delivery failures; missing logs are an operational risk.
