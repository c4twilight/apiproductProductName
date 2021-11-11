docker run --net kong-net --name kong `
  --env KONG_ONEAPI_CONFIG_ENCRYPTION=false `
  --env KONG_DATABASE=off `
  --env KONG_PLUGINS="bundled, oneapi" `
  --env KONG_LOG_LEVEL=debug `
  --env KONG_ONEAPI_ENVIRONMENT=development `
  --env KONG_ONEAPI_GATEWAY_KEY=KONG_ONEAPI_GATEWAY_KEY_HERE `
  --env KONG_ONEAPI_GATEWAY_SECRET=KONG_ONEAPI_GATEWAY_SECRET_HERE `
  --env KONG_DECLARATIVE_CONFIG="/kong_dbless/kong.yml" `
  --env KONG_ONEAPI_HTTPS_PROXY=http://proxy-loc-mbusa.americas.svc.corpintra.net:3128 `
  --env KONG_ADMIN_LISTEN="0.0.0.0:8001, 0.0.0.0:8444 ssl" `
  --env KONG_NGINX_HTTP_PROXY_SSL_VERIFY=off `
  -v ${pwd}/kong-dev.yaml:/kong_dbless/kong.yml `
  -p 8000:8000 `
  -p 8001:8001 `
  -p 8100:8100 `
  registry.app.corpintra.net/oneapi/kong-oneapi:2.5.1-1.1.1