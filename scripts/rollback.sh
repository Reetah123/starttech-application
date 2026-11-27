#!/usr/bin/env bash
# Rolls the backend back to the previous ReplicaSet (previous image).
set -euo pipefail
kubectl rollout undo deployment/backend-api
kubectl rollout status deployment/backend-api --timeout=300s
