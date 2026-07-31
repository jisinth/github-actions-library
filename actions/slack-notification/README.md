# slack-notification

Composite action that posts a formatted status message to Slack via an incoming webhook.

## Overview

Designed for the end of a CI/CD pipeline (`workflows/cd.yml`, `workflows/release.yml`) to report success/failure with a link back to the run.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `webhook-url` | no | `""` | Slack incoming webhook URL. Empty = skip silently (no-op) — safe to wire up unconditionally in a pipeline where the webhook is optionally configured |
| `status` | yes | — | `success` \| `failure` \| `warning` \| `info` (controls attachment color) |
| `title` | yes | — | Message title |
| `message` | no | `""` | Message body |
| `channel` | no | `""` | Override the webhook's default channel |

## Outputs

None.

## Permissions

```yaml
permissions:
  contents: read
```

## Workflow Diagram

```
Deployment Finished
   │
   ▼
Slack
   │
   ▼
Teams
   │
   ▼
Email
   │
   ▼
Discord
```

## Example Usage

See [`example.yaml`](example.yaml).

```yaml
- uses: jisinth/github-actions-library/actions/slack-notification@v1
  if: always()
  with:
    webhook-url: ${{ secrets.SLACK_WEBHOOK_URL }}
    status: ${{ job.status }}
    title: "CI finished for ${{ github.repository }}"
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `curl: (22) The requested URL returned error: 404` | Webhook URL revoked or wrong | Regenerate the incoming webhook in Slack app settings |
| No message appears in channel | `channel` override points to a channel the webhook isn't installed in | Remove `channel` override or reinstall the webhook to that channel |

## Troubleshooting

- **Message posts but fields are empty**: confirm `github.repository`/`github.ref_name` context is available (not overridden by a matrix `strategy` renaming context).
- **Gating on whether a webhook is configured**: don't write `if: secrets.SLACK_WEBHOOK_URL != ''` — GitHub Actions rejects the `secrets` context inside `if:` conditionals (`Unrecognized named-value: 'secrets'`). Instead, always invoke this action and pass the secret straight through to `webhook-url`; it no-ops when the value is empty.

## Security Notes

- `webhook-url` must be stored as a secret — it grants posting rights to the channel with no further auth.
- Do not echo the webhook URL in logs; this action never prints it.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
