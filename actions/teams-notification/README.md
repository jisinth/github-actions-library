# teams-notification

Composite action that posts a formatted status card to Microsoft Teams via an incoming webhook.

## Overview

Same trigger points as `slack-notification` — typically run in parallel with it at the end of `workflows/cd.yml` or `workflows/release.yml`.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `webhook-url` | no | `""` | Teams incoming webhook URL. Empty = skip silently (no-op) — safe to wire up unconditionally in a pipeline where the webhook is optionally configured |
| `status` | yes | — | `success` \| `failure` \| `warning` \| `info` |
| `title` | yes | — | Message title |
| `message` | no | `""` | Message body |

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

```yaml
- uses: jisinth/github-actions-library/actions/teams-notification@v1
  if: always()
  with:
    webhook-url: ${{ secrets.TEAMS_WEBHOOK_URL }}
    status: ${{ job.status }}
    title: "CI finished for ${{ github.repository }}"
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `400 Bad Request` from Teams | Malformed JSON (usually unescaped quotes in `title`/`message`) | Avoid embedding raw double quotes; keep messages plain text |
| No card appears | Using a classic "Incoming Webhook" connector that's been deprecated by Microsoft | Recreate the webhook using the Teams "Workflows" app |

## Troubleshooting

- **Card renders but theme color is ignored**: some Teams clients don't render `themeColor` on `MessageCard` — this is a client limitation, not an action bug.
- **Gating on whether a webhook is configured**: don't write `if: secrets.TEAMS_WEBHOOK_URL != ''` — GitHub Actions rejects the `secrets` context inside `if:` conditionals (`Unrecognized named-value: 'secrets'`). Instead, always invoke this action and pass the secret straight through to `webhook-url`; it no-ops when the value is empty.

## Security Notes

- `webhook-url` must be stored as a secret.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
