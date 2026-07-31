# Changelog

## [Unreleased]

### Changed

- `webhook-url` is now optional (default `""`) and the action no-ops silently when it's empty, instead of requiring callers to gate the step with `if: secrets.* != ''` — which GitHub Actions rejects (`secrets` context isn't allowed in `if:` conditionals).

## [1.0.0] - 2026-01-01

### Added

- Initial release: webhook-based Slack notification with status coloring.
