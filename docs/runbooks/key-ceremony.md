# Key Ceremony

**Audience:** Two people — one operator and one witness (another
operator, or a maintainer, or a NoH ops lead)
**Source:** ADR-0016
**Frequency:** At system launch, then every 12 months, or on suspicion
of compromise.

## 0. What this ceremony produces

- An X25519 keypair.
- The private key written to a primary YubiKey (used daily).
- The private key written to a backup YubiKey (sealed, stored
  separately).
- The public key, packaged for deployment to the intake server.
- A signed record of the ceremony.

⚠️ **Both participants are required for every step.** A ceremony done
alone is invalid and must be redone.

## 1. Preconditions

- The air-gap machine is booted, sealed, and verified (per
  `airgap-workstation.md` §5.1).
- Two fresh YubiKey 5 devices are present (primary and backup).
- A tamper-evident envelope and numbered seal are present.
- A blank LUKS USB is present (for storing the sealed backup and
  ceremony record).
- A printer is **not** connected. All records are handwritten or
  written to the LUKS USB.

## 2. Initial ceremony (first deployment)

### 2.1 Generate the keypair

On the air-gap machine:

```bash
airgap ceremony generate --out /mnt/ceremony-keys/
```

Expected output:

```
Generated X25519 keypair at 2026-12-03T09:14:22Z
  public key:  a1b2c3d4e5f60718293a4b5c6d7e8f90...
  private key: /mnt/ceremony-keys/operator.key (LUKS-encrypted)
  backup:      /mnt/ceremony-keys/operator.key.bak (LUKS-encrypted)
```

The private key files are wrapped in an additional LUKS layer with a
passphrase. The passphrase is written down once and sealed with the
backup YubiKey.

### 2.2 Write to primary YubiKey

⚠️ **Both participants must be physically present at the screen.**

```bash
airgap ceremony write-yubikey \
    --key /mnt/ceremony-keys/operator.key \
    --slot 9c \
    --yubikey primary
```

The CLI will:

1. Prompt for the LUKS passphrase (unlocks the key file).
2. Prompt for a new PIV PIN (choose a strong 8-digit PIN; both
   participants watch the entry).
3. Write the private key to slot `9c` (PIV Authentication).
4. Verify by decrypting a test envelope.

Expected: `YubiKey written successfully. Test decryption OK.`

### 2.3 Write to backup YubiKey

```bash
airgap ceremony write-yubikey \
    --key /mnt/ceremony-keys/operator.key.bak \
    --slot 9c \
    --yubikey backup
```

Same as §2.2 but for the backup device. Use a _different_ PIN.
Write both PINs down, seal them in tamper-evident envelopes, and
store them separately from the YubiKeys.

### 2.4 Destroy the intermediate key files

```bash
airgap ceremony zero --path /mnt/ceremony-keys/
sudo umount /mnt/ceremony-keys
sudo cryptsetup luksClose ceremony-keys
```

Verify:

```bash
lsblk
```

Expected: no ceremony-keys device.

✓ Intermediate LUKS volumes are closed and unmounted.

### 2.5 Package the public key for deployment

```bash
airgap ceremony export-pubkey \
    --yubikey primary \
    --out /mnt/deploy/k_pub_current.pem \
    --sign-with /path/to/operator-signing-key.pem
```

Produces:

- `k_pub_current.pem` — the X25519 public key
- `k_pub_current.sig` — signature by the operator's signing key
- `k_pub_metadata.json` — creation date, ceremony date, participants
  initials (not names)

Copy to a transport USB and move to the intake server deploy pipeline
(T5.6).

### 2.6 Record the ceremony

Both participants write in the physical chain-of-custody log:

```
=== KEY CEREMONY ===
Date: 2026-12-03
Location: <operator station id>
Participants: OP-1 (operator), OP-2 (witness)
Public key SHA-256: <hex>
Primary YubiKey serial: <serial>
Backup YubiKey serial: <serial>
Primary PIN envelope seal: <number>
Backup PIN envelope seal: <number>
Backup YubiKey storage location: <safe ID>
Intermediate keys destroyed: YES/NO
Deployment package hash: <hex>

Signatures:
OP-1: ________
OP-2: ________
```

Seal the backup YubiKey in the tamper-evident envelope. Apply the
numbered seal. Store the envelope in the designated safe, not with
the primary YubiKey.

## 3. Rotation ceremony (annual or on suspicion)

### 3.1 Preconditions

- The current primary YubiKey is functional and has been in use.
- A new primary YubiKey and a new backup YubiKey are ready (four
  YubiKeys total: old primary, old backup, new primary, new backup).
- All unretrieved `.bin` files have been pulled to the transport
  machine. Do not rotate with pending ciphertext on the intake
  server — the server will not accept the old key after rotation.

### 3.2 Generate the new keypair

Same as §2.1, but write to `/mnt/ceremony-keys-new/`.

### 3.3 Write to new primary and new backup

Same as §2.2 and §2.3, with the new YubiKeys.

### 3.4 Deploy the new public key alongside the old

Copy `k_pub_current.pem` (new) and rename the previous to
`k_pub_previous.pem`. Deploy both to the intake server. The client
accepts both during the grace window (default 90 days, ADR-0016).

The old public key is marked `previous` in the metadata; new
submissions always use `current`.

### 3.5 Run the old primary for 90 days in read-only mode

The old YubiKey continues to decrypt:

- Envelopes made before rotation (existing ciphertext).
- No new submissions.

The CLI will try current key first, fall back to previous key. If
both fail, the ciphertext is corrupt (or the wrong YubiKey).

### 3.6 Seal the old backup YubiKey

Seal the old backup YubiKey in a tamper-evident envelope. Write
`DESTROY AFTER 2027-03-03` on the envelope. Store in the safe.

### 3.7 End of grace window

After 90 days:

1. Confirm all pre-rotation ciphertext has been pulled and processed.
2. Destroy the old primary YubiKey per §6.
3. Destroy the old backup YubiKey per §6.
4. Record in the chain-of-custody log.
5. Update the intake server to remove `k_pub_previous`.

### 3.8 Rotation ceremony record

Same as §2.6, plus:

```
Rotation: YES
Old key SHA-256: <hex>
New key SHA-256: <hex>
Old primary destroyed: date
Old backup destroyed: date
Grace window ended: date
```

## 4. Emergency rotation (suspected compromise)

⚠️ **This is a time-critical procedure.** If you suspect the private
key is compromised, do this within hours.

### 4.1 Disable intake acceptance

On the intake server (from an operator console):

```bash
airgap-ops intake-disable
```

Expected: `Intake disabled. All submissions will return 503.`

### 4.2 Pull all pending ciphertext immediately

Per `operator-workflow.md`. The intake server's ciphertext may be
compromised (if the compromise is server-side). Assume the worst.

### 4.3 If the compromise is on the YubiKey

Assume the private key is known to the adversary. Any ciphertext
that has not been pulled and decrypted is compromised — a future
decryption by the attacker is possible.

Follow `incident-response.md` §2 to notify NoH and affected parties.

### 4.4 Generate new keypair

Same as §3.2–§3.6.

### 4.5 Resume intake

```bash
airgap-ops intake-enable
```

### 4.6 Public disclosure

See `incident-response.md` §7 and `disclosure.md`.

## 5. Backup YubiKey access

The backup YubiKey is used only if:

1. The primary YubiKey is physically lost or destroyed.
2. The primary YubiKey's PIN is forgotten and no recovery is possible.

In either case:

1. Retrieve the sealed envelope from the safe with the second
   participant present.
2. Verify the tamper-evident seal.
3. If broken, treat as `incident-response.md` §2 (suspected
   compromise).
4. Unseal. Use the backup PIN.
5. The backup YubiKey becomes the new primary.
6. Rotate to a fresh keypair at the next opportunity.

Do **not** reset the primary YubiKey's PIN without first confirming
the private key is recoverable from the backup. PIV PIN retry
limits mean a lost PIN can brick the primary.

## 6. Destruction

### 6.1 YubiKey destruction

Physical destruction is required. Accepted methods:

1. **Shred.** Cross-cut shredder rated P-6 or better.
2. **Incineration.** In a controlled environment, with the burned
   remains disposed of per local regulations.
3. **Drill.** Drill through the secure element (the metal pad on
   the YubiKey). Two holes minimum, orthogonal.

⚠️ **Factory reset is not destruction.** A factory reset leaves the
secure element intact. An adversary with electron microscopy can
potentially recover data.

### 6.2 Record destruction

In the chain-of-custody log:

```
=== DESTRUCTION ===
Date: 2027-03-03
Item: YubiKey primary, serial <serial>
Method: drill, two holes orthogonal, then shred
Witness: OP-2
Remains disposed: <method>
```

## 7. Failure modes

| Situation                                                   | Response                                                                                                     |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------ |
| `airgap ceremony generate` fails with `libsodium not found` | The air-gap CLI needs libsodium. Reinstall: `sudo apt install libsodium23`.                                  |
| YubiKey write fails at slot `9c`                            | Slot occupied. Use `ykman piv reset` (⚠️ destroys everything on the key), then retry.                        |
| YubiKey not detected by `airgap ceremony write-yubikey`     | Check `pcsc_scan`. If it finds it, run `airgap signer list` — you may have the wrong serial.                 |
| Primary YubiKey fails mid-ceremony                          | Do **not** proceed with backup. Abort. The partial state is invalid. Redo from §2.1 with two fresh YubiKeys. |
| Backup envelope seal broken at access                       | Stop. Follow `incident-response.md` §2.                                                                      |
| Public key deployment fails signature verification          | Check the signing key. If compromised, do a full key rotation and audit all recent deployments.              |

## 8. Change log

| Date       | Change                       | By        |
| ---------- | ---------------------------- | --------- |
| 2026-12-02 | Initial draft                | Developer |
| —          | Updated after first ceremony | (pending) |
