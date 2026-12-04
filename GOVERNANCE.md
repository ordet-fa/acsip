# Governance

## Maintainer roles

| Role                 | Responsibilities                                             |
| -------------------- | ------------------------------------------------------------ |
| **Lead maintainer**  | Merge rights on `main`, security response lead, ADR approval |
| **Crypto reviewer**  | Second approval on security-sensitive paths                  |
| **Operator liaison** | Represents NoH field operators; review-only                  |
| **Module owner**     | CODEOWNERS entry per module; PR triage                       |

Maintainer identities are verified privately to the org. Public
handles only in the repo.

## Decisions

- **ADRs** for architectural decisions. Any maintainer may propose;
  lead maintainer approves.
- **Tickets** for implementation work. Assigned at phase start.
- **Consensus on security.** Any maintainer may veto a merge on
  security grounds; the veto is recorded in the PR and in HANDOFF.md.

## Adding maintainers

Two existing maintainers nominate. 14-day comment window. Lead
maintainer approves. Identity verified privately.

## Removing maintainers

Automatic after 90 days of inactivity. Manual for cause, by lead
maintainer with recorded rationale in HANDOFF.md.

## Conflict resolution

Escalate to lead maintainer. If the lead is a party, escalate to the
operator liaison.
