# docker-build

Composite action that builds, tags, scans, and pushes a Docker image to Docker Hub, GHCR, ACR, or ECR using Buildx with GHA layer caching.

## Overview

`docker-build` standardizes the "build → tag → scan → push" sequence used across `workflows/docker.yml` and `workflows/pull-request.yml`. It tags images with the short git SHA plus `latest` on the default branch, runs a Trivy scan before push, and supports multi-arch builds via QEMU + Buildx.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `image-name` | yes | — | Image name without registry prefix |
| `registry` | yes | — | `dockerhub` \| `ghcr` \| `acr` \| `ecr` |
| `registry-url` | no | `""` | Registry hostname; required for `acr`/`ecr` |
| `username` | no | `""` | Registry username (not needed for `ecr`, uses AWS creds) |
| `password` | no | `""` | Registry password/token |
| `tags` | no | `""` | Comma-separated extra tags |
| `dockerfile` | no | `./Dockerfile` | Path to Dockerfile |
| `context` | no | `.` | Build context |
| `build-args` | no | `""` | Newline-separated `KEY=VALUE` build args |
| `push` | no | `true` | Push after building |
| `scan` | no | `true` | Run Trivy scan before push |
| `fail-on-critical` | no | `true` | Fail build on CRITICAL findings |
| `platforms` | no | `linux/amd64` | Comma-separated buildx platforms |

## Outputs

| Name | Description |
|---|---|
| `image-ref` | Fully qualified image ref with the primary (SHA) tag |
| `digest` | Digest of the pushed image |
| `tags` | All applied tags, newline-separated |

## Permissions

```yaml
permissions:
  contents: read
  packages: write   # only if registry: ghcr
  id-token: write   # only if using OIDC (aws-login/azure-login/gcp-login) for acr/ecr
```

## Workflow Diagram

```
Code Push
   │
   ▼
Docker Login
   │
   ▼
Build Image
   │
   ▼
Tag Image
   │
   ▼
Scan Image
   │
   ▼
Push to Registry
```

## Example Usage

```yaml
- uses: jisinth/github-actions-library/actions/docker-build@v1
  with:
    image-name: my-app
    registry: ghcr
    username: ${{ github.actor }}
    password: ${{ secrets.GITHUB_TOKEN }}
```

See [`examples/ghcr.yml`](examples/ghcr.yml) and [`examples/ecr.yml`](examples/ecr.yml) for full workflows.

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `registry-url is required when registry=acr` | Missing `registry-url` for ACR/ECR | Pass the registry hostname explicitly |
| `unauthorized: authentication required` | Bad or missing credentials | Check `username`/`password` secrets or the login action ran first |
| Trivy step fails the job | CRITICAL/HIGH vulnerability found | Patch the base image or set `fail-on-critical: false` (not recommended) |

## Troubleshooting

- **Build is slow every run**: confirm `cache-from`/`cache-to: type=gha` is hitting cache — check the "Build image" step logs for `CACHED` layers.
- **Multi-arch build fails on a native step**: some Dockerfiles (e.g. those compiling native deps) need `platforms` restricted or `--platform=$BUILDPLATFORM` in the Dockerfile.
- **Wrong image pushed to `latest`**: `latest` is only applied when `GITHUB_REF_NAME` equals the repo's default branch — check branch protection/trigger config.

## Security Notes

- All third-party actions referenced inside `action.yml` are pinned to a commit SHA, not a mutable tag.
- Trivy scan runs against the locally built (unpushed) image so vulnerable images are never pushed when `fail-on-critical: true`.
- Never pass registry passwords via plain workflow inputs — always source them from `secrets`.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
