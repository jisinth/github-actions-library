# sonarqube

Composite action that runs SonarQube/SonarCloud static analysis and enforces the project's quality gate.

## Overview

Run this after your build/test step so coverage reports are present for Sonar to ingest — see `workflows/pull-request.yml` and `templates/java/sonarqube.yml` for placement in a full pipeline.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `sonar-host-url` | no | `""` | SonarQube server URL; omit for SonarCloud |
| `sonar-token` | yes | — | Auth token |
| `project-key` | yes | — | Sonar project key |
| `organization` | no | `""` | SonarCloud organization key |
| `quality-gate-wait` | no | `true` | Wait for and enforce the quality gate |
| `extra-args` | no | `""` | Additional `sonar-scanner` CLI args |

## Outputs

| Name | Description |
|---|---|
| `quality-gate-status` | `PASSED` \| `FAILED` \| `NONE` |

## Permissions

```yaml
permissions:
  contents: read
```

## Workflow Diagram

```
Checkout
   │
   ▼
Build
   │
   ▼
Sonar Analysis
   │
   ▼
Quality Gate
   │
   ▼
Fail if Quality Gate Fails
```

## Example Usage

```yaml
- uses: jisinth/github-actions-library/actions/sonarqube@v1
  with:
    project-key: my-org_my-app
    organization: my-org
    sonar-token: ${{ secrets.SONAR_TOKEN }}
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `Not authorized. Please check the properties sonar.login...` | Invalid/expired `sonar-token` | Rotate the token in Sonar and update the repo/org secret |
| Quality gate step times out | Sonar server slow to compute the gate, or `timeout-minutes` too low | Increase the action's step timeout or check server load |
| No coverage shown in Sonar | Coverage report not generated before this step, or wrong `sonar.coverage.jacoco.xmlReportPaths` (etc.) | Run tests with coverage first; pass the report path via `extra-args` |

## Troubleshooting

- **Quality gate always `NONE`**: `quality-gate-wait: false` or the project has no gate configured server-side.
- **Shallow-clone blame warnings**: SonarQube uses git blame for new-code detection — use `actions/checkout` with `fetch-depth: 0`.

## Security Notes

- `sonar-token` must come from `secrets`, never hardcoded.
- Scope the token to the specific project when supported by your Sonar edition.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
