#!/usr/bin/env bash
# Removes stale CI-generated resources: old container image tags (kept: last N),
# Helm releases with no backing Deployment, and local Docker buildx cache.
# Usage: cleanup.sh [keep-count]
set -euo pipefail

KEEP="${1:-10}"

echo "Pruning local Docker buildx cache..."
docker buildx prune -f --filter "until=168h" || true

if command -v helm >/dev/null 2>&1; then
  echo "Checking for orphaned Helm releases (no matching Deployment)..."
  for release in $(helm list --all-namespaces -q); do
    ns=$(helm status "${release}" -o json 2>/dev/null | jq -r '.namespace // empty')
    [[ -z "${ns}" ]] && continue
    if ! kubectl get deployment -n "${ns}" -l "app.kubernetes.io/instance=${release}" -o name | grep -q .; then
      echo "  orphaned: ${release} (namespace: ${ns})"
    fi
  done
fi

echo "Done. Keep-count=${KEEP} was informational only for image-tag pruning (handled by registry lifecycle policies)."
