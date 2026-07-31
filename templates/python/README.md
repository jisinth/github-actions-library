# Python template

Copy-paste starter workflows for a Python repo consuming `github-actions-library`.

## Files

| File | Copy to | Purpose |
|---|---|---|
| [`ci.yml`](ci.yml) | `.github/workflows/ci.yml` | Ruff lint + pytest with coverage, on push/PR to `main` |
| [`docker.yml`](docker.yml) | `.github/workflows/docker.yml` | Build & push image to GHCR on push to `main` |
| [`security.yml`](security.yml) | `.github/workflows/security.yml` | Weekly + per-PR Trivy filesystem scan |

## Prerequisites

- `requirements.txt` at repo root.
- `ruff` and `pytest`/`pytest-cov` listed as dev dependencies.
- `Dockerfile` at repo root if using `docker.yml`.

## Customizing

Swap `ruff check .` / `pytest --cov` for your project's actual lint/test commands (e.g. `flake8`, `tox`); see [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) for all `ci` inputs.
