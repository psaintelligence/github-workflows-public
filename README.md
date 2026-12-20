# github-workflows-public

Shared, security-hardened reusable GitHub Actions workflows maintained by **[PSA Intelligence](https://github.com/psaintelligence)**.

Hosted publicly so **both public and private** repositories can call them via `workflow_call` with full 40-character commit SHA pinning and automated Dependabot updates.

## Naming & Organization

GitHub Actions requires all `workflow_call` files to live directly in `.github/workflows/` (flat directory). Workflows are organized by domain prefix:

| Domain | Workflow | Purpose | Docs |
| --- | --- | --- | --- |
| `container` | `.github/workflows/container-publish.yml` | Lint (Hadolint + ShellCheck), build, test, Trivy scan/SARIF + CycloneDX SBOM, publish (GHCR primary + Docker Hub secondary), BuildKit provenance/SBOM, GitHub Artifact Attestations, and Sigstore Cosign keyless signing | [docs/container-workflows.md](docs/container-workflows.md) |
| `container` | `.github/workflows/container-dockerhub-description.yml` | Sync `README.md` and short description to Docker Hub on `main` updates | [docs/container-workflows.md](docs/container-workflows.md) |
| `meta` | `.github/workflows/meta-validate.yml` | Internal self-CI (`actionlint` + 40-char SHA-pin enforcement) | — |

Future non-Docker domains (`python-*`, `go-*`, `node-*`, `security-*`) follow the same `<domain>-<action>.yml` naming convention.

## Pinning & Versioning Policy

- **Always pin callers to a full 40-character commit SHA** with a SemVer tag comment:
  ```yaml
  uses: psaintelligence/github-workflows-public/.github/workflows/container-publish.yml@<40-char-sha> # v1.0.0
  ```
- Releases use standard repo-wide SemVer tags (`v1.0.0`, `v1.1.0`, ...) so Dependabot `github-actions` automatically opens PRs when new versions are released.
- Inputs within a major version are kept strictly additive with backwards-compatible defaults across all domains.
- Every external action inside this repository is itself 40-character SHA-pinned, enforced by `meta-validate.yml`, and kept up to date via `.github/dependabot.yml`.

## Quick Start (Container Repositories)

See [docs/container-workflows.md](docs/container-workflows.md) for complete caller examples, input/secret reference tables, `vX.Y.Z+YYYYMMDDa` tag behavior, and image verification commands (`gh attestation verify` and `cosign verify`).

## License

MIT License — see [LICENSE](LICENSE).
