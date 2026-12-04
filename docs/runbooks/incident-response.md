# Incident Response

**Audience:** Operator, maintainer, NoH ops lead
**Purpose:** What to do when something goes wrong. Every section is
a self-contained playbook — read only the section that applies.

## 1. How to use this document

1. **Stay calm.** Panic causes worse outcomes than the incident.
2. **Identify the scenario** from the list below.
3. **Read the entire section** before acting. Some steps are
   order-sensitive.
4. **Record everything** in the chain-of-custody log (physical, plus
   digital copy on LUKS USB).
5. **Notify NoH ops lead** within 1 hour of any incident, using a
   channel you have verified out-of-band (not email that might be
   compromised).

## 2. Scenarios

| ID  | Scenario                                             |
| --- | ---------------------------------------------------- |
| §3  | Suspected compromise of the intake server            |
| §4  | Suspected compromise of the transport machine        |
| §5  | Suspected compromise of the air-gap machine          |
| §6  | YubiKey lost, stolen, or PIN forgotten               |
| §7  | Operator coercion                                    |
| §8  | Operator observes suspicious activity during a batch |
| §9  | Cryptographic bug disclosed                          |
| §10 | Chassis seal broken or missing                       |

## 3. Suspected compromise of the intake server

**Symptoms:** Unauthorized access in logs, unexpected admin activity,
alerts from hosting provider, NoH receives a threat referencing the
server.

### 3.1 Immediate (first 30 minutes)

1. On an operator console, disable intake:

```bash
airgap-ops intake-disable
```

2. Pull all unretrieved ciphertext to the transport machine.

```bash
airgap pull --url http://10.66.0.1:8443/internal/pull --out /media/usb-a/raw
```

3. Snapshot the server (disk image, memory dump if possible) to a
   separate encrypted volume for forensic review.
4. Do **not** reboot — you may lose volatile evidence.
5. Change the root password, all SSH keys.
6. Notify NoH ops lead.
7. Notify maintainer.

### 3.2 Within 24 hours

1. Rotate the intake server's TLS certificate.
2. Rotate the WireGuard peer keys (T5.4).
3. Review the entire access log — find the entry point.
4. Assume the ciphertext blobs were read. Ciphertext alone is not a
   confidentiality breach (ADR-0004), but it is a **loss of
   deniability** if the attacker also obtained the private key
   (which is on the air-gap, so should not be affected by a server
   compromise).
5. Notify NoH ops lead of the breach.

### 3.3 Within 7 days

1. Rebuild the server from a clean image (`T5.6`).
2. Re-deploy the intake service.
3. Confirm intake-disabled → intake-enabled transitions are logged.
4. File a public disclosure if the compromise could affect
   submitters (`disclosure.md`).

### 3.4 Do NOT

- Do not blame a submitter or operator. Focus on containment.
- Do not delete anything from the server before snapshotting.
- Do not assume ciphertext was not read. Assume it was.

## 4. Suspected compromise of the transport machine

**Symptoms:** Unusual processes, unexpected outbound connections,
files modified.

### 4.1 Immediate

1. Disconnect from the network (unplug Ethernet, disable Wi-Fi in
   BIOS).
2. Power off if the machine is active and you cannot otherwise
   isolate it.
3. If the machine was recently used to pull ciphertext, treat the
   pulled `.bin` files as untrusted. Do not decrypt them on the
   air-gap until verified against the intake server's hash log (if
   available).
4. Notify NoH ops lead.

### 4.2 Within 24 hours

1. Forensic image of the machine.
2. Rebuild the machine from scratch (it is not a trusted machine
   anymore).
3. Rotate the WireGuard peer key for this machine.
4. Change the operator's passwords for any service accessed from
   this machine.

### 4.3 Do NOT

- Do not connect the compromised machine back to the network to
  "check something."
- Do not log into any account from the compromised machine.

## 5. Suspected compromise of the air-gap machine

**Symptoms:** Chassis seal broken or missing, unexpected files on
the air-gap, unusual activity during a review session, the
`airgap-cli` binary does not match its published hash.

### 5.1 Immediate

1. **Stop all operations.** Do not decrypt anything further.
2. Power off the machine.
3. Notify NoH ops lead and maintainer immediately.
4. Preserve the machine in its current state. Do not reboot.
5. Preserve any active session state — do not clean up.

### 5.2 Within 24 hours

1. Assume the private key has been extracted.
2. Initiate emergency key rotation (`key-ceremony.md` §4).
3. Assume any plaintext visible in the current session has been
   leaked.
4. Assess the scope: which batches were open? Which submissions
   were decrypted since the last known-good seal check?

### 5.3 Within 7 days

1. Rebuild the air-gap machine (`airgap-workstation.md` §1–§3).
2. Notify NoH submitters whose submissions were on this machine if
   the compromise could have deanonymized them — NoH ops lead
   decides on a case-by-case basis.
3. Consider whether to publicize the incident (`disclosure.md`).

## 6. YubiKey lost, stolen, or PIN forgotten

### 6.1 Lost or stolen

1. Consider it compromised. An attacker with the YubiKey still needs
   the PIN, but PINs can be brute-forced if the attacker has time
   and the YubiKey.
2. Initiate emergency rotation (`key-ceremony.md` §4) immediately.
3. Notify NoH ops lead.
4. If the YubiKey was the primary, use the backup per
   `key-ceremony.md` §5.

### 6.2 PIN forgotten

1. Attempt to use the backup YubiKey.
2. If the backup works, rotate to a new keypair
   (`key-ceremony.md` §3).
3. **Do not** attempt to reset the primary's PIN — it will brick
   the YubiKey after 3 failed PIN attempts.
4. If both PINs are forgotten: the keypair is lost. Any ciphertext
   still on the intake server is unreadable. Initiate a fresh key
   ceremony and disable intake until ready.

## 7. Operator coercion

**Symptoms:** The operator is contacted by authorities, threatened,
or physically coerced.

### 7.1 Immediate

1. **Prioritize physical safety.** Nothing in this runbook is worth
   endangering the operator.
2. If the operator has a "duress" option on their YubiKey (a
   secondary PIN that produces an error), use it. If not, the
   operator should refuse to assist without physically endangering
   themselves.
3. Contact NoH ops lead via a pre-arranged emergency channel.
4. If the operator cannot reach NoH without alerting the coercing
   party, they should delay action and contact NoH at the next safe
   opportunity.

### 7.2 Within 24 hours (once safe)

1. The operator does not access the air-gap or the transport
   machine until cleared.
2. NoH ops lead decides on key rotation based on what the operator
   believes was disclosed.
3. If the operator disclosed the private key or any decrypted
   submission: rotate per `key-ceremony.md` §4, and notify affected
   submitters if possible.
4. If the operator was coerced but not compromised: no rotation, but
   the operator takes a leave of absence if they need it.

### 7.3 Supporting the operator

Coercion is a traumatic event. NoH ops lead provides:

- Time off.
- Referral to professional support.
- Non-judgmental debrief.
- A path back to the role when they are ready.

**Do not** treat coercion as a personal failure. It is an attack on
the operator by an adversary.

## 8. Operator observes suspicious activity during a batch

**Symptoms:** Unexpected file, unexpected process, TUI behavior that
does not match the runbook, `airgap-cli` produces a hash that does
not verify, YubiKey prompts for PIN at unexpected times.

### 8.1 Immediate

1. Stop the batch. Do not save the draft.
2. Power off the air-gap machine.
3. Notify NoH ops lead.
4. Follow `§5` if the suspicious activity indicates air-gap
   compromise.

### 8.2 Do NOT

- Do not "just finish the batch." A half-reviewed submission is
  better than a batch processed on a suspected-compromised machine.
- Do not save any intermediate state.

## 9. Cryptographic bug disclosed

**Symptoms:** A researcher or user reports a bug in the crypto,
client, CLI, or envelope format.

### 9.1 Immediate

1. Acknowledge the report within 48 hours (per `SECURITY.md`).
2. Triage within 5 business days.
3. If the bug allows plaintext recovery or submission
   deanonymization: treat as **critical**.
4. Disable intake if the bug can be exploited against active
   submissions:

```bash
airgap-ops intake-disable
```

### 9.2 Within 7 days

1. Assess scope: which submissions are affected?
2. Determine whether to rotate keys or rotate the cryptographic
   construction (if the primitive itself is suspect, this is an
   emergency ADR and a new spec version).
3. Coordinate disclosure with the researcher (`disclosure.md`).
4. Prepare a public advisory.

## 10. Chassis seal broken or missing

### 10.1 Immediate

1. Do not open the air-gap machine.
2. Photograph the seal area.
3. Notify NoH ops lead.
4. Follow `§5` (suspected compromise).

### 10.2 Within 24 hours

1. If the seal is broken but the machine is functional, the machine
   is still compromised by definition. Rebuild per
   `airgap-workstation.md` §1–§3.
2. If the seal is merely missing (e.g., you know you re-sealed it
   with a different number), check the log. If the log does not
   account for the difference, treat as compromise.

## 11. Escalation contacts

These are not in the public repo. NoH ops lead maintains the current
contact list. Operators memorize the NoH ops lead's emergency
contact and one maintainer's contact.

## 12. Record keeping

Every incident gets a record in `docs/handoffs/archive/incident-NNN.md`
(where NNN is a sequential number). The record includes:

- Date and time.
- Scenario (§ number).
- What was observed.
- What was done.
- Notification timestamps.
- Follow-up actions and owners.
- Whether public disclosure is required.

Post-incident, review whether this runbook needs updating.
