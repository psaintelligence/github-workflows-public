# GitHub Workflows

[![Validate](https://github.com/psaintelligence/github-workflows-public/actions/workflows/meta-validate.yml/badge.svg?branch=main)](https://github.com/psaintelligence/github-workflows-public/actions/workflows/meta-validate.yml)
[![Docs](https://github.com/psaintelligence/github-workflows-public/actions/workflows/meta-docs.yml/badge.svg?branch=main)](https://github.com/psaintelligence/github-workflows-public/actions/workflows/meta-docs.yml)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](https://github.com/psaintelligence/github-workflows-public/blob/main/LICENSE)

Shared, security-hardened reusable GitHub Actions workflows authored and maintained by **[PSA Intelligence Pte Ltd](https://www.psaintelligence.com)**.

Designed to be called via `workflow_call` with full 40-character commit SHA pinning and automated Dependabot updates.

## Workflow Domains

GitHub Actions requires all `workflow_call` files to live directly in `.github/workflows/` (flat directory). Workflows are organized by domain prefix:

| Domain | Workflow | Purpose | Guide |
| --- | --- | --- | --- |
| `container` | `.github/workflows/container-publish.yml` | Lint (Hadolint + ShellCheck), build, test, Trivy scan/SARIF + CycloneDX SBOM, publish (GHCR primary + Docker Hub secondary), BuildKit provenance/SBOM, GitHub Artifact Attestations, and Sigstore Cosign keyless signing | [Container Workflows](container-workflows.md) |
| `container` | `.github/workflows/container-dockerhub-description.yml` | Sync `README.md` and short description to Docker Hub on `main` updates | [Container Workflows](container-workflows.md) |
| `python` | `.github/workflows/python-test.yml` | Reusable `uv` Python matrix (`ruff`, typecheck, `pytest`, optional coverage), macOS/Windows matrix, and wheel/CLI smoke test | [Python Workflows](python-workflows.md) |
| `python` | `.github/workflows/python-build.yml` | Regex tag-to-`__version__` check, `uv build`, `SHA256SUMS.txt`, optional CycloneDX SBOM, and staged artifact upload | [Python Workflows](python-workflows.md) |
| `python` | `.github/workflows/python-release.yml` | Download staged artifact, optional SLSA provenance + SBOM attestations, and GitHub Release creation | [Python Workflows](python-workflows.md) |
| `python` | `.github/workflows/python-publish.yml` | *(Non-PyPI / GitHub-Release-only callers — see `job_workflow_ref` note in guide)* All-in-one Python release workflow | [Python Workflows](python-workflows.md) |
| `security` | `.github/workflows/security-python.yml` | Trivy filesystem vulnerability scan, CodeQL Python analysis, and OSSF Scorecard (non-PR) | [Security Workflows](security-workflows.md) |
| `docs` | `.github/workflows/docs-zensical.yml` | Isolated `uv` Zensical `--clean --strict` build and GitHub Pages artifact deployment (`actions/deploy-pages`) | [Docs Workflows](docs-workflows.md) |
| `docs` | `.github/workflows/docs-zensical-build.yml` | Read-only isolated `uv` Zensical `--clean --strict` build verification (`contents: read`, fork-PR safe) | [Docs Workflows](docs-workflows.md) |
| `docs` | `.github/workflows/docs-mkdocs.yml` | *(Deprecated — retained for `v1.x` compatibility)* Legacy MkDocs-Material build and `gh-pages` deployment | [Docs Workflows](docs-workflows.md) |
| `docs` | `.github/workflows/docs-mkdocs-build.yml` | *(Deprecated — retained for `v1.x` compatibility)* Legacy read-only MkDocs-Material build verification | [Docs Workflows](docs-workflows.md) |
| `meta` | `.github/workflows/meta-validate.yml` | Internal self-CI (`actionlint` + 40-char SHA-pin enforcement + flat layout check) | — |
| `meta` | `.github/workflows/meta-release.yml` | Validates workflows and creates a GitHub Release with generated release notes on `v*` tags | — |
| `meta` | `.github/workflows/meta-docs.yml` | Self-CI caller building and publishing this Zensical documentation site | [Docs Workflows](docs-workflows.md) |

## Pinning & Versioning Policy

- **Always pin callers to a full 40-character commit SHA** with a SemVer tag comment:

  ```yaml
  uses: psaintelligence/github-workflows-public/.github/workflows/<domain>-<action>.yml@<40-char-sha> # v1.0.0
  ```

- Releases use standard repo-wide SemVer tags (`v1.0.0`, `v1.1.0`, ...) so Dependabot `github-actions` automatically opens grouped PRs when new versions are released.
- Inputs within a major version are kept strictly additive with backwards-compatible defaults across all domains.
- Every external action inside this repository is itself 40-character SHA-pinned, enforced by `meta-validate.yml`, and updated weekly via `.github/dependabot.yml`.
