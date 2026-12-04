# ADR-0006: Air-gap operator workflow

**Status:** Accepted
**Date:** 2026-12-02
**Impact:** High

## Context

Operators must read, redact, and publish submissions. The threat model
assumes the intake server may be seized or compelled. If the operator
workstation is co-located or networked to the intake server, seizure
compromises everything, including decryption capability if the private
key is present.

Options:

1. **Admin UI on the intake server.** Rejected. Puts the private key on
   the same host as the ciphertext.
2. **Operator workstation on the same network, no air-gap.** Rejected.
   Network compromise cascades to operator.
3. **Two-machine air-gap workflow with hardware-key decryption.**
   Adopted.

## Decision

Adopt option 3. Three machines:

1. **Intake server.** Public-facing. Holds ciphertext only. No private
   key. No admin UI. Exposes a WireGuard-only internal endpoint for
   pulling `.bin` files, authenticated with mutual TLS.
2. **Transport machine.** Operator workstation with WireGuard. Pulls
   `.bin` files to a LUKS-encrypted USB drive via the internal endpoint.
   Then disconnects from the network. No decryption here.
3. **Air-gapped review machine.** No network interfaces. Boots from
   LUKS. USB is mounted read-only. Operator inserts YubiKey. Runs
   `airgap-review-cli` to decrypt, view, and redact. Exports sanitized
   package to a second LUKS USB. Disconnected.

**Transport steps (recorded in `docs/runbooks/chain-of-custody.md`):**

1. Operator uses a logged-in session on the transport machine to pull
   all unprocessed `.bin` files onto USB-A (LUKS).
2. Operator records the pull in the chain-of-custody log: timestamp,
   batch ID, file hashes.
3. Operator unmounts USB-A, physically carries it to the air-gapped
   review machine.
4. On the review machine, operator inserts YubiKey, boots, mounts
   USB-A read-only, runs the CLI. The CLI produces sanitized output
   packages (`.md`, `.json`) which are exported to USB-B (LUKS).
5. Operator records every action in the chain-of-custody log.
6. USB-A is wiped after the batch is fully processed (ciphertext
   retention policy is defined in `docs/runbooks/chain-of-custody.md`).
7. USB-B is carried to the publishing machine (separate, network-bound,
   controlled content publishing only).

**Key handling:**

- Private key lives on the YubiKey's PIV slot or GPG applet.
- No private key ever touches the review machine's disk.
- Decryption is done by the CLI invoking the YubiKey via PKCS#11.
- YubiKey PIN is required for each batch.

**Review machine hardening:**

- No Wi-Fi hardware (removed or never installed).
- Bluetooth hardware removed or kernel-blacklisted.
- USB ports are physically sealed except when in use.
- Full-disk LUKS.
- No persistent shell history.
- Boot is tamper-evident (UEFI Secure Boot with custom keys; re-flashing
  required to bypass).

**Publishing:**

- The sanitized output (ADR-0008's "public summary") goes to a separate
  publishing machine. That machine has network, but never sees
  ciphertext or the private key.
- The public site displays redacted summaries only. Raw files are never
  published.

## Consequences

**Positive:**

- Seizure of the intake server yields nothing.
- Compromise of the transport machine yields ciphertext only.
- Compromise of the review machine requires physical access; the
  private key remains on the YubiKey.
- Compromise of the publishing machine yields sanitized text only.

**Negative:**

- Manual process with latency. The turnaround for a submission is
  hours-to-days, not seconds.
- Requires operator training and physical discipline.
- Operator fatigue is a real risk; the runbook must be readable and
  the CLI must be usable.
- Chain-of-custody log is human-maintained; errors are possible.

**Neutral:**

- Chain-of-custody logs are physical or on a separate encrypted USB;
  they are not part of the intake server.

## Alternatives considered

- **Admin UI on intake server:** rejected.
- **Same-network operator:** rejected.
- **Cloud KMS for decryption:** rejected — cloud provider is a
  compellable third party, and the threat model includes cloud provider
  compromise.

## Review trigger

- Introduction of a second operator workstation.
- Any networked review workflow.
- Any change in the private-key custody model.
