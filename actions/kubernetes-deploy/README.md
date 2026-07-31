# kubernetes-deploy

Composite action that authenticates to a cluster, updates a Deployment's image, waits for rollout, runs an optional health check, and automatically rolls back on failure.

## Overview

Assumes cluster authentication (`kubectl` context) has already been configured by a cloud-specific step before this action runs — see [Example Usage](#example-usage) for AKS/EKS/GKE auth.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `cluster-type` | yes | — | `aks` \| `eks` \| `gke` (informational; used in logs) |
| `cluster-name` | yes | — | Target cluster name |
| `namespace` | yes | — | Kubernetes namespace |
| `deployment` | yes | — | Deployment name to update |
| `container` | yes | — | Container name within the Deployment |
| `image` | yes | — | Fully qualified image ref to deploy |
| `manifests-path` | no | `""` | Manifests to `kubectl apply` before the image update |
| `rollout-timeout` | no | `300s` | `kubectl rollout status` timeout |
| `health-check-url` | no | `""` | URL to curl post-rollout |
| `auto-rollback` | no | `true` | Roll back automatically on failure |

## Outputs

| Name | Description |
|---|---|
| `rollout-status` | `success` \| `rolled-back` \| `failed` |

## Permissions

No GitHub token permissions beyond `contents: read`. Cluster access is via `kubectl` context set up by a prior cloud-login step (`aws-login`, `azure-login`, `gcp-login`) plus that provider's `get-credentials` CLI call.

## Workflow Diagram

```
Docker Image Ready
   │
   ▼
Authenticate Cluster
   │
   ▼
Update Image
   │
   ▼
kubectl Apply
   │
   ▼
Wait Rollout
   │
   ▼
Health Check
   │
   ▼
Rollback if Failed
```

## Example Usage

```yaml
- uses: jisinth/github-actions-library/actions/aws-login@v1
  with:
    role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
    aws-region: us-east-1

- run: aws eks update-kubeconfig --name my-cluster --region us-east-1

- uses: jisinth/github-actions-library/actions/kubernetes-deploy@v1
  with:
    cluster-type: eks
    cluster-name: my-cluster
    namespace: production
    deployment: my-app
    container: my-app
    image: ghcr.io/org/my-app:abc1234
    health-check-url: https://my-app.internal/healthz
```

See [`examples/aks`](../../examples/aks/), [`examples/eks`](../../examples/eks/), [`examples/gke`](../../examples/gke/) at the repo root for full cluster-auth-to-deploy pipelines.

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `error: deployment "x" not found` | Wrong `namespace`/`deployment` or `kubectl` context not pointed at the right cluster | Verify the preceding auth + `get-credentials` step targets `cluster-name` |
| `Waiting for deployment rollout to finish` never completes | Bad image, failing readiness probe, or insufficient resources | Check `kubectl describe pod` / `kubectl logs`; rollback runs automatically if `auto-rollback: true` |
| Health check fails but rollout succeeded | App up but not serving on `health-check-url` yet, or wrong URL/path | Increase startup probe delay or verify the URL is reachable from the runner |

## Troubleshooting

- **Rollback didn't trigger**: confirm `auto-rollback` is `true` (default) and that the failure occurred in the `deploy` step, not a prior `kubectl apply` of unrelated manifests.
- **Stuck rollout on canary-style deployments**: `rollout-timeout` may be too short for a slow-draining old ReplicaSet — increase it.

## Security Notes

- This action does not manage cloud credentials itself — always pair it with a scoped OIDC login action rather than long-lived kubeconfig secrets.
- Namespace-scoped RBAC is recommended for the identity used to run `kubectl` — avoid cluster-admin in CI.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
