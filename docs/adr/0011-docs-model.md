# ADR-0011: Documentation model

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** Medium

## Context

ACSIP spans four modules, multiple audiences (developers, operators,
submitters, auditors, funders), and a multi-month development timeline.
Without structure, docs drift, decisions get re-litigated, and sessions
lose context between contributors.

Options:

1. **Wiki.** Easy, but unstructured, searchable poorly, and disconnects
   from code review.
2. **Per-repo docs.** Each module has its own docs. Downside: cross-
   cutting decisions (crypto construction, envelope format) end up
   duplicated or scattered.
3. **Five doc types in one MkDocs site, with HANDOFF.md at repo root.**
   Adopted.

## Decision

Adopt option 3. Five doc types:

| Type         | Location                                | Owner                      | Cadence                   |
| ------------ | --------------------------------------- | -------------------------- | ------------------------- |
| **Specs**    | `docs/spec/`                            | Protocol maintainers       | On protocol change        |
| **ADRs**     | `docs/adr/`                             | Any contributor (reviewed) | On architectural decision |
| **Tickets**  | `docs/tickets/phase-N/`                 | Maintainers                | Per phase                 |
| **Runbooks** | `docs/runbooks/`                        | Operators + maintainers    | On operational change     |
| **Handoffs** | `HANDOFF.md` + `docs/handoffs/archive/` | Session lead               | Every session             |

**Rules:**

- `HANDOFF.md` is committed after every session, not on a timer.
  Session state that is not committed did not happen.
- The live `HANDOFF.md` is current state. The archive keeps one file
  per session so history is auditable.
- Specs are normative. Code implements specs. If code deviates, an ADR
  records the deviation and the spec is updated.
- ADRs are immutable once accepted. Changes are new ADRs that supersede
  old ones.
- Tickets reference ADRs. ADRs do not reference tickets (tickets change;
  ADRs are permanent).
- Runbooks are procedures. They are checked against reality after
  every phase.

**Docs site:** MkDocs Material with `mike` versioning, single site for
all modules. Navigation mirrors the five doc types.

## Consequences

**Positive:**

- Every decision has a home.
- New contributors read the ADR index and understand the architecture.
- Session continuity survives contributor turnover.
- Auditors get a single site.

**Negative:**

- Overhead per session: `HANDOFF.md` update takes 15–30 minutes.
- Risk of ADR bloat; need to be disciplined about "is this an ADR or a
  spec note?"
- Docs site must be kept green in CI (`mkdocs build --strict`).

**Neutral:**

- All docs are in Markdown; no proprietary format.

## Alternatives considered

- **Wiki:** rejected on structure and code proximity.
- **Per-repo docs:** rejected on cross-cutting duplication.
- **Issues-only for decisions:** rejected — issues close; decisions
  must be durable.

## Review trigger

- Any change that requires a new doc type.
- If `HANDOFF.md` grows beyond practical size (current estimate:
  under 500 lines with a linked archive).
