#!/usr/bin/env bash
# Checks the deployed app through CloudFront.
# Usage: ./scripts/health-check.sh https://dxxxxxxxx.cloudfront.net
set -euo pipefail
URL="${1:?Usage: $0 https://<cloudfront-domain>}"

echo "Frontend (/)"
curl -fsS -o /dev/null -w "  HTTP %{http_code}\n" "$URL/"

echo "SPA route refresh (/todos should return index.html with 200)"
curl -fsS -o /dev/null -w "  HTTP %{http_code}\n" "$URL/todos"

echo "Backend health (/api/health)"
curl -fsS "$URL/api/health"
echo
