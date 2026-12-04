# react-zero-knowledge-intake

Client-side zero-knowledge submission components for React and Next.js.

[![npm](https://img.shields.io/npm/v/react-zero-knowledge-intake.svg)](https://www.npmjs.com/package/react-zero-knowledge-intake)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> Part of [NoH ACSIP](../../README.md). **Not audited.** See
> [ADR-0008](../../docs/adr/0008-no-audit-compensating-controls.md).

## What this is

A React package that abstracts the ACSIP client-side pipeline into
standard UI hooks and components:

- **Hybrid encryption** in the browser (X25519 + XChaCha20-Poly1305
  via `libsodium-wrappers`) per
  [ADR-0003](../../docs/adr/0003-hybrid-crypto-construction.md).
- **Metadata scrubbing** for images (EXIF, XMP, IPTC, GPS) via
  HTML5 Canvas.
- **Panic button** and session purge for emergency exits.
- **Zero persistence** — no `localStorage`, cookies, or IndexedDB
  (per [ADR-0010](../../docs/adr/0010-client-key-material.md)).
- **RTL and low-literacy UX** baseline (per
  [ADR-0015](../../docs/adr/0015-rtl-low-literacy-ux.md)).

The output is a `.bin` envelope per
[`docs/spec/bin-format.md`](../../docs/spec/bin-format.md), consumable
by [`stateless-intake-fastapi`](../../apps/stateless-intake-fastapi/) and
[`airgap-review-cli`](../../apps/airgap-review-cli/).

## Install

```bash
pnpm add react-zero-knowledge-intake
```

Peer dependencies: `react >= 18`, `react-dom >= 18`.

## Quickstart

```tsx
import {
  useZeroKnowledgeUpload,
  MetadataScrubber,
  PanicButton,
} from "react-zero-knowledge-intake";

function SubmissionForm() {
  const { submit, isSubmitting, error } = useZeroKnowledgeUpload({
    intakeUrl: "https://example.org/api/v1/intake",
    recipientPublicKey: OPERATOR_PUBLIC_KEY, // 32-byte Uint8Array
  });

  async function handleFile(file: File) {
    const scrubbed = await MetadataScrubber.scrubImage(file);
    await submit(scrubbed);
  }

  return (
    <>
      <input
        type="file"
        accept="image/*"
        onChange={(e) => e.target.files?.[0] && handleFile(e.target.files[0])}
      />
      {isSubmitting && <p>Submitting…</p>}
      {error && <p role="alert">{error.message}</p>}
      <PanicButton neutralUrl="https://weather.example" />
    </>
  );
}
```

## API

### `useZeroKnowledgeUpload(options)`

| Option               | Type                      | Required    | Default                   |
| -------------------- | ------------------------- | ----------- | ------------------------- |
| `intakeUrl`          | `string`                  | yes         | —                         |
| `recipientPublicKey` | `Uint8Array`              | yes         | —                         |
| `operatorSigningKey` | `Uint8Array`              | recommended | — (verifies trust anchor) |
| `onProgress`         | `(bytes: number) => void` | no          | —                         |

Returns:

| Field          | Type                                     |
| -------------- | ---------------------------------------- |
| `submit`       | `(payload: Uint8Array) => Promise<void>` |
| `isSubmitting` | `boolean`                                |
| `error`        | `Error \| null`                          |

### `<MetadataScrubber />`

Props:

| Prop         | Type                                                 |
| ------------ | ---------------------------------------------------- |
| `onScrubbed` | `(bytes: Uint8Array, mime: string) => void`          |
| `accept`     | `string` (default `image/jpeg,image/png,image/webp`) |

Or use the static helper: `MetadataScrubber.scrubImage(file: File): Promise<Uint8Array>`.

### `<PanicButton />`

Props:

| Prop             | Type      | Default          |
| ---------------- | --------- | ---------------- |
| `neutralUrl`     | `string`  | — (required)     |
| `enableKeyboard` | `boolean` | `false`          |
| `label`          | `string`  | localized "Exit" |

### `useSessionPurge()`

Returns `{ purge: () => void }`. Registers cleanup with the package's
purge registry. Called by `<PanicButton />`.

### `useIntl()`

Returns `{ locale, setLocale, t }`. Backed by the three JSON bundles
in `src/locales/`. RTL is set automatically for `fa` and `prs`.

## What this package does NOT do

- **No account system.** No identifiers, no sessions (per ADR-0004).
- **No local persistence.** Nothing survives a page reload.
- **No Tor integration.** Submitters may use Tor; the package does
  not require or detect it.
- **No audio/video metadata scrubbing.** `MediaRecorder` output is
  typically free of device metadata; other sources may not be. See
  `docs/spec/acsip-v1.md` §9 limitation 6.
- **No server-side receipt.** `submit()` resolves on HTTP 200; there
  is no retrieval endpoint (per ADR-0013).

## Security

- Every `K_sym` is freshly random per submission.
- `K_sym` and the ephemeral scalar are zeroized after assembly
  (best-effort in JS; see ADR-0010).
- The recipient public key is verified against the operator's signing
  key before use. An unverified key is rejected.
- The package ships **no telemetry**, **no analytics**, and **no CDN
  references**. Fonts (Vazirmatn, OFL-1.1) are bundled and self-hosted.

To report a vulnerability, see [SECURITY.md](../../SECURITY.md).
**Do not open a public issue.**

## Testing

The package includes KAT tests that verify byte-for-byte agreement
with the spec fixtures:

```bash
pnpm test
```

KAT files live in [`docs/spec/test-vectors/`](../../docs/spec/test-vectors/).
A KAT failure is a spec drift, not a bug fix.

## License

MIT. See [LICENSE](LICENSE) and
[`LICENSE-NOTICE.md`](../../LICENSE-NOTICE.md).
