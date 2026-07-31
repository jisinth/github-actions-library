# GKE example

End-to-end pipeline: build → push to GHCR → deploy to Google Kubernetes Engine, using the `cd.yml` reusable workflow.

## Required repo secrets

| Secret | Purpose |
|---|---|
| `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_SERVICE_ACCOUNT` | Workload Identity Federation login (see [`actions/gcp-login`](../../actions/gcp-login/)) |
| `SLACK_WEBHOOK_URL` | Optional deploy notification |

## Prerequisites

- A GKE cluster named `my-gke-cluster` in zone `us-central1-a`.
- The impersonated service account granted `roles/container.developer` (or narrower) on the cluster's project.

Copy [`deploy.yml`](deploy.yml) to `.github/workflows/deploy.yml` and adjust names/zones.
