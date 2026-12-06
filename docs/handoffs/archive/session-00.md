# HANDOFF.md

> **Purpose:** Session-to-session state for NoH ACSIP.
> **Rule:** Updated at every checkpoint. Committed after every update.
> **Last updated:** 2026-12-05
> **Session:** 02

## 1. Project State

**Pre-T1.1.** The scaffold is complete on disk and committed. GitHub
repo is public at `<personal>/acsip` (NoH org transfer at 1.0 per
T7.4). CI is wired and gated on T1.1. Scaffold verified by
`scripts/verify-scaffold.sh`.

**What exists:**

- 18 ADRs, 52 tickets across phases 1–7, 9 spec docs, 11 runbooks,
  5 module READMEs, 5 module docs pages, 9 guides, 4 workflows,
  4 issue templates, 16 root config files, 12 scripts.
- Git hooks installed (`core.hooksPath = scripts/git-hooks`): DCO
  sign-off + commit message validator.
- Context reload tooling (`prompt.md` + `scripts/context.sh`).
- GitHub setup automation (`scripts/github-setup.sh` + runbook).
- Scaffold verifier (`scripts/verify-scaffold.sh`).

**What does NOT yet exist:**

- `pnpm-lock.yaml`, `apps/stateless-intake-fastapi/uv.lock`,
  `Cargo.lock` — T1.1 produces these.
- `packages/react-zero-knowledge-intake/src/index.ts` — T1.1.
- `packages/shared-types/src/index.ts` — T1.1.
- `apps/stateless-intake-fastapi/app/main.py` — T1.1.
- `apps/airgap-review-cli/crates/*/src/*.rs` — T1.1.

**Decisions locked:**

- Hybrid monorepo, three toolchains, `Makefile` orchestrator (ADR-0001)
- `.bin` envelope v1 (ADR-0002)
- No external audit, compensating controls mandatory (ADR-0008)
- Strict contribution policy (ADR-0009)
- Rust for `airgap-review-cli`
- GitHub Actions only
- Org: NoH
- **Repo is public from bootstrap** (changed from "private during MVP" — see §4)
- **Repo currently on personal GitHub account** (NoH org transfer at T7.4)
- **Full scope, no cuts** (user confirmed; see §5)
- **No timeline pressure** (user confirmed; see §5)

Blockers: none.

Next: **T1.1 — scaffold hybrid monorepo.**

## 2. Current Session

**Working on:** CI pipeline stabilization & docs deployment
**Status:** complete

**What was done this session:**

- Fixed `release.yml` placeholder to stop GitHub Actions YAML errors.
- Fixed `security.yml` Trivy action version.
- Fixed `ci.yml` `ci-gate` syntax error (the string formatting loop).
- Fixed MkDocs strict mode by generating the full 52-ticket/18-ADR nav tree in `mkdocs.yml`.
- Updated all broken relative paths in markdown files to absolute GitHub URLs (required by MkDocs strict mode).
- Fixed the `docs.yml` deployment step to look in the `/site` directory instead of `/docs/site`.
- Renamed Phase 1 tickets from `T1.1.md` to `T1.1-scaffold-monorepo.md` (and all others) to match the descriptive slug format of Phases 2-7.
- Updated `mkdocs.yml` with the correct `ordet-fa.github.io` URL.
- **Docs Site is now LIVE:** https://ordet-fa.github.io/acsip/
- **CI is structurally sound:** `Docs` and `Security` pass. `ci.yml` correctly fails at `Preflight` waiting for T1.1.

**Files touched this session:**

- `.github/workflows/*.yml`
- `docs/mkdocs.yml`
- `docs/tickets/phase-1/*.md` (renamed)
- Various docs files (link fixes)
- `HANDOFF.md` (this update)

**Uncommitted:** None. All changes committed and pushed.

**Uncommitted:** All of the above. Commit as `chore: correct HANDOFF for post-bootstrap state`.

## 3. Completed Tickets

| Ticket | Title                             | Commit     | Notes                                                                             |
| ------ | --------------------------------- | ---------- | --------------------------------------------------------------------------------- |
| —      | Pre-Phase-1 planning              | session 00 | Original HANDOFF                                                                  |
| —      | Bootstrap (Batches 1–9 + tooling) | session 01 | All files on disk and committed; GitHub repo created; CI wired; scaffold verified |

No T-series tickets are complete yet. T1.1 is next.

## 4. Deviations from Spec

| Date       | Spec                    | Deviation                                                      | Rationale                                                                                                                                                                          |
| ---------- | ----------------------- | -------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| 2026-12-02 | Original NoH timeline   | Development window is now Dec 2026 – Q1 2027                   | Original Sep–Dec window closed before work started                                                                                                                                 |
| 2026-12-02 | ACSIP v1.0 doc          | Two-way comms deferred post-MVP                                | ADR-0013 formalises                                                                                                                                                                |
| 2026-12-02 | Original scope          | Added scaffold, ADRs, docs site, strict CI as explicit Phase 1 | Overhead not in original 174h estimate                                                                                                                                             |
| 2026-12-05 | §1 prior state          | **Repo is public, not private during MVP**                     | User decision; repo is designed to be safe to publish (no real data, strict contribution policy, no operator identities). Public also unlocks free-tier Pages + unlimited Actions. |
| 2026-12-05 | §1 prior state          | **Repo on personal GitHub account, not NoH org**               | NoH org does not exist yet. Migration scheduled at T7.4.                                                                                                                           |
| 2026-12-05 | §5 prior open questions | **Timeline rebaselining: closed**                              | User: "time is okay, don't worry." No rebaseline.                                                                                                                                  |
| 2026-12-05 | §5 prior open questions | **MVP scope compression: closed**                              | User: "don't cut anything." Full ~224h scope proceeds.                                                                                                                             |
| 2026-12-05 | §5 prior open questions | **`spec/` location: closed**                                   | `docs/spec/` only. No top-level symlink. All references resolve.                                                                                                                   |

## 5. Open Questions / Decisions Pending

Resolved since session 00:

- ~~Timeline rebaselining~~ — no rebaseline, full scope.
- ~~MVP scope compression~~ — no cuts.
- ~~`spec/` location~~ — `docs/spec/` only.

Still open:

- [ ] **PGP key custody.** Who holds the `security@noh` private key?
      Recommend: one NoH operator + one maintainer, both air-gapped.
      Decide at T1.5.
- [ ] **Staging environment.** None exists. Needed for Playwright E2E
      (T2.6) and air-gap drill (T6.4). Recommend a co-tenant host
      outside Iran/Afghanistan at T2.6.
- [ ] **Operator hardware procurement.** T1.7 needs procurement lead
      time. Confirm acquisition channel and delivery-address security.
- [ ] **Persian/Dari/Arabic translation review.** T2.8 baseline is
      placeholder copy. Native-speaker review needed for safety-critical
      text (panic button, submission confirmation). Identify reviewer.

## 6. Next Action

**T1.1 — scaffold hybrid monorepo.**

Rationale: T1.1 produces the three lockfiles and the three source
stubs. Until it lands, `Preflight` fails, CI cannot gate, and no
ticket can be tested. T1.1 is the first real work.

**Before starting T1.1:**

- Run `bash scripts/context.sh` and paste the output (or confirm this
  HANDOFF is the latest).
- Confirm `bash scripts/verify-scaffold.sh` still shows 0 failures.
- Confirm `gh auth status` shows authenticated with the `workflow`
  scope.

**T1.1 scope** (from `docs/tickets/phase-1/T1.1-scaffold-monorepo.md`):

- Three lockfiles: `pnpm-lock.yaml`, `uv.lock`, `Cargo.lock`.
- Source stubs: `packages/*/src/index.ts`,
  `apps/stateless-intake-fastapi/app/main.py`,
  `apps/airgap-review-cli/crates/*/src/*.rs`.
- Per-package `package.json`, `pyproject.toml`, `Cargo.toml`,
  `tsconfig.json`.
- All three toolchains pass `make install && make check`.

**Ask for files before proposing:** T1.1 depends on `package.json`,
`pnpm-workspace.yaml`, `Cargo.toml`, `rust-toolchain.toml`,
`tsconfig.base.json`, `Makefile`, `turbo.json`, `.nvmrc`,
`.python-version`, and `docs/tickets/phase-1/T1.1-scaffold-monorepo.md`.
Request these via one `cat` batch.

**After T1.1:** T1.2 (`.bin` spec + KATs).

## 7. Environment / Non-Obvious Notes

- Node 22.23.3, pnpm 10.33.0, Python 3.12, Rust 1.83.0, libsodium 1.22.
- **`gh` CLI installed and authenticated.** Scopes include `repo`,
  `read:org`, `workflow`. If `workflow` is missing, `.github/workflows/`
  pushes fail: `gh auth refresh -h github.com -s workflow`.
- **Repo at `<personal>/acsip`, public.** Migration to `NoH/acsip`
  at T7.4.
- **`core.hooksPath = scripts/git-hooks`.** Do not use `.git/hooks/`.
  Verify with `git config core.hooksPath`.
- **First CI run is expected to fail at `Preflight`** until T1.1
  produces the lockfiles. This is the correct gate, not a bug.
- **Branch protection on `main` requires** `Preflight` and `CI Gate`
  checks, signed commits, linear history, and one review. On a public
  free-tier repo all of this applies.
- **Pages source is GitHub Actions** (Settings → Pages). The docs
  workflow builds on PR and deploys on `main`.
- **Context reload:** `prompt.md` + `bash scripts/context.sh`. If the
  assistant drifts, paste `prompt.md` and re-run `context.sh`.
- **Scaffold check:** `bash scripts/verify-scaffold.sh --quiet`. Zero
  failures expected before any ticket begins.
- **Turborepo caches TS only.** Python and Rust re-run every CI run.
- **`make` is the orchestrator, not `turbo`.**
- **Mixed licensing.** No root `LICENSE`. Each module carries its own.
- **GPG signing required on `main`.** Set `user.signingkey` before the
  first signed commit.
- **gitleaks custom rules** catch Persian/Arabic phone numbers and GPS.
  Do not disable without an ADR.
- **No real data.** Fixtures synthetic. For a test phone use `09120000000`.
- **Repo is public.** Do not commit operational details, real bot
  tokens, real domains, real operator identities, or real submissions.
  ADR-0009 strict contribution policy applies.

## 8. Session Log

| Date                    | Session | Focus                                     | Outcome                                                                                                                   | Threat-model impact     | Next            |
| ----------------------- | ------- | ----------------------------------------- | ------------------------------------------------------------------------------------------------------------------------- | ----------------------- | --------------- |
| 2026-12-02              | 00      | Pre-Phase-1 planning                      | Initial HANDOFF, ADRs 0001/0002/0008/0009, Phase 1 ticket list                                                            | None — planning only    | Commit scaffold |
| 2026-12-02 → 2026-12-05 | 01      | Batch delivery + bootstrap                | Batches 1–9 + prompt.md + context/GitHub/verifier scripts committed; public repo on GitHub; CI wired                      | None — scaffolding only | T1.1            |
| 2026-12-05              | 02      | HANDOFF correction + public-repo decision | HANDOFF rewritten; README/docs/index/prompt/CHANGELOG updated for public repo                                             | None — docs only        | T1.1            |
| 2026-12-05              | 03      | CI Stabilization & Docs Deployment        | Fixed CI YAML syntax, Trivy version, MkDocs strict nav, and deployment paths. Renamed Phase 1 tickets. Docs site is live. | None — CI/docs only     | T1.1            |

## 9. Files of Interest

- Context reload: `prompt.md`, `scripts/context.sh`
- Scaffold verifier: `scripts/verify-scaffold.sh`
- GitHub setup: `scripts/github-setup.sh`, `docs/runbooks/github-setup.md`
- Spec: `docs/spec/acsip-v1.md`
- Envelope: `docs/spec/bin-format.md` + `docs/spec/test-vectors/`
- Threat model: `docs/spec/threat-model.md`
- Audit prep: `docs/spec/audit-prep.md` (ADR-0008)
- ADRs: `docs/adr/README.md`
- Tickets: `docs/tickets/README.md`
- Runbooks: `docs/runbooks/index.md`
- CI: `.github/workflows/`
