# HANDOFF.md

> **Purpose:** Session-to-session state for NoH ACSIP.
> **Rule:** Updated at every checkpoint. Committed after every update.
> **Last updated:** 2026-12-02
> **Session:** 00

## 1. Project State

Pre-T1.1. Repository scaffolded conceptually — tree, root files,
ADRs 0001/0002/0008/0009, Phase 1 tickets, and this handoff exist as
drafts pending commit.

No code. No CI. No crypto.

Decisions locked:

- Hybrid monorepo, three toolchains, `Makefile` orchestrator (ADR-0001)
- `.bin` envelope v1 (ADR-0002)
- No external audit, compensating controls mandatory (ADR-0008)
- Strict contribution policy (ADR-0009)
- Rust for `airgap-review-cli`
- GitHub Actions only
- Org: NoH
- Private repo during development, migrate to NoH org at 1.0

Blockers: none.

Next: **commit the scaffold, then T1.1**.

## 2. Current Session

**Working on:** Pre-Phase-1 scaffolding decisions
**Status:** complete (drafts produced; awaiting user commit)

**What was decided:**

- All architecture decisions above.
- No audit budget — ADR-0008 is the contract for compensating controls.
- Documentation model: specs / ADRs / tickets / runbooks / handoffs.
- The timeline needs rebaselining: today is 2026-12-02; original plan
  put Sep-Dec 2026 as the build window. See §5.

**Files produced this session:**

- Repo tree (HANDOFF §9)
- Root files: README, LICENSE-NOTICE, CONTRIBUTING, SECURITY,
  GOVERNANCE, CODE_OF_CONDUCT, CODEOWNERS, PR template
- ADRs 0001, 0002, 0008, 0009 (index lists 18 total planned)
- Tickets T1.1–T1.10 fully specified; Phases 2–7 outlined
- This HANDOFF.md

**Uncommitted / incomplete work:** All of the above. Awaiting first commit.

## 3. Completed Tickets

| Ticket | Title                | Commit           | Notes        |
| ------ | -------------------- | ---------------- | ------------ |
| —      | Pre-Phase-1 planning | (pending commit) | This session |

## 4. Deviations from Spec

| Date       | Spec                  | Deviation                                                             | Rationale                                                            |
| ---------- | --------------------- | --------------------------------------------------------------------- | -------------------------------------------------------------------- |
| 2026-12-02 | Original NoH timeline | Development window is now Dec 2026 – Q1 2027, not Sep–Dec 2026        | Today is 2026-12-02. Original Sep–Dec window has closed. See §5.     |
| 2026-12-02 | ACSIP v1.0 doc        | Two-way comms deferred post-MVP                                       | Confirmed scope decision, recorded here; ADR-0013 to formalize.      |
| 2026-12-02 | Original scope        | Added scaffold, ADRs, docs site, strict CI as explicit Phase 1 (~30h) | Not in original 174h development estimate. Overhead is real. See §5. |

## 5. Open Questions / Decisions Pending

- [ ] **Timeline rebaselining.** Original: Sep–Dec 2026 (174h dev) +
      Dec training (20h) + Jan–Sep 2027 maintenance. Today: 2026-12-02.
      Recommend: Dec 2026 – Feb 2027 dev (compressed MVP), Mar 2027
      training, Apr 2027+ maintenance. Needs NoH sign-off.
- [ ] **MVP scope compression.** Full Phase 1–7 is ~224h. 174h was
      budgeted. Recommend trimming Phase 2–5 to MVP-only: text + voice
      only (drop photo/video for MVP), English + Persian UI only, single
      air-gap station, basic compose (not full IaC). Needs NoH sign-off.
- [ ] **`spec/` location** — top-level symlink vs only `docs/spec/`.
      Recommendation: only `docs/spec/`, update tooling.
- [ ] **PGP key custody.** Who holds the `security@noh` private key?
      Recommend: one NoH operator + one maintainer, both air-gapped.
      Needs decision at T1.5.
- [ ] **Staging environment.** None exists. Needed for Playwright E2E
      (T2.6) and air-gap drill (T6.4). Options: (a) co-tenant a staging
      host outside Iran/Afghanistan, (b) run E2E only locally, (c) delay
      E2E until after MVP. Recommend (a) at T2.6.
- [ ] **Operator hardware procurement.** T1.7 needs procurement lead
      time. Confirm acquisition channel and delivery address security.
- [ ] **Persian/Dari/Arabic translation review.** T2.8 baseline is
      placeholder copy. Need native-speaker review of safety-critical
      text (panic button, submission confirmation). Identify reviewer.

## 6. Next Action

**Commit the scaffold, then start T1.1.**

Rationale: the tree, root files, and Phase 1 tickets exist only in the
planning session. Nothing is real until committed.

**Steps:**

1. Create private GitHub repo `noh-acsip` under personal account.
2. `git init`, copy the tree from HANDOFF §9, add all root files.
3. Add ADRs 0001/0002/0008/0009.
4. Add Phase 1 tickets to `docs/tickets/phase-1/`.
5. Commit with DCO sign-off and GPG signature.
6. Immediately begin T1.1 (the tree is a plan, not working code).

**Decisions needed before starting:**

- Confirm `spec/` location (top-level symlink vs `docs/spec/` only).
- Confirm PGP key custody plan for `SECURITY.md`.

**After T1.1:** T1.2 (`.bin` spec + KATs) — the protocol contract must
exist before any other code.

## 7. Environment / Non-Obvious Notes

- Node 22.x, pnpm 10.x
- Python 3.12 (pinned in `apps/stateless-intake-fastapi/.python-version`)
- Rust stable 1.83+ (pinned in `rust-toolchain.toml`)
- **Turborepo caches TS only.** Python and Rust re-run every CI run.
  Monitor free-tier minutes.
- **`make` is the orchestrator, not `turbo`.** New contributors should
  never need to know `turbo` exists.
- **Mixed licensing.** Do not add a root `LICENSE` file. Each module
  carries its own. `LICENSE-NOTICE.md` explains.
- **`cargo tree` must not show any MIT module.** If `airgap-core`
  ever depends on a JS or Python package, stop — it is a licensing bug.
- **GPG signing required.** Set up `git config user.signingkey` before
  the first commit; CI rejects unsigned commits on `main`.
- **DCO hook.** `.git/hooks/prepare-commit-msg` template appends the
  `Signed-off-by` line. Committed to `scripts/git-hooks/` and installed
  by `make install`.
- **gitleaks custom rules** in `.gitleaks.toml` catch Persian/Arabic
  phone numbers and GPS coordinates. Do not disable without an ADR.
- **No real data.** Ever. Fixtures are synthetic. If a real incident
  is needed for a test, generate a synthetic analogue.
- **`security@noh` PGP key is generated offline.** Never on a networked
  machine. The public key is committed; the private key lives with the
  two designated holders.

## 8. Session Log

| Date       | Session | Focus                | Outcome                                                                        | Threat-model impact  | Next                       |
| ---------- | ------- | -------------------- | ------------------------------------------------------------------------------ | -------------------- | -------------------------- |
| 2026-12-02 | 00      | Pre-Phase-1 planning | Repo tree, root files, ADRs 0001/0002/0008/0009, Phase 1 tickets, this handoff | None — planning only | Commit scaffold, then T1.1 |

## 9. Files of Interest

- Spec: `docs/spec/acsip-v1.md`
- Envelope: `docs/spec/bin-format.md` + `docs/spec/test-vectors/`
- Threat model: `docs/spec/threat-model.md`
- Audit prep: `docs/spec/audit-prep.md` (ADR-0008)
- ADRs: `docs/adr/README.md`
- Tickets: `docs/tickets/README.md`
- Runbooks: `docs/runbooks/index.md`
- CI: `.github/workflows/`
