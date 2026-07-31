# release

Composite action that creates a GitHub Release from a tag, with auto-generated or custom notes and optional asset uploads.

## Overview

Pairs with `workflows/release.yml`, which triggers on tag creation and typically calls this action followed by a notification step.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `tag-name` | no | triggering ref | Tag to release |
| `generate-notes` | no | `true` | Auto-generate notes from merged PRs |
| `notes-file` | no | `""` | Custom notes file, overrides `generate-notes` |
| `assets` | no | `""` | Newline-separated glob patterns to upload |
| `draft` | no | `false` | Create as draft |
| `prerelease` | no | `false` | Mark as prerelease |
| `github-token` | yes | — | Token used to create the release |

## Outputs

| Name | Description |
|---|---|
| `release-url` | URL of the created release |
| `release-id` | ID of the created release |

## Permissions

```yaml
permissions:
  contents: write
```

## Workflow Diagram

```
Tag Created
   │
   ▼
Generate Release Notes
   │
   ▼
Create GitHub Release
   │
   ▼
Upload Assets
   │
   ▼
Notify Team
```

## Example Usage

```yaml
on:
  push:
    tags: ["v*"]

permissions:
  contents: write

jobs:
  release:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: jisinth/github-actions-library/actions/release@v1
        with:
          assets: |
            dist/*.tar.gz
            dist/*.zip
          github-token: ${{ secrets.GITHUB_TOKEN }}
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `Resource not accessible by integration` | Missing `contents: write` permission | Add it to the job `permissions` block |
| `Tag ... does not exist` | Workflow ran on a push that isn't a tag ref | Guard the job with `if: startsWith(github.ref, 'refs/tags/')` |
| Assets missing from the release | Glob in `assets` didn't match anything (e.g. build step ran after this action) | Ensure build artifacts exist before this step; verify the glob path |

## Troubleshooting

- **Auto-generated notes are empty**: GitHub's auto-notes need a previous tag to diff against — ensure this isn't the first tag, or provide `notes-file`.

## Security Notes

- Use the default `GITHUB_TOKEN` (scoped to this repo) rather than a broader PAT unless cross-repo release automation is required.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
