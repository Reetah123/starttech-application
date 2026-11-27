#!/usr/bin/env bash
# Manual frontend deploy (same steps as the pipeline).
# Usage: FRONTEND_BUCKET=... CLOUDFRONT_DISTRIBUTION_ID=... ./scripts/deploy-frontend.sh
set -euo pipefail
: "${FRONTEND_BUCKET:?Set FRONTEND_BUCKET}"
: "${CLOUDFRONT_DISTRIBUTION_ID:?Set CLOUDFRONT_DISTRIBUTION_ID}"

cd "$(dirname "$0")/../frontend"
npm ci
npm audit --audit-level=critical
VITE_API_BASE_URL=/api npm run build
aws s3 sync dist/ "s3://${FRONTEND_BUCKET}" --delete
aws cloudfront create-invalidation --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" --paths "/*"