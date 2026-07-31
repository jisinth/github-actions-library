#!/usr/bin/env bash
# Resolves the fully-qualified image name and tag list for actions/docker-build.
# Reads: IMAGE_NAME, REGISTRY, REGISTRY_URL, EXTRA_TAGS
# Writes to $GITHUB_OUTPUT: registry-host, image-ref, tags, tags-csv
set -euo pipefail

case "$REGISTRY" in
  dockerhub)
    REGISTRY_HOST="docker.io"
    IMAGE_BASE="${IMAGE_NAME}"
    ;;
  ghcr)
    REGISTRY_HOST="ghcr.io"
    IMAGE_BASE="ghcr.io/${GITHUB_REPOSITORY_OWNER,,}/${IMAGE_NAME}"
    ;;
  acr|ecr)
    if [[ -z "${REGISTRY_URL}" ]]; then
      echo "::error::registry-url is required when registry=${REGISTRY}" >&2
      exit 1
    fi
    REGISTRY_HOST="${REGISTRY_URL}"
    IMAGE_BASE="${REGISTRY_URL}/${IMAGE_NAME}"
    ;;
  *)
    echo "::error::Unsupported registry '${REGISTRY}'. Use dockerhub|ghcr|acr|ecr." >&2
    exit 1
    ;;
esac

SHA_TAG="${IMAGE_BASE}:${GITHUB_SHA::7}"
TAGS=("${SHA_TAG}")

if [[ "${GITHUB_REF_NAME:-}" == "${GITHUB_DEFAULT_BRANCH:-main}" ]]; then
  TAGS+=("${IMAGE_BASE}:latest")
fi

if [[ -n "${EXTRA_TAGS}" ]]; then
  IFS=',' read -ra CUSTOM <<< "${EXTRA_TAGS}"
  for t in "${CUSTOM[@]}"; do
    TAGS+=("${IMAGE_BASE}:${t}")
  done
fi

TAGS_CSV=$(IFS=,; echo "${TAGS[*]}")
TAGS_NEWLINE=$(printf '%s\n' "${TAGS[@]}")

{
  echo "registry-host=${REGISTRY_HOST}"
  echo "image-ref=${SHA_TAG}"
  echo "tags-csv=${TAGS_CSV}"
  echo "tags<<EOF_TAGS"
  echo "${TAGS_NEWLINE}"
  echo "EOF_TAGS"
} >> "${GITHUB_OUTPUT}"
