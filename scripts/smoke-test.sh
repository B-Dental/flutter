#!/usr/bin/env bash
# Checks the web image. Usage: smoke-test.sh <image> <version>
set -euo pipefail
export MSYS_NO_PATHCONV=1
image=${1:?image is required}
version=${2:?version is required}
name="b-dental-web-test-$$"
api="https://api.example.test"

cleanup() { docker rm -f "$name" "$name-default" "$name-bad" >/dev/null 2>&1 || true; }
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

start "$name" -e "BACKEND_URL=$api/"
page=$(curl -fsS "$base/")
grep -q 'config.js' <<<"$page" || fail "the page does not load config.js"
[ "$(curl -fsS "$base/config.js")" = "window.BACKEND_URL = \"$api\";" ] || fail "BACKEND_URL is not in config.js"
curl -fsS "$base/version.json" | grep -q "\"version\":\"$version\"" || fail "version.json is not $version"
size=$(curl -fsS "$base/main.dart.js" | wc -c)
[ "$size" -gt 500000 ] || fail "main.dart.js looks incomplete"
docker exec "$name" grep -q BACKEND_URL /usr/share/nginx/html/main.dart.js || fail "the app does not read BACKEND_URL"
for file in assets/assets/logo_nobg.png canvaskit/canvaskit.wasm; do
  bytes=$(curl -fsS "$base/$file" | wc -c) || fail "$file is missing"
  [ "$bytes" -gt 1000 ] || fail "$file is empty"
done
echo "ok: serves version $version with BACKEND_URL"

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
