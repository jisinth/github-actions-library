# helm-deploy

Composite action that lints, template-validates, packages (optionally), and upgrades/installs a Helm chart, then verifies the release's pods are healthy.

## Overview

Requires an existing `kubectl` context (set up by a prior cloud-login + `get-credentials` step) since it dry-run validates rendered manifests against the live cluster API and verifies pod status post-deploy.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `chart-path` | yes | — | Path to the chart directory |
| `release-name` | yes | — | Helm release name |
| `namespace` | yes | — | Target namespace |
| `values-file` | no | `""` | Path to a values file |
| `set-values` | no | `""` | Comma-separated `--set` overrides |
| `version` | no | `""` | Chart version to package |
| `create-namespace` | no | `true` | Create namespace if missing |
| `wait-timeout` | no | `5m` | `helm upgrade --wait` timeout |

## Outputs

| Name | Description |
|---|---|
| `release-status` | `deployed` \| `failed` |

## Permissions

```yaml
permissions:
  contents: read
  id-token: write   # for the cloud login action that provides kubectl context
```

## Workflow Diagram

```
Package Chart
   │
   ▼
Lint Chart
   │
   ▼
Template Validation
   │
   ▼
Upgrade Install
   │
   ▼
Verify Pods
```

## Example Usage

See [`examples/deploy.yml`](examples/deploy.yml). Example values: [`helm-values.yaml`](helm-values.yaml).

```yaml
- uses: jisinth/github-actions-library/actions/helm-deploy@v1
  with:
    chart-path: charts/my-app
    release-name: my-app
    namespace: production
    values-file: charts/my-app/values-prod.yaml
    set-values: image.tag=${{ github.sha }}
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `Error: INSTALLATION FAILED: cannot re-use a name` | Prior failed release left in a bad state | `helm uninstall` the stuck release or use `helm upgrade --install` (already default here) |
| Template validation dry-run fails | Rendered manifest invalid against live API (e.g. missing CRD) | Install required CRDs first or check `apiVersion` compatibility |
| Verify pods step fails after successful upgrade | Pods pending/crashlooping after Helm reports success (`--wait` covers readiness, not steady-state) | Check `kubectl describe pod` / `kubectl logs` in the namespace |

## Troubleshooting

- **Chart lint passes but template validation fails**: lint only checks chart structure, not rendered output against the cluster — check CRDs and RBAC exist.
- **Timeout waiting for release**: increase `wait-timeout` for charts with slow-starting dependencies (e.g. database migrations as hooks).

## Security Notes

- Namespace-scoped RBAC recommended for the CI identity; avoid `cluster-admin`.
- Do not bake secrets into `values-file` — use `--set` sourced from `secrets`, or a secrets-manager-backed values provider.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
