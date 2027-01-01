#!/usr/bin/env bash
# Checks the web image. Usage: smoke-test.sh <image> <version>
set -euo pipefail
export MSYS_NO_PATHCONV=1
image=${1:?image is required}
version=${2:?version is required}
name="b-dental-web-test-$$"
net="$name-net"

cleanup() { docker rm -f "$name" "$name-default" "$name-bad" "$name-backend" >/dev/null 2>&1 || true; docker network rm "$net" >/dev/null 2>&1 || true; }
trap cleanup EXIT
fail() { echo "FAILED: $1" >&2; exit 1; }

start() { # <container> [docker run options]
  local container=$1; shift
  docker run -d --name "$container" -p 127.0.0.1::8080 "$@" "$image" >/dev/null
  base="http://$(docker port "$container" 8080/tcp | head -n 1)"
  for _ in $(seq 20); do
    curl -fs "$base/" >/dev/null && return
    sleep 0.5
  done
  docker logs "$container" >&2
  fail "$container did not answer"
}

# The backend is only reachable by its name inside this Docker network.
docker network create "$net" >/dev/null
start "$name" --network "$net" -e "BACKEND_URL=http://test-backend:3000/"
page=$(curl -fsS "$base/")
grep -q 'config.js' <<<"$page" || fail "the page does not load config.js"
curl -fsS "$base/config.js" | grep -q 'new URL("api"' || fail "the app is not told to use /api"
curl -fsS "$base/version.json" | grep -q "\"version\":\"$version\"" || fail "version.json is not $version"
size=$(curl -fsS "$base/main.dart.js" | wc -c)
[ "$size" -gt 500000 ] || fail "main.dart.js looks incomplete"
docker exec "$name" grep -q BACKEND_URL /usr/share/nginx/html/main.dart.js || fail "the app does not read BACKEND_URL"
for file in assets/assets/logo_nobg.png canvaskit/canvaskit.wasm; do
  bytes=$(curl -fsS "$base/$file" | wc -c) || fail "$file is missing"
  [ "$bytes" -gt 1000 ] || fail "$file is empty"
done
echo "ok: serves version $version with BACKEND_URL"

# Started after the web container on purpose. It answers with what it received.
[ "$(curl -s "$base/api/visits/" | grep -c '502 Bad Gateway')" -gt 0 ] || fail "expected 502 while the backend is down"
docker run -d --name "$name-backend" --network "$net" --network-alias test-backend --entrypoint sh "$image" -c '
  echo "pid /tmp/b.pid; events {} http { server { listen 3000; client_max_body_size 0; location / {
    return 200 \"\$request_method \$request_uri \$http_host \$http_authorization \$content_length\"; } } }" > /tmp/b.conf
  exec nginx -c /tmp/b.conf -g "daemon off;"' >/dev/null
for _ in $(seq 30); do
  curl -fs "$base/api/" >/dev/null && break
  sleep 0.5
done
got=$(curl -fsS -H 'Authorization: Bearer abc' "$base/api/visits/profile/7?a=1&b=x%20y") || fail "/api does not reach the backend"
[ "$got" = "GET /visits/profile/7?a=1&b=x%20y test-backend:3000 Bearer abc " ] || fail "the backend received: $got"
got=$(head -c 5000000 /dev/zero | curl -fsS -X POST --data-binary @- "$base/api/casePhotos/") || fail "a 5 MB upload was refused"
[ "$got" = "POST /casePhotos/ test-backend:3000  5000000" ] || fail "the backend received: $got"
got=$(curl -fsS -X DELETE "$base/api/visits/7")
[[ "$got" == "DELETE /visits/7 "* ]] || fail "the backend received: $got"
echo "ok: passes /api on to a backend inside the Docker network"

[ "$(docker exec "$name" id -u)" != 0 ] || fail "runs as root"
found=$(docker exec "$name" find / -xdev \( -name '.env' -o -name '.env.*' -o -name '.git' \) -print 2>/dev/null || true)
[ -z "$found" ] || fail "private files in the image: $found"
echo "ok: not root, no private files"

start "$name-default"
[ "$(curl -fsS "$base/config.js")" = 'window.BACKEND_URL = "";' ] || fail "config.js is wrong without BACKEND_URL"
echo "ok: starts without BACKEND_URL"

if timeout 15 docker run --name "$name-bad" -e 'BACKEND_URL=https://x";alert(1)//' "$image" >/dev/null 2>&1; then
  fail "accepted an unsafe BACKEND_URL"
fi
[ "$(docker inspect -f '{{.State.Running}}' "$name-bad")" = false ] || fail "kept running with an unsafe BACKEND_URL"
echo "ok: refuses an invalid BACKEND_URL"

echo "ALL PASSED"
