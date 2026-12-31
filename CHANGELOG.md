# Changelog

All notable changes to `github-workflows-public` are documented in this file.

The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this repository adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html), keeping `workflow_call` inputs additive within each major version.

## [Unreleased]

## [1.3.2] - 2027-01-01

### Security
- Added `persist-credentials: false` to read-only `actions/checkout` steps in `container-publish.yml`, `container-dockerhub-description.yml`, and `meta-validate.yml`.

### Fixed
- **docs:** Added `publish_pypi: false` to the `python-publish.yml` caller example, documented Inputs/Secrets tables for `container-dockerhub-description.yml`, broadened `README.md` Quick Start to all workflow domains, and aligned `docs/zensical.toml` social links.

## [1.3.1] - 2026-12-21

### Added
- **meta:** `meta-release.yml` — validates workflows via `meta-validate.yml` and creates a GitHub Release with generated release notes on `v*` tags.

### Changed
- **meta:** Enabled `workflow_call` and workflow-scoped concurrency on `meta-validate.yml`.

## [1.3.0] - 2026-12-21

### Added
- **python:** `python-build.yml` — composable tag-alignment, `uv build`, `SHA256SUMS.txt`, optional CycloneDX SBOM, and staged artifact upload workflow (`contents: read`).
- **python:** `python-release.yml` — composable artifact download, optional SLSA provenance + SBOM attestation, and GitHub Release workflow (`id-token: write`, `attestations: write`, `contents: write`).

### Changed
- **docs:** Documented the composable `python-build.yml` + inline OIDC `publish-pypi` + `python-release.yml` pattern for PyPI Trusted Publishing (required because PyPI rejects reusable-workflow `job_workflow_ref` OIDC claims). Kept `python-publish.yml` intact for `v1.x` backwards compatibility.

## [1.2.0] - 2026-12-21

### Added
- **python:** `python-test.yml` — reusable `uv` Python test matrix (`ruff`, typecheck, `pytest`, optional coverage), optional macOS/Windows cross-platform matrix, and optional throwaway-venv wheel/CLI smoke test.
- **python:** `python-publish.yml` — split least-privilege release workflow: regex tag-to-`__version__` verification, `uv build`, `SHA256SUMS.txt`, optional CycloneDX SBOM (`anchore/sbom-action`), OIDC PyPI Trusted Publishing (before GitHub Release), optional SLSA provenance + SBOM attestations, and GitHub Release creation with staged `dist/release/*`.
- **security:** `security-python.yml` — reusable Trivy filesystem vulnerability scan, CodeQL Python analysis, and OSSF Scorecard (non-PR events, SARIF upload).
- **docs:** Added `docs/docs/python-workflows.md` and `docs/docs/security-workflows.md`; updated `docs/zensical.toml`, `README.md`, and `docs/docs/index.md`.

### Changed
- **ci:** Bumped `astral-sh/setup-uv` to `v10.4.2`, added 14-day Dependabot `cooldown`, and standardized docs branding/badges/icons (since `v1.1.0`).

## [1.1.0] - 2026-12-20

### Added
- **docs:** `docs-zensical.yml` — reusable isolated-`uv` Zensical (`zensical build --clean --strict`) and GitHub Pages artifact deployment workflow (`actions/configure-pages`, `actions/upload-pages-artifact`, `actions/deploy-pages`, single build, optional temporary-config `GOOGLE_ANALYTICS_KEY` overlay).
- **docs:** `docs-zensical-build.yml` — dedicated read-only (`permissions: contents: read`) reusable Zensical build verification workflow for build-only callers, pre-release repositories, and fork pull requests.
- **docs:** `docs-mkdocs-build.yml` — dedicated read-only (`permissions: contents: read`) legacy MkDocs-Material build workflow for `v1.x` compatibility on build-only callers and fork pull requests.
- **meta:** `make validate` target in `Makefile` mirroring `meta-validate.yml` (flat `.github/workflows/` check, 40-character SHA-pin enforcement, and digest-pinned `actionlint`).

### Changed
- **docs:** Migrated this repository's own documentation site from MkDocs-Material (`docs/mkdocs.yml`) to Zensical (`docs/zensical.toml`, `docs/pyproject.toml` with `zensical>=0.1.5`, `docs/uv.lock`, `Makefile` `docs-build`/`docs-serve`, `.gitignore` adding `docs/.cache/`).
- **docs:** Marked `docs-mkdocs.yml` and `docs-mkdocs-build.yml` as deprecated in comments and documentation while keeping them intact for `v1.x` backwards compatibility; hardened `docs-mkdocs.yml` with mutually exclusive `build`/`deploy` jobs (avoiding duplicate builds when `deploy: true`), scoped `${{ inputs.docs_dir }}/uv.lock` cache glob, `${{ runner.temp }}/.venvs/docs-mkdocs`, `persist-credentials: false` on read-only checkouts, and explicit `github-actions[bot]` git identity before `mkdocs gh-deploy`.
- **meta:** Updated `meta-docs.yml` to run `docs-zensical-build.yml` on pull requests (`contents: read`) and `docs-zensical.yml` on pushes/manual dispatches (`contents: read`, `pages: write`, `id-token: write`).
- **meta:** Pinned `docker.io/rhysd/actionlint:1.7.12` in `meta-validate.yml` to its immutable `@sha256:` OCI index digest.
- **all:** Added explicit `timeout-minutes` to all jobs in `container-publish.yml`, `container-dockerhub-description.yml`, `meta-validate.yml`, `docs-mkdocs-build.yml`, `docs-zensical.yml`, and `docs-zensical-build.yml`.
- **docs:** Updated `README.md`, `docs/docs/index.md`, `docs/docs/docs-workflows.md` (including GitHub Pages **Source: GitHub Actions** setup), and `docs/docs/container-workflows.md` (documenting `ignore-unfixed: true`, multi-arch SBOM scope, and ShellCheck auto-discovery).

### Fixed
- **container:** Removed single-repo `sshjumphost` hardcode from ShellCheck auto-discovery in `container-publish.yml` and aligned the `shellcheck_files` input description (`*.sh` and `entrypoint`).
- **container:** Scoped `container-publish.yml` `concurrency.group` to include `${{ github.workflow }}` and `${{ inputs.image_name }}` so multi-image repositories do not cancel each other.
- **container:** Matched `dev_branch` strictly against `refs/heads/<dev_branch>` (`format('refs/heads/{0}', inputs.dev_branch)`) so tags sharing the dev branch name cannot trigger dev publishing.
- **container:** Replaced per-run `github.run_id` Trivy DB cache key with a daily UTC date key (`trivy-db-<os>-YYYY-MM-DD`) to prevent cache thrashing.
- **container:** Added `set -euo pipefail` to Trivy convert/gate steps, guarded the release gate with `steps.scan.outcome == 'success'`, and added fail-fast validation ensuring `trivy_block_severity` is a subset of `trivy_severity`.
- **container:** Unified deterministic `BUILD_DATE` (UTC commit timestamp via job output) between `build-test-scan` and `publish-sign` to prevent BuildKit layer cache invalidation.

## [1.0.0] - 2026-12-20

### Added
- **container:** `container-publish.yml` — unified lint (Hadolint + ShellCheck), Buildx check, local build & `./tests/run.sh` execution, single-scan Trivy JSON/SARIF + CycloneDX SBOM + `CRITICAL` release gate, GHCR-primary + Docker Hub-secondary publishing, decoupled `vX.Y.Z+YYYYMMDDa` -> `vX.Y.Z-YYYYMMDDa` / `vX.Y.Z` / `latest` tagging, BuildKit `provenance: mode=max` + `sbom: true`, GitHub Artifact Attestations (`actions/attest` for SLSA provenance + CycloneDX SBOM), and Sigstore Cosign keyless OIDC signing.
- **container:** `container-dockerhub-description.yml` — `README.md` and short-description sync to Docker Hub with relative URL completion.
- **docs:** `docs-mkdocs.yml` — reusable isolated-`uv` MkDocs-Material `--strict` build and optional GitHub Pages deployment workflow.
- **meta:** `meta-validate.yml` (`actionlint` + 40-character SHA-pin enforcement + flat directory check), `meta-docs.yml` (self-CI MkDocs caller), `Makefile`, `.gitignore`, and `.github/dependabot.yml` (including `/docs` `uv` updates).
- **docs:** `README.md`, MkDocs-Material site under `docs/`, `docs/docs/container-workflows.md`, and `docs/docs/docs-workflows.md`.
