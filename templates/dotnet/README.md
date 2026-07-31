# .NET template

Copy-paste starter workflows for a .NET repo consuming `github-actions-library`.

## Files

| File | Copy to | Purpose |
|---|---|---|
| [`ci.yml`](ci.yml) | `.github/workflows/ci.yml` | `dotnet test` with coverage collection, on push/PR to `main` |
| [`docker.yml`](docker.yml) | `.github/workflows/docker.yml` | Build & push image to GHCR on push to `main` |
| [`release.yml`](release.yml) | `.github/workflows/release.yml` | Create a GitHub Release on tag push |

## Prerequisites

- `.sln`/`.csproj` at repo root.
- `Dockerfile` at repo root if using `docker.yml`.
- A `dotnet pack` step producing `artifacts/*.nupkg` before `release.yml` runs, if publishing NuGet packages as release assets.

## Customizing

Adjust `runtime-version` to your target framework (e.g. `6.0.x`, `9.0.x`).
