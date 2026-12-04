# Runbooks

Operational procedures for NoH ACSIP. Every runbook is written for
someone who has never done this before, possibly under stress.

| Runbook                  | Written at         | Purpose                                                | Audience                       |
| ------------------------ | ------------------ | ------------------------------------------------------ | ------------------------------ |
| `airgap-workstation.md`  | T1.7               | Provisioning, verification, daily use, decommissioning | Operator, sysadmin             |
| `chain-of-custody.md`    | T1.7               | Log template, per-batch workflow, transfer, retention  | Operator                       |
| `key-ceremony.md`        | Phase 3 (ADR-0016) | Key generation, backup, rotation, destruction          | Operator + witness             |
| `operator-onboarding.md` | Phase 4            | How a new operator is trained and verified             | Maintainer + NoH ops lead      |
| `operator-workflow.md`   | T6.5               | End-to-end day-to-day operator procedure               | Operator                       |
| `quick-reference.md`     | T6.5               | One-page card, printable                               | Operator                       |
| `troubleshooting.md`     | T6.5               | Failure modes and fixes                                | Operator                       |
| `red-team-checklist.md`  | T6.6               | Pre-release adversarial review                         | Internal reviewer              |
| `incident-response.md`   | Phase 5            | Compromise playbooks                                   | Operator, maintainer, NoH lead |
| `disclosure.md`          | T7.5               | Public vulnerability disclosure                        | Maintainer                     |
| `verify-release.md`      | T4.6               | Verify a signed release artifact                       | Operator, researcher           |

## Conventions

- **`$COMMAND`** — run this command.
- **`<PLACEHOLDER>`** — replace with the value from your environment.
- **⚠️** — step where a mistake causes real harm.
- **✓** — verification step; do not proceed if it fails.

## Principles

1. **Every step is copy-pasteable.** If a step requires typing by
   hand, something is wrong with this runbook, not with you.
2. **Every failure mode has a "if this happens, do this" section.**
   If you hit one that does not, that is a runbook bug — report it.
3. **Synthetic data only in examples.** Never put real submission
   content, real operator names, or real hostnames in a runbook.
4. **Reviewed by someone who has never done this before.** A runbook
   that only its author can follow is not a runbook.
