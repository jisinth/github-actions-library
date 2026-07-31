#!/usr/bin/env bash
# Rolls back a failed deployment to its previous revision.
# Reads: NAMESPACE, DEPLOYMENT
set -euo pipefail

echo "Rolling back deployment/${DEPLOYMENT} in namespace ${NAMESPACE}..."
kubectl rollout undo "deployment/${DEPLOYMENT}" -n "${NAMESPACE}"
kubectl rollout status "deployment/${DEPLOYMENT}" -n "${NAMESPACE}" --timeout=120s
echo "Rollback complete."
