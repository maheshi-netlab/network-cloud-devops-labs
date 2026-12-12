# SAP Fiori WAF Production-Readiness Test Matrix

Run in an authorized Non-Production environment with representative policy enforcement. Record expected and actual results.

| ID | Test case | Expected result | Evidence |
|---|---|---|---|
| T01 | Load Fiori Launchpad and static UI5 resources | Required resources load; unexpected methods are rejected | Browser Network + WAF logs |
| T02 | OData GET with normal query | Valid response | Request/response metadata |
| T03 | Legitimate OData $filter expression | Works without broad SQLi bypass | WAF match details + SAP response |
| T04 | Controlled SQLi test signature | Security control detects/blocks as designed | WAF event |
| T05 | OData V2 multipart/mixed $batch | Supported batch succeeds within approved limit | Content-Type, body size, WAF and SAP logs |
| T06 | OData V4 JSON batch (if used) | JSON parsing and policy behave as designed | WAF and SAP logs |
| T07 | Required POST/PATCH/PUT/DELETE operation | Required methods work with auth/CSRF | Browser + Gateway logs |
| T08 | Valid binary upload below limit | Upload succeeds | Content-Type, size, WAF and SAP evidence |
| T09 | Upload above approved maximum | Rejected at intended layer | WAF/proxy/SAP logs |
| T10 | Invalid file type / malware test fixture | Backend validation/scanning rejects according to policy | Application/VSI evidence |
| T11 | SAML/OAuth login and callback | Authentication completes | IdP/SAP/WAF correlation |
| T12 | Unapproved source IP | Denied without bypassing managed inspection for approved sources | WAF policy log |
| T13 | Corporate NAT shared source traffic | Legitimate users not unintentionally rate-limited | Traffic baseline |
| T14 | WebSocket handshake (if used) | Supported upgrade succeeds; connection controls apply | Proxy/WAF/application logs |
| T15 | Exception regression | Only approved rule/field/path scope changes; unrelated protections remain | Before/after rule evidence |

## Sign-off

- SAP application owner:
- SAP Basis:
- WAF/security owner:
- Network owner:
- QA/UAT:
- Security approver:
- Test date:
- Change/reference ID:
