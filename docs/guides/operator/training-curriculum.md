# Training curriculum

**Status:** Stub — full content delivered at T7.6
**Audience:** NoH ops lead, new operators
**Prerequisites:** None for session 1; sessions 2–5 require a
functioning air-gap station.

## Purpose

This curriculum takes a new operator from "has never seen ACSIP"
to "can run a batch independently and handle the four emergency
scenarios." It is the substantive content behind the five sessions
in [operator-onboarding](../../runbooks/operator-onboarding.md).

Training is delivered by NoH ops lead plus one maintainer. It is
not self-paced — the supervised sessions are the point.

## Session 1 — Concepts (2 hours)

**Goal:** The new operator can explain the threat model correctly
in their own words.

### Topics

1. **What ACSIP is and is not.** One-way, zero-knowledge, stateless.
2. **The three trust boundaries.**
   - Client: what the browser does, why it matters.
   - Server: why it is blind, what it stores.
   - Operator: the decryption boundary, the air-gap.
3. **The four adversaries.**
   - Passive network observer (ISP).
   - Server-side adversary (legal compulsion, seizure).
   - Device adversary (shared phone, forensic exam).
   - Operator coercion (the hardest one).
4. **The limits.** What ACSIP does not protect against.
5. **The redaction discipline.** Why "redact by default" is the
   rule.

### Deliverable

The new operator explains the threat model back, without notes. If
they miss a key point, retrain it.

### Materials

- [`threat-model.md`](../../spec/threat-model.md)
- [`acsip-v1.md`](../../spec/acsip-v1.md) §1–§3
- [`problem-solution.md`](../../spec/problem-solution.md)

## Session 2 — Shadowing (4 hours)

**Goal:** The new operator watches a full batch and fills in the
chain-of-custody log under supervision.

### Activities

1. Existing operator runs a full batch (pull → decrypt → redact →
   export → destroy).
2. New operator fills in the log as each step happens.
3. Existing operator reviews the log at the end.

### Deliverable

The log is accurate and complete. Any missed entry is a teaching
moment, not a failure.

### Materials

- [`operator-workflow.md`](../../runbooks/operator-workflow.md)
- [`chain-of-custody.md`](../../runbooks/chain-of-custody.md)

## Session 3 — Supervised run (4 hours)

**Goal:** The new operator performs a full batch under supervision.

### Activities

1. New operator drives. Existing operator does not touch the
   keyboard or screen.
2. Existing operator may prompt with questions ("what's next?",
   "are you sure?"), may stop the session for safety issues.
3. At the end, both review the log.

### Deliverable

One full batch completed successfully. The existing operator signs
the log as observer.

### Materials

Same as session 2.

## Session 4 — Unsupervised run + review (4 hours)

**Goal:** The new operator performs a full batch alone, then
debriefs.

### Activities

1. New operator runs a full batch alone. Existing operator is in the
   room but silent.
2. Debrief: what was hard, what was unclear, what almost went wrong.
3. Runbook and workflow updates from the feedback.

### Deliverable

Existing operator signs off that the new operator can run a batch
independently. Runbook updates are filed as PRs.

### Materials

Same as session 2, plus a scratchpad for the debrief.

## Session 5 — Emergency drill (2 hours)

**Goal:** The new operator responds correctly to four simulated
incidents.

### Scenarios

The trainer presents each scenario; the trainee responds as if it
were real.

1. **Seal broken on arrival.** (Follow
   [incident-response §10](../../runbooks/incident-response.md))
2. **YubiKey PIN fails once, then works.**
   (Follow [troubleshooting §4](../../runbooks/troubleshooting.md))
3. **A draft package hash does not verify.**
   (Follow [incident-response §8](../../runbooks/incident-response.md))
4. **The transport USB fails to mount.**
   (Follow [troubleshooting §1](../../runbooks/troubleshooting.md))

### Deliverable

The new operator responds correctly to all four. Any misstep is
retrained on the spot, then re-tested.

### Materials

- [`incident-response.md`](../../runbooks/incident-response.md)
- [`troubleshooting.md`](../../runbooks/troubleshooting.md)

## After training

1. NoH ops lead adds the operator to the roster.
2. Operator receives:
   - Unique initials code (for the log).
   - Physical access to their air-gap station.
   - Escalation contacts (memorized, not written in the repo).
3. The onboarding completion is recorded in the private NoH ops log.
4. The maintainer team is notified.

## Refresher

If an operator has been off-role for more than 90 days, they repeat
sessions 2–5. Session 1 may be skipped if they can still explain the
threat model correctly.

## Training materials to be produced at T7.6

- Slide deck for session 1.
- Printable quick-reference cards (see
  [quick-reference](../../runbooks/quick-reference.md) — the card
  content is already drafted; T7.6 produces the printed version).
- Video walkthrough (recorded; stored on LUKS, not public).
- Post-training survey.

## Failure modes

| Situation                                        | Response                                                                                            |
| ------------------------------------------------ | --------------------------------------------------------------------------------------------------- |
| Trainee fails an emergency scenario              | Do not authorize. Retrain the specific scenario, re-test.                                           |
| Trainee discloses operational detail outside NoH | Report to NoH ops lead; run `incident-response §7` if the disclosure could deanonymize a submitter. |
| Trainee refuses to sign the operator agreement   | Do not onboard.                                                                                     |
| Existing operator is unavailable for sessions    | Delay training. Do not compress.                                                                    |
