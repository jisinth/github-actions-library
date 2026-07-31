# GitHub Actions Best Practices

Conventions this library follows and recommends to consumers.

## Reusable workflows

- Callable (`workflow_call`) workflows must live in a repository's `.github/workflows/` directory — GitHub will not resolve `uses:` against any other path. This library's canonical copies live in [`.github/workflows/`](../.github/workflows/); see [`workflows/README.md`](../workflows/README.md) for why a top-level `workflows/` directory also exists as a design reference.
- Declare `inputs`, `secrets`, and `outputs` explicitly on every `workflow_call` trigger — never rely on implicit context leaking from the caller.
- Prefer `secrets: inherit` only at the top of a call chain you control end-to-end; for a general-purpose library, name secrets explicitly so consumers know exactly what to configure.

## Composite actions

- Package repeated step sequences (login → build → scan → push) as a composite action under `actions/<name>/action.yml` rather than duplicating steps across workflows.
- Composite actions can't declare their own `permissions:` — the calling job must grant them.
- Reference third-party actions used *inside* a composite action by commit SHA (see [Version pinning](#version-pinning-for-actions)) — composite actions don't get Dependabot version-bump PRs the way a workflow's direct `uses:` does, so pin tightly.

## Matrix builds

Use `strategy.matrix` to fan out over runtime versions or OSes instead of duplicating jobs:

```yaml
strategy:
  fail-fast: false
  matrix:
    node-version: ["18", "20", "22"]
jobs:
  test:
    uses: jisinth/github-actions-library/.github/workflows/ci.yml@v1
    with:
      runtime: node
      runtime-version: ${{ matrix.node-version }}
```

## Secret management

- Never hardcode credentials in workflow YAML or composite action defaults.
- Prefer OIDC federated login (`aws-login`, `azure-login`, `gcp-login`) over long-lived cloud credentials stored as secrets.
- Scope secrets to the narrowest environment that needs them (repo vs. org vs. environment secrets) — production deploy credentials belong on a protected `environment`, not a repo-wide secret.

## OIDC authentication

All three cloud login actions in this library use OIDC:

```yaml
permissions:
  id-token: write   # required for any OIDC-based cloud login
  contents: read
```

Configure the trust relationship (IAM role trust policy / Azure federated credential / GCP Workload Identity Pool provider) to match the specific `repo:org/repo:ref:refs/heads/main` claim — not a wildcard — to prevent other repos or branches from assuming the same identity.

## Dependency caching

- Use the built-in `cache:` option on `actions/setup-node`, `setup-python`, `setup-java`, `setup-go` rather than a manual `actions/cache` step where available.
- `docker-build` uses `cache-from: type=gha` / `cache-to: type=gha,mode=max` for Buildx layer caching — no extra setup required.

## Concurrency control

Cancel superseded runs on the same ref to avoid racing deploys:

```yaml
concurrency:
  group: ${{ github.workflow }}-${{ github.ref }}
  cancel-in-progress: true
```

For deploy workflows, omit `cancel-in-progress` (or scope the group to exclude `main`) so an in-flight production deploy is never killed mid-rollout.

## Environment protection rules

Gate `apply`/deploy jobs behind a GitHub `environment` with required reviewers:

```yaml
jobs:
  deploy:
    environment: production
    steps: [...]
```

This library's `terraform` action's `apply` input and `kubernetes.yml`/`helm.yml` reusable workflows are designed to sit behind an `environment: production` gate in the calling workflow.

## Self-hosted runners

- Label self-hosted runners specifically (e.g. `[self-hosted, linux, gpu]`) and pin `runs-on` to that label set — never fall back silently to `ubuntu-latest` for workloads that require self-hosted capabilities.
- Treat self-hosted runners as untrusted-by-default for public repos: restrict which workflows/branches can target them via runner group permissions, since a malicious PR could otherwise execute arbitrary code on your infrastructure.

## Version pinning for actions

- Pin third-party actions to a full commit SHA, with the human-readable version as a trailing comment (`uses: foo/bar@<sha> # v1.2.3`) — tags are mutable and a compromised upstream tag is a supply-chain risk.
- Pin actions *within this library* (`jisinth/github-actions-library/...@v1`) to a major-version tag, and maintain that tag as a moving alias to the latest compatible release, per semver. Consumers who need reproducibility can pin to a specific `vX.Y.Z` tag or commit SHA instead.
- Re-tag major version aliases (`v1`, `v2`) after each release; never force-move a *minor/patch* tag once published.
