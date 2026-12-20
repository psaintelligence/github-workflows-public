SHELL := /usr/bin/env bash
.PHONY: help validate docs-sync docs-build docs-serve
.DEFAULT_GOAL := help

DOCS_VENV := $(HOME)/.local/venvs/github-workflows-public-docs
DOCS_CACHE := /tmp/.uv-cache-github-workflows-public-docs
DOCS_UV := UV_PROJECT_ENVIRONMENT=$(DOCS_VENV) UV_CACHE_DIR=$(DOCS_CACHE) UV_LINK_MODE=copy uv
ACTIONLINT_IMAGE := docker.io/rhysd/actionlint:1.7.12@sha256:b1934ee5f1c509618f2508e6eb47ee0d3520686341fec936f3b79331f9315667

help:
	@echo "Validation:"
	@echo "  make validate    - Run flat-layout, 40-char SHA-pin, and actionlint checks"
	@echo ""
	@echo "Documentation:"
	@echo "  make docs-sync   - Sync documentation dependencies"
	@echo "  make docs-build  - Build documentation site (--strict)"
	@echo "  make docs-serve  - Serve documentation locally"

validate:
	@set -euo pipefail; \
	echo "=== 1. Verify flat .github/workflows directory ==="; \
	nested=$$(find .github/workflows -mindepth 2 -type f \( -name '*.yml' -o -name '*.yaml' \) || true); \
	if [ -n "$$nested" ]; then \
		echo "ERROR: Nested workflow files are not supported by GitHub Actions: $$nested"; \
		exit 1; \
	fi; \
	echo "OK: Flat .github/workflows/ directory verified."; \
	echo "=== 2. Enforce 40-character commit SHA pinning ==="; \
	failed=0; \
	while IFS= read -r file; do \
		while IFS=: read -r lineno line; do \
			ref=$$(printf '%s\n' "$$line" | sed -E 's/^[[:space:]-]*uses:[[:space:]]*//; s/#.*$$//; s/["'"'"']//g; s/[[:space:]]+$$//'); \
			if [[ "$$ref" == ./* ]]; then \
				continue; \
			fi; \
			if ! [[ "$$ref" =~ @[0-9a-f]{40}$$ ]]; then \
				echo "ERROR $${file}:$${lineno}: Not pinned to a 40-char SHA: $${ref}"; \
				failed=1; \
			fi; \
		done < <(grep -nE '^[[:space:]-]*uses:[[:space:]]+' "$$file" || true); \
	done < <(find .github/workflows -maxdepth 1 -type f \( -name '*.yml' -o -name '*.yaml' \) | sort); \
	if [ "$$failed" -ne 0 ]; then exit 1; fi; \
	echo "OK: All external workflow 'uses:' references are pinned to 40-character commit SHAs."; \
	echo "=== 3. Run actionlint ==="; \
	if command -v actionlint >/dev/null 2>&1; then \
		actionlint; \
	elif command -v docker >/dev/null 2>&1; then \
		docker run --rm \
			-v "$(CURDIR):/repo:ro" \
			-w /repo \
			$(ACTIONLINT_IMAGE); \
	else \
		echo "ERROR: neither actionlint nor docker is available to run actionlint"; \
		exit 1; \
	fi; \
	echo "OK: actionlint passed."

docs-sync:
	cd docs && $(DOCS_UV) sync

docs-build:
	cd docs && $(DOCS_UV) run zensical build --clean --strict

docs-serve:
	cd docs && $(DOCS_UV) run zensical serve
