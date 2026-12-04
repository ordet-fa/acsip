# Module: react-zero-knowledge-intake

> Client-side zero-knowledge submission components for React and
> Next.js. MIT licensed.

## At a glance

|                       |                                                                                                                        |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| **Language**          | TypeScript                                                                                                             |
| **License**           | MIT                                                                                                                    |
| **Distribution**      | npm (`react-zero-knowledge-intake`)                                                                                    |
| **Primary consumers** | Web developers embedding secure submission into existing sites                                                         |
| **Ticket**            | [T2.1](../tickets/phase-2/T2.1-package-scaffold.md)–[T2.8](../tickets/phase-2/T2.8-rtl-localization-baseline.md) |

## What it provides

The browser half of the ACSIP pipeline:

1. **Metadata scrubbing** — Canvas/OffscreenCanvas re-encode that
   strips EXIF, XMP, IPTC, and GPS from images.
2. **Hybrid encryption** — X25519 + XChaCha20-Poly1305 via
   `libsodium-wrappers`, producing a `.bin` envelope per
   [ADR-0002](../adr/0002-bin-envelope-format.md).
3. **Panic button** — in-memory key zeroization, history replacement,
   navigation to a neutral URL. Per
   [ADR-0010](../adr/0010-client-key-material.md).
4. **RTL and low-literacy baseline** — Vazirmatn font,
   `dir="rtl"` for `fa`/`prs`, Persian digits via
   `Intl.NumberFormat`. Per
   [ADR-0015](../adr/0015-rtl-low-literacy-ux.md).

## What it deliberately omits

- **No accounts.** No registration, no email, no phone verification.
- **No CAPTCHA.** No anti-bot challenge that could harvest user data.
- **No persistent state.** No `localStorage`, cookies, or IndexedDB.
- **No third-party scripts.** No CDN, no analytics, no telemetry.
- **No audio/video metadata scrubbing** in v1.0. Documented limitation.

## Security properties

Every submission:

- Uses a fresh `K_sym` and nonce.
- Zeroizes `K_sym` and the ephemeral scalar after envelope assembly.
- Verifies the operator's public key against the embedded trust
  anchor before encryption.

An unverified key is rejected with a user-visible error. The client
does **not** fall back to an unverified key.

## Constraints

- **Not audited.** ADR-0008 documents the compensating controls.
- **Client-side trust.** The served JavaScript bundle can be
  substituted by an attacker who controls the origin. Mitigated by
  SRI, CSP, and reproducible builds (ADR-0017, ADR-0018), not
  eliminated.
- **No recovery.** If the browser closes mid-submission, the
  submission is lost. This is intentional.

## Getting started

See the [package README](https://github.com/ordet-fa/acsip/blob/main/packages/react-zero-knowledge-intake/README.md).

## Related

- [Spec: ACSIP v1](../spec/acsip-v1.md)
- [Spec: `.bin` format](../spec/bin-format.md)
- [Spec: crypto construction](../spec/crypto.md)
- [ADR-0003: hybrid crypto](../adr/0003-crypto-construction.md)
- [ADR-0010: client key handling](../adr/0010-client-key-material.md)
- [ADR-0015: RTL and low-literacy UX](../adr/0015-rtl-low-literacy-ux.md)
