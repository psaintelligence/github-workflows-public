# Container Workflows Reference

Documentation for `.github/workflows/container-publish.yml` and `.github/workflows/container-dockerhub-description.yml`.

---

## 1. `container-publish.yml`

### Registry Priority
- **GHCR (`ghcr.io/<org>/<image_name>`) is primary** and enabled by default (`enable_ghcr: true`), authenticated via `GITHUB_TOKEN`.
- **Docker Hub (`docker.io/<org>/<image_name>`) is secondary** (`enable_dockerhub: true`) and automatically skipped with a notice if `DOCKERHUB_USERNAME` / `DOCKERHUB_TOKEN` secrets are not provided.

### Tagging & Release Behavior
- **Pull requests (`main`, `dev`) & pushes to `main`:** Runs `lint` and `build-test-scan` only (never pushes images).
- **Pushes to `dev` (`dev_branch`):** Matches `refs/heads/<dev_branch>` explicitly (tags named after `dev_branch` do not trigger dev publishing) and publishes `dev-<short-sha>`. Not signed by default (`sign_dev: false`).
- **Release tags (`vX.Y.Z+YYYYMMDDa` or `vX.Y.Z`):** Enforces the Trivy `CRITICAL` gate, publishes **all three** OCI tags, signs the digest with Sigstore Cosign (OIDC), and attaches GitHub Artifact Attestations (SLSA provenance + CycloneDX SBOM) to the GHCR primary digest:
  - `v1.2.3-20261220a` — immutable build tag (`+` sanitized to `-` per OCI tag rules)
  - `v1.2.3` — moving patch tag (advances when `v1.2.3+20261221a` is cut after a base-image security update)
  - `latest` — moving latest release tag
- **Pre-release tags** (e.g. `v2.0.0-rc.1+20261220a`): Publishes **only** `v2.0.0-rc.1-20261220a` so `latest` and `v2.0.0` are never overwritten.
- **OCI Version Label:** `org.opencontainers.image.version` preserves the exact Git tag (e.g. `v1.2.3+20261220a`).

### Scanning, SBOM Scope & Linting Details
- **Trivy `ignore-unfixed: true`:** Vulnerability scanning runs with `ignore-unfixed: true`, so only vulnerabilities with an available upstream fix are reported in SARIF/JSON outputs and evaluated by the `trivy_block_severity` release gate. The workflow validates up front in `lint` that every severity in `trivy_block_severity` is included in `trivy_severity`.
- **Multi-arch SBOM scope:** The Trivy CycloneDX SBOM workflow artifact (`sbom-cyclonedx`) and GitHub CycloneDX SBOM attestation (`actions/attest`) are generated from the local `linux/amd64` scan image. When multi-arch `platforms` are configured (e.g. `linux/amd64,linux/arm64`), BuildKit's native `sbom: true` and `provenance: mode=max` attach per-platform SPDX SBOMs and SLSA provenance attestations to every pushed platform manifest in the OCI index.
- **ShellCheck auto-discovery:** When `shellcheck_files` is empty, `lint` automatically discovers `*.sh` and `entrypoint` files across the repository (excluding `.git`). Pass `shellcheck_files` explicitly to lint extensionless shell scripts with other names.

### Caller Example (`.github/workflows/docker-publish.yml`)

```yaml
name: Container Build & Publish

on:
  pull_request:
    branches:
      - main
      - dev
  push:
    branches:
      - main
      - dev
    tags:
      - 'v*'
  workflow_dispatch:

permissions: {}

jobs:
  container:
    uses: psaintelligence/github-workflows-public/.github/workflows/container-publish.yml@<40-char-sha> # v1.0.0
    permissions:
      contents: read
      packages: write
      security-events: write
      id-token: write
      attestations: write
    with:
      image_name: exiftool-web
    secrets:
      DOCKERHUB_USERNAME: ${{ secrets.DOCKERHUB_USERNAME }}
      DOCKERHUB_TOKEN: ${{ secrets.DOCKERHUB_TOKEN }}
```

### Inputs Reference

| Input | Type | Required | Default | Description |
| --- | --- | :---: | --- | --- |
| `image_name` | string | Yes | — | Image name without namespace (e.g. `exiftool-web`) |
| `context` | string | No | `.` | Docker build context directory |
| `dockerfile` | string | No | `Dockerfile` | Path to Dockerfile |
| `platforms` | string | No | `linux/amd64` | Target platforms (e.g. `linux/amd64,linux/arm64` for opt-in multi-arch) |
| `enable_ghcr` | boolean | No | `true` | Publish to GHCR (primary) |
| `ghcr_namespace` | string | No | `""` | GHCR namespace override (defaults to `github.repository_owner`) |
| `enable_dockerhub` | boolean | No | `true` | Additionally publish to Docker Hub (secondary) |
| `dockerhub_namespace` | string | No | `""` | Docker Hub namespace override (defaults to `github.repository_owner`) |
| `dev_branch` | string | No | `dev` | Branch that publishes `dev-<short-sha>` |
| `trivy_severity` | string | No | `HIGH,CRITICAL` | Severities reported in Trivy JSON/SARIF outputs |
| `trivy_block_severity` | string | No | `CRITICAL` | Severities blocking `v*` publishes (empty disables gating) |
| `artifact_retention_days` | number | No | `30` | Artifact retention in days |
| `test_command` | string | No | `./tests/run.sh` | Test command receiving `TEST_IMAGE` env var (empty skips) |
| `require_tests` | boolean | No | `false` | Fail when default `./tests/run.sh` is absent |
| `shellcheck_files` | string | No | `""` | Whitespace-separated shell scripts (auto-discovers `*.sh` and `entrypoint` when empty) |
| `extra_build_args` | string | No | `""` | Newline-separated `KEY=VALUE` build args |
| `sign_dev` | boolean | No | `false` | Also sign `dev` builds with Cosign & attestations |

### Secrets Reference

| Secret | Required | Description |
| --- | :---: | --- |
| `DOCKERHUB_USERNAME` | No | Docker Hub username (needed only if publishing to Docker Hub) |
| `DOCKERHUB_TOKEN` | No | Docker Hub access token with Read & Write permissions |

---

## 2. `container-dockerhub-description.yml`

Syncs `README.md` (and optional short description) to Docker Hub when `README.md` changes on `main`.

### Inputs Reference

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `dockerhub_repository` | `string` | *(required)* | Docker Hub repository in `namespace/name` format (e.g., `psaintelligence/exiftool-web`) |
| `short_description` | `string` | `""` | Optional short description for Docker Hub (max 100 chars) |
| `readme_filepath` | `string` | `"./README.md"` | Path to README file to sync |
| `enable_url_completion` | `boolean` | `true` | Convert relative links in `README.md` to absolute GitHub URLs |

### Secrets Reference

| Secret | Required | Description |
| --- | --- | --- |
| `DOCKERHUB_USERNAME` | Yes | Docker Hub username |
| `DOCKERHUB_TOKEN` | Yes | Docker Hub access token with Read & Write permissions |

### Caller Example (`.github/workflows/dockerhub-description.yml`)

```yaml
name: Docker Hub Description Sync

on:
  push:
    branches:
      - main
    paths:
      - 'README.md'
  workflow_dispatch:

permissions: {}

jobs:
  sync:
    uses: psaintelligence/github-workflows-public/.github/workflows/container-dockerhub-description.yml@<40-char-sha> # v1.0.0
    permissions:
      contents: read
    with:
      dockerhub_repository: psaintelligence/exiftool-web
      short_description: "WebAssembly ExifTool metadata extractor served via unprivileged nginx"
    secrets:
      DOCKERHUB_USERNAME: ${{ secrets.DOCKERHUB_USERNAME }}
      DOCKERHUB_TOKEN: ${{ secrets.DOCKERHUB_TOKEN }}
```

---

## 3. Verifying Signed Images & Attestations

### Verify GitHub SLSA Build Provenance (GHCR)
```bash
gh attestation verify oci://ghcr.io/psaintelligence/<image>:latest \
  --owner psaintelligence
```

### Verify GitHub CycloneDX SBOM Attestation (GHCR)
```bash
gh attestation verify oci://ghcr.io/psaintelligence/<image>:latest \
  --owner psaintelligence \
  --predicate-type https://cyclonedx.org/bom
```

### Verify Sigstore Cosign Keyless Signature (GHCR or Docker Hub)
```bash
cosign verify ghcr.io/psaintelligence/<image>:latest \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity-regexp '^https://github\.com/psaintelligence/github-workflows-public/\.github/workflows/container-publish\.yml@'
```
