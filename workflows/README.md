# A note on this directory

GitHub only allows a `workflow_call` workflow to be referenced via `uses:` when it lives in a repository's **`.github/workflows/`** directory — a file at `workflows/ci.yml` (this directory) cannot be invoked remotely with `uses: jisinth/github-actions-library/workflows/ci.yml@v1`.

To keep the reusable workflows actually usable, the canonical, invocable copies live in [`.github/workflows/`](../.github/workflows/). This directory is kept as the structural home described in the project goals doc; treat the files here as the design reference, and `.github/workflows/` as the source of truth to `uses:` from other repos.

| Workflow | Canonical location |
|---|---|
| CI Pipeline | [`.github/workflows/ci.yml`](../.github/workflows/ci.yml) |
| CD Pipeline | [`.github/workflows/cd.yml`](../.github/workflows/cd.yml) |
| Docker Build | [`.github/workflows/docker.yml`](../.github/workflows/docker.yml) |
| Terraform | [`.github/workflows/terraform.yml`](../.github/workflows/terraform.yml) |
| Kubernetes | [`.github/workflows/kubernetes.yml`](../.github/workflows/kubernetes.yml) |
| Helm | [`.github/workflows/helm.yml`](../.github/workflows/helm.yml) |
| Security | [`.github/workflows/security.yml`](../.github/workflows/security.yml) |
| Release | [`.github/workflows/release.yml`](../.github/workflows/release.yml) |
| Lint | [`.github/workflows/lint.yml`](../.github/workflows/lint.yml) |
| Pull Request Validation | [`.github/workflows/pull-request.yml`](../.github/workflows/pull-request.yml) |
