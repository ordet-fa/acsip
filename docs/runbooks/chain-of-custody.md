# Chain of Custody

**Audience:** Operator
**Source:** T1.7, ADR-0006
**Purpose:** Every `.bin` envelope, every pull, every decrypt, every
export is recorded. The record is what protects both submitters (from
silent mishandling) and operators (from false accusations).

## 1. Principles

1. **Every physical transfer is logged.** Even moving a USB from
   one drawer to another.
2. **Every batch has a batch ID.** Format: `BATCH-YYYYMMDD-<seq>`
   (e.g., `BATCH-20261203-01`).
3. **Every file is hashed.** SHA-256 of every `.bin` pulled, and of
   every exported package.
4. **Every destruction is witnessed.** When a `.bin` is deleted, a
   second person signs the log entry.
5. **The log is never destroyed.** It survives the submissions it
   describes.

## 2. Log format

The log is a physical, numbered notebook (paper) kept with the
air-gapped machine. A secondary digital copy is maintained on a
LUKS USB that is stored with the paper log.

Every entry has:

- Date and time (UTC and local)
- Batch ID
- Action (`PULL`, `MOUNT`, `DECRYPT`, `REDACT`, `EXPORT`, `DESTROY`, `SEAL-CHECK`, `INCIDENT`)
- File hashes (SHA-256), one per line, truncated to first 16 hex
  chars for readability (full hash in digital copy)
- Operator initials (not full name)
- Witness initials (for `DESTROY` and `INCIDENT` only)
- Notes (free text, brief)

## 3. Batch template

Copy this into the physical log for each new batch:

```
=== BATCH-<YYYYMMDD>-<seq> ===
Date opened:
Date closed:
Operator:
Witness (for destroy):

PULL (from intake server, on transport machine):
  time:
  count: <N>
  hashes:
    <hash16>  <filename>
    ...

MOUNT (on air-gap):
  time:
  seal-check: intact | broken
  seal-number:

DECRYPT (per file):
  time:
  envelope: <hash16>
  outcome: OK | FAIL-<error>
  plaintext-len: <N>

REDACT (per file):
  time:
  envelope: <hash16>
  categories: [name, phone, address, gps, other]
  exported-as: <uuid>

EXPORT (per batch):
  time:
  target: <usb-id>
  package-hashes:
    <hash16>  <filename>

DESTROY (per batch):
  time:
  count: <N>
  method: <shred | luksErase | both>
  witness:

INCIDENT (if any):
  time:
  summary:
  response-runbook: <section>

Operator sign-off:
Witness sign-off (destroy only):
```

## 4. Per-batch workflow

### 4.1 Open the batch

Record: date, operator initials. Increment the daily sequence number
for the batch ID.

### 4.2 Pull

On the transport machine (ADR-0006):

```bash
airgap pull --url http://10.66.0.1:8443/internal/pull --out /media/usb-a/raw
```

The CLI prints a list of pulled files with hashes. Record them in
the log.

### 4.3 Unmount and transport

```bash
sudo umount /media/usb-a
```

Record in log: time unmounted, seal-check of the physical USB bag.

⚠️ **Never carry the USB without the sealed bag.** A naked USB can
be swapped.

### 4.4 Mount on air-gap

Follow `airgap-workstation.md` §5.2. Record: mount time, chassis
seal-check.

### 4.5 Decrypt

```bash
airgap review --batch /mnt/transport/raw --draft /mnt/transport/drafts
```

The TUI opens. For each envelope:

- Record time, envelope hash, outcome.
- Perform review and redaction per `operator-workflow.md`.
- On export, record the package hash.

### 4.6 Export

```bash
airgap export --draft /mnt/transport/drafts/<uuid>.draft --out /mnt/export
```

Where `/mnt/export` is USB-B (LUKS). Record package hashes.

### 4.7 Unmount and transport

Unmount both USBs. Record.

### 4.8 Destroy raw batch

⚠️ **Only after all packages in the batch have been verified on the
publisher.**

```bash
airgap destroy --batch /media/usb-a/raw --confirm
sudo cryptsetup luksErase /dev/sdb1
```

The `destroy` subcommand overwrites each `.bin` with `shred -n 3
-z`. `luksErase` destroys the LUKS header — nothing is recoverable.

Record: count destroyed, method, witness initials.

### 4.9 Close the batch

Record: date closed, operator sign-off, witness sign-off.

## 5. Transfer of custody between operators

If two operators share a station:

1. Outgoing operator closes the current batch (`§4.9`) or leaves it
   open with a note.
2. Incoming operator records: time, outgoing initials, incoming
   initials.
3. Chassis seal checked. Seal number recorded.
4. Both sign.

A handoff during an open batch is allowed. A handoff during an
open _decrypt_ is not — finish the decrypt and export first.

## 6. Retention

| Artifact                | Retained                        | Where                              |
| ----------------------- | ------------------------------- | ---------------------------------- |
| Physical log            | Forever                         | Locked drawer with air-gap         |
| Digital log backup      | Forever                         | LUKS USB, stored with physical log |
| Raw `.bin` files        | Until batch closes, max 30 days | Transport USB-A                    |
| Decrypted plaintext     | Only in memory during review    | Never persisted                    |
| Drafts                  | Until exported, max 7 days      | Transport USB-A                    |
| Export packages         | Forever                         | Publisher side, LUKS backup        |
| Destroyed `.bin` hashes | Forever (in log)                | Physical + digital log             |

## 7. Audit

Once per quarter, a maintainer reviews the physical log for:

- Every batch has a `PULL`, `MOUNT`, `DECRYPT`, `EXPORT`, `DESTROY`,
  `CLOSE` entry.
- Every entry has an operator sign-off.
- Every `DESTROY` has a witness sign-off.
- No entries are back-dated (check pen pressure and ink consistency,
  or use a tamper-evident notebook).
- Chassis seal numbers match across `MOUNT` entries.

Findings go into the next `HANDOFF.md` session log.

## 8. Sample entries (synthetic)

```
=== BATCH-20261203-01 ===
Date opened: 2026-12-03 09:14 UTC / 12:44 local
Operator: AB
Witness (destroy): CD

PULL:
  2026-12-03 09:31 UTC
  count: 3
  hashes:
    a1b2c3d4e5f60718  env-0001.bin
    b2c3d4e5f6071829  env-0002.bin
    c3d4e5f60718293a  env-0003.bin

MOUNT:
  2026-12-03 09:47 UTC
  seal-check: intact
  seal-number: 4488321

DECRYPT env-0001:
  2026-12-03 09:52 UTC
  hash: a1b2c3d4e5f60718
  outcome: OK
  plaintext-len: 1247

REDACT env-0001:
  2026-12-03 10:04 UTC
  categories: [name, phone]
  exported-as: 5e6f7081-92a3-4b4c-8d9e-0f1a2b3c4d5e

EXPORT:
  2026-12-03 10:18 UTC
  target: usb-b-2026-12
  hashes:
    d4e5f60718293a4b  5e6f7081-....md
    e5f60718293a4b5c  5e6f7081-....json
    f60718293a4b5c6d  5e6f7081-....sha256

DESTROY:
  2026-12-03 10:32 UTC
  count: 3
  method: shred-3z + luksErase
  witness: CD

Operator sign-off: AB
Witness sign-off (destroy only): CD
```

## 9. Failure modes

| Situation                                                    | Response                                                                                    |
| ------------------------------------------------------------ | ------------------------------------------------------------------------------------------- |
| A `.bin` hash does not match what the intake server reported | Stop. Follow `incident-response.md` §3.                                                     |
| A package hash does not match after `export --verify`        | Re-export. If it fails again, the draft is corrupt — abandon batch and file incident.       |
| Chassis seal broken                                          | Stop. `incident-response.md` §5.                                                            |
| Operator forgets to log an entry                             | Add it immediately with a note `(backlogged YYYY-MM-DD HH:MM)`. Do not back-date the entry. |
| Two operators disagree about who did what                    | Both sign a joint note; escalate to NoH ops lead.                                           |
