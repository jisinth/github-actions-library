# trivy-scan

Composite action that runs Trivy (filesystem/image/IaC config), Gitleaks (secrets), Checkov (IaC misconfig), and Grype (SBOM/dependency) scans, then uploads a combined SARIF report to GitHub code scanning.

## Overview

Despite the directory name, this action is the umbrella "Security" scan step referenced by `workflows/security.yml` — Trivy is the primary scanner, with Gitleaks/Checkov/Grype as optional additional layers.

## Inputs

| Name | Required | Default | Description |
|---|---|---|---|
| `scan-type` | no | `fs` | `fs` \| `image` \| `config` (Trivy scan mode) |
| `image-ref` | no | `""` | Image ref when `scan-type: image` |
| `scan-path` | no | `.` | Path scanned by Trivy/Checkov/Grype |
| `severity` | no | `CRITICAL,HIGH` | Severities to report |
| `fail-on-findings` | no | `true` | Fail the job on findings at/above `severity` |
| `run-gitleaks` | no | `true` | Enable Gitleaks secrets scan |
| `run-checkov` | no | `true` | Enable Checkov IaC scan |
| `run-grype` | no | `true` | Enable Grype SBOM scan |

## Outputs

| Name | Description |
|---|---|
| `sarif-path` | Path to the primary SARIF report uploaded to code scanning |

## Permissions

```yaml
permissions:
  contents: read
  security-events: write   # to upload SARIF to code scanning
```

## Workflow Diagram

```
Checkout
   │
   ▼
Trivy Scan
   │
   ▼
Secrets Scan (Gitleaks)
   │
   ▼
Dependency Scan (Grype)
   │
   ▼
SARIF Upload
   │
   ▼
Security Report
```

## Example Usage

```yaml
permissions:
  contents: read
  security-events: write

steps:
  - uses: actions/checkout@v4
  - uses: jisinth/github-actions-library/actions/trivy-scan@v1
    with:
      scan-type: fs
      scan-path: .
```

## Common Errors

| Error | Cause | Fix |
|---|---|---|
| `Resource not accessible by integration` on SARIF upload | Missing `security-events: write` permission | Add it to the calling workflow/job |
| Job fails immediately with no findings printed | `image-ref` not set while `scan-type: image` | Provide `image-ref`, typically from `docker-build`'s `image-ref` output |
| Gitleaks flags a false positive | Test fixtures or example secrets in repo | Add a `.gitleaks.toml` allowlist entry, don't disable the scan repo-wide |

## Troubleshooting

- **Scan takes much longer on image mode**: image scans pull the full image layer set; use `docker-build`'s local cache/build-in-job pattern to avoid a redundant pull.
- **SARIF upload succeeds but no annotations appear on PR**: code scanning alerts on PRs require the workflow to run on `pull_request` (not just `push`) with the same `security-events: write` permission.

## Security Notes

- All four scanners default to failing the build on CRITICAL/HIGH findings — treat `fail-on-findings: false` as an explicit, reviewed exception, not a default.
- SARIF upload happens on `always()` so partial scan results are still visible even if an earlier scanner step fails the job.

## Version History

See [CHANGELOG.md](CHANGELOG.md).
