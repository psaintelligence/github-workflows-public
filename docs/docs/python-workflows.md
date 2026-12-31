# Python Workflows

Reusable GitHub Actions workflows for Python projects managed with `uv` (PEP 735 dependency groups, `ruff`, `basedpyright`, `pytest`, wheel smoke checks, OIDC PyPI publishing, CycloneDX SBOMs, and GitHub Artifact Attestations).

## `python-test.yml`

Runs an Ubuntu Python version matrix (`uv sync --locked`, optional `ruff check` + `ruff format --check`, optional type checking, `pytest` with optional coverage), an optional macOS/Windows cross-platform matrix, and an optional throwaway-venv wheel smoke test (Python snippet and/or CLI command).

### Inputs

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `python_versions` | `string` | `'["3.10", "3.11", "3.12", "3.13", "3.14"]'` | JSON array of Python versions for Ubuntu matrix |
| `dev_group` | `string` | `"dev"` | PEP 735 dependency group synced with `uv` |
| `lint_paths` | `string` | `"src tests"` | Space-separated paths for `ruff check` and `ruff format --check` |
| `coverage_package` | `string` | `""` | Package name passed to `pytest --cov` (empty disables coverage) |
| `pytest_args` | `string` | `"-vv"` | Space-separated extra arguments passed to `pytest` |
| `run_ruff` | `boolean` | `true` | Enable `ruff` lint and format checks |
| `run_typecheck` | `boolean` | `true` | Enable type-check step |
| `typecheck_command` | `string` | `"basedpyright"` | Type checker command run via `uv run --group <dev_group>` |
| `cross_platform` | `boolean` | `true` | Run `pytest` on `macos-latest` and `windows-latest` |
| `cross_platform_python` | `string` | `"3.13"` | Python version for macOS and Windows jobs |
| `build_smoke` | `boolean` | `true` | Build wheel/sdist and install wheel in a throwaway venv |
| `smoke_python` | `string` | `"3.12"` | Python version for build smoke job |
| `smoke_command` | `string` | `""` | Optional Python snippet passed to `python -c` in smoke venv |
| `smoke_cli` | `string` | `""` | Optional CLI executable and args run from smoke venv `bin/` |

### Caller Example

```yaml
name: project-tests

on:
  push:
    branches: ["main"]
  pull_request:
    branches: ["main"]
  workflow_call:
  workflow_dispatch:

permissions: {}

jobs:
  tests:
    uses: psaintelligence/github-workflows-public/.github/workflows/python-test.yml@<40-char-sha> # v1.2.0
    permissions:
      contents: read
    with:
      coverage_package: my_package
      smoke_command: "import my_package; print(my_package.__version__)"
      smoke_cli: "my-cli --version"
```

## Recommended PyPI Trusted Publishing Pattern (`python-build.yml` + inline `publish-pypi` + `python-release.yml`)

!!! warning "PyPI Trusted Publishing & Reusable Workflows"
    PyPI does **not** support GitHub Actions reusable workflows (`workflow_call`) for OIDC Trusted Publishing: GitHub sets the OIDC `job_workflow_ref` claim to the called reusable workflow instead of the caller's `publish.yml`, causing PyPI to reject the exchange with `invalid-publisher`.

    Keep only the short `publish-pypi` job inline inside your repository's `publish.yml`, and reuse `python-test.yml`, `python-build.yml`, and `python-release.yml` for everything else.

### `python-build.yml`

Verifies `refs/tags/vX.Y.Z` matches `__version__` via regex (no package import), builds wheel/sdist into `dist/packages/`, generates `dist/SHA256SUMS.txt`, optionally generates `dist/sbom.cdx.json` via `anchore/sbom-action`, stages `dist/release/`, and uploads the artifact (`contents: read`).

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `version_file` | `string` | *(required)* | File containing `__version__ = "X.Y.Z"` |
| `python_version` | `string` | `"3.12"` | Python version used to build distributions |
| `generate_sbom` | `boolean` | `true` | Generate CycloneDX SBOM (`dist/sbom.cdx.json`) |
| `artifact_name` | `string` | `"release-dist"` | Uploaded artifact name |

### `python-release.yml`

Downloads the staged artifact from `python-build.yml`, optionally generates GitHub Artifact Attestations (SLSA provenance and CycloneDX SBOM), and creates the GitHub Release (`id-token: write`, `attestations: write`, `contents: write`).

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `artifact_name` | `string` | `"release-dist"` | Uploaded artifact name from `python-build.yml` |
| `generate_sbom` | `boolean` | `true` | Attest `dist/sbom.cdx.json` when `attest_provenance` is `true` |
| `attest_provenance` | `boolean` | `true` | Attach GitHub SLSA provenance and SBOM attestations |

### Caller Example (PyPI Trusted Publishing)

```yaml
name: publish

on:
  push:
    tags:
      - "v*"

permissions: {}

concurrency:
  group: publish-${{ github.ref }}
  cancel-in-progress: false

jobs:
  tests:
    name: "Test suite (reusable)"
    uses: psaintelligence/github-workflows-public/.github/workflows/python-test.yml@<40-char-sha> # v1.3.0
    permissions:
      contents: read
    with:
      coverage_package: my_package

  build:
    name: "Build, Checksum & SBOM"
    needs: [tests]
    uses: psaintelligence/github-workflows-public/.github/workflows/python-build.yml@<40-char-sha> # v1.3.0
    permissions:
      contents: read
    with:
      version_file: src/my_package/__init__.py

  publish-pypi:
    name: "Publish to PyPI (OIDC)"
    needs: [build]
    runs-on: ubuntu-latest
    timeout-minutes: 10
    environment: pypi
    permissions:
      id-token: write
    steps:
      - name: Download build artifacts
        uses: actions/download-artifact@9000827ccba6bdab643e8b6fd33ac0654aef8333 # v8.0.2
        with:
          name: release-dist
          path: dist

      - name: Publish package to PyPI
        uses: pypa/gh-action-pypi-publish@7245906fb61fa33a13554f9d5fb856fe61758086 # v1.14.3
        with:
          packages-dir: dist/packages/

  github-release:
    name: "Attest & Create GitHub Release"
    needs: [build, publish-pypi]
    uses: psaintelligence/github-workflows-public/.github/workflows/python-release.yml@<40-char-sha> # v1.3.0
    permissions:
      id-token: write
      attestations: write
      contents: write
```

## `python-publish.yml` *(Retained for `v1.x` compatibility)*

All-in-one release workflow for non-PyPI / GitHub-Release-only callers (`publish_pypi: false`). **Do not use `publish_pypi: true` with PyPI OIDC Trusted Publishing** — PyPI rejects reusable-workflow `job_workflow_ref` claims; use the composable `python-build.yml` + inline `publish-pypi` + `python-release.yml` pattern above instead.

### Inputs

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `version_file` | `string` | *(required)* | File containing `__version__ = "X.Y.Z"` |
| `python_version` | `string` | `"3.12"` | Python version used to build distributions |
| `pypi_environment` | `string` | `"pypi"` | GitHub Environment for PyPI OIDC Trusted Publishing |
| `publish_pypi` | `boolean` | `true` | Publish built artifacts to PyPI |
| `create_github_release` | `boolean` | `true` | Create GitHub Release with staged artifacts |
| `generate_sbom` | `boolean` | `true` | Generate CycloneDX SBOM (`dist/sbom.cdx.json`) |
| `attest_provenance` | `boolean` | `true` | Attach GitHub SLSA provenance and SBOM attestations |

### Caller Example

```yaml
name: publish

on:
  push:
    tags:
      - "v*"

permissions: {}

jobs:
  tests:
    uses: psaintelligence/github-workflows-public/.github/workflows/python-test.yml@<40-char-sha> # v1.2.0
    permissions:
      contents: read
    with:
      coverage_package: my_package

  publish:
    needs: [tests]
    uses: psaintelligence/github-workflows-public/.github/workflows/python-publish.yml@<40-char-sha> # v1.2.0
    permissions:
      contents: write
      id-token: write
      attestations: write
    with:
      version_file: src/my_package/__init__.py
      publish_pypi: false
```
