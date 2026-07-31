# AKS example

End-to-end pipeline: build → push to ACR → deploy to Azure Kubernetes Service, using the `cd.yml` reusable workflow.

## Required repo secrets

| Secret | Purpose |
|---|---|
| `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID` | OIDC federated login (see [`actions/azure-login`](../../actions/azure-login/)) |
| `SLACK_WEBHOOK_URL` | Optional deploy notification |

## Prerequisites

- An AKS cluster named `my-aks-cluster` in a resource group `my-aks-cluster-rg` (see [`.github/workflows/kubernetes.yml`](../../.github/workflows/kubernetes.yml) for the exact `az aks get-credentials` call).
- An ACR instance at `myregistry.azurecr.io` with the Azure AD app granted `AcrPush`.

Copy [`deploy.yml`](deploy.yml) to `.github/workflows/deploy.yml` and adjust names/URLs.
