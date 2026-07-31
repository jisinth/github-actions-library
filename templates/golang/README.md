# Go template

Copy-paste starter workflows for a Go repo consuming `github-actions-library`.

## Files

| File | Copy to | Purpose |
|---|---|---|
| [`ci.yml`](ci.yml) | `.github/workflows/ci.yml` | `go vet` + `go test` with coverage, on push/PR to `main` |
| [`docker.yml`](docker.yml) | `.github/workflows/docker.yml` | Multi-arch build & push to GHCR on push to `main` |
| [`release.yml`](release.yml) | `.github/workflows/release.yml` | Create a GitHub Release on tag push |

## Prerequisites

- `go.mod` at repo root.
- `Dockerfile` at repo root if using `docker.yml`; use `--platform=$BUILDPLATFORM` in build stages for cross-compilation.
- A `dist/` build step producing `*.tar.gz` archives before `release.yml` runs, e.g. via `goreleaser`.

## Customizing

Adjust `runtime-version` to your `go.mod`'s Go directive; drop `linux/arm64` from `platforms` if you don't need multi-arch images.
