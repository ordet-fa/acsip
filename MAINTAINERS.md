# Maintainers

Roles, not people. Identity of individuals holding these roles is
verified privately to NoH and is not published in this repository
(see ADR-0009 §4). Public handles only.

## Current maintainers

| Handle                  | Role                                            | Since      |
| ----------------------- | ----------------------------------------------- | ---------- |
| `@noh-lead`             | Lead maintainer                                 | 2026-12-02 |
| `@noh-crypto`           | Crypto reviewer                                 | 2026-12-02 |
| `@noh-frontend`         | Module owner — `react-zero-knowledge-intake`    | 2026-12-02 |
| `@noh-backend`          | Module owner — `stateless-intake-fastapi`       | 2026-12-02 |
| `@noh-rust`             | Module owner — `airgap-review-cli`              | 2026-12-02 |
| `@noh-devops`           | Module owner — `hardened-intake-infra`          | 2026-12-02 |
| `@noh-operator-liaison` | Operator liaison (review-only, no merge rights) | 2026-12-02 |

During MVP, one person may hold multiple roles. The strict
two-reviewer rule (ADR-0009) requires two _distinct_ individuals on
security-sensitive paths — one person cannot approve their own PR.

## Responsibilities

### Lead maintainer

- Merge rights on `main`.
- Security response lead. Owns `SECURITY.md` SLA.
- Approves or rejects ADRs.
- Approves new maintainers and removes inactive ones.
- Signs release artifacts (per ADR-0018).

### Crypto reviewer

- Second approval on security-sensitive paths (per CODEOWNERS).
- Reviews any change to:
  - `docs/spec/`
  - `packages/react-zero-knowledge-intake/src/crypto/`
  - `crates/airgap-core/`
  - `apps/stateless-intake-fastapi/app/core/security.py`
- Owns the crypto KATs and the audit-prep document.
- Vetoes any PR on security grounds; veto is recorded in the PR and
  in `HANDOFF.md`.

### Module owners

- First-pass triage of PRs touching their module.
- Own the module's tests and CI configuration.
- Review-only during MVP: cannot merge.

### Operator liaison

- Represents NoH field operators in the issue tracker.
- Reviews any change that affects `docs/runbooks/` or operator-facing
  behavior.
- No merge rights. This is deliberate — operators are not always
  contributors and contributors are not always operators.

## Becoming a maintainer

Per `GOVERNANCE.md`:

1. Nominated by two existing maintainers.
2. 14-day public comment window.
3. Lead maintainer approves.
4. Identity verified privately to NoH ops lead.

New maintainers start with module-owner rights. Promotion to crypto
reviewer requires demonstrated depth in the crypto spec and a
successful review of at least three security-sensitive PRs under
supervision.

## Emeritus

Maintainers who step away remain listed under Emeritus (below) if they
prefer; otherwise they are removed. Emeritus status grants no rights
and imposes no obligations.

| Handle | Role (emeritus) | Since | Stepped back |
| ------ | --------------- | ----- | ------------ |
| —      | —               | —     | —            |

## Removing a maintainer

Per `GOVERNANCE.md`:

- **Inactive:** automatic removal after 90 days with no commits,
  reviews, or issue participation, on the first business day of the
  month following the 90th day.
- **For cause:** lead maintainer decision, recorded in `HANDOFF.md`,
  with rationale. Not subject to appeal during MVP; post-MVP a
  process is defined by an ADR.

Removal does not revoke prior cryptographic signatures. It removes
merge rights and CODEOWNERS references.

## Conflict of interest

Maintainers must recuse from PRs where they have a personal
relationship with the author that could compromise objectivity.
Recusal is noted in the PR.

Maintainers employed by a government, military, or entity with a
demonstrable interest in the populations ACSIP serves must disclose
this to the lead maintainer (privately; the disclosure is not in
the repo). A disclosed conflict is not a disqualifier by itself;
the lead maintainer decides whether the role is compatible.
