#!/usr/bin/env bash
# Generic local/manual deploy helper mirroring what actions/kubernetes-deploy
# does in CI — useful for reproducing a failed CI deploy locally.
# Usage: deploy.sh <namespace> <deployment> <container> <image> [rollout-timeout]
set -euo pipefail

NAMESPACE="${1:?namespace required}"
DEPLOYMENT="${2:?deployment required}"
CONTAINER="${3:?container required}"
IMAGE="${4:?image required}"
ROLLOUT_TIMEOUT="${5:-300s}"

echo "Deploying ${IMAGE} to ${DEPLOYMENT}/${CONTAINER} in ${NAMESPACE}..."
kubectl set image "deployment/${DEPLOYMENT}" "${CONTAINER}=${IMAGE}" -n "${NAMESPACE}"
kubectl rollout status "deployment/${DEPLOYMENT}" -n "${NAMESPACE}" --timeout="${ROLLOUT_TIMEOUT}"
echo "Deploy complete."
