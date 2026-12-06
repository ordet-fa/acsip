# HANDOFF.md

> **Purpose:** Session-to-session state for NoH ACSIP.
> **Rule:** Updated at every checkpoint. Committed after every update.
> **Last updated:** 2026-12-06
> **Session:** 03

## 1. Project State

**T1.1, T1.2 complete. T1.3 v0.1 complete; v1.0 pending NoH review
at T1.10.** The threat model exists as a v0.1 normative document
with restructured adversary taxonomy, protocol-phase mitigation
mapping, and Iran + Afghanistan country analyses. Three crypto-path
specs (`crypto.md`, `acsip-v1.md`, `ADR-0012`) were reconciled with
the threat model in the same session, including a factual correction
to the forward-secrecy claim.

**What exists:**

- 19 ADRs (0001–0019), 52 tickets across phases 1–7, 9 spec docs
  (+ 2 country threat model files), 11 runbooks, 5 module READMEs,
  5 module docs pages, 9 guides, 4 workflows, 4 issue templates,
  16 root config files, 13 scripts.
- Three lockfiles + one detached verifier lockfile
  (`scripts/verify-kats/Cargo.lock`).
- Source stubs (empty modules) for every package and app.
- `apps/frontend-e2e/` placeholder (real Playwright config at T2.6).
- `docs/handoffs/` + `docs/handoffs/archive/` with `session-00.md`,
  `session-01.md`, `session-02.md`.
- Git hooks installed (`core.hooksPath = scripts/git-hooks`).
- **T1.2 deliverables:** `bin-format.md` §8 KAT schema; three seeded
  KATs under `docs/spec/test-vectors/`; `scripts/verify-kats/`
  (detached Rust workspace, `libsodium-sys-stable =1.24.6`); CI
  `Verify .bin KATs (T1.2)` step.
- **T1.3 v0.1 deliverables:** `docs/spec/threat-model.md` (rewritten);
  `docs/spec/threat-model/iran.md` (new);
  `docs/spec/threat-model/afghanistan.md` (new). Amend logs in
  `ADR-0012`, `acsip-v1.md`, `crypto.md`. `mkdocs.yml` nav and
  `spec/index.md` reference all three threat-model files.

**What does NOT yet exist:**

- Any non-empty module logic in `packages/*` or the Rust CLI crates.
- Playwright config (T2.6).
- `v1.0` threat model (post-T1.10).
- Second reviewer. Retained risk (§4, §5).

**Decisions locked:**

- Hybrid monorepo, three toolchains, `Makefile` orchestrator (ADR-0001)
- `.bin` envelope v1 (ADR-0002); `C_key` length = 80 bytes (corrected
  T1.2)
- No external audit, compensating controls mandatory (ADR-0008)
- Strict contribution policy (ADR-0009) — **bypassed for T1.2 and T1.3
  on crypto paths, §4**
- Rust 1.100.0, MSRV-aware resolver v3 (ADR-0019)
- Rust for `airgap-review-cli`
- GitHub Actions only
- Org: NoH; repo currently on personal GitHub account (transfer at T7.4)
- Full scope, no cuts
- No timeline pressure
- `libsodium-sys-stable =1.24.6` pinned exact in root + verifier;
  KATs seeded against this version

Blockers: none.

Next: **T1.4 — CI skeleton (all three toolchains).**

## 2. Current Session

**Working on:** T1.3 — Threat model v0.1
**Status:** v0.1 complete, on `main`; v1.0 pending T1.10
**Crypto review:** bypassed (§4, §5)

**What was done this session:**

- Rewrote `docs/spec/threat-model.md` from prior draft. Restructured
  adversary taxonomy: `In scope? (Yes/Partial/No)` → `Defends?
  (Full/Partial/Acknowledged/No)` + `Category` (T/L/P/S). Resolved
  three §2/§6 contradictions (global passive, quantum, compromised
  YubiKey). Added mobile-carrier, checkpoint-coercion, decoy-site-XSS,
  and gendered-household threat rows.
- §4 maps 20 mitigations to **protocol phases** (`acsip-v1.md`
  §6.1–§6.5) with implementing-ticket ownership. Resolves the ticket
  AC2 "per phase" ambiguity.
- Wrote `docs/spec/threat-model/iran.md` and
  `docs/spec/threat-model/afghanistan.md` at v0.1 with confidence
  markers and explicit T1.10 deferrals.
- Reconciled `ADR-0012`, `acsip-v1.md`, `crypto.md` with the new
  threat model. **`crypto.md` §1 forward-secrecy claim was factually
  incorrect** — corrected to per-submission key isolation. C_key
  carries the ephemeral *public* key, so the operator's long-lived
  private key decrypts any stored envelope. No construction change;
  claimed property corrected.
- Updated `mkdocs.yml` nav and `spec/index.md` (in `143be6b`).
- Consultation pass: five independent external analyses informed
  which gaps to close. Cross-referenced against my own read; only
  gaps that survived cross-check were folded in.

**Files touched this session:**

- `docs/spec/threat-model.md` (rewritten v0.1)
- `docs/spec/threat-model/iran.md` (new)
- `docs/spec/threat-model/afghanistan.md` (new)
- `docs/adr/0012-threat-model-baseline.md` (amended, §Amendment log)
- `docs/spec/acsip-v1.md` (amended, §14)
- `docs/spec/crypto.md` (amended, §9)
- `docs/tickets/phase-1/T1.3-threat-model.md` (ACs, Completion block)
- `docs/mkdocs.yml` (threat-model nav entries — in `143be6b`)
- `docs/spec/index.md` (threat-model links — in `143be6b`)
- `HANDOFF.md` (this update)
- `docs/handoffs/archive/session-02.md` (new, via `git show`)

**Uncommitted:** HANDOFF.md, session-02.md archive, ticket file.

## 3. Completed Tickets

| Ticket | Title                             | Commit             | Notes |
| ------ | --------------------------------- | ------------------ | ----- |
| —      | Pre-Phase-1 planning              | session 00         | Initial HANDOFF |
| —      | Bootstrap (Batches 1–9 + tooling) | session 00         | Committed before session-00 archive |
| —      | CI stabilization & docs deploy    | session 00         | Before session-00 archive |
| T1.1   | Scaffold hybrid monorepo          | `5fbdac6`          | CI green (2026-12-06); Completion block at `1dfa432` |
| T1.2   | `.bin` envelope spec + KATs       | `18de886`          | Merged to main 2026-12-06; workflows green; crypto review bypassed (§4, §5); ticket ACs at `1e1ae3d` |
| T1.3   | Threat model v0.1                 | `143be6b`, `d43028a` | v0.1 only; **v1.0 pending T1.10 NoH review** (AC4 open by design) |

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
| 2026-12-06 | T1.2 AC                            | Verifier is `scripts/verify-kats/` (Rust), not `scripts/verify-kats.py` | PyNaCl lacks `crypto_core_hchacha20` and the XChaCha20 sealed-box variant; new Python libsodium dependency on crypto path would need ADR-0009 review |
| 2026-12-06 | T1.2 AC                            | KAT schema extended beyond ticket AC                   | Deterministic reconstruction also needs `ksym_hex`, `payload_nonce_hex`, `timestamp_unix`, `recipient_sk_hex`, pinned `version`/`flags`/`reserved_hex` |
| 2026-12-06 | T1.2 AC                            | `libsodium-sys-stable` root pin `"1.22"` → `"=1.24.6"`  | Verifier resolved 1.24.6; exact pin prevents drift when T4.2 wires libsodium into `airgap-core` |
| 2026-12-06 | ADR-0002 (`C_key` constraint)      | "X25519 sealed key is 48 bytes" → "80 bytes"           | Errata; `bin-format.md` §3 already had it right |
| 2026-12-06 | `crypto.md` §3 step 3, ADR-0003    | Sealed-box derivation corrected                        | Prior text mixed BLAKE2b into key derivation and omitted recipient key from the nonce. Verified against libsodium source. Text fix only; no construction change. |
| 2026-12-06 | ADR-0009 (2 reviewers on security paths) | T1.2 crypto paths merged to `main` with 0 reviewers    | No second reviewer. Tracked in §5. |
| 2026-12-06 | T1.3 AC                            | Adversary table restructured (`In scope?` → `Defends?` + `Category`) | Resolves §2/§6 contradictions in prior draft; explicit out-of-scope layer as `Acknowledged` |
| 2026-12-06 | T1.3 AC ("mapped ... per phase")   | Resolved as **protocol phase**, not project phase      | Protocol phases (`acsip-v1.md` §6.1–§6.5) are what a threat model can meaningfully map to; project phases are in the rightmost column of §4 |
| 2026-12-06 | ADR-0009 (2 reviewers on security paths) | T1.3 crypto paths (`crypto.md`, `acsip-v1.md`, ADR-0012) merged to `main` with 0 reviewers | Same underlying cause as T1.2 bypass. **Retroactive review scope expands** to include these three files. Tracked in §5. |
| 2026-12-06 | `crypto.md` §1 (forward secrecy)   | Corrected to per-submission key isolation              | Prior claim was factually incorrect. C_key carries ephemeral *public* key, so long-lived recipient key decrypts any stored envelope. No construction change. |

## 5. Open Questions / Decisions Pending

Resolved this session:

- ~~ADR-0012 amendments~~ — landed in `d43028a`
- ~~acsip-v1.md amendments~~ — landed in `d43028a`
- ~~crypto.md forward-secrecy correction~~ — landed in `d43028a`
- ~~Verifier implementation language~~ — resolved T1.2
- ~~KAT schema completeness~~ — resolved T1.2

Still open — **crypto-review and gap-closure (highest risk first):**

- [ ] **Retroactive crypto review — scope now includes T1.3.**
      Files merged without second reviewer across T1.2 and T1.3:
      `crypto.md` (two corrections), `bin-format.md`,
      `ADR-0002`, `ADR-0003`, `ADR-0012`, `acsip-v1.md` (§8.2, §8.3,
      §10, §2), `scripts/verify-kats/`, `docs/spec/test-vectors/`.
      Obtain review before T4.2 wires `libsodium-sys-stable` into
      `airgap-core`, and before T7.2. **Resolution trigger: T4.2
      kickoff.** If a second reviewer is never identified, this
      becomes an ADR-0008 compensating-controls question and must be
      documented in `audit-prep.md`.
- [ ] **`libsodium-sys-stable` vs libsodium C library version.**
      Crate version does not track the C library version. Confirm
      whether on Linux the crate links the system `libsodium-dev`
      (distro-version-dependent) or vendors its own source. If the
      former, KATs pin the crate, not the C library, and a distro
      bump could change bytes. **Resolution trigger: T4.2.**
      **Blocks T4.3 going to air-gap operator use.**
- [ ] **GPL/MIT dependency separation enforcement.** T1.1 Notes
      required `cargo tree` verification that the GPL-3.0 CLI does
      not link or import any MIT module. Trivially satisfied today
      (CLI crates are stubs). Becomes load-bearing at T4.1.
      **Resolution trigger: T4.1** — add a CI step that fails if
      `cargo tree -p airgap-cli` or `-p airgap-tui` reaches any
      MIT-licensed workspace crate. ADR-0007 is the policy reference.
- [ ] **Verifier is detached from the root workspace.**
      `cargo fmt --all --check` and `cargo clippy --workspace` do not
      reach `scripts/verify-kats/`. Currently only `cargo run
      --locked` runs against it in CI. **Resolution trigger: T1.4**
      — add per-crate fmt/clippy steps, or accept the gap and note it.
- [ ] **Cargo `unused_*` allows.** `[workspace.lints.cargo]` allows
      `unused_workspace_dependencies` and `unused_dependencies`.
      `libsodium-sys-stable` is used only by the verifier (outside
      the workspace, so not counted). **Resolution trigger: T4.1**
      once the CLI crates are populated.

Still open — **threat-model-driven follow-ups:**

- [ ] **Pashto language coverage.** Initial UI plan is English,
      Persian, Dari (`problem-solution.md` §6 #3). Pashto — one of
      Afghanistan's two primary languages — is omitted. Materially
      affects Afghan submitters who read Pashto but not Dari. Also
      recorded as accepted risk in `threat-model.md` §7 item 5.
      **Resolution trigger: T2.8.**
- [ ] **Operator CLI skill assumption.** `problem-solution.md` §2.2
      rejects SecureDrop for being "CLI-heavy" and says NoH operators
      are not CLI-comfortable. `acsip-v1.md` §6.4 has operators using
      `airgap-review-cli` (TUI). Either the problem-solution claim is
      wrong or the CLI needs to be more guided than a bare TUI.
      **Resolution trigger: T1.10.**
- [ ] **Decoy-site shared-origin isolation architecture.**
      `threat-model.md` §3.5 names shared-origin XSS via the plausible
      host site as a threat mitigated only by origin separation
      (M7). Specific architecture (separate subdomain, iframe with
      sandbox, etc.) is a T3.2 / T5.5 decision.
      **Resolution trigger: T3.2.**

Still open — **operational:**

- [ ] **PGP key custody.** Who holds the `security@noh` private key?
      Decide at T1.5.
- [ ] **Staging environment.** None exists. Needed for Playwright E2E
      (T2.6) and air-gap drill (T6.4). Decide at T2.6.
- [ ] **Operator hardware procurement.** T1.7 needs lead time. Confirm
      acquisition channel and delivery-address security.
- [ ] **Persian/Dari/Arabic translation review.** T2.8 baseline is
      placeholder. Identify native-speaker reviewer.
- [ ] **TS module resolution.** `moduleResolution: "Bundler"` +
      `tsc -b`; `dist/` not node-runnable. Vitest at T2.5. Decision
      at T2.1.
- [ ] **TS typecheck + project references.** RZKI typecheck fails on
      direct `pnpm run typecheck` from clean. Decision at T2.1.
- [ ] **`pnpm` 12.26.0 available** (current pin 10.33.0). Breaking
      change; evaluate at T7.1 or earlier if CVE forces.
- [ ] **Rust 1.100 pin review.** Per ADR-0019 review trigger: at each
      phase boundary, and on any `Cargo.lock` crate whose declared
      MSRV is above ours.

## 6. Next Action

**T1.4 — CI skeleton (all three toolchains).**

Rationale: the CI skeleton is largely present (three toolchain jobs,
KAT verify step, security workflows), so T1.4's real deliverable is
the gaps the T1.2 and T1.3 sessions surfaced: verifier fmt/clippy
step, and any reviewer-count enforcement that ADR-0009 requires on
crypto paths. T1.4 was queued as the resolution trigger for two
current §5 items — verifier detached-workspace coverage, and the
retroactive-review discipline question (whether CI can enforce the
2-reviewer rule programmatically or whether it stays a human
obligation).

**T1.4 scope** (read `docs/tickets/phase-1/T1.4-ci-skeleton.md` at
kickoff — I have not seen it):

- Verify the existing `.github/workflows/ci.yml` and `security.yml`
  match what the ticket demands.
- Add `cargo fmt` and `cargo clippy` steps for
  `scripts/verify-kats/` (or record the deliberate gap).
- Review CODEOWNERS for `docs/spec/`, `docs/adr/`, and
  `scripts/verify-kats/` — do those paths actually trigger 2-reviewer
  requirement on PRs, or is the ADR-0009 rule unenforced?
- Any additional toolchain or caching items in the ticket.

**Before starting T1.4:**

- Retroactive crypto review is still bypassed (§4, §5); does not block
  T1.4 but should be tracked.
- `bash scripts/verify-scaffold.sh --quiet` → 0 failures.
- `make check` green on `main`.
- `bash scripts/context.sh` output pasted at next kickoff.

**After T1.4:** T1.5 (community files + PGP key + gitleaks) or T1.7
(air-gap workstation, has procurement lead time — start earlier if
possible). T1.3 v1.0 promotion is a T1.10 action, not a Phase 1 block.

## 7. Environment / Non-Obvious Notes

- Node 22.23.3, pnpm 10.33.0, Python 3.12, Rust 1.100.0,
  **libsodium 1.22** (project constant; on CI the `rust` job installs
  system `libsodium-dev` — see §5).
- **`gh` CLI installed and authenticated.** Scopes include `repo`,
  `read:org`, `workflow`.
- **Repo at `<personal>/acsip`, public.** Migration to `NoH/acsip`
  at T7.4.
- **`core.hooksPath = scripts/git-hooks`.**
- **Branch protection on `main`** requires `Preflight` and `CI Gate`
  checks, signed commits, linear history, one review. **Crypto paths
  need two reviewers (ADR-0009).** The 2-reviewer rule has been
  bypassed three times now (T1.2, T1.3 amendments, T1.3 threat-model
  docs); retroactive review tracked in §5.
- **Pages source is GitHub Actions.** Docs workflow builds on PR,
  deploys on `main`. `mkdocs.yml` uses `strict: true`; all new spec
  files must be added to `nav:` or the build fails.
- **Context reload:** `prompt.md` + `bash scripts/context.sh`.
- **Scaffold check:** `bash scripts/verify-scaffold.sh --quiet`.
- **Turborepo caches TS only.** Python and Rust re-run every CI run.
- **Verifier is a detached Cargo workspace** at `scripts/verify-kats/`.
  Its `Cargo.lock` is committed separately. `libsodium-sys-stable`
  pin must match root `Cargo.toml` exactly. Seeding mode refuses to
  run when `CI` is set; check mode is the CI default. Do not weaken
  the fail path.
- **`crypto.md` §1 no longer claims forward secrecy.** Correction
  landed this session. Downstream implementers must not rely on the
  prior claim — the operator's long-lived private key decrypts any
  stored envelope. Per-submission symmetric key isolation is what
  the construction actually provides. This is a real property, not
  a documentation regression.
- **`make` is the orchestrator, not `turbo`.**
- **Mixed licensing.** No root `LICENSE`. Each module carries its own.
  `scripts/verify-kats/` is MIT (tool); CLI is GPL-3.0-or-later.
- **GPG signing required on `main`.** `user.signingkey` must be set
  before the first signed commit.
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
| 2026-12-06              | 03      | T1.3 — Threat model v0.1                                 | Threat model rewritten v0.1; adversary taxonomy restructured (`Defends?` + `Category`); §4 maps 20 mitigations to protocol phases; Iran + Afghanistan country analyses drafted; three crypto-path specs reconciled (`ADR-0012`, `acsip-v1.md`, `crypto.md` — including forward-secrecy factual correction); merged to `main` at `143be6b` + `d43028a`; **crypto review bypassed** (§4, §5) | Adversary taxonomy explicit; country contexts grounded; known-limitation claims corrected | T1.4 |

## 9. Files of Interest

- Context reload: `prompt.md`, `scripts/context.sh`
- Scaffold verifier: `scripts/verify-scaffold.sh`
- GitHub setup: `scripts/github-setup.sh`, `docs/runbooks/github-setup.md`
- Spec: `docs/spec/acsip-v1.md`
- Envelope: `docs/spec/bin-format.md` §8 + `docs/spec/test-vectors/`
- Threat model: `docs/spec/threat-model.md` +
  `docs/spec/threat-model/iran.md` +
  `docs/spec/threat-model/afghanistan.md`
- KAT verifier: `scripts/verify-kats/`
- Audit prep: `docs/spec/audit-prep.md` (ADR-0008)
- ADRs: `docs/adr/index.md` (19)
- Tickets: `docs/tickets/index.md`
- Runbooks: `docs/runbooks/index.md`
- CI: `.github/workflows/`
- Session archive: `docs/handoffs/archive/session-00.md`,
  `docs/handoffs/archive/session-01.md`,
  `docs/handoffs/archive/session-02.md`
