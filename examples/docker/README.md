# Docker-only example

Standalone build → scan → push pipeline using the `docker-build` composite action directly, without a Kubernetes deploy step — useful for library/CLI images that aren't deployed as a service.

Copy [`build-and-push.yml`](build-and-push.yml) to `.github/workflows/build-and-push.yml`. Requires no extra secrets beyond the built-in `GITHUB_TOKEN` when pushing to GHCR.
