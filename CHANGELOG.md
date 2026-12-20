# Changelog

All notable changes to `github-workflows-public` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this repository adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html), keeping `workflow_call` inputs additive within each major version.

## [Unreleased]

### Added
- **container:** `container-publish.yml` — unified lint (Hadolint + ShellCheck), Buildx check, local build & `./tests/run.sh` execution, single-scan Trivy JSON/SARIF + CycloneDX SBOM + `CRITICAL` release gate, GHCR-primary + Docker Hub-secondary publishing, decoupled `vX.Y.Z+YYYYMMDDa` -> `vX.Y.Z-YYYYMMDDa` / `vX.Y.Z` / `latest` tagging, BuildKit `provenance: mode=max` + `sbom: true`, GitHub Artifact Attestations (`actions/attest` for SLSA provenance + CycloneDX SBOM), and Sigstore Cosign keyless OIDC signing.
- **container:** `container-dockerhub-description.yml` — `README.md` and short-description sync to Docker Hub with relative URL completion.
- **meta:** `meta-validate.yml` (`actionlint` + 40-character SHA-pin enforcement + flat directory check) and `.github/dependabot.yml`.
- **docs:** `README.md` and `docs/container-workflows.md`.
