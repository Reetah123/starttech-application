#!/usr/bin/env bash
# Manual backend deploy (same steps as the pipeline).
# Usage: ./scripts/deploy-backend.sh [tag]   (default tag: current git SHA)
set -euo pipefail

REGION="eu-west-1"
CLUSTER="starttech-cluster"
REPO="starttech-backend-api"
TAG="${1:-$(git rev-parse --short HEAD)}"

ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
IMAGE="${REGISTRY}/${REPO}:${TAG}"

cd "$(dirname "$0")/.."
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker build -t "$IMAGE" backend
docker push "$IMAGE"

aws eks update-kubeconfig --name "$CLUSTER" --region "$REGION"
kubectl apply -f k8s/
kubectl set image deployment/backend-api backend-api="$IMAGE"
kubectl rollout status deployment/backend-api --timeout=300s
