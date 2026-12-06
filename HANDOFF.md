# HANDOFF.md

> **Purpose:** Session-to-session state for NoH ACSIP.
> **Rule:** Updated at every checkpoint. Committed after every update.
> **Last updated:** 2026-12-06
> **Session:** 01

## 1. Project State

**T1.1 complete pending CI verification.** The hybrid monorepo scaffold is
on disk, lockfiles committed, and `make check` passes end-to-end across
all three toolchains. GitHub repo is public at `<personal>/acsip` (NoH
org transfer at 1.0 per T7.4). The `Preflight` job should now pass and
the `CI Gate` job is the last unverified acceptance criterion for T1.1.

**What exists:**

- 19 ADRs (0001–0019), 52 tickets across phases 1–7, 9 spec docs,
  11 runbooks, 5 module READMEs, 5 module docs pages, 9 guides,
  4 workflows, 4 issue templates, 16 root config files, 12 scripts.
- Three lockfiles: `pnpm-lock.yaml`,
  `apps/stateless-intake-fastapi/uv.lock`, `Cargo.lock`.
- Source stubs (empty modules) for every package and app:
  `packages/*/src/*.ts`, `apps/stateless-intake-fastapi/app/*.py`,
  `apps/airgap-review-cli/crates/*/src/*.rs`.
- `apps/frontend-e2e/` placeholder (real Playwright config at T2.6).
- `.prettierrc.json` + `.prettierignore`.
- `docs/handoffs/` + `docs/handoffs/archive/` (with `.gitkeep`).
- Git hooks installed (`core.hooksPath = scripts/git-hooks`).
- ADR-0019: Rust toolchain tracks latest stable (1.100.0).

**What does NOT yet exist:**

- Any non-empty module logic. All `src/` files are `export {};` or
  placeholder docstrings. T1.2 (`.bin` spec + KATs) is next.
- `docs/spec/bin-format.md` test vectors
  (`docs/spec/test-vectors/`).
- Detailed `docs/spec/threat-model/` pages.
- Playwright config (T2.6).

**Decisions locked:**

- Hybrid monorepo, three toolchains, `Makefile` orchestrator (ADR-0001)
- `.bin` envelope v1 (ADR-0002)
- No external audit, compensating controls mandatory (ADR-0008)
- Strict contribution policy (ADR-0009)
- Rust 1.100.0, MSRV-aware resolver v3 (ADR-0019 — new this session)
- Rust for `airgap-review-cli`
- GitHub Actions only
- Org: NoH
- Repo public from bootstrap
- Repo currently on personal GitHub account (NoH org transfer at T7.4)
- Full scope, no cuts
- No timeline pressure

Blockers: none.

Next: **T1.2 — `.bin` envelope spec + KATs.**

## 2. Current Session

**Working on:** T1.1 — scaffold hybrid monorepo
**Status:** complete pending CI verification

**What was done this session:**

- Removed stale `spec` symlink (`git rm spec`) — matches prior resolution
  (HANDOFF §4: `docs/spec/` only).
- Removed stale `apps/airgap-review-cli/Cargo.lock` and
  `apps/airgap-review-cli/Cargo.toml` (root is the workspace; sub-manifest
  was 0-byte and unused).
- Wrote all 0-byte per-package configs:
  - `packages/shared-types/{package,tsconfig}.json`
  - `packages/react-zero-knowledge-intake/{package,tsconfig}.json`
  - `apps/stateless-intake-fastapi/pyproject.toml`
  - `apps/airgap-review-cli/crates/*/Cargo.toml` (per-crate)
  - `apps/frontend-e2e/package.json` + `README.md` (placeholder)
- Added `.prettierrc.json` (`printWidth: 100`) + `.prettierignore`.
- Filled source stubs (13 files): `export {};`, FastAPI stub,
  cargo `fn main() {}`.
- Generated lockfiles: `pnpm install`, `uv sync`,
  `cargo generate-lockfile` + `cargo fetch --locked`.
- **ADR-0019 accepted:** Rust toolchain bumped 1.83.0 → 1.100.0,
  `resolver = "3"`, `rust-version = "1.100"`. 1.83 could not parse
  edition-2024 manifests pulled in transitively
  (`windows-link 0.101.0`, `darling 0.24.1`, `instability 0.3.14`,
  `clap 4.6.10`).
- Added `pytest-cov>=7` to Python dev deps (CI runs `--cov=app`).
- Extended `Makefile format-check` to run `ruff format --check`
  (previously only prettier + `cargo fmt --check`; CI already ran it).
- Fixed `Clippy` 1.100 lint priorities in `[workspace.lints.*]`
  (`priority = -1` for `rust_2018_idioms`, `all`, `pedantic`,
  `nursery`).
- Fixed `doc_markdown` on `YubiKey` / `TUI` in crate doc comments.
- Targeted `#[allow(clippy::missing_const_for_fn)]` on `main`.
- Added `unused_dependencies = "allow"` to `[workspace.lints.cargo]`
  alongside the existing `unused_workspace_dependencies`.
- Per-package `tsBuildInfoFile` overrides in each package's
  `tsconfig.json` to avoid a base-config collision at repo root.
- `make check` green: prettier, `cargo fmt --check`, turbo lint ×3,
  `ruff check`, turbo typecheck ×3, `mypy`, `cargo clippy
  -- -D warnings`, turbo test ×3, `pytest`, `cargo test`.

**Files touched this session:**

- Root: `Cargo.toml`, `rust-toolchain.toml`, `package.json`,
  `turbo.json`, `Makefile`, `.prettierrc.json`, `.prettierignore`
- `packages/*/{package.json,tsconfig.json,src/*}`
- `apps/stateless-intake-fastapi/{pyproject.toml,app/*,tests/*,uv.lock}`
- `apps/airgap-review-cli/crates/*/{Cargo.toml,src/*}`
- `apps/frontend-e2e/` (new)
- `.github/workflows/ci.yml` (toolchain 1.83.0 → 1.100.0)
- `docs/adr/0019-rust-toolchain-msrv.md` (new)
- `docs/adr/index.md`, `docs/mkdocs.yml` (ADR-0019 rows)
- `docs/handoffs/archive/session-00.md` (new)
- `HANDOFF.md` (this update)

**Uncommitted:** None (committed as `T1.1: scaffold hybrid monorepo`).

## 3. Completed Tickets

| Ticket | Title                             | Commit             | Notes |
| ------ | --------------------------------- | ------------------ | ----- |
| —      | Pre-Phase-1 planning              | session 00         | Initial HANDOFF |
| —      | Bootstrap (Batches 1–9 + tooling) | session 00         | Committed before session-00 archive |
| —      | CI stabilization & docs deploy    | session 00         | Before session-00 archive |
| T1.1   | Scaffold hybrid monorepo          | `<sha-pending>`    | CI green follow-up: see §2 / §6 |

## 4. Deviations from Spec

| Date       | Spec                               | Deviation                                              | Rationale |
| ---------- | ---------------------------------- | ------------------------------------------------------ | --------- |
| 2026-12-02 | Original NoH timeline              | Dev window now Dec 2026 – Q1 2027                      | Original Sep–Dec window closed |
| 2026-12-02 | ACSIP v1.0 doc                     | Two-way comms deferred post-MVP                        | ADR-0013 |
| 2026-12-02 | Original scope                     | Scaffold, ADRs, docs site, strict CI as explicit Phase 1 | Overhead not in original estimate |
| 2026-12-05 | §1 prior state                     | Repo is public, not private during MVP                 | User decision |
| 2026-12-05 | §1 prior state                     | Repo on personal GitHub account, not NoH org           | NoH org does not exist yet |
| 2026-12-05 | §5 prior open questions            | Timeline rebaselining: closed                          | User: "time is okay" |
| 2026-12-05 | §5 prior open questions            | MVP scope compression: closed                          | User: "don't cut anything" |
| 2026-12-05 | §5 prior open questions            | `spec/` location: closed                               | `docs/spec/` only; symlink removed in T1.1 |
| 2026-12-06 | Project constant (HANDOFF §7, ADR-0001) | Rust 1.83.0 → 1.100.0                             | ADR-0019 |
| 2026-12-06 | T1.1 AC                            | Removed `apps/airgap-review-cli/Cargo.toml` (0-byte redundant) | Root `Cargo.toml` is the workspace |
| 2026-12-06 | T1.1 AC                            | `apps/frontend-e2e/` created                           | Referenced by `pnpm-workspace.yaml` + `Makefile`. Real config at T2.6 |
| 2026-12-06 | T1.1 AC                            | `Makefile format-check` includes `ruff format --check` | Was a real gap — CI already ran it |
| 2026-12-06 | T1.1 AC                            | `docs/handoffs/` + `.gitkeep` added                    | `verify-scaffold.sh` requires the dir; empty dirs don't survive git |

## 5. Open Questions / Decisions Pending

Resolved since session 00:

- ~~Timeline rebaselining~~ — no rebaseline, full scope.
- ~~MVP scope compression~~ — no cuts.
- ~~`spec/` location~~ — `docs/spec/` only; symlink removed in T1.1.
- ~~Rust toolchain~~ — ADR-0019 accepted: 1.100.0, resolver v3.

Still open:

- [ ] **PGP key custody.** Who holds the `security@noh` private key?
      Decide at T1.5.
- [ ] **Staging environment.** None exists. Needed for Playwright E2E
      (T2.6) and air-gap drill (T6.4). Decide at T2.6.
- [ ] **Operator hardware procurement.** T1.7 needs lead time. Confirm
      acquisition channel and delivery-address security.
- [ ] **Persian/Dari/Arabic translation review.** T2.8 baseline is
      placeholder. Identify native-speaker reviewer.
- [ ] **Cargo `unused_*` allows.** `[workspace.lints.cargo]` in T1.1
      allows `unused_workspace_dependencies` (7 workspace deps declared
      ahead of use: `libsodium-sys-stable`, `zeroize`, `serde`,
      `serde_json`, `sha2`, `cryptoki`, `airgap-tui`) and
      `unused_dependencies` (per-crate: `airgap-cli` declares
      `airgap-core`/`clap`/`thiserror` before T4.3). **Remove both
      allows at T4.1** once the crates are populated.
- [ ] **TS module resolution.** `tsconfig.base.json` uses
      `moduleResolution: "Bundler"` + `tsc -b`, so `dist/` is not
      node-runnable. Unit tests need Vitest (T2.5). Decision (keep
      Bundler for library consumers, or per-package `NodeNext`
      overrides) at T2.1.
- [ ] **TS typecheck + project references.** RZKI's `typecheck` is
      `tsc --noEmit -p .` with a `references` entry to shared-types.
      Works under `make check` (turbo's `^build` guarantees shared-types
      is built first), but fails on direct `pnpm run typecheck` from
      clean. Decision at T2.1: switch to `tsc -b`, or add
      `@noh/shared-types: workspace:*` and rely on node_modules
      resolution.
- [ ] **pnpm 12.26.0 available** (current pin 10.33.0). Breaking change
      to `packageManager` + lockfile format. Evaluate at T7.1 or
      earlier if a CVE forces it.
- [ ] **Rust 1.100 pin review.** Per ADR-0019 review trigger: at each
      phase boundary, and on any Cargo.lock crate whose declared MSRV
      is above ours.

## 6. Next Action

**T1.2 — `.bin` envelope spec + KATs.**

Rationale: T1.1 is complete except for the CI green checkbox. T1.2 is
the protocol contract — no module can implement crypto or wire format
before the envelope spec is final and KATs exist. Everything in
Phases 2–6 depends on it.

**T1.2 scope** (from `docs/tickets/phase-1/T1.2-bin-envelope-spec-kats.md`):

- Finalise `docs/spec/bin-format.md`.
- Author KAT vectors under `docs/spec/test-vectors/`.
- Cross-check against `docs/spec/crypto.md` and ADR-0002 / ADR-0003.
- Produce or wire `scripts/verify-kats.py`.

**Before starting T1.2:**

- Run `bash scripts/context.sh` and paste the output.
- `bash scripts/verify-scaffold.sh --quiet` → 0 failures.
- `make check` green on `main`.
- Confirm CI is green on the T1.1 push (the pending checkbox).

**After T1.2:** T1.3 (threat model).

## 7. Environment / Non-Obvious Notes

- Node 22.23.3, pnpm 10.33.0, Python 3.12, Rust 1.100.0, libsodium 1.22.
- **`gh` CLI installed and authenticated.** Scopes include `repo`,
  `read:org`, `workflow`.
- **Repo at `<personal>/acsip`, public.** Migration to `NoH/acsip`
  at T7.4.
- **`core.hooksPath = scripts/git-hooks`.** Verify with
  `git config core.hooksPath`.
- **Branch protection on `main`** requires `Preflight` and `CI Gate`
  checks, signed commits, linear history, one review.
- **Pages source is GitHub Actions.** Docs workflow builds on PR,
  deploys on `main`.
- **Context reload:** `prompt.md` + `bash scripts/context.sh`.
- **Scaffold check:** `bash scripts/verify-scaffold.sh --quiet`.
- **Turborepo caches TS only.** Python and Rust re-run every CI run.
- **`make` is the orchestrator, not `turbo`.**
- **Mixed licensing.** No root `LICENSE`. Each module carries its own.
- **GPG signing required on `main`.** Set `user.signingkey` before
  the first signed commit.
- **gitleaks custom rules** catch Persian/Arabic phone numbers and GPS.
- **No real data.** Fixtures synthetic. Test phone: `09120000000`.
- **Repo is public.** No operational details, real tokens, real
  domains, operator identities. ADR-0009 strict contribution policy
  applies.

## 8. Session Log

| Date                    | Session | Focus                                                    | Outcome                                                                                                       | Threat-model impact       | Next |
| ----------------------- | ------- | -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- | ------------------------- | ---- |
| 2026-12-02 → 2026-12-05 | 00      | Pre-Phase-1 planning; bootstrap; CI stabilization & docs | Scaffold committed; 18 ADRs; 52 tickets; docs site live; CI gated on T1.1                                     | None — planning/scaffold  | T1.1 |
| 2026-12-06              | 01      | T1.1 — scaffold hybrid monorepo                          | Lockfiles; source stubs; ADR-0019 (Rust 1.100.0); `make check` green; CI pending                               | None — scaffolding only   | T1.2 |

## 9. Files of Interest

- Context reload: `prompt.md`, `scripts/context.sh`
- Scaffold verifier: `scripts/verify-scaffold.sh`
- GitHub setup: `scripts/github-setup.sh`, `docs/runbooks/github-setup.md`
- Spec: `docs/spec/acsip-v1.md`
- Envelope: `docs/spec/bin-format.md` + `docs/spec/test-vectors/`
- Threat model: `docs/spec/threat-model.md`
- Audit prep: `docs/spec/audit-prep.md` (ADR-0008)
- ADRs: `docs/adr/index.md` (now 19)
- Tickets: `docs/tickets/index.md`
- Runbooks: `docs/runbooks/index.md`
- CI: `.github/workflows/`
- Session archive: `docs/handoffs/archive/session-00.md`
