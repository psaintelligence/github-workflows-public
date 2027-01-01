# Docs Workflows

Reusable [Zensical](https://github.com/zensical/zensical) documentation build and GitHub Pages deployment workflows using isolated `uv` environments:

- **`.github/workflows/docs-zensical-build.yml`** — Read-only build verification (`permissions: contents: read`). Safe for build-only callers, pre-release repositories, and pull requests from forks.
- **`.github/workflows/docs-zensical.yml`** — Single-build Zensical (`zensical build --clean --strict`) and GitHub Pages artifact deployment via `actions/configure-pages`, `actions/upload-pages-artifact`, and `actions/deploy-pages` (`permissions: contents: read`, `pages: write`, `id-token: write` — no `contents: write` or `gh-pages` branch required).

!!! note "Legacy MkDocs-Material Workflows (Deprecated)"
    `.github/workflows/docs-mkdocs.yml` and `.github/workflows/docs-mkdocs-build.yml` remain intact for `v1.x` backwards compatibility, but are **deprecated** in favor of Zensical (the official successor to Material for MkDocs).

## Caller Examples

### Build + Deploy to GitHub Pages (Fork-PR Safe)

Split read-only pull request verification (`docs-zensical-build.yml`) from Pages deployment (`docs-zensical.yml`) so fork pull requests pass cleanly while pushes to `main` deploy to GitHub Pages via OIDC:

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
  docs-build:
    if: github.event_name == 'pull_request'
    uses: psaintelligence/github-workflows-public/.github/workflows/docs-zensical-build.yml@<40-char-sha> # v1.1.0
    permissions:
      contents: read

  docs-deploy:
    if: github.event_name == 'push' || github.event_name == 'workflow_dispatch'
    uses: psaintelligence/github-workflows-public/.github/workflows/docs-zensical.yml@<40-char-sha> # v1.1.0
    permissions:
      contents: read
      pages: write
      id-token: write
    with:
      deploy: true
```

> **Note:** `docs-zensical.yml` builds the site **once** in `build` (`contents: read`), uploads `${{ inputs.docs_dir }}/site` via `actions/upload-pages-artifact`, and deploys the artifact in `deploy` (`pages: write`, `id-token: write`). Because `deploy` declares `pages: write` and `id-token: write`, GitHub Actions requires callers of `docs-zensical.yml` to grant those permissions even when `deploy: false`; use `docs-zensical-build.yml` for read-only callers and fork PRs.

### Build-Only (Pre-Release Repositories & Fork PRs)

Use `docs-zensical-build.yml` when you only need `contents: read` (no GitHub Pages deployment):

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
    uses: psaintelligence/github-workflows-public/.github/workflows/docs-zensical-build.yml@<40-char-sha> # v1.1.0
    permissions:
      contents: read
```

## Inputs (`docs-zensical.yml` & `docs-zensical-build.yml`)

| Input | Workflows | Type | Default | Description |
| --- | --- | --- | --- | --- |
| `docs_dir` | Both | `string` | `"docs"` | Relative path to the Zensical `uv` project directory |
| `python_version` | Both | `string` | `"3.12"` | Python version used to build the site |
| `strict` | Both | `boolean` | `true` | Run `zensical build --clean` with `--strict` |
| `deploy` | `docs-zensical.yml` | `boolean` | `false` | Upload Pages artifact and deploy via `actions/deploy-pages` |
| `deploy_environment` | `docs-zensical.yml` | `string` | `"github-pages"` | GitHub Environment name for the deploy job |

## Secrets

| Secret | Required | Description |
| --- | --- | --- |
| `GOOGLE_ANALYTICS_KEY` | No | When non-empty, injected at build time via a temporary `zensical.toml` overlay (`[project.extra.analytics]` with `provider = "google"`) and cleaned up immediately on exit |

## Expected Repository Layout

```text
docs/
├── zensical.toml
├── pyproject.toml
├── uv.lock
└── docs/
    ├── index.md
    └── assets/
        ├── css/extra.css
        └── img/psa-intelligence-logo-256w.png
```

Ensure `.gitignore` ignores both `docs/site/` and `docs/.cache/`.

Recommended lean `docs/pyproject.toml`:

```toml
[project]
name = "<repo>-docs"
version = "0.1.0"
description = "<Title> Documentation"
requires-python = ">=3.12, <4"
dependencies = [
    "zensical>=0.1.6",
]

[tool.uv]
exclude-newer = "14 days ago"
```

## AI-Ready Documentation (`llms.txt` & `llms-full.txt`)

`zensical>=0.1.6` includes native `llmstxt` support (no extra Python plugins required). Enable it in `docs/zensical.toml` alongside `site_url` so every GitHub Pages deployment publishes `/llms.txt`, `/llms-full.txt`, and per-page Markdown exports automatically:

```toml
[project.plugins.llmstxt]
full_output = "llms-full.txt"
markdown_description = "<Concise project summary for LLMs, maintained by PSA Intelligence Pte Ltd.>"

[project.plugins.llmstxt.sections]
"Overview" = ["index.md"]
"Guides" = ["<guide>.md"]
"License" = ["license.md"]
```

- `site_url` must be set under `[project]`.
- `docs-zensical.yml` uploads the entire `docs/site/` directory, so `llms.txt`, `llms-full.txt`, and per-page `.md` files are deployed to GitHub Pages automatically with no workflow changes.

## GitHub Pages Setup

In the caller repository, configure **Settings → Pages → Build and deployment → Source** to **GitHub Actions** (no `gh-pages` branch is needed), and ensure the `github-pages` environment (or custom `deploy_environment`) allows deployments from `main`.

## Legacy MkDocs-Material Workflows (`docs-mkdocs.yml` & `docs-mkdocs-build.yml`)

Retained for `v1.x` backwards compatibility for repositories that still build with `docs/mkdocs.yml` and deploy to `gh-pages`:

- `docs-mkdocs-build.yml` requires `permissions: contents: read` (inputs: `docs_dir`, `python_version`, `strict`, `no_mkdocs_2_warning`; optional secret: `GOOGLE_ANALYTICS_KEY`).
- `docs-mkdocs.yml` requires `permissions: contents: write` (adds `deploy`, `deploy_environment`). When `deploy: true`, it runs a single `deploy` job using `mkdocs gh-deploy --force [--strict]` and configures `github-actions[bot]` git identity automatically.
