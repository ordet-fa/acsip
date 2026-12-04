# ADR-0001: Hybrid monorepo

**Status:** Accepted
**Date:** 2026-12-02

## Context

ACSIP spans three toolchains (TypeScript, Python, Rust) and four
modules. The modules are independently usable — a journalist might
adopt only `react-zero-knowledge-intake` — but they share a protocol
contract (`.bin` format, crypto construction, threat model) that must
version together.

Options:

1. **Polyrepo.** One repo per module. Clean per-module CI and licensing.
   Downside: protocol drift, cross-cutting changes require multi-repo
   PRs, KATs duplicated.
2. **Monorepo, single toolchain.** Pick one language for everything.
   Downside: forces the wrong language for each component (browser needs
   TS, backend needs Python or Go, CLI needs Rust for safety).
3. **Hybrid monorepo, native toolchains per module.** pnpm+Turborepo for
   TS, uv for Python, Cargo for Rust, a thin `Makefile` orchestrator.

## Decision

Adopt option 3.

- `pnpm-workspace.yaml` configures TS packages.
- `apps/stateless-intake-fastapi/pyproject.toml` (uv) configures Python.
- `Cargo.toml` at repo root is a workspace for `airgap-review-cli` crates.
- Root `Makefile` is the single entry point (`make install`, `make test`,
  `make build`, `make fuzz`).
- `turbo.json` caches TS tasks; Python and Rust tasks run uncached for
  now.
- `docs/` is a single MkDocs Material site covering all modules.

## Consequences

**Positive:**

- One protocol version. KATs live once, in `docs/spec/test-vectors/`.
- Cross-cutting changes (crypto construction, `.bin` format) land in one PR.
- Docs are discoverable in one place.
- Migration to NoH org at 1.0 is a repo transfer, not a multi-repo move.

**Negative:**

- Mixed licensing in one repo. Mitigated by per-directory `LICENSE` files
  and `LICENSE-NOTICE.md`.
- CI complexity: three toolchains must be installed and kept in sync. See
  ADR-0008 for the CI budget.
- Turborepo does not cache Python/Rust. Accept for Phase 1; revisit if
  CI time exceeds budget.

## Alternatives considered

- Polyrepo: rejected on protocol-drift risk.
- Single toolchain: rejected as wrong for at least one component.
- Bazel: rejected as operational overhead too high for a small team.
