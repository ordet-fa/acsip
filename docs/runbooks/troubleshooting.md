# Troubleshooting

**Audience:** Operator
**Purpose:** Common failure modes and fixes. If your problem is not
here, stop and escalate — do not improvise on safety-critical steps.

## 1. Transport machine

### WireGuard not connecting

```bash
sudo wg show
```

If no handshake in the last 5 minutes:

1. Verify network connectivity: `ping -c 3 1.1.1.1`
2. Verify WireGuard config exists: `ls /etc/wireguard/`
3. Bring down and up:
   ```bash
   sudo wg-quick down wg0
   sudo wg-quick up wg0
   ```
4. If still failing, check the intake server is up (via NoH ops
   lead; do not bypass WireGuard).

### USB-A not detected

```bash
lsblk
```

If the USB does not appear:

1. Re-seat it.
2. Try a different USB port.
3. If still absent, the USB is dead. Do not attempt to use it.
   Pull a fresh USB from stock (do not process unverified ciphertext).

## 2. Air-gap machine

### `airgap signer list` returns nothing

1. Is the YubiKey inserted? Yes — re-seat.
2. `pcsc_scan` — does it find the YubiKey?
   - Yes: run `sudo systemctl restart pcscd`, try again.
   - No: try the other USB port.
   - Still no: YubiKey is bad. Use the backup per
     `key-ceremony.md` §5.

### `airgap review` aborts with `PlaintextLengthMismatch`

The envelope is corrupted in transfer or the plaintext length field
is wrong. This is a data-integrity failure, not a crypto failure.

1. Do not process this envelope.
2. Record the envelope hash in the log with `DECRYPT FAIL`.
3. Re-pull the envelope from the intake server (if it is still
   there).
4. If re-pull still fails, mark the envelope as lost in the log
   and report to NoH ops lead.

### `airgap review` asks for PIN repeatedly

The YubiKey's PIN is cached for the session. If it asks again:

- The session may have expired (30 minutes by default).
- The YubiKey may have been re-inserted.

If it asks on every envelope, the YubiKey is not being persisted
correctly. Report to NoH ops lead — this is a bug.

### Draft directory not writable

```bash
ls -la /mnt/transport/drafts
```

If the directory does not exist or is read-only:

1. `sudo mkdir -p /mnt/transport/drafts`
2. `sudo chmod 0750 /mnt/transport/drafts`
3. `sudo chown $USER:$USER /mnt/transport/drafts`

If the USB itself is read-only (mounted `ro`), you mounted it wrong.
See `airgap-workstation.md` §5.2 — the raw USB is mounted read-only,
but a separate drafts USB is mounted read-write. The transport USB
holds `raw` (read-only); the drafts USB is separate (write).

## 3. LUKS

### `cryptsetup luksOpen` fails with `Device is in use`

```bash
sudo fuser -m /dev/sdb1
```

Kill any process using it, then retry.

### `cryptsetup luksOpen` fails with `No key available with this passphrase`

- Verify keyboard layout (LUKS passphrase may be in a different
  layout than expected).
- Try again, carefully.
- After 3 failures, stop. Do not guess. Report to NoH ops lead.

### `luksErase` fails with `Device is busy`

Same as above: `sudo fuser -m /dev/sdb1`, kill, retry. If it still
fails, unmount and try again.

## 4. YubiKey

### `airgap signer list` shows the YubiKey, but decrypt fails with `PIN incorrect`

- Your PIN might be wrong. Try again carefully.
- After 3 failures, the YubiKey's PIV PIN is locked.
- Do not attempt to reset it — you may lose the key.
- Report to NoH ops lead. Use the backup YubiKey per
  `key-ceremony.md` §5.

### YubiKey not detected at all

- Try a different USB port.
- Try a different cable (if you use one).
- Verify the YubiKey's LED blinks when inserted.
- If LED does not blink on any port: the YubiKey is dead. Use the
  backup.

### YubiKey prompts for PIN but rejects immediately without waiting

- The PIV PIN has been locked (3 failed attempts).
- Use the backup.

## 5. CLI

### `airgap: command not found`

The CLI is not installed. Follow `airgap-workstation.md` §2.3.

### `airgap --version` prints an unexpected version

Do not proceed. The CLI may have been tampered with or corrupted.
Report to NoH ops lead.

### `airgap export` fails with `target not on removable media`

The CLI refuses to export to non-removable media (safety feature).
Verify `/mnt/export` is under `/media/` or `/mnt/`. If the mount
point is correct and the error persists, the CLI is checking mount
flags — verify with:

```bash
findmnt /mnt/export
```

Expected: filesystem is on `/dev/mapper/export` (LUKS) and
`OPTIONS` includes `ro` or `rw`. If the mount point is not a
removable device, this is correct behavior — move the target.

## 6. Logs and records

### You forgot to log an entry

Add it now with a note:

```
BACKLOGGED 2026-12-03 14:22: entry for event at 13:05
```

Do not back-date the entry. Do not hide the omission.

### You disagree with the last entry

Both operators sign a joint note explaining the disagreement.
Escalate to NoH ops lead.

## 7. When to stop

Stop and escalate to NoH ops lead if:

- You cannot find the failure mode in this runbook.
- A step fails twice in a row.
- You are unsure whether an action is safe.
- You feel pressured or rushed.
- Any seal, hash, or signature does not match.

No submission is worth a mistake. Stop, log it, and get help.
