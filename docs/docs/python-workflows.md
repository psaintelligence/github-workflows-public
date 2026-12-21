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

## `python-publish.yml`

Split, least-privilege release workflow triggered on `v*` tags:

1. `tag-alignment` (`contents: read`): validates `refs/tags/vX.Y.Z` matches `__version__` in `version_file` via regex (no package import).
2. `build` (`contents: read`): builds wheel/sdist into `dist/packages/`, generates `dist/SHA256SUMS.txt`, optionally generates `dist/sbom.cdx.json` via `anchore/sbom-action`, and stages `dist/release/`.
3. `publish-pypi` (`id-token: write` only): publishes to PyPI via OIDC Trusted Publishing *before* creating the GitHub Release.
4. `github-release` (`id-token: write`, `attestations: write`, `contents: write`): attests build provenance and CycloneDX SBOM, then publishes the GitHub Release with `dist/release/*`.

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
```
