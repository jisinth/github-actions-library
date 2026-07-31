#!/usr/bin/env bash
# Prints the next semver tag based on existing git tags and a bump type.
# Usage: version.sh [major|minor|patch]   (default: patch)
set -euo pipefail

BUMP="${1:-patch}"
LATEST=$(git tag --list 'v*' --sort=-v:refname | head -n1)

if [[ -z "${LATEST}" ]]; then
  echo "v0.1.0"
  exit 0
fi

VERSION="${LATEST#v}"
IFS='.' read -r MAJOR MINOR PATCH <<< "${VERSION}"

case "${BUMP}" in
  major) MAJOR=$((MAJOR + 1)); MINOR=0; PATCH=0 ;;
  minor) MINOR=$((MINOR + 1)); PATCH=0 ;;
  patch) PATCH=$((PATCH + 1)) ;;
  *)
    echo "Usage: $0 [major|minor|patch]" >&2
    exit 1
    ;;
esac

echo "v${MAJOR}.${MINOR}.${PATCH}"
