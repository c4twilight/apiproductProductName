  # define all gateway credentials
$KONG_ONEAPI_GATEWAY_KEY_dev = "KONG_ONEAPI_GATEWAY_KEY_HERE"
$KONG_ONEAPI_GATEWAY_SECRET_dev = "KONG_ONEAPI_GATEWAY_SECRET_HERE"

$KONG_ONEAPI_GATEWAY_KEY_qa = "KONG_ONEAPI_GATEWAY_KEY_HERE"
$KONG_ONEAPI_GATEWAY_SECRET_qa = "KONG_ONEAPI_GATEWAY_SECRET_HERE"

$KONG_ONEAPI_GATEWAY_KEY_prod = "KONG_ONEAPI_GATEWAY_KEY_HERE"
$KONG_ONEAPI_GATEWAY_SECRET_prod = "KONG_ONEAPI_GATEWAY_SECRET_HERE"

# setup environment for local development
$GWY_ENV = "dev"

# default environment for kong is development
$KONG_ONEAPI_ENVIRONMENT = "development"

# derive kong env based on config env
if ($GWY_ENV.Equals("dev")) {
  $KONG_ONEAPI_ENVIRONMENT = "development"
} elseif ($GWY_ENV.Equals("qa")) {
  $KONG_ONEAPI_ENVIRONMENT = "testing"
} elseif ($GWY_ENV.Equals("prod")) {
  $KONG_ONEAPI_ENVIRONMENT = "production"
}

Write-Output $GWY_ENV
Write-Output $KONG_ONEAPI_ENVIRONMENT

$KONG_ONEAPI_GATEWAY_KEY = (Get-Variable -Name ('KONG_ONEAPI_GATEWAY_KEY_{0}' -f $GWY_ENV)).Value
$KONG_ONEAPI_GATEWAY_SECRET =  (Get-Variable -Name ('KONG_ONEAPI_GATEWAY_SECRET_{0}' -f $GWY_ENV)).Value
Write-Output $KONG_ONEAPI_GATEWAY_KEY
Write-Output $KONG_ONEAPI_GATEWAY_SECRET

docker run --net kong-net --name kong `
  --env KONG_ONEAPI_CONFIG_ENCRYPTION=false `
  --env KONG_DATABASE=off `
  --env KONG_PLUGINS="bundled, oneapi" `
  --env KONG_LOG_LEVEL=debug `
  --env KONG_ONEAPI_ENVIRONMENT=$KONG_ONEAPI_ENVIRONMENT `
  --env KONG_ONEAPI_GATEWAY_KEY=$KONG_ONEAPI_GATEWAY_KEY `
  --env KONG_ONEAPI_GATEWAY_SECRET=$KONG_ONEAPI_GATEWAY_SECRET `
  --env KONG_DECLARATIVE_CONFIG="/kong_dbless/kong.yml" `
  --env KONG_ONEAPI_HTTPS_PROXY=http://proxy-loc-mbusa.americas.svc.corpintra.net:3128 `
  --env KONG_ADMIN_LISTEN="0.0.0.0:8001, 0.0.0.0:8444 ssl" `
  -v ${pwd}/kong-$GWY_ENV.yaml:/kong_dbless/kong.yml `
  -p 8000:8000 `
  -p 8001:8001 `
  -p 8100:8100 `
  registry.app.corpintra.net/oneapi/kong-oneapi:2.6.0-1.2.0
