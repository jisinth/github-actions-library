# azure-login

Thin wrapper around `azure/login` for OIDC-based (federated credential) Azure authentication — no client secret stored.

## Overview

Requires the caller's job to declare `permissions: id-token: write` and an Azure AD app registration with a federated credential trusting this repo's GitHub Actions OIDC issuer.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `client-id` | yes | — | Azure AD application (client) ID |
| `tenant-id` | yes | — | Azure AD tenant ID |
| `subscription-id` | yes | — | Azure subscription ID |

## Outputs

None (the Azure CLI/session is authenticated for subsequent steps).

## Permissions

```yaml
permissions:
  id-token: write
  contents: read
```

## Example Usage

```yaml
- uses: jisinth/github-actions-library/actions/azure-login@v1
  with:
    client-id: ${{ secrets.AZURE_CLIENT_ID }}
    tenant-id: ${{ secrets.AZURE_TENANT_ID }}
    subscription-id: ${{ secrets.AZURE_SUBSCRIPTION_ID }}
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `AADSTS70021: No matching federated identity record found` | Federated credential subject doesn't match the workflow's repo/branch/environment | Update the app registration's federated credential subject identifier |
| `Login failed with Error: Using auth-type: SERVICE_PRINCIPAL...` | Missing `id-token: write` | Add it to the job `permissions` block |

## Troubleshooting

- **Works locally with `az login` but not in CI**: local `az login` uses interactive/device-code auth; CI must use the federated credential path above — don't mix in a `client-secret`.

## Security Notes

- No client secret is stored as a GitHub secret; the federated credential trust relationship replaces it.
- Scope the federated credential subject to specific branches/environments, not `*`.

## Version History

- **1.0.0** (2026-01-01) — Initial release.
