# github-actions-library

A collection of reusable GitHub Actions workflows and composite actions for CI/CD, security, infrastructure, Kubernetes, Docker, and cloud deployments.

## Why

Instead of copy-pasting the same CI/CD YAML across every repo, pull it from one versioned, tested, documented source.

## Structure

| Path | Purpose |
|---|---|
| [`actions/`](actions/) | Composite actions (Docker build, Terraform, Kubernetes, Helm, security scanning, notifications, cloud login, release) |
| [`workflows/`](workflows/) | Reusable workflows (`workflow_call`) wiring the actions above into full pipelines |
| [`templates/`](templates/) | Copy-paste starter workflows per language/runtime |
| [`examples/`](examples/) | End-to-end example configs for AKS, EKS, GKE, and plain Docker |
| [`scripts/`](scripts/) | Standalone helper scripts used by actions and local dev |
| [`docs/`](docs/) | Best practices and deeper reference docs |

## Quick start

Reference a reusable workflow from your own repo:

```yaml
jobs:
  ci:
    uses: jisinth/github-actions-library/.github/workflows/ci.yml@v1
    with:
      runtime: node
      node-version: "20"
```

Or use a single composite action:

```yaml
steps:
  - uses: jisinth/github-actions-library/actions/docker-build@v1
    with:
      image-name: my-app
      registry: ghcr.io
```

> Pin to a tag (`@v1`) or full commit SHA in production. Avoid `@main`. See [docs/best-practices.md](docs/best-practices.md#version-pinning-for-actions).

## Versioning

This repo follows the roadmap in [ROADMAP](#roadmap) below and tags releases as `v1`, `v2`, etc. Each action/workflow's own `CHANGELOG.md` tracks per-component history.

## Roadmap

- **v1.0** — CI, Docker, Terraform, Kubernetes
- **v2.0** — Helm, SonarQube, Trivy, Slack notifications
- **v3.0** — Azure/AWS/GCP login, reusable workflows
- **v4.0** — Multi-environment deployments, matrix builds, composite actions, release automation
- **v5.0** — AI-generated release notes, AI workflow optimization, policy-as-code validation, cost estimation before deployment

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

## License

[MIT](LICENSE)
