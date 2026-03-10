param(
  [ValidateSet("dev", "qa", "prod")]
  [string]$Environment = "dev"
)

$configFile = "kong-$Environment.yaml"
if (!(Test-Path $configFile)) {
  throw "Kong config file not found: $configFile"
}

if ([string]::IsNullOrWhiteSpace($env:KONG_ONEAPI_GATEWAY_KEY)) {
  throw "Missing required env var: KONG_ONEAPI_GATEWAY_KEY"
}

if ([string]::IsNullOrWhiteSpace($env:KONG_ONEAPI_GATEWAY_SECRET)) {
  throw "Missing required env var: KONG_ONEAPI_GATEWAY_SECRET"
}

$kongEnv = switch ($Environment) {
  "dev" { "development" }
  "qa" { "testing" }
  "prod" { "production" }
}

Write-Output "Starting Kong with config: $configFile"
Write-Output "KONG_ONEAPI_ENVIRONMENT: $kongEnv"

docker run --rm --name kong `
  --env KONG_ONEAPI_CONFIG_ENCRYPTION=false `
  --env KONG_DATABASE=off `
  --env KONG_PLUGINS="bundled,oneapi" `
  --env KONG_LOG_LEVEL=info `
  --env KONG_ONEAPI_ENVIRONMENT=$kongEnv `
  --env KONG_ONEAPI_GATEWAY_KEY=$env:KONG_ONEAPI_GATEWAY_KEY `
  --env KONG_ONEAPI_GATEWAY_SECRET=$env:KONG_ONEAPI_GATEWAY_SECRET `
  --env KONG_DECLARATIVE_CONFIG="/kong_dbless/kong.yml" `
  --env KONG_ADMIN_LISTEN="0.0.0.0:8001,0.0.0.0:8444 ssl" `
  -v "${pwd}/$configFile:/kong_dbless/kong.yml" `
  -p 8000:8000 `
  -p 8001:8001 `
  -p 8443:8443 `
  kong:3.6
