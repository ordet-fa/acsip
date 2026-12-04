# Operator Onboarding

**Audience:** NoH ops lead + a maintainer
**Purpose:** Define how a new operator is trained, verified, and
brought into the trust network. Operators hold the private key to
every submission. Onboarding is a security event, not a formality.

## 1. Prerequisites

Before onboarding begins:

- [ ] NoH ops lead has confirmed the candidate's role and authority.
- [ ] The candidate has read `acsip-v1.md` and `threat-model.md`.
- [ ] The candidate has read this runbook and
      `operator-workflow.md`.
- [ ] The candidate has signed the operator agreement (private
      document; not in this repo).
- [ ] The candidate's identity is verified privately to NoH
      (not in this repo).

## 2. Training path

### Session 1 — Concepts (2 hours, NoH ops lead + maintainer)

Topics:

- The threat model: why an air gap, why no metadata, why a panic
  button.
- The three trust boundaries (client, server, operator).
- What ACSIP does NOT protect against.
- The operator's authority: what they can decide, what they must
  escalate.

Deliverable: candidate explains the threat model back in their own
words, correctly.

### Session 2 — Shadowing (4 hours, existing operator)

The candidate watches an existing operator run a full batch:

- Pull from transport machine.
- Move USB to air-gap.
- Decrypt.
- Redact.
- Export.
- Chain-of-custody log.

Deliverable: candidate fills in the chain-of-custody log during the
session, under supervision.

### Session 3 — Supervised run (4 hours, existing operator)

The candidate performs a full batch under supervision.

- Existing operator does not touch the keyboard or screen.
- Existing operator may prompt with questions, may stop the session
  for safety issues.
- Deliverable: one full batch completed successfully by the
  candidate.

### Session 4 — Unsupervised run + review (4 hours, shadow observer)

The candidate runs a full batch alone, in a room with an existing
operator present but silent. After the batch:

- Debrief: what was hard, what was unclear, what almost went wrong.
- Runbook and workflow updates from the candidate's feedback.

Deliverable: sign-off from the observer that the candidate can run
a batch independently.

### Session 5 — Emergency drill (2 hours, existing operator)

The candidate is presented with a simulated incident:

- Chassis seal broken on arrival.
- YubiKey PIN fails once, then works.
- A draft package hash does not verify.
- The transport USB fails to mount.

The candidate responds to each. Observer verifies the candidate
follows `incident-response.md` and `troubleshooting.md`.

Deliverable: candidate responds correctly to all four scenarios.

## 3. Verification checklist

Before the candidate is authorized to run batches alone:

- [ ] Passed sessions 1–5 above.
- [ ] Can explain the threat model correctly.
- [ ] Can perform a full batch without prompting.
- [ ] Can respond to all four emergency scenarios.
- [ ] Understands chain-of-custody logging, including witness
      responsibilities.
- [ ] Knows who to escalate to and how.
- [ ] Has a documented escalation path for legal/coercive threats
      (e.g., "if I am contacted by authorities, I do X").

## 4. Authorization

When the checklist is complete, NoH ops lead:

1. Adds the candidate to the operator roster (private document).
2. Provides the candidate with:
   - A unique operator initials code (used in logs, not their name).
   - Physical access to the air-gap station they will use.
   - Contact info for maintainers and NoH ops lead.
3. Records the onboarding completion in the private NoH ops log.
4. Notifies the maintainer team.

## 5. Authority boundaries

Operators are authorized to:

- Run batches independently.
- Decide on redaction of submission content.
- Refuse to process a submission they judge unsafe to handle.
- Escalate any concern without going through the normal workflow.

Operators are NOT authorized to:

- Change the key material without a ceremony (`key-ceremony.md`).
- Authorize a new operator (only NoH ops lead can).
- Deploy to production (only via T5.6 deploy scripts, by a
  maintainer).
- Access the intake server's admin interface (there is none;
  retrieval is via the CLI only).

## 6. Offboarding

When an operator leaves the role (resignation, role change, or for
cause):

1. Remove from the operator roster.
2. Retrieve their YubiKey. If they used the primary, rotate
   (ADR-0016) within 30 days.
3. Retrieve physical access (keys, badges, safe codes).
4. Revoke their WireGuard peer (T5.4).
5. Record in the private NoH ops log.
6. If the departure is adversarial, follow `incident-response.md`
   §2.

## 7. Re-onboarding

An operator returning after more than 90 days off-role must repeat
sessions 2–5 (shadowing, supervised, unsupervised, emergency drill).
Session 1 may be skipped if they can still explain the threat model
correctly.

## 8. Failure modes

| Situation                                                    | Response                                                                                               |
| ------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------ |
| Candidate fails an emergency scenario                        | Do not authorize. Retrain the specific scenario; re-test.                                              |
| Candidate discloses an operational detail outside NoH        | Report to NoH ops lead; run `incident-response.md` §7 if the disclosure could deanonymize a submitter. |
| Candidate refuses to sign the operator agreement             | Do not onboard.                                                                                        |
| Existing operator cannot be reached for a supervised session | Delay onboarding; do not compress training.                                                            |
