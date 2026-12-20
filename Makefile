.PHONY: help docs-sync docs-build docs-serve
.DEFAULT_GOAL := help

DOCS_VENV := $(HOME)/.local/venvs/github-workflows-public-docs
DOCS_CACHE := /tmp/.uv-cache-github-workflows-public-docs
DOCS_UV := UV_PROJECT_ENVIRONMENT=$(DOCS_VENV) UV_CACHE_DIR=$(DOCS_CACHE) UV_LINK_MODE=copy uv

help:
	@echo "Documentation:"
	@echo "  make docs-sync   - Sync documentation dependencies"
	@echo "  make docs-build  - Build documentation site (--strict)"
	@echo "  make docs-serve  - Serve documentation locally"

docs-sync:
	cd docs && $(DOCS_UV) sync

docs-build:
	cd docs && $(DOCS_UV) run mkdocs build --strict

docs-serve:
	cd docs && $(DOCS_UV) run mkdocs serve
