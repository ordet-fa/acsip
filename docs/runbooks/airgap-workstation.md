# Air-Gapped Workstation — Provisioning and Use

**Audience:** Operator, sysadmin
**Source:** T1.7, ADR-0006
**Tested:** Drill at T6.4, drill report at `docs/spec/airgap-drill-report.md`

## 0. Purpose

This runbook covers the air-gapped review machine (T1.7 in the ticket
plan): procurement, OS install, network removal, YubiKey setup, daily
use, and decommissioning.

Do **not** skip steps. Every "⚠️" here is a step where a mistake
causes real harm to submitters.

## 1. Hardware specification

Minimum:

- x86_64 mini-PC (Intel NUC class or equivalent)
- 16 GB RAM
- 256 GB SSD (larger if you expect large submission volumes)
- **No Wi-Fi card, or Wi-Fi card physically removed**
- **No Bluetooth, or Bluetooth physically removed**
- UEFI with Secure Boot capability and a custom key option
- 2 USB-A ports (one for YubiKey, one for LUKS USB)
- Ethernet port — for the _provisioning_ phase only, physically
  disabled after

Recommended:

- A small, quiet machine that fits in a locked drawer
- A tamper-evident seal kit (numbered cable ties or tamper-evident
  bag)

⚠️ **Do not buy a machine with a soldered Wi-Fi module.** You must be
able to physically remove the wireless card. "Disabled in BIOS" is
not enough — BIOS can be reset, modules can be re-enabled by kernel
bugs.

## 2. OS install (network-connected phase)

This phase happens on a **network-connected** machine, once. After
this phase, the machine is air-gapped forever.

### 2.1 Download and verify

On a _different_ machine:

- Download Debian 12 netinst ISO from `https://cdimage.debian.org/`
- Verify the SHA-256 against the published checksum
- Verify the GPG signature against Debian's signing key
- Copy the ISO to a USB stick

✓ `sha256sum debian-12.*-amd64-netinst.iso` matches the published
checksum.
✓ `gpg --verify SHA256SUMS.sign SHA256SUMS` reports a good signature.

### 2.2 Install

On the target machine, boot from the USB. Install Debian 12 with:

- **Encrypted LVM** (full-disk LUKS). Choose a strong passphrase
  (6+ diceware words). Write the passphrase down **once** on paper,
  seal it in the tamper-evident envelope, and store it separately
  from the machine.
- **Minimal install** — uncheck "Debian desktop environment" and
  "standard system utilities" if you will not need them. Install
  only `ssh-server` if you will use a keyboard (recommended: no
  ssh).
- **Non-root user** `review` with a strong password. Add to `sudo`
  group for provisioning, then remove from `sudo` before sealing.

### 2.3 First boot and package install

Connect Ethernet for this step only.

```bash
sudo apt update && sudo apt upgrade -y
sudo apt install -y \
    openssl \
    libsodium23 \
    pcscd \
    pcsc-tools \
    opensc \
    gnupg2 \
    gnupg-agent \
    scdaemon \
    cryptsetup \
    yubikey-manager \
    yubikey-personalization \
    curl \
    ca-certificates \
    zstd
```

Install the air-gap CLI release:

```bash
cd /tmp
curl -LO https://github.com/ordet-fa/acsip/releases/download/v1.0.0/airgap-cli-linux-x86_64
curl -LO https://github.com/ordet-fa/acsip/releases/download/v1.0.0/airgap-cli-linux-x86_64.sig
curl -LO https://github.com/ordet-fa/acsip/releases/download/v1.0.0/SHA256SUMS
curl -LO https://github.com/ordet-fa/acsip/releases/download/v1.0.0/SHA256SUMS.sig
```

Then verify per `verify-release.md`. Only after verification:

```bash
sudo install -m 0755 airgap-cli-linux-x86_64 /usr/local/bin/airgap
sudo chown root:root /usr/local/bin/airgap
```

✓ `airgap --version` prints `1.0.0`.

## 3. Network removal (irreversible)

⚠️ **This is the point of no return.** After this, the machine has
no network. If you need to install anything else, do it now.

### 3.1 Physical

1. Power off.
2. Open the chassis.
3. **Physically remove** the Wi-Fi module and any Bluetooth module.
   Keep the modules in a labelled anti-static bag with the machine
   — you will need them for decommissioning (§7).
4. **Physically unplug** the Ethernet port's internal cable (or
   desolder if necessary — most mini-PCs have an internal header).
5. Reassemble.
6. Apply the tamper-evident seal to the chassis screw. Record the
   seal number in the chain-of-custody log.

### 3.2 Kernel-level (defense in depth)

Boot. Confirm no network interfaces exist beyond `lo`:

```bash
ip link show
```

Expected: only `1: lo: <LOOPBACK> ...`

If you see `eth0`, `wlan0`, or `enp*`, the physical removal failed.
Do not proceed. Re-open the chassis and fix it.

Blacklist any radio modules still compiled into the kernel:

```bash
sudo tee /etc/modprobe.d/no-radio.conf <<'EOF'
blacklist bluetooth
blacklist btusb
blacklist iwlwifi
blacklist iwlmvm
blacklist rtlwifi
blacklist rtl8xxxu
blacklist ath9k
blacklist ath10k_pci
EOF
```

Blacklist the unused Ethernet driver if present:

```bash
lspci | grep -i ethernet
```

Take the driver name from the output (e.g., `r8169`), then:

```bash
echo "blacklist r8169" | sudo tee -a /etc/modprobe.d/no-radio.conf
sudo update-initramfs -u
```

### 3.3 Verify

```bash
sudo rfkill list
```

Expected: no entries, or all entries `Soft blocked: yes`.

```bash
ss -tlnp
```

Expected: only `sshd` if enabled (recommended: disable sshd), or
nothing.

```bash
sudo systemctl disable --now ssh
```

✓ `ip link show` shows only `lo`.
✓ `rfkill list` shows nothing or all-blocked.
✓ `ss -tlnp` shows no listening sockets (or only sshd if you kept it).
✓ `/var/log/syslog` shows no `NetworkManager` or `systemd-networkd`
activity for eth/wlan interfaces.

Apply the final chassis seal. Record the number.

## 4. YubiKey setup

⚠️ **The YubiKey holds the operator private key.** There is exactly
one primary YubiKey and one sealed backup. Both are generated at the
key ceremony (`key-ceremony.md`), not here. This section is for
setting up the _software_ to talk to a YubiKey.

### 4.1 Verify YubiKey is detected

Insert the YubiKey. Wait 5 seconds.

```bash
pcsc_scan
```

Expected: a line that includes `Yubico YubiKey` and a PIV ATR.

Press `Ctrl+C` to stop scanning.

```bash
ykman info
```

Expected: `Device type: YubiKey 5 NFC` (or similar), with `PIV` in
the list of applications.

### 4.2 Verify the CLI can see the YubiKey

```bash
airgap signer list
```

Expected: one entry, `pkcs11:...Yubico YubiKey...`, with a slot
description.

✓ `pcsc_scan` finds the YubiKey.
✓ `ykman info` shows the PIV applet.
✓ `airgap signer list` lists the YubiKey.

### 4.3 If the YubiKey is not detected

1. Re-seat it in the other USB port.
2. `sudo systemctl restart pcscd`
3. Try again.
4. If it still fails, the YubiKey is the problem — see
   `troubleshooting.md` §4.

## 5. Daily use

The operator workflow is documented in `operator-workflow.md`. This
section is the boot-and-mount sequence specific to the air-gap.

### 5.1 Boot and unlock

1. Power on.
2. Enter the LUKS passphrase.
3. Verify no network interfaces:

```bash
ip link show
```

Expected: only `lo`.

### 5.2 Mount the transport USB

1. Insert the LUKS-encrypted USB (from the transport machine).
2. Find the device:

```bash
lsblk
```

Identify the USB device (e.g., `/dev/sdb`) and its partition (e.g.,
`/dev/sdb1`).

3. Unlock it:

```bash
sudo cryptsetup luksOpen /dev/sdb1 transport
```

4. Mount read-only:

```bash
sudo mkdir -p /mnt/transport
sudo mount -o ro /dev/mapper/transport /mnt/transport
```

### 5.3 Insert YubiKey and verify

Insert the YubiKey. Then:

```bash
airgap signer list
```

Expected: the YubiKey entry.

### 5.4 Run the review

Per `operator-workflow.md`. The CLI will prompt for the YubiKey PIN
once per session.

### 5.5 Clean up

```bash
sudo umount /mnt/transport
sudo cryptsetup luksClose transport
```

Remove the USB. Remove the YubiKey. Power off when done.

✓ `sudo umount /mnt/transport` succeeds (if it fails, "target is
busy" — a process still has a file open; run `sudo lsof /mnt/transport`
to find it, then close it).
✓ `sudo cryptsetup luksClose transport` succeeds.
✓ `lsblk` no longer shows the USB mounted.

## 6. Tamper evidence

- Verify the chassis seal at the start of every session. Record the
  seal number in the chain-of-custody log.
- If the seal is broken or missing, **stop**. Follow
  `incident-response.md` §5.
- Re-seal after any hardware change (only in the provisioning phase).

## 7. Decommissioning

When the air-gap machine reaches end of life:

1. Remove all data:

```bash
sudo cryptsetup luksErase /dev/nvme0n1p3
sudo wipefs -a /dev/nvme0n1
```

2. Physically destroy the SSD (drill through the NAND chips, or
   shred).
3. Destroy the YubiKey per `key-ceremony.md` §6.
4. Remove tamper-evident seals and record destruction in the
   chain-of-custody log.
5. If the machine is being replaced, follow §1–§5 for the new one.

⚠️ **Do not sell, donate, or recycle the machine.** Destroy it.

## 8. Failure modes

| Symptom                                               | Likely cause                                                    | Fix                                                                |
| ----------------------------------------------------- | --------------------------------------------------------------- | ------------------------------------------------------------------ |
| `ip link show` shows `eth0`                           | Ethernet not physically unplugged                               | Re-open, unplug, re-seal                                           |
| `pcsc_scan` finds nothing                             | pcscd not running                                               | `sudo systemctl restart pcscd`                                     |
| `airgap signer list` returns nothing                  | YubiKey PIV not configured                                      | Key ceremony not run — see `key-ceremony.md`                       |
| `cryptsetup luksOpen` fails                           | Wrong passphrase, or USB corrupted                              | Try again; if repeated, USB is bad — see `incident-response.md` §3 |
| `airgap review` aborts with `PlaintextLengthMismatch` | Envelope corrupted in transfer                                  | Re-pull from intake; do not proceed with corrupt data              |
| Boot asks for LUKS passphrase twice                   | Normal on some hardware (one for `/`, one for swap if separate) | Enter twice                                                        |

## 9. Change log

| Date       | Change                       | By        |
| ---------- | ---------------------------- | --------- |
| 2026-12-02 | Initial draft (T1.7)         | Developer |
| —          | Updated after drill 1 (T6.4) | (pending) |
