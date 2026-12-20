# Changelog

All notable changes to `github-workflows-public` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this repository adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html), keeping `workflow_call` inputs additive within each major version.

## [Unreleased]

## [1.0.0] - 2026-12-20

### Added
- **container:** `container-publish.yml` — unified lint (Hadolint + ShellCheck), Buildx check, local build & `./tests/run.sh` execution, single-scan Trivy JSON/SARIF + CycloneDX SBOM + `CRITICAL` release gate, GHCR-primary + Docker Hub-secondary publishing, decoupled `vX.Y.Z+YYYYMMDDa` -> `vX.Y.Z-YYYYMMDDa` / `vX.Y.Z` / `latest` tagging, BuildKit `provenance: mode=max` + `sbom: true`, GitHub Artifact Attestations (`actions/attest` for SLSA provenance + CycloneDX SBOM), and Sigstore Cosign keyless OIDC signing.
- **container:** `container-dockerhub-description.yml` — `README.md` and short-description sync to Docker Hub with relative URL completion.
- **docs:** `docs-mkdocs.yml` — reusable isolated-`uv` MkDocs-Material `--strict` build and optional GitHub Pages deployment workflow.
- **meta:** `meta-validate.yml` (`actionlint` + 40-character SHA-pin enforcement + flat directory check), `meta-docs.yml` (self-CI MkDocs caller), `Makefile`, `.gitignore`, and `.github/dependabot.yml` (including `/docs` `uv` updates).
- **docs:** `README.md`, MkDocs-Material site under `docs/`, `docs/docs/container-workflows.md`, and `docs/docs/docs-workflows.md`.
