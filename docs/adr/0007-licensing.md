# ADR-0007: Licensing: MIT core + GPL-3.0 CLI

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** Medium

## Context

The project has two audiences with different needs:

- **Adopters** (newsrooms, legal clinics, NGOs, journalists) want to
  embed parts of ACSIP into their own sites. Friction kills adoption.
- **Operators** (those who decrypt and redact submissions) run the
  most sensitive part of the pipeline. Bugs here leak plaintext.
  Forked-and-closed versions of the CLI are a risk because their
  redaction logic can silently leak PII without the community seeing
  the change.

Options:

1. **All MIT.** Maximum adoption. But a proprietary fork of the CLI
   could ship redaction bugs to users without community review.
2. **All GPL-3.0.** Maximum copyleft. But newsrooms will not embed a
   GPL-licensed client package into their CMS.
3. **Mixed: MIT for the client + backend + infra, GPL-3.0 for the CLI.**
   Adopted.

## Decision

Adopt option 3.

| Module                        | License          | Rationale                                                     |
| ----------------------------- | ---------------- | ------------------------------------------------------------- |
| `react-zero-knowledge-intake` | MIT              | Embeddable; adoption is the mission                           |
| `packages/shared-types`       | MIT              | Types are not security-critical on their own                  |
| `stateless-intake-fastapi`    | MIT              | Deployable; adoption is the mission                           |
| `hardened-intake-infra`       | MIT              | Deployable; adoption is the mission                           |
| `airgap-review-cli`           | GPL-3.0-or-later | Operator-side; changes must be published for community review |
| `docs/`                       | CC-BY-4.0        | Documentation reuse                                           |

**GPL rationale:** The CLI is the one component where a silent
proprietary fork is a safety risk. Redaction logic is where PII leaks
live. Copyleft ensures any fork's changes are visible to operators and
to us. Operators are not end-users being sold to; they are peers in a
trust network, and copyleft is appropriate for peer infrastructure.

**No CLA.** Contributions are made under the project's existing
licenses. This is a deliberate anti-relicensing posture: we will not
"relicense in a future version" without community consent.

**Enforcement:** `LICENSE-NOTICE.md` at repo root. Per-directory
`LICENSE` files. CI checks that `cargo tree` shows no MIT-licensed
crate as a direct dependency of `airgap-core` (preserves the licensing
separation).

## Consequences

**Positive:**

- MIT core maximizes adoption.
- GPL CLI ensures redaction changes are auditable.
- No CLA means contributors keep their rights and the project cannot
  silently move to a proprietary license.
- CC-BY docs allow reuse in training materials.

**Negative:**

- GPL-3.0 may exclude some enterprise adopters from running the CLI.
  Accepted; the target users are NGOs and journalists, not enterprises.
- Mixed licensing requires per-directory attribution and a check in CI.
- Some adopters may assume the whole repo is MIT; `LICENSE-NOTICE.md`
  must be prominent.

**Neutral:**

- The MIT modules can be used by GPL projects. The GPL CLI cannot be
  linked with proprietary code, but it is standalone.

## Alternatives considered

- **All MIT:** rejected on fork-safety.
- **All GPL:** rejected on adoption.
- **Apache-2.0 core + AGPL-3.0 CLI:** considered. Apache adds patent
  grant and trademark clauses that add friction to embedding. AGPL
  would be a stronger copyleft but is heavier than needed for a
  standalone binary.

## Review trigger

- Any proposal to change a license.
- Any external contribution that requires a CLA (rejected).
- Any legal question about compatibility.
