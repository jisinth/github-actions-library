# Changelog

All notable changes to `actions/docker-build` are documented here.
Format based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

## [1.0.0] - 2026-01-01

### Added

- Initial release: build/tag/scan/push for Docker Hub, GHCR, ACR, ECR.
- Multi-arch builds via QEMU + Buildx.
- GHA layer caching.
- Trivy pre-push scan with configurable severity gate.
