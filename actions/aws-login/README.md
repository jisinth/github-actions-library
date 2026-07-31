# aws-login

Thin wrapper around `aws-actions/configure-aws-credentials` for OIDC-based AWS authentication — no static access keys.

## Overview

Requires the caller's job to declare `permissions: id-token: write` and the target IAM role to trust this repo's OIDC provider (`token.actions.githubusercontent.com`).

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `role-to-assume` | yes | — | ARN of the IAM role to assume |
| `aws-region` | yes | — | AWS region |
| `role-session-name` | no | `gha-<run_id>` | Session name for auditing |

## Outputs

None (exports AWS credentials to the job environment via the underlying action).

## Permissions

```yaml
permissions:
  id-token: write
  contents: read
```

## Example Usage

```yaml
- uses: jisinth/github-actions-library/actions/aws-login@v1
  with:
    role-to-assume: ${{ secrets.AWS_ROLE_ARN }}
    aws-region: us-east-1
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `Not authorized to perform sts:AssumeRoleWithWebIdentity` | Role's trust policy doesn't allow this repo/branch | Update the trust policy `Condition` to match `repo:org/repo:ref:refs/heads/main` (or the relevant claim) |
| `Credentials could not be loaded` in later steps | Missing `id-token: write` permission on the job | Add it to the workflow/job `permissions` block |

## Troubleshooting

- **Works on `main`, fails on PRs from forks**: forked PRs don't receive OIDC tokens for security reasons — gate deploy steps to non-fork events.

## Security Notes

- No AWS access keys are stored as GitHub secrets — this is the primary reason to use this action over manual `aws configure`.
- Scope the IAM role's trust policy to specific repos/branches, not `repo:org/*:*`.

## Version History

- **1.0.0** (2026-01-01) — Initial release.
