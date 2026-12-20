# Docs Workflows

Reusable MkDocs-Material build and GitHub Pages deployment workflow using isolated `uv` environments (`docs-mkdocs.yml`).

## Caller Examples

### Build + Deploy to GitHub Pages

```yaml
name: Docs

on:
  push:
    branches: ["main"]
    paths:
      - "docs/**"
      - "README.md"
      - ".github/workflows/docs.yml"
  pull_request:
    branches: ["main"]
    paths:
      - "docs/**"
      - "README.md"
      - ".github/workflows/docs.yml"
  workflow_dispatch:

permissions: {}

jobs:
  docs:
    uses: psaintelligence/github-workflows-public/.github/workflows/docs-mkdocs.yml@<40-char-sha> # v1.0.0
    permissions:
      contents: write
    with:
      deploy: ${{ github.event_name == 'push' || github.event_name == 'workflow_dispatch' }}
```

### Build-Only (Pre-Release Repositories)

```yaml
name: Docs

on:
  push:
    branches: ["main"]
    paths:
      - "docs/**"
      - "README.md"
      - ".github/workflows/docs.yml"
  pull_request:
    branches: ["main"]
    paths:
      - "docs/**"
      - "README.md"
      - ".github/workflows/docs.yml"
  workflow_dispatch:

permissions: {}

jobs:
  docs:
    uses: psaintelligence/github-workflows-public/.github/workflows/docs-mkdocs.yml@<40-char-sha> # v1.0.0
    permissions:
      contents: read
    with:
      deploy: false
```

## Inputs

| Input | Type | Default | Description |
| --- | --- | --- | --- |
| `docs_dir` | `string` | `"docs"` | Relative path to the MkDocs `uv` project directory |
| `python_version` | `string` | `"3.12"` | Python version used to build the site |
| `strict` | `boolean` | `true` | Run `mkdocs build` / `mkdocs gh-deploy` with `--strict` |
| `deploy` | `boolean` | `false` | Run the `gh-deploy --force` job to publish to `gh-pages` |
| `deploy_environment` | `string` | `"github-pages"` | GitHub Environment name for the deploy job |
| `no_mkdocs_2_warning` | `boolean` | `true` | Suppress MkDocs 2.0 deprecation banners in CI logs |

## Secrets

| Secret | Required | Description |
| --- | --- | --- |
| `GOOGLE_ANALYTICS_KEY` | No | Passed into the build/deploy environment if `mkdocs.yml` references `!ENV GOOGLE_ANALYTICS_KEY` |

## Expected Repository Layout

```text
docs/
├── mkdocs.yml
├── pyproject.toml
├── uv.lock
└── docs/
    ├── index.md
    └── assets/
        ├── css/extra.css
        └── img/psa-intelligence-logo-256w.png
```

Recommended lean `docs/pyproject.toml`:

```toml
[project]
name = "<repo>-docs"
version = "0.1.0"
description = "<Title> Documentation"
requires-python = ">=3.12, <4"
dependencies = [
    "mkdocs>=1.6,<2",
    "mkdocs-material>=9.5",
    "mkdocs-minify-plugin>=0.8",
    "mkdocs-redirects>=1.2",
    "pymdown-extensions>=10.0",
]

[tool.uv]
exclude-newer = "14 days ago"
```

## GitHub Pages Setup

In the caller repository, configure **Settings → Pages → Build and deployment** to deploy from the `gh-pages` branch (`/ (root)`), and ensure the `github-pages` environment (or custom `deploy_environment`) allows deployments from `main`.
