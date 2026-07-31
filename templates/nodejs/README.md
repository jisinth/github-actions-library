# Node.js template

Copy-paste starter workflows for a Node.js repo consuming `github-actions-library`.

## Files

| File | Copy to | Purpose |
|---|---|---|
| [`ci.yml`](ci.yml) | `.github/workflows/ci.yml` | Lint, test with coverage, on push/PR to `main` |
| [`docker.yml`](docker.yml) | `.github/workflows/docker.yml` | Build & push image to GHCR on push to `main` |
| [`release.yml`](release.yml) | `.github/workflows/release.yml` | Create a GitHub Release + Slack notify on tag push |

## Prerequisites

- `package.json` with `lint` and `test` scripts.
- `Dockerfile` at repo root (see [`actions/docker-build`](../../actions/docker-build/)).
- Repo secret `SLACK_WEBHOOK_URL` if using `release.yml`'s notification.

## Customizing

Adjust `runtime-version`, `image-name`, and script commands to match your project; see each reusable workflow's inputs in [`.github/workflows/`](../../.github/workflows/) for the full list of options.
