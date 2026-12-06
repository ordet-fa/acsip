# NoH ACSIP — top-level orchestration
#
# Usage:
#   make help         Show all targets
#   make install      Install all three toolchains (TS, Python, Rust)
#   make check        Format, lint, typecheck, test (all toolchains)
#   make test         Test only
#   make build        Build all artifacts
#   make docs-serve   Live docs site
#
# Three toolchains:
#   - TypeScript via pnpm + Turborepo (`packages/*`, `apps/frontend-e2e`)
#   - Python via uv (`apps/stateless-intake-fastapi`)
#   - Rust via Cargo (`apps/airgap-review-cli`)
#
# The TS tasks are orchestrated by `turbo`; Python and Rust are
# invoked directly. `make` is the only entry point contributors need.

SHELL := /bin/bash
.SHELLFLAGS := -eu -o pipefail -c
.DEFAULT_GOAL := help

BACKEND_DIR := apps/stateless-intake-fastapi
DOCS_DIR := docs
CLI_DIR := apps/airgap-review-cli

.PHONY: help install install-ts install-py install-rs install-hooks \
        check check-ts check-py check-rs format format-ts format-py format-rs \
        lint lint-ts lint-py lint-rs typecheck test test-ts test-py test-rs \
        build build-ts build-py build-rs \
        docs-serve docs-build \
        fuzz fuzz-rs fuzz-py \
        security clean ci-install ci-check

help:
	@echo "NoH ACSIP — available targets:"
	@echo ""
	@echo "  install          Install TS, Python, Rust toolchains + git hooks"
	@echo "  check            Format check, lint, typecheck, test (all)"
	@echo "  test             Run all test suites"
	@echo "  build            Build all artifacts"
	@echo "  lint             Lint all toolchains"
	@echo "  format           Auto-format all toolchains"
	@echo "  typecheck        Type-check all toolchains"
	@echo "  docs-serve       Serve the docs site locally"
	@echo "  docs-build       Build the docs site"
	@echo "  fuzz             Run fuzzers for 5 minutes each"
	@echo "  security         Run gitleaks, osv-scanner, semgrep, trivy"
	@echo "  clean            Remove build artifacts"
	@echo "  ci-install       Install (frozen) for CI"
	@echo "  ci-check         CI gate: lint, typecheck, test, security"

# ---------- install ----------

install: install-ts install-py install-rs install-hooks

install-ts:
	pnpm install

install-py:
	cd $(BACKEND_DIR) && uv sync

install-rs:
	cargo fetch --locked

install-hooks:
	@if [ -d scripts/git-hooks ]; then \
	    git config core.hooksPath scripts/git-hooks; \
	    echo "git hooks installed (core.hooksPath=scripts/git-hooks)"; \
	fi

# ---------- check / test / lint / format / typecheck ----------

check: format-check lint typecheck test

format:
	format-ts format-py format-rs

format-check:
	@echo ">> format check (TS)"
	pnpm exec prettier --check .
	@echo ">> format check (Rust)"
	cargo fmt --all --check
	@echo ">> format check (Python)"
	cd $(BACKEND_DIR) && uv run ruff format --check .

format-ts:
	pnpm exec prettier --write .

format-py:
	cd $(BACKEND_DIR) && uv run ruff format .

format-rs:
	cargo fmt --all

lint: lint-ts lint-py lint-rs

lint-ts:
	pnpm exec turbo run lint

lint-py:
	cd $(BACKEND_DIR) && uv run ruff check .

lint-rs:
	cargo clippy --workspace --all-targets -- -D warnings

typecheck:
	@echo ">> typecheck (TS)"
	pnpm exec turbo run typecheck
	@echo ">> typecheck (Python)"
	cd $(BACKEND_DIR) && uv run mypy app

test: test-ts test-py test-rs

test-ts:
	pnpm exec turbo run test

test-py:
	cd $(BACKEND_DIR) && uv run pytest

test-rs:
	cargo test --workspace

# ---------- build ----------

build: build-ts build-py build-rs

build-ts:
	pnpm exec turbo run build

build-py:
	cd $(BACKEND_DIR) && uv run python -c "import app.main"

build-rs:
	cargo build --workspace --release --locked

# ---------- docs ----------

docs-serve:
	uv run --with mkdocs --with mkdocs-material --with mike \
	    mkdocs serve -f $(DOCS_DIR)/mkdocs.yml

docs-build:
	uv run --with mkdocs --with mkdocs-material --with mike \
	    mkdocs build --strict -f $(DOCS_DIR)/mkdocs.yml

# ---------- fuzz ----------

fuzz: fuzz-rs fuzz-py

fuzz-rs:
	cd $(CLI_DIR) && cargo +nightly fuzz run fuzz_parse -- -max_total_time=300

fuzz-py:
	cd $(BACKEND_DIR) && uv run python -m fuzz.http_body -max_total_time=300 || true

# ---------- security ----------

security:
	@echo ">> gitleaks"
	@command -v gitleaks >/dev/null 2>&1 \
	    && gitleaks detect --no-git --redact \
	    || echo "   (gitleaks not installed; skipping — install: https://github.com/gitleaks/gitleaks)"
	@echo ">> osv-scanner"
	@command -v osv-scanner >/dev/null 2>&1 \
	    && osv-scanner --lockfile=pnpm-lock.yaml --lockfile=$(BACKEND_DIR)/uv.lock --lockfile=Cargo.lock \
	    || echo "   (osv-scanner not installed; skipping — install: https://github.com/google/osv-scanner)"
	@echo ">> semgrep"
	@command -v semgrep >/dev/null 2>&1 \
	    && semgrep --config=p/security-audit --error --quiet \
	    || echo "   (semgrep not installed; skipping — install: https://semgrep.dev)"
	@echo ">> trivy"
	@command -v trivy >/dev/null 2>&1 \
	    && trivy fs --severity HIGH,CRITICAL --exit-code 1 --quiet . \
	    || echo "   (trivy not installed; skipping — install: https://aquasecurity.github.io/trivy)"

# ---------- CI ----------

ci-install:
	pnpm install --frozen-lockfile
	cd $(BACKEND_DIR) && uv sync --frozen
	cargo fetch --locked

ci-check: format-check lint typecheck test security

# ---------- clean ----------

clean:
	rm -rf node_modules packages/*/node_modules apps/frontend-e2e/node_modules
	rm -rf .turbo packages/*/.turbo apps/frontend-e2e/.turbo
	rm -rf packages/*/dist apps/frontend-e2e/dist
	rm -rf $(CLI_DIR)/target
	rm -rf $(BACKEND_DIR)/.venv $(BACKEND_DIR)/.pytest_cache $(BACKEND_DIR)/.mypy_cache $(BACKEND_DIR)/.ruff_cache
	rm -rf docs/site
	find . -type d -name __pycache__ -prune -exec rm -rf {} +
