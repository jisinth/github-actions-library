# EKS example

End-to-end pipeline: build → push to Amazon ECR → deploy to Elastic Kubernetes Service, using the `cd.yml` reusable workflow.

## Required repo secrets

| Secret | Purpose |
|---|---|
| `AWS_ROLE_ARN` | OIDC federated login (see [`actions/aws-login`](../../actions/aws-login/)) |
| `SLACK_WEBHOOK_URL` | Optional deploy notification |

## Prerequisites

- An EKS cluster named `my-eks-cluster` in `us-east-1`, with the IAM role mapped in `aws-auth`/access entries.
- An ECR repository matching `image-name` in the same account/region.

Copy [`deploy.yml`](deploy.yml) to `.github/workflows/deploy.yml` and adjust names/regions.
