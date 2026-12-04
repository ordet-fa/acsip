# Operator Workflow — Day-to-Day

**Audience:** Operator
**Source:** T6.5
**Purpose:** End-to-end operator procedure for one batch, written so
that someone who has never done this can follow it under stress.

## 0. Before you begin

You need:

- The transport machine (WireGuard connected).
- The air-gap machine (no network).
- USB-A: LUKS-encrypted, for moving `.bin` files.
- USB-B: LUKS-encrypted, for moving exported packages.
- YubiKey (primary).
- The physical chain-of-custody log and pen.
- This runbook open on a separate device, or printed.

⚠️ **Have the paper log next to you. Do not process anything you
cannot log.**

## 1. Pull

### 1.1 On the transport machine

Connect to WireGuard. Verify:

```bash
sudo wg show
```

Expected: at least one handshake in the last 2 minutes.

Insert USB-A. Unlock and mount:

```bash
sudo cryptsetup luksOpen /dev/sdb1 usb-a
sudo mkdir -p /media/usb-a
sudo mount /dev/mapper/usb-a /media/usb-a
```

Pull pending ciphertext:

```bash
airgap pull --url http://10.66.0.1:8443/internal/pull --out /media/usb-a/raw
```

Expected: a list of pulled files with their SHA-256 prefixes and a
final count.

### 1.2 Record in the log

Copy the list from the terminal output into the physical log. Fill
in `PULL` section. Sign.

### 1.3 Unmount

```bash
sync
sudo umount /media/usb-a
sudo cryptsetup luksClose usb-a
```

Remove USB-A. Place it in the tamper-evident bag. Apply the seal
number. Record seal in the log.

## 2. Move to air-gap

Physically carry USB-A and the log to the air-gap station.

## 3. On the air-gap: boot and verify

### 3.1 Boot

Power on. Enter the LUKS passphrase.

### 3.2 Verify air-gap

```bash
ip link show
```

Expected: only `lo`.

If anything else appears: **stop**. Follow
`incident-response.md` §5.

### 3.3 Check chassis seal

Verify the seal number on the chassis matches the last entry in the
log.

If broken or missing: **stop**. Follow `incident-response.md` §10.

Record `MOUNT` section in the log with seal number.

### 3.4 Mount USB-A read-only

Insert USB-A. Find the partition:

```bash
lsblk
```

Example output:

```
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINT
sda      8:0    1   16G  0 disk
└─sda1   8:1    1   16G  0 part
```

Unlock and mount:

```bash
sudo cryptsetup luksOpen /dev/sda1 transport
sudo mkdir -p /mnt/transport
sudo mount -o ro /dev/mapper/transport /mnt/transport
```

### 3.5 Insert YubiKey

Insert YubiKey. Verify:

```bash
airgap signer list
```

Expected: a YubiKey entry.

## 4. Review each envelope

### 4.1 List pending

```bash
airgap review --batch /mnt/transport/raw --draft /mnt/transport/drafts
```

The TUI opens. It shows a list of envelopes in the batch.

### 4.2 For each envelope

1. Select the envelope. Press `Enter`.
2. Enter the YubiKey PIN (once per session; subsequent files use
   the same session).
3. The plaintext appears in the left pane.
4. Read it carefully.
5. In the right pane, write a redacted summary:
   - **Do** include: what the submission is about, key facts,
     approximate dates and regions.
   - **Do not** include: names, phone numbers, addresses, GPS
     coordinates, identifying details (a specific shop, a specific
     day, a specific position).
   - If unsure, redact.
6. Press `Ctrl+R` on any selection to mark it `[REDACTED]` in the
   summary with a preview.
7. When the summary is ready, press `Ctrl+S`.
8. Record `DECRYPT` and `REDACT` sections in the log.
9. Move to the next envelope with `n`.

### 4.3 Heuristic warnings

The TUI highlights patterns the operator should consider redacting:

- Phone-like sequences.
- Email-like sequences.
- Address-like sequences (street numbers, etc.).
- Named entities that match the operator's configured list (no
  automatic PII detection; the operator decides).

⚠️ **Heuristic warnings are hints, not guarantees.** A clean
submission can still contain PII. Redact based on your judgment.

## 5. Export

### 5.1 Mount USB-B

Insert USB-B.

```bash
sudo cryptsetup luksOpen /dev/sdb1 export
sudo mkdir -p /mnt/export
sudo mount /dev/mapper/export /mnt/export
```

### 5.2 Export the batch

```bash
airgap export --draft /mnt/transport/drafts --out /mnt/export
```

Expected: three files per submission (`.md`, `.json`, `.sha256`).

### 5.3 Verify

```bash
airgap export --verify /mnt/export
```

Expected: `All packages verify.`

If any package fails verification: **stop**. Follow
`incident-response.md` §8.

### 5.4 Record in log

Copy the list of package hashes into the log. Sign.

### 5.5 Unmount

```bash
sync
sudo umount /mnt/export
sudo cryptsetup luksClose export
sudo umount /mnt/transport
sudo cryptsetup luksClose transport
```

Remove USB-A and USB-B. Remove YubiKey. Power off.

## 6. Destroy raw envelopes

⚠️ **Only after all packages in the batch have been verified on
the publisher.**

On the transport machine (or the air-gap, per `chain-of-custody.md`
§4.8 — the destruction method must be logged):

```bash
sudo cryptsetup luksOpen /dev/sdb1 usb-a
sudo mount /dev/mapper/usb-a /media/usb-a
airgap destroy --batch /media/usb-a/raw --confirm
sudo umount /media/usb-a
sudo cryptsetup luksErase /dev/sdb1
```

**Witness required.** Another operator, NoH ops lead, or a
designated witness must be physically present and sign the log
`DESTROY` section.

## 7. Deliver packages

Physically carry USB-B to the publisher machine. Unlock the LUKS
volume on the publisher, copy the packages into the publishing
inbox.

```bash
# On the publisher machine
sudo cryptsetup luksOpen /dev/sdb1 export
sudo mount /dev/mapper/export /mnt/export
rsync -av --ignore-existing /mnt/export/ /srv/publish/inbox/
sudo umount /mnt/export
sudo cryptsetup luksClose export
```

Record in log: `EXPORT` delivery time, publisher initials.

## 8. Close the batch

Fill in `Date closed`, `Operator sign-off`, `Witness sign-off` in
the log.

## 9. If you cannot complete a batch

If you must stop mid-batch:

1. Do not save the in-progress draft.
2. Power off the air-gap.
3. Note in the log: `BATCH OPEN — paused by <initials> at <time>`.
4. Another operator may resume the batch, but must sign
   `BATCH OPEN — resumed by <initials> at <time>` in the log.

## 10. What to do if unsure

- If a step is unclear, **stop** and call the NoH ops lead.
- If a submission contains something unusual (threat of violence
  against a specific person, content suggesting imminent harm),
  **escalate**. Do not process it alone.
- If you are unwell, tired, or distracted, **do not process**. A
  mistake under stress is exactly what this process is designed to
  prevent.
