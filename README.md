# Kong API Product Template (Production-Ready Reference)

Reusable template for building and operating a Kong-based API product across `dev`, `qa`, and `prod`.

## What This Template Includes

- Environment-specific declarative Kong config:
  - `kong-dev.yaml`
  - `kong-qa.yaml`
  - `kong-prod.yaml`
- Product metadata file:
  - `gateway.yaml`
- OpenAPI contract template:
  - `service_name-version.yaml`
- Local run script (Docker + DB-less Kong):
  - `run.ps1`
- CI validation workflow:
  - `.github/workflows/gateway-ci.yml`

## Repository Structure

```text
.
|-- gateway.yaml
|-- kong-dev.yaml
|-- kong-qa.yaml
|-- kong-prod.yaml
|-- service_name-version.yaml
|-- run.ps1
`-- .github/workflows/gateway-ci.yml
```

## Quick Start

1. Update metadata in `gateway.yaml`.
2. Replace placeholders in `kong-*.yaml`:
   - service name, upstream host/path, route paths
   - auth mode and auth endpoints
   - secret references (`vault://...`) to your org standard
3. Update `service_name-version.yaml` with your real API contract.
4. Validate locally:

```powershell
# Parse YAML sanity
yq e 'true' kong-dev.yaml
yq e 'true' kong-qa.yaml
yq e 'true' kong-prod.yaml

# Kong config validation
deck validate -s kong-dev.yaml
deck validate -s kong-qa.yaml
deck validate -s kong-prod.yaml
```

## Run Kong Locally (DB-less)

Set required secrets first:

```powershell
$env:KONG_ONEAPI_GATEWAY_KEY="your-key"
$env:KONG_ONEAPI_GATEWAY_SECRET="your-secret"
```

Start environment config:

```powershell
.\run.ps1 -Environment dev
```

## Production Readiness Checklist

- Do not commit plaintext secrets.
- Use vault references or secret manager integration.
- Enforce TLS upstream (`protocol: https`, `tls_verify: true`).
- Set explicit timeouts/retries for upstream resilience.
- Define authentication strategy per environment.
- Apply request/response hardening plugins.
- Keep OpenAPI spec in sync with routed API behavior.
- Require CI validation on all pull requests.
- Tag resources by product/environment/owner for governance.

## CI Behavior

The workflow validates:

1. `gateway.yaml` metadata presence
2. YAML syntax for all environment files
3. `deck validate` for each Kong file
4. OpenAPI file has required root sections

## Customization Tips

- For strict schema checks, extend CI with Spectral/Redocly OpenAPI linting.
- Add plugin policy bundles per environment (e.g., stricter rate limits in prod).
- Add deployment job(s) separately from validation to keep promotions controlled.
