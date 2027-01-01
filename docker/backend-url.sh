#!/bin/sh
# Connects the web app to BACKEND_URL. The browser calls /api on this server
# and nginx passes it on, so BACKEND_URL can be a name that only exists inside
# Docker, such as http://b-dental:3000. Empty keeps the app's default server,
# which the browser calls directly.
set -eu

url="${BACKEND_URL:-}"
url="${url%/}"
rm -f /tmp/backend.conf

if [ -z "$url" ]; then
  echo 'window.BACKEND_URL = "";' > /tmp/config.js
  echo "BACKEND_URL: not set, using the default server"
  exit 0
fi

# These characters are also safe inside the nginx settings below.
if [ "$(printf '%s' "$url" | wc -l)" -ne 0 ] ||
   ! printf '%s' "$url" | grep -qxE 'https?://[A-Za-z0-9._-]+(:[0-9]+)?(/[A-Za-z0-9._/-]*)?'; then
  echo "BACKEND_URL is not valid: '$url'. Example: http://b-dental:3000" >&2
  exit 1
fi

scheme="${url%%://*}"
rest="${url#*://}"
host="${rest%%/*}"
path="${rest#"$host"}"
dns=$(awk '$1 == "nameserver" { print ($2 ~ /:/ ? "[" $2 "]" : $2) }' /etc/resolv.conf | tr '\n' ' ')

cat > /tmp/backend.conf <<CONF
location /api/ {
    # The variable makes nginx look the name up again while running, so the
    # backend can start later or come back with another address.
    resolver ${dns}valid=5s ipv6=off;
    set \$backend "$scheme://$host";
    rewrite ^/api/(.*)\$ $path/\$1 break;
    proxy_pass \$backend;

    proxy_http_version 1.1;
    proxy_set_header Connection "";
    proxy_ssl_server_name on;
    proxy_ssl_verify on;
    proxy_ssl_verify_depth 4;
    proxy_ssl_trusted_certificate /etc/ssl/certs/ca-certificates.crt;

    # Photo uploads.
    client_max_body_size 50m;
    proxy_read_timeout 120s;

    add_header X-Content-Type-Options "nosniff";
}
CONF

echo 'window.BACKEND_URL = new URL("api", document.baseURI).href;' > /tmp/config.js
echo "BACKEND_URL: /api is passed on to $url"
