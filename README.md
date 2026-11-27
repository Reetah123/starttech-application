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

