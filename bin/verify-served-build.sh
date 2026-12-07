#!/usr/bin/env bash
# Confirm that a live site serves the build you just deployed.
# Usage: bin/verify-served-build.sh <https-url> <expected-build-id>
# Exits 0 only when the expected id appears in the served response.
# It does not deploy, promote or roll back anything.
set -euo pipefail
url="${1:?usage: $0 <https-url> <expected-build-id>}"
expected="${2:?usage: $0 <https-url> <expected-build-id>}"
case "$url" in https://*) ;; *) echo "URL must use https" >&2; exit 2 ;; esac
body="$(curl -fsSL --max-time 20 -H 'Cache-Control: no-cache' "$url")"
if grep -qF -- "$expected" <<<"$body"; then
  echo "OK: $url serves $expected"
else
  echo "MISMATCH: $url does not serve $expected. Production may still be on the old build." >&2
  exit 1
fi
