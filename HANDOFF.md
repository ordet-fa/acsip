# HANDOFF.md

> **Purpose:** Session-to-session state for NoH ACSIP.
> **Rule:** Updated at every checkpoint. Committed after every update.
> **Last updated:** 2026-12-06
> **Session:** 02

## 1. Project State

**T1.2 complete and on `main` (`18de886`); all workflows green.**
Crypto-review bypass recorded in §4 and tracked in §5 — retroactive
review owed before T4.2. The `.bin` envelope spec is final, three KATs
are seeded and committed, and the independent verifier
(`scripts/verify-kats/`, Rust, detached workspace) passes in both seed
and check modes. Envelope bytes were verified by hand against
`bin-format.md` §2 (byte-level offsets match). Normative corrections
to `crypto.md` §3 step 3 and ADR-0003 (sealed-box derivation) landed
in the same commit. ADR-0002's `C_key` length note corrected 48 → 80.

**What exists:**

- 19 ADRs (0001–0019), 52 tickets across phases 1–7, 9 spec docs,
  11 runbooks, 5 module READMEs, 5 module docs pages, 9 guides,
  4 workflows, 4 issue templates, 16 root config files, 13 scripts.
- Three lockfiles: `pnpm-lock.yaml`,
  `apps/stateless-intake-fastapi/uv.lock`, `Cargo.lock`, plus a
  fourth, detached lockfile at `scripts/verify-kats/Cargo.lock`.
- Source stubs (empty modules) for every package and app.
- `apps/frontend-e2e/` placeholder (real Playwright config at T2.6).
- `docs/handoffs/` + `docs/handoffs/archive/` with `session-00.md`,
  `session-01.md`.
- Git hooks installed (`core.hooksPath = scripts/git-hooks`).
- **T1.2 deliverables:** `docs/spec/bin-format.md` §8 (expanded KAT
  schema), three seeded KATs under `docs/spec/test-vectors/`,
  `docs/spec/test-vectors/README.md`, `scripts/verify-kats/`
  (detached Rust workspace, seeded against `libsodium-sys-stable
  =1.24.6`), CI step `Verify .bin KATs (T1.2)` in the `rust` job.

**What does NOT yet exist:**

- Any non-empty module logic in `packages/*` or the Rust CLI crates.
  All `src/` files are `export {};`, docstring stubs, or `fn main() {}`.
- Playwright config (T2.6).
- Detailed `docs/spec/threat-model/` pages.
- Second reviewer. This is now a tracked risk (§4, §5).

**Decisions locked:**

- Hybrid monorepo, three toolchains, `Makefile` orchestrator (ADR-0001)
- `.bin` envelope v1 (ADR-0002) — **`C_key` length constraint corrected
  to 80 bytes in T1.2**
- No external audit, compensating controls mandatory (ADR-0008)
- Strict contribution policy (ADR-0009) — **bypassed for T1.2, §4**
- Rust 1.100.0, MSRV-aware resolver v3 (ADR-0019)
- Rust for `airgap-review-cli`
- GitHub Actions only
- Org: NoH; repo currently on personal GitHub account (transfer at T7.4)
- Full scope, no cuts
- No timeline pressure
- **`libsodium-sys-stable` pinned exact `=1.24.6` in both root
  `Cargo.toml` and `scripts/verify-kats/Cargo.toml`. KATs were seeded
  against this version; bumping requires re-seeding and (per §5) the
  retroactive review.**

Blockers: none.

Next: **T1.3 — threat model v0.1 (Iran + Afghanistan).**

## 2. Current Session

**Working on:** T1.2 — `.bin` envelope spec + KATs
**Status:** complete, on `main` (`18de886`); CI green
**Crypto review:** bypassed (§4, §5)

**What was done this session:**

- Confirmed `bin-format.md` §2 header layout matches the byte layout the
  verifier produces (offsets, lengths, reserved-split at `6..8` and
  `40..64`, total 26 bytes of reserved).
- Authored and landed the KAT schema, extended beyond the ticket's
  minimum with `ksym_hex`, `payload_nonce_hex`, `timestamp_unix`,
  `version`, `flags`, `reserved_hex`, `recipient_sk_hex`, and an
  `expected_parse` block containing `version`, `flags`, and
  `reserved_must_be_zero: true`. Added `ephemeral_pk_hex` only in
  `kat-empty.json`, marked `_derived_informational: true`, to document
  the X25519 base-mult point for fresh implementers without making it a
  schema-wide redundancy.
- Seeded three KATs deterministically and verified envelope bytes by
  hand against `bin-format.md` §2 (`kat-empty`: 184 bytes;
  `kat-1byte`: 185; `kat-64byte`: 248; header offsets all match).
- Wrote `scripts/verify-kats/` — detached Rust workspace using
  `libsodium-sys-stable` directly (`crypto_core_hchacha20`,
  `crypto_scalarmult_curve25519`, `crypto_generichash`,
  `crypto_aead_xchacha20poly1305_ietf_encrypt`). `--seed` fills null
  derived fields, refuses to overwrite, refuses when `CI` is set.
  Check mode is the CI default; on failure it exits non-zero with a
  per-KAT, per-field, per-offset message. No silent-success paths.
- Corrected `crypto.md` §3 step 3 and ADR-0003 Layer 2: the sealed-box
  nonce is `BLAKE2b(epk || K_pub)` truncated to 24 bytes, and key
  derivation is `HChaCha20(zero_nonce, X25519(esk, K_pub))`. BLAKE2b is
  not used for key derivation. The prior text would have produced wrong
  bytes if implemented literally. Verified against libsodium source
  (`crypto_box_curve25519xchacha20poly1305_beforenm` and
  `_crypto_box_curve25519xchacha20poly1305_seal_nonce`).
- Corrected ADR-0002's `C_key` length note (48 → 80 bytes).
- Pinned `libsodium-sys-stable` to exact `=1.24.6` in both root and
  verifier `Cargo.toml` so that when T4.2 wires libsodium into
  `airgap-core`, resolution cannot drift from the KAT-seeded version.
- Added the `Verify .bin KATs (T1.2)` step to the `rust` CI job.
- **Crypto review bypassed** at user direction; recorded in §4 and
  tracked in §5 with a T4.2 resolution trigger.

**Files touched this session:**

- `docs/spec/bin-format.md` (§8 replaced)
- `docs/spec/crypto.md` (§3 step 3 corrected)
- `docs/spec/test-vectors/README.md` (new)
- `docs/spec/test-vectors/kat-{empty,1byte,64byte}.json` (seeded)
- `docs/adr/0002-bin-envelope-format.md` (errata)
- `docs/adr/0003-crypto-construction.md` (Layer 2 corrected)
- `scripts/verify-kats/Cargo.toml` (new)
- `scripts/verify-kats/Cargo.lock` (new, generated)
- `scripts/verify-kats/src/main.rs` (new)
- `Cargo.toml` (`libsodium-sys-stable` pinned exact)
- `.github/workflows/ci.yml` (KAT verify step)
- `.gitignore` (`scripts/verify-kats/target/`)
- `docs/handoffs/archive/session-01.md` (copy of prior HANDOFF)
- `docs/tickets/phase-1/T1.2-bin-envelope-spec-kats.md` (ACs checked, deviations annotated)

- `HANDOFF.md` (this update)

**Uncommitted:** none. Pushed as `18de886` plus a HANDOFF follow-up.

## 3. Completed Tickets

| Ticket | Title                             | Commit     | Notes |
| ------ | --------------------------------- | ---------- | ----- |
| —      | Pre-Phase-1 planning              | session 00 | Initial HANDOFF |
| —      | Bootstrap (Batches 1–9 + tooling) | session 00 | Committed before session-00 archive |
| —      | CI stabilization & docs deploy    | session 00 | Before session-00 archive |
| T1.1   | Scaffold hybrid monorepo          | `5fbdac6`  | CI green (2026-12-06) |
| T1.2   | `.bin` envelope spec + KATs       | `18de886`  | Merged to main 2026-12-06; workflows green; crypto review bypassed (§4, §5) |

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
| 2026-12-06 | T1.2 AC                            | Verifier is `scripts/verify-kats/` (Rust), not `scripts/verify-kats.py` | PyNaCl lacks `crypto_core_hchacha20` and the XChaCha20 sealed-box variant; adding a new Python libsodium dependency on a crypto path would require an ADR-0009 review. The Rust path reuses `libsodium-sys-stable` already in the workspace. |
| 2026-12-06 | T1.2 AC                            | KAT schema extended beyond ticket AC                   | Ticket listed only 4 fields; deterministic reconstruction also needs `ksym_hex`, `payload_nonce_hex`, `timestamp_unix`, `recipient_sk_hex`, plus pinned `version`/`flags`/`reserved_hex`. Documented in `bin-format.md` §8. |
| 2026-12-06 | T1.2 AC                            | `libsodium-sys-stable` root pin `"1.22"` → `"=1.24.6"`  | Verifier resolved 1.24.6 via semver; pinning both root and verifier to exact removes future drift risk when T4.2 wires libsodium into `airgap-core`. |
| 2026-12-06 | ADR-0002 (`C_key` constraint)      | "X25519 sealed key is 48 bytes" → "80 bytes"           | Errata; `bin-format.md` §3 already had it right. |
| 2026-12-06 | `crypto.md` §3 step 3, ADR-0003    | Sealed-box derivation corrected                        | Prior text mixed BLAKE2b into key derivation and omitted the recipient key from the nonce. Actual construction: `nonce = BLAKE2b(epk \|\| K_pub)[:24]`, `K_seal = HChaCha20(0, X25519(esk, K_pub))`. Verified against libsodium source. Text fix only; no construction change. |
| 2026-12-06 | ADR-0009 (2 reviewers on security paths) | T1.2 crypto paths merged to `main` with 0 reviewers    | No second reviewer currently on the project. Retroactive review owed before T4.2 (verifier becomes load-bearing for the CLI) and before T7.2 (public spec + audit-prep). Tracked in §5. |

## 5. Open Questions / Decisions Pending

Resolved since session 01:

- ~~KAT schema completeness~~ — extended in T1.2, documented in
  `bin-format.md` §8.
- ~~Verifier implementation language~~ — Rust, at
  `scripts/verify-kats/`.

Still open:

- [ ] **Retroactive crypto review for T1.2.** `crypto.md` §3,
      ADR-0003 Layer 2, ADR-0002 errata, `scripts/verify-kats/`, and
      the seeded KATs merged without a second reviewer (§4,
      2026-12-06). Obtain review before T4.2 wires
      `libsodium-sys-stable` into `airgap-core`, and before T7.2.
      **Resolution trigger: T4.2 kickoff.** If a second reviewer is
      never identified, this becomes an ADR-0008 compensating-controls
      question and must be documented in `audit-prep.md`.
- [ ] **`libsodium-sys-stable` vs libsodium C library version.**
      The crate version does not track the C library version. Confirm
      whether on Linux the crate links the system `libsodium-dev`
      (distro-version-dependent) or vendors its own source. If the
      former, the KATs pin the crate, not the C library, and a distro
      bump could change behaviour. Investigate before T4.2 declares
      libsodium byte-compatible. **Blocks T4.3 going to air-gap
      operator use.**
- [ ] **Verifier is detached from the root workspace.**
      `cargo fmt --all --check` and `cargo clippy --workspace` do not
      reach `scripts/verify-kats/`. Currently only `cargo run
      --locked` runs against it in CI. Decide at T1.4 whether to add
      per-crate fmt/clippy steps or accept the gap.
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
      ahead of use) and `unused_dependencies`. `libsodium-sys-stable`
      is now used by the verifier (outside the workspace, so not
      counted); remove both allows at T4.1 once the CLI crates are
      populated.
- [ ] **TS module resolution.** `tsconfig.base.json` uses
      `moduleResolution: "Bundler"` + `tsc -b`, so `dist/` is not
      node-runnable. Unit tests need Vitest (T2.5). Decision at T2.1.
- [ ] **TS typecheck + project references.** RZKI's `typecheck` is
      `tsc --noEmit -p .` with a `references` entry to shared-types.
      Works under `make check` but fails on direct `pnpm run typecheck`
      from clean. Decision at T2.1.
- [ ] **`pnpm` 12.26.0 available** (current pin 10.33.0). Breaking
      change to `packageManager` + lockfile format. Evaluate at T7.1
      or earlier if a CVE forces it.
- [ ] **Rust 1.100 pin review.** Per ADR-0019 review trigger: at each
      phase boundary, and on any `Cargo.lock` crate whose declared
      MSRV is above ours.
- [ ] **GPL/MIT dependency separation enforcement.** T1.1 Notes
      required `cargo tree` verification that the GPL-3.0 CLI does
      not link or import any MIT module. Trivially satisfied today
      (CLI crates are stubs). Becomes load-bearing at T4.1 when
      `airgap-core` gains real dependencies. **Resolution trigger:
      T4.1 kickoff** — add a CI step that fails if `cargo tree -p
      airgap-cli` or `-p airgap-tui` reaches any MIT-licensed
      workspace crate. ADR-0007 is the policy reference.

## 6. Next Action

**T1.3 — threat model v0.1 (Iran + Afghanistan).**

Rationale: T1.2 defined the wire format. T1.3 defines the adversary
the format must survive. Every subsequent ticket in Phases 2–6
defends against a specific threat enumerated here. T1.3 is 12h — the
largest single Phase 1 ticket — and blocks T1.10 (NoH workshop), T7.2
(public spec + audit-prep), and the internal red-team pass at T6.6.

**T1.3 scope** (from `docs/tickets/phase-1/T1.3-threat-model.md`, to
be read at kickoff):

- Threat model v0.1 for two named adversary contexts (Iran,
  Afghanistan).
- STRIDE or equivalent per asset.
- Explicit out-of-scope list (timing attacks per ADR-0012, replay
  per `crypto.md` §6, etc.).

**Before starting T1.3:**

- T1.2 crypto review was bypassed (§4); recorded in §5 with a T4.2
  resolution trigger. Does not block T1.3.
- `bash scripts/verify-scaffold.sh --quiet` → 0 failures.
- `make check` green on `main`.
- `bash scripts/context.sh` output pasted at next kickoff.

**After T1.3:** T1.4 (CI skeleton finalization — already largely
present; the T1.4 decision on verifier fmt/clippy is queued in §5) or
T1.5, depending on which is unblocked first.

## 7. Environment / Non-Obvious Notes

- Node 22.23.3, pnpm 10.33.0, Python 3.12, Rust 1.100.0,
  **libsodium 1.22** (project constant; on CI the `rust` job installs
  system `libsodium-dev` — see §5 open item).
- **`gh` CLI installed and authenticated.** Scopes include `repo`,
  `read:org`, `workflow`.
- **Repo at `<personal>/acsip`, public.** Migration to `NoH/acsip`
  at T7.4.
- **`core.hooksPath = scripts/git-hooks`.**
- **Branch protection on `main`** requires `Preflight` and `CI Gate`
  checks, signed commits, linear history, one review. **Crypto paths
  need two reviewers (ADR-0009).** `docs/spec/crypto.md`,
  `docs/spec/bin-format.md`, ADR-0002/0003, and anything under
  `scripts/verify-kats/` are crypto paths. **T1.2 bypassed this;
  retroactive review is tracked in §5.**
- **Pages source is GitHub Actions.** Docs workflow builds on PR,
  deploys on `main`.
- **Context reload:** `prompt.md` + `bash scripts/context.sh`.
- **Scaffold check:** `bash scripts/verify-scaffold.sh --quiet`.
- **Turborepo caches TS only.** Python and Rust re-run every CI run.
- **Verifier is a detached Cargo workspace** at `scripts/verify-kats/`.
  Its `Cargo.lock` is committed separately from the root lockfile.
  `libsodium-sys-stable` pin must match root `Cargo.toml` exactly.
  Seeding mode refuses to run when `CI` is set; check mode is the CI
  default. Do not weaken the fail path.
- **`make` is the orchestrator, not `turbo`.**
- **Mixed licensing.** No root `LICENSE`. Each module carries its own.
  `scripts/verify-kats/` is MIT (tool); the CLI is GPL-3.0-or-later.
- **GPG signing required on `main`.** Set `user.signingkey` before the
  first signed commit.
- **gitleaks custom rules** catch Persian/Arabic phone numbers and GPS.
- **No real data.** Fixtures synthetic. Test phone: `09120000000`.
- **Repo is public.** No operational details, real tokens, real
  domains, operator identities. ADR-0009 strict contribution policy
  applies.

## 8. Session Log

| Date                    | Session | Focus                                                    | Outcome                                                                                                       | Threat-model impact       | Next |
| ----------------------- | ------- | -------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------- | ------------------------- | ---- |
| 2026-12-02 → 2026-12-05 | 00      | Pre-Phase-1 planning; bootstrap; CI stabilization & docs | Scaffold committed; 18 ADRs; 52 tickets; docs site live; CI gated on T1.1                                     | None — planning/scaffold  | T1.1 |
| 2026-12-06              | 01      | T1.1 — scaffold hybrid monorepo                          | Lockfiles; source stubs; ADR-0019 (Rust 1.100.0); `make check` green; CI green on `5fbdac6`                   | None — scaffolding only   | T1.2 |
| 2026-12-06              | 02      | T1.2 — `.bin` envelope spec + KATs                       | Spec finalized; 3 KATs seeded and hand-verified; Rust verifier at `scripts/verify-kats/`; `crypto.md` §3 and ADR-0003 sealed-box derivation corrected; ADR-0002 48→80 errata; `libsodium-sys-stable` pinned `=1.24.6`; merged to `main` at `18de886`; **crypto review bypassed** (§4, §5) | Wire format defined; error taxonomy stable; no adversary analysis yet | T1.3 |

## 9. Files of Interest

- Context reload: `prompt.md`, `scripts/context.sh`
- Scaffold verifier: `scripts/verify-scaffold.sh`
- GitHub setup: `scripts/github-setup.sh`, `docs/runbooks/github-setup.md`
- Spec: `docs/spec/acsip-v1.md`
- Envelope: `docs/spec/bin-format.md` §8 + `docs/spec/test-vectors/`
- KAT verifier: `scripts/verify-kats/`
- Threat model: `docs/spec/threat-model.md` (next ticket)
- Audit prep: `docs/spec/audit-prep.md` (ADR-0008)
- ADRs: `docs/adr/index.md` (19)
- Tickets: `docs/tickets/index.md`
- Runbooks: `docs/runbooks/index.md`
- CI: `.github/workflows/`
- Session archive: `docs/handoffs/archive/session-00.md`,
  `docs/handoffs/archive/session-01.md`
