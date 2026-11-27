# starttech-application

MuchToDo: React frontend (S3 + CloudFront) and Go API (EKS), deployed with GitHub Actions.

```
Browser --HTTPS--> CloudFront --*------> S3 (React build)
                              --/api/*--> ALB --> NodePort 30080 --> backend-api pods (8080)
                                                                      |-> ElastiCache Redis
                                                                      '-> MongoDB Atlas
```

## Layout
- `frontend/`: React app (from the developer repo, unchanged). Built with `VITE_API_BASE_URL=/api`.
- `backend/`: Go API (from the developer repo, unchanged) plus `Dockerfile`.
- `k8s/`: Deployment (rolling update, maxSurge 1 / maxUnavailable 0), NodePort Service, Ingress.
- `scripts/`: manual deploy, health check, rollback.

## Pipelines
| Workflow | Trigger | Steps |
|---|---|---|
| `frontend-ci-cd.yml` | `frontend/**` | npm ci, npm audit, npm run build, s3 sync, CloudFront invalidation |
| `backend-ci-cd.yml` | `backend/**`, `k8s/**` | go test, docker build (git SHA tag), Trivy scan, push to ECR, update manifest, kubectl apply, rollout status (auto-rollback on failure) |

## Security scanning
Both pipelines scan for known vulnerabilities on every run:
- **Frontend:** `npm audit --audit-level=critical` checks the npm dependencies.
- **Backend:** Trivy scans the built Docker image (HIGH and CRITICAL, fixable issues only) before it is pushed to ECR. ECR `scan_on_push` (set in starttech-infra) scans it again after the push.

Both scan steps use `continue-on-error: true`. When issues are found, the step is marked as failed so the findings stay visible in the Actions run, but the deployment continues.

**Why the scans report instead of block:** the findings are in dependencies pinned by the application's developers: `go.mod` (for example `golang.org/x/crypto v0.42.0`) and `package-lock.json` (for example `tar`, `seroval`). Fixing them means upgrading those dependencies, which is a change to the application code and outside the scope of the assesment requirements.

**Fixed within scope:** the Docker image is built with `golang:1.26`, which removes the Go standard-library vulnerabilities present in Go 1.25.1. The runtime image is distroless (no shell or package manager) and runs as the non-root user 65532.

## GitHub settings
Secrets: `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `MONGO_URI`, `JWT_SECRET_KEY`
Variables: `FRONTEND_BUCKET`, `CLOUDFRONT_DISTRIBUTION_ID`, `REDIS_HOST`, `APP_DOMAIN` (the CloudFront domain, without https://)

## Verify
```bash
./scripts/health-check.sh https://<cloudfront-domain>
```

## Roll back
```bash
./scripts/rollback.sh
```

