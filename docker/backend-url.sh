#!/bin/sh
# Writes the page's config.js from BACKEND_URL. Empty keeps the app's default.
set -eu

url="${BACKEND_URL:-}"
url="${url%/}"

if [ -n "$url" ] && ! printf '%s' "$url" | grep -qxE 'https?://[A-Za-z0-9._:/-]+'; then
  echo "BACKEND_URL is not valid: '$url'. Example: https://api.example.com" >&2
  exit 1
fi
# Also refuses a value with more than one line.
if [ "$(printf '%s' "$url" | wc -l)" -ne 0 ]; then
  echo "BACKEND_URL must be a single line." >&2
  exit 1
fi

printf 'window.BACKEND_URL = "%s";\n' "$url" > /tmp/config.js
echo "BACKEND_URL: ${url:-not set, using the default server}"
