# Java template

Copy-paste starter workflows for a Maven-based Java repo consuming `github-actions-library`.

## Files

| File | Copy to | Purpose |
|---|---|---|
| [`maven.yml`](maven.yml) | `.github/workflows/maven.yml` | `mvn verify` on push/PR to `main` |
| [`docker.yml`](docker.yml) | `.github/workflows/docker.yml` | Build & push image to GHCR on push to `main` |
| [`sonarqube.yml`](sonarqube.yml) | `.github/workflows/sonarqube.yml` | Build then SonarQube/SonarCloud quality gate |

## Prerequisites

- Maven project with a `pom.xml` at repo root.
- `Dockerfile` at repo root if using `docker.yml`.
- Repo secret `SONAR_TOKEN` and a registered project in SonarCloud/SonarQube for `sonarqube.yml`.

## Customizing

For Gradle projects, replace `mvn -B verify` with `./gradlew build` and adjust Sonar's Gradle plugin invocation instead of `actions/sonarqube`.
