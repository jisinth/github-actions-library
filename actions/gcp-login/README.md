# gcp-login

Thin wrapper around `google-github-actions/auth` + `setup-gcloud` for Workload Identity Federation — no service account JSON key stored.

## Overview

Requires the caller's job to declare `permissions: id-token: write` and a Workload Identity Pool/Provider configured to trust this repo's OIDC token, plus IAM binding allowing that provider to impersonate `service-account`.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `workload-identity-provider` | yes | — | Full resource name, e.g. `projects/123/locations/global/workloadIdentityPools/pool/providers/provider` |
| `service-account` | yes | — | Email of the service account to impersonate |

## Outputs

None (authenticates the `gcloud` CLI and ADC for subsequent steps).

## Permissions

```yaml
permissions:
  id-token: write
  contents: read
```

## Example Usage

```yaml
- uses: jisinth/github-actions-library/actions/gcp-login@v1
  with:
    workload-identity-provider: ${{ secrets.GCP_WORKLOAD_IDENTITY_PROVIDER }}
    service-account: ${{ secrets.GCP_SERVICE_ACCOUNT }}
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `permission_denied: The caller does not have permission` | Missing `roles/iam.workloadIdentityUser` binding on the service account for this repo's principal | Add the IAM binding scoped to the specific repo attribute condition |
| `unable to generate Google Cloud federated token` | Missing `id-token: write` permission | Add it to the job `permissions` block |

## Troubleshooting

- **Auth succeeds but `gcloud` commands fail with 403**: authentication succeeded but the impersonated service account lacks the target resource-level IAM role — that's separate from the WIF trust relationship.

## Security Notes

- No long-lived service account key is stored as a GitHub secret.
- Scope the Workload Identity Pool provider's attribute condition to specific repos, not `assertion.repository_owner` alone.

## Version History

- **1.0.0** (2026-01-01) — Initial release.
