# Verify a Signed Release

**Audience:** Operator, researcher, or anyone running `airgap-cli`
**Source:** T4.6, ADR-0018
**Purpose:** Verify that a downloaded release artifact matches the
source and was signed by a NoH maintainer.

## 1. What you need

- The release artifacts from the NoH GitHub releases page:
  - `airgap-cli-linux-x86_64` (or your platform)
  - `airgap-cli-linux-x86_64.sig` (cosign signature)
  - `airgap-cli-linux-x86_64.minisig` (minisign signature)
  - `SHA256SUMS`
  - `SHA256SUMS.minisig`
  - `sbom.cdx.json`
- `cosign` (Sigstore CLI)
- `minisign` (or `rsign` compatible)
- The NoH maintainer minisign public key (embedded in this doc and in
  `docs/spec/trust-keys.md`)

## 2. Step 1 — Verify the SHA-256

```bash
sha256sum -c SHA256SUMS --ignore-missing
```

Expected: `airgap-cli-linux-x86_64: OK` for your platform.

If this fails, the download is corrupt. Re-download.

## 3. Step 2 — Verify the cosign signature

```bash
cosign verify-blob \
    --signature airgap-cli-linux-x86_64.sig \
    --key https://github.com/ordet-fa/acsip/raw/main/trust/cosign.pub \
    airgap-cli-linux-x86_64
```

Expected: `Verified OK`.

The signature is keyless (Sigstore). `cosign` will also check the
Rekor transparency log. If the artifact is not in Rekor, the
verification fails.

## 4. Step 3 — Verify the minisign signature

Minisign is offline-friendly, for operators who verify on the
air-gap.

```bash
minisign -Vm airgap-cli-linux-x86_64 -p /path/to/noh-minisign.pub
```

Where `/path/to/noh-minisign.pub` is the NoH maintainer's public
key. It is committed to `docs/spec/trust-keys.md` and also printed
below.

Expected: `Signature and comment signature verified`.

Trust key (minisign format):

```
untrusted comment: minisign public key: NoH ACSIP release signing
RWQ...<base64>
```

⚠️ **Do not trust the key from the same network as the download.** If
you are on the air-gap, the key is pre-staged (see
`airgap-workstation.md` §2.3).

## 5. Step 4 — Verify reproducibility (optional but recommended)

If you want to verify the binary was built from the published
source:

1. Download the source tarball for the release.
2. Build using the Dockerfile in `crates/airgap-cli/`:

```bash
docker run --rm -v "$PWD:/src" -w /src \
    rust:1.83-slim-bookworm \
    cargo build --locked --release --offline
```

3. Compare the resulting binary hash to the downloaded one.

If they match, the binary is what the source says it is.

## 6. Step 5 — Verify the SBOM

```bash
cosign verify-blob \
    --signature sbom.cdx.json.sig \
    --key https://github.com/ordet-fa/acsip/raw/main/trust/cosign.pub \
    sbom.cdx.json
```

Then review the SBOM for any unexpected dependencies (particularly
crypto-adjacent ones).

## 7. Failure modes

| Symptom                       | Meaning                                              | Action                                             |
| ----------------------------- | ---------------------------------------------------- | -------------------------------------------------- |
| SHA-256 mismatch              | Download corrupt or tampered                         | Re-download. If it happens twice, stop and report. |
| cosign verify fails           | Signature invalid or Rekor entry missing             | Do not run the binary. Report to `security@noh`.   |
| minisign verify fails         | Same                                                 | Do not run. Report.                                |
| Reproducibility build differs | Binary was built from different source than released | Do not run. Report.                                |
| SBOM missing or unsigned      | Release incomplete                                   | Re-download. If still missing, report.             |

## 8. Sign-off

After successful verification, record in the chain-of-custody log
or in your notes:

```
Verified release: airgap-cli v1.0.0
Date: YYYY-MM-DD
Verifier: <initials>
SHA-256: <hex>
Signatures verified: cosign OK, minisign OK
Reproducibility: verified | not attempted
```
