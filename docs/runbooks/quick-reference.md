# Operator Quick Reference

One-page card. Print and keep at the air-gap station.

---

## Pre-batch

- [ ] Transport machine: WireGuard up (`sudo wg show` shows handshake).
- [ ] USB-A unlocked (`sudo cryptsetup luksOpen /dev/sdb1 usb-a`).
- [ ] Pull: `airgap pull --url http://10.66.0.1:8443/internal/pull --out /media/usb-a/raw`
- [ ] Log `PULL` (hashes + count + initials).
- [ ] Unmount: `sudo umount /media/usb-a && sudo cryptsetup luksClose usb-a`
- [ ] USB-A sealed in tamper-evident bag.

## At air-gap

- [ ] Boot, unlock LUKS.
- [ ] Verify no network: `ip link show` (only `lo`).
- [ ] Check chassis seal matches log. Record in `MOUNT`.
- [ ] Mount USB-A read-only:
      `     sudo cryptsetup luksOpen /dev/sda1 transport
    sudo mount -o ro /dev/mapper/transport /mnt/transport
    `
- [ ] Insert YubiKey: `airgap signer list` shows it.

## Review

- [ ] `airgap review --batch /mnt/transport/raw --draft /mnt/transport/drafts`
- [ ] For each envelope: `Enter` → PIN (once) → read → redact → `Ctrl+S`.
- [ ] Record `DECRYPT` and `REDACT` per envelope.

## Export

- [ ] Mount USB-B: `sudo cryptsetup luksOpen /dev/sdb1 export`, `sudo mount /dev/mapper/export /mnt/export`.
- [ ] `airgap export --draft /mnt/transport/drafts --out /mnt/export`
- [ ] `airgap export --verify /mnt/export` (must print "All packages verify")
- [ ] Log `EXPORT` (hashes + initials).
- [ ] Unmount both: `sync && sudo umount /mnt/export /mnt/transport`, then `cryptsetup luksClose export transport`.
- [ ] Remove YubiKey, power off.

## Destroy (with witness)

- [ ] Witness present, initials in log.
- [ ] `airgap destroy --batch /media/usb-a/raw --confirm`
- [ ] `sudo cryptsetup luksErase /dev/sdb1`
- [ ] Log `DESTROY` (count, method, witness initials).
- [ ] Close batch in log.

## STOP if

- Seal broken → `incident-response.md` §10
- Network interface appears → `incident-response.md` §5
- Any hash or signature mismatch → `incident-response.md` §8
- YubiKey lost or PIN locked → `incident-response.md` §6
- Coercion → `incident-response.md` §7
- You are unsure → NoH ops lead

**Escalation contacts** (do not write in this repo; memorize from
onboarding).

---

_Never process a submission under time pressure. Stop and get help._
