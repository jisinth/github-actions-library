# terraform

Composite action that runs `fmt`, `validate`, `init`, `plan`, and (gated) `apply` for a Terraform root module, across AWS, Azure, and GCP.

## Overview

Applies are gated behind `apply: true` so the default behavior in pull requests is plan-only. Combine with `workflows/terraform.yml` for the full PR → approval → apply flow.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `working-directory` | no | `.` | Root module directory |
| `command` | yes | — | `fmt` \| `validate` \| `plan` \| `apply` |
| `terraform-version` | no | pinned in `terraform-version.txt` | Override Terraform version |
| `var-file` | no | `""` | Path to `.tfvars` |
| `backend-config` | no | `""` | Path to backend config file |
| `apply` | no | `false` | Safety gate — must be explicitly `true` to run `terraform apply` |
| `post-plan-comment` | no | `true` | Post plan result as a PR comment |

## Outputs

| Name | Description |
|---|---|
| `plan-exitcode` | `0` = no changes, `2` = changes present (from `-detailed-exitcode`) |
| `fmt-outcome` | Outcome of the `terraform fmt -check` step |

## Permissions

```yaml
permissions:
  contents: read
  id-token: write       # for cloud OIDC login actions
  pull-requests: write   # to post the plan comment
```

## Workflow Diagram

```
Pull Request
   │
   ▼
Terraform Format
   │
   ▼
Terraform Validate
   │
   ▼
Terraform Init
   │
   ▼
Terraform Plan
   │
   ▼
Approval
   │
   ▼
Terraform Apply
```

## Example Usage

See [`examples/aws.yml`](examples/aws.yml), [`examples/azure.yml`](examples/azure.yml), [`examples/gcp.yml`](examples/gcp.yml).

```yaml
- uses: jisinth/github-actions-library/actions/terraform@v1
  with:
    working-directory: infra
    command: plan
    var-file: envs/prod.tfvars
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `Backend configuration changed` | Stale `.terraform` state from a prior run on the same runner | Ensure a clean checkout per job; avoid caching `.terraform/` |
| `terraform fmt -check` fails | Unformatted `.tf` files | Run `terraform fmt -recursive` locally and commit |
| Apply step does nothing | `apply` input left at default `false` | Set `apply: true` explicitly, typically only on the `main` branch after approval |

## Troubleshooting

- **Plan differs between local and CI**: check provider version pinning (`required_providers`) and that CI uses the same `terraform-version`.
- **State lock errors**: another run or a local `terraform apply` holds the lock — check your backend's lock table/blob.

## Security Notes

- `apply` requires an explicit opt-in input; there is no implicit apply-on-plan behavior.
- Use OIDC login actions (`aws-login`, `azure-login`, `gcp-login`) instead of long-lived cloud credentials.
- Never commit `.tfvars` or backend config files containing secrets — pass sensitive values via `TF_VAR_*` environment variables backed by `secrets`.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
