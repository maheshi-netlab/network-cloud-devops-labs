# 04 – Body Inspection, Request Size and File Uploads

## 1. Four separate controls

These terms are often confused.

| Control | Meaning | Typical failure |
|---|---|---|
| Inspection window | Number of request-body bytes the WAF inspects | Payload beyond window may not be inspected |
| Maximum body size / enforcement | Threshold at which a request is rejected | Legitimate large request is blocked |
| File upload limit | Maximum permitted file-upload size under product-specific classification | File exceeds upload threshold |
| Oversize handling | Action when body exceeds what a rule can inspect | Fail-open/continue or fail-closed/match behaviour |

A configured 100 MB file-upload allowance does not mean the WAF inspects all 100 MB of file contents for malware.

## 2. Inspection-window concept

Example:
- Request body: 5 MB.
- WAF inspection window: 8 KB.

The WAF may inspect only the configured window. How bytes beyond the window are handled depends on the cloud product, rule and oversize configuration.

This creates a padding risk: an attacker may place benign-looking content before a malicious pattern so the pattern falls beyond the inspected region. Mitigate with endpoint-specific size limits, supported fail-closed handling and backend validation.

## 3. Platform notes from the supplied guide

The supplied PDF lists these reference values and behaviours. They are not universal constants; verify current service docs, SKU, association type and ruleset version before production use.

| Platform | Inspection window in supplied guide | Important distinction |
|---|---|---|
| AWS WAF | ALB: 8 KB default, configurable up to 64 KB; other integrations have different defaults/limits | Per-rule oversize handling; managed size restriction rules may block over-window bodies |
| Azure Application Gateway WAF_v2 | Configurable up to 128 KB | Inspection limit is separate from request-body enforcement and file-upload limit |
| Azure Front Door | First 128 KB inspected in the guide | Behaviour differs from Application Gateway; do not reuse App Gateway settings |
| GCP Cloud Armor | 8/16/32/48/64 KB options in the guide | Bytes beyond window are not evaluated; use explicit size policy where needed |

## 4. Azure Application Gateway upload classification

The supplied guide highlights a potential trap:
- `multipart/form-data` with a filename can be treated as a file upload for the separate file-upload limit.
- SAP Fiori may use `application/octet-stream` with a `Slug` header for binary upload.
- That binary pattern may be subject to request-body size enforcement rather than the separate file-upload limit.

Therefore, a large file can fail even when the configured file-upload limit appears sufficient.

Validate the exact request headers/body format and current Application Gateway WAF behaviour. Do not rely on this classification without testing the deployed version.

## 5. Policy design

Example requirements (illustrative only):
- Static UI path: small request body; strict enforcement.
- OData read/write: modest body limit aligned to service needs.
- $batch: larger explicit limit; inspect supported format; choose oversize handling.
- Binary attachment: business-approved size; if deep inspection is relaxed, add malware scanning and backend controls.

Avoid one global large-body allowance.

## 6. Align all layers

The effective request limit may be the smallest limit in the path:

```text
Browser
  -> CDN / WAF
  -> Load balancer / reverse proxy
  -> SAP Web Dispatcher
  -> SAP ICM
  -> ABAP application
```

Confirm limits at each layer:
- WAF inspection window and body enforcement.
- WAF file-upload setting.
- Load balancer/proxy request limits.
- SAP Web Dispatcher and ICM limits.
- Application-specific upload limit.
- Storage and malware scanning constraints.

## 7. Upload troubleshooting checklist

1. Capture failed request in DevTools (method, URI, content type, content length).
2. Identify whether request is multipart/form-data or octet-stream.
3. Find the WAF event and matched size rule.
4. Determine whether the failure is inspection-window, maximum-body or upload-limit enforcement.
5. Check proxy and SAP Web Dispatcher/ICM limits.
6. Confirm approved business maximum with application owner.
7. Design a path-specific limit and oversize behaviour.
8. Confirm backend MIME/extension/content validation and malware scanning.
9. Test allowed-size, boundary-size, oversized, unauthenticated and malformed requests in UAT.
10. Record evidence and obtain security approval before production.

## 8. GCP Content-Length caution

A CEL expression that checks Content-Length can provide an explicit size gate, but Content-Length may be absent or may not represent every possible request framing scenario. Test how the deployed load balancer exposes request metadata and define safe handling for missing/invalid values. Do not treat a simple header check as a universal body-size enforcement substitute.
