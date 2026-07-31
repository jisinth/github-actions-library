#!/usr/bin/env bash
# Updates the deployment's container image, waits for rollout, and runs an
# optional HTTP health check. Reads: NAMESPACE, DEPLOYMENT, CONTAINER, IMAGE,
# ROLLOUT_TIMEOUT, HEALTH_CHECK_URL
set -euo pipefail

echo "Updating ${DEPLOYMENT}/${CONTAINER} -> ${IMAGE} in namespace ${NAMESPACE}"
kubectl set image "deployment/${DEPLOYMENT}" "${CONTAINER}=${IMAGE}" -n "${NAMESPACE}"

echo "Waiting for rollout (timeout ${ROLLOUT_TIMEOUT})..."
kubectl rollout status "deployment/${DEPLOYMENT}" -n "${NAMESPACE}" --timeout="${ROLLOUT_TIMEOUT}"

if [[ -n "${HEALTH_CHECK_URL}" ]]; then
  echo "Health checking ${HEALTH_CHECK_URL}..."
  for i in {1..10}; do
    if curl -fsS --max-time 5 "${HEALTH_CHECK_URL}" >/dev/null; then
      echo "Health check passed."
      exit 0
    fi
    echo "Attempt ${i}/10 failed, retrying in 5s..."
    sleep 5
  done
  echo "Health check failed after 10 attempts." >&2
  exit 1
fi
