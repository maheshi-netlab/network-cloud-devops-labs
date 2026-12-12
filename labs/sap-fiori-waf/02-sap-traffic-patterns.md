# 02 – SAP Fiori Traffic Patterns and False Positives

## 1. Endpoint and traffic inventory

Before tuning a WAF, identify the application paths, methods, content types, authentication flows and business operations. Do not assume every SAP system uses every path listed below.

| Traffic tier | Example paths / patterns | Typical function |
|---|---|---|
| Static UI5 and Launchpad | `/sap/bc/ui5_ui5/*`, `/sap/public/*` | HTML, JavaScript, CSS, images and UI resources |
| OData V2/V4 | `/sap/opu/odata/*`, `/sap/opu/odata4/*` | Business data reads and writes |
| OData batch | Service path ending in `/$batch` | Multiple operations in one HTTP request |
| Uploads | Service-specific attachment/document paths | Binary or multipart document transfer |
| ABAP Push Channels | Often `/sap/bc/apc/*` | WebSocket-based real-time communication |
| Authentication | SAML/OAuth/login/callback paths | Identity redirects and assertions |

The actual path inventory must come from the deployed SAP landscape and application owners.

## 2. OData query syntax and SQLi false positives

OData query options such as `$filter`, `$select`, `$expand`, `$orderby` and entity keys are legitimate application syntax. Expressions may include:
- `eq`, `ne`, `gt`, `lt`
- `and`, `or`
- string literals and parentheses
- long select/expand lists

Example (illustrative):

```http
GET /sap/opu/odata/sap/ZSALES_SRV/SalesOrderSet?$filter=Status eq 'OPEN'
Accept: application/json
```

A generic SQL injection signature can mistake SQL-like operators, quotes or encoded values for an attack. A match is evidence to investigate, not proof of a false positive.

Investigation:
1. Record exact URI, method and query argument.
2. Record managed rule ID and matched field/value from WAF logs.
3. Ask the SAP OData owner whether the syntax is expected.
4. Test equivalent safe requests in UAT.
5. If confirmed, scope any exclusion to the narrowest supported path/rule/field.
6. Keep other SQLi protections active.

## 3. OData V2 $batch

OData V2 batch commonly uses `multipart/mixed` with a boundary and nested `application/http` parts.

```http
POST /sap/opu/odata/sap/ZSALES_SRV/$batch
Content-Type: multipart/mixed; boundary=batch_123
```

The body can contain multiple embedded GET/POST operations. Generic content-type allowlists or multipart parsers may reject or misinterpret this structure.

Validate:
- Whether the deployed service actually uses V2 batch.
- Whether multipart/mixed is expected.
- Boundary syntax and request size.
- Supported WAF multipart parsing and oversize behaviour.
- Required methods and authentication/CSRF handling.

Do not allow multipart/mixed globally merely because one batch endpoint requires it.

## 4. OData V4 and JSON batch

Some OData V4 services support JSON batch requests. Example content type:

```http
Content-Type: application/json
```

JSON parsing can help a WAF inspect structured payloads when supported and correctly configured. Do not assume every V4 service uses JSON batch or that JSON parsing handles multipart bodies.

## 5. Headers, cookies and methods

SAP traffic may include session, context, language, client and CSRF-related headers/cookies. Examples found in the supplied guide include:
- `x-csrf-token`
- `sap-contextid`
- `sap-client`
- `sap-language`
- `SAP_SESSIONID_*`
- `MYSAPSSO2` in relevant SAP SSO configurations

Method override headers and verbs such as PATCH, PUT and DELETE may also be required by specific services.

Best practice:
- Inventory required methods per endpoint.
- Preserve authentication/session headers.
- Do not use cookie or Referer values as proof of identity.
- Redact all session tokens and cookies from tickets and HAR exports.
- Validate CSRF at the SAP application/Gateway layer.

## 6. Binary and multipart uploads

Two common patterns are:
- `multipart/form-data` with a boundary and file part.
- `application/octet-stream` binary body, potentially with a `Slug` or content-disposition-related header.

The supplied guide highlights an Azure Application Gateway WAF_v2 concern: a binary octet-stream upload may not be classified the same way as multipart/form-data for file-upload handling. It may be subject to request-body size enforcement instead of the separate file upload limit. Validate the actual SKU, configuration and current product behaviour before relying on this distinction.

For every upload endpoint, record:
- Expected content type and method.
- Maximum legitimate file size.
- WAF inspection window and oversize handling.
- WAF maximum body enforcement.
- SAP Web Dispatcher/ICM limits.
- Backend file validation and malware scanning controls.

A WAF upload size allowance is not equivalent to full malware scanning.

## 7. WebSockets / ABAP Push Channels

Some Fiori real-time features use WebSocket upgrade requests. The handshake is HTTP; after a successful upgrade, communication uses WebSocket frames rather than ordinary HTTP requests.

Validate:
- The exact endpoint and supported upgrade path.
- Authentication of the handshake.
- Proxy/load-balancer support for WebSockets.
- Connection limits, idle timeouts and monitoring.
- Which inspection controls apply before and after upgrade.

## 8. SAML, OAuth and SSO

Authentication redirects and callback requests may carry large or encoded payloads:
- SAMLResponse (encoded XML assertion).
- RelayState.
- OAuth authorization code/state.
- Session and SSO cookies.

Potential failures include request-size limits, URL-length rules, generic signatures and cookie/header limits. A WAF exclusion does not validate the identity assertion.

The SAP Service Provider / identity layer remains responsible for appropriate validation such as signature, issuer, audience, validity window, state and token checks according to the protocol and deployment.

## 9. Production test matrix

| Test | Expected evidence |
|---|---|
| Launchpad load | Static assets return expected status and content type |
| OData GET | Expected JSON/XML response |
| OData filter | Valid filter succeeds; malicious test remains detected |
| OData POST/PATCH | Required method, CSRF and authorization work |
| V2 $batch | Multipart parser and body limits behave as designed |
| V4 JSON batch | JSON parsing and body limits behave as designed |
| Upload | Valid file within approved size succeeds |
| Oversized upload | Rejected at intended layer with clear logs |
| SAML/OAuth login | Redirect/callback completes; no token leakage in logs |
| WebSocket | Handshake and connection work through the supported path |

## 10. Owner validation

- SAP Basis: Gateway, ICM, Web Dispatcher, authentication and SAP logs.
- ABAP/UI5 team: OData implementation, payload and business validation.
- WAF team: rule match, policy evaluation, exclusion and cloud logs.
- Network team: DNS, proxy, NAT, source IP and routing.
- Security owner: risk acceptance and exception approval.
