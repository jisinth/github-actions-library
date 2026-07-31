# Contributing

## Adding or changing a composite action

1. Live under `actions/<name>/`.
2. Must contain: `action.yml`, `README.md` (Overview, Inputs, Outputs, Permissions, Workflow Diagram, Example Usage, Common Errors, Troubleshooting, Security Notes, Version History), and a `CHANGELOG.md`.
3. Pin any third-party actions used inside the composite to a full commit SHA.
4. Add or update an example under `actions/<name>/examples/` if inputs changed.

## Adding or changing a reusable workflow

1. Live under `workflows/`.
2. Must declare `on: workflow_call` with explicit `inputs`, `secrets`, and `outputs` — no implicit context leakage.
3. Update the relevant `templates/<lang>/` starter if the workflow's inputs changed in a breaking way.

## Style

- Lint with `actionlint` before committing.
- Keep step names short and imperative ("Run tests", not "This step runs the test suite").
- Prefer composite actions over duplicated step blocks across workflows.
- Never hardcode secrets or credentials in examples — use `${{ secrets.* }}` placeholders.

## Versioning & releases

- Follow semver for tags (`v1.2.3`) and maintain major-version aliases (`v1`, `v2`) per [docs/best-practices.md](docs/best-practices.md#version-pinning-for-actions).
- Update the root `README.md` roadmap section when a milestone lands.
- Use `actions/release` (this repo's own release action) to cut releases — see [actions/release/README.md](actions/release/README.md).

## Pull requests

- One logical change per PR.
- CI (`workflows/pull-request.yml`) must pass: lint, tests, Terraform validate, Docker build, security scan.
- Include before/after workflow run links in the PR description when changing pipeline behavior.
