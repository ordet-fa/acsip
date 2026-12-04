# For operators

This section is for people deploying ACSIP, running the air-gap
workflow, or training new operators.

If you are new to ACSIP, start with the
[deployment walkthrough](deploy-walkthrough.md). If you are taking
over an existing deployment, start with the
[training curriculum](training-curriculum.md).

## The two roles

ACSIP distinguishes two operator roles:

- **Deployer** — the person who installs the intake server, sets up
  the air-gap machine, runs the key ceremony, and hands off.
- **Operator** — the person who pulls batches, decrypts, reviews,
  redacts, exports, and destroys.

One person may hold both roles in a small deployment. In a larger
deployment, they are separate — the deployer needs sysadmin skills,
the operator needs judgment and care.

## Essential runbooks

Both roles should read these before touching a production system:

- [Air-gap workstation](../../runbooks/airgap-workstation.md) —
  provision and verify the isolated review machine
- [Operator workflow](../../runbooks/operator-workflow.md) — the
  day-to-day batch process
- [Chain of custody](../../runbooks/chain-of-custody.md) — the log
  that protects both submitters and operators
- [Key ceremony](../../runbooks/key-ceremony.md) — generate and
  rotate the operator's keypair
- [Incident response](../../runbooks/incident-response.md) — what
  to do when something goes wrong
- [Troubleshooting](../../runbooks/troubleshooting.md) — common
  failure modes

## What operators must understand

Before running a batch alone:

1. **The threat model.** Why the air-gap exists, why the server is
   blind, why the panic button matters.
2. **The three trust boundaries.** Client, server, operator. What
   each protects, what each does not.
3. **The limits.** ACSIP does not protect against a compromised
   device, a coerced operator, or a determined forensic adversary.
4. **The redaction discipline.** Every name, phone, address, GPS
   coordinate, and specific date is a deanonymization risk. Redact
   by default; include only what is necessary.
5. **Escalation.** Who to call, when, and how — before you need it.

The [training curriculum](training-curriculum.md) covers all of
this in detail.

## What operators must NOT do

- Do not access the intake server from the air-gap machine.
- Do not decrypt submissions on the transport machine.
- Do not save drafts to shared storage.
- Do not share YubiKeys between operators.
- Do not improvise when a runbook step fails. Stop and escalate.
- Do not process submissions when tired, rushed, or distracted.

The runbooks cover the "do" side. This list is the "do not" side
that is easy to forget under pressure.

## Onboarding a new operator

See [operator-onboarding](../../runbooks/operator-onboarding.md). It
defines the five training sessions, the verification checklist, and
the authority boundaries.

Do not skip the emergency drill. The moment an operator needs it is
the worst moment to learn it.
