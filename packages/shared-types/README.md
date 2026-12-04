# @noh/acsip-shared-types

TypeScript types and constants for the ACSIP `.bin` envelope format.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

> Part of [NoH ACSIP](../../README.md). This package contains **no
> cryptographic logic** — types and constants only.

## What this is

A small, dependency-free package that exports:

- **TypeScript types** for the envelope structure per
  [`docs/spec/bin-format.md`](../../docs/spec/bin-format.md).
- **Constants** shared by client, backend (via OpenAPI), and any
  future consumer: magic bytes, version, header size, field offsets,
  `MAX_PAYLOAD` default.
- **Helpers** for byte-offset arithmetic and validation-error
  taxonomy. No crypto.

## Install

```bash
pnpm add @noh/acsip-shared-types
```

## Usage

```ts
import {
  MAGIC,
  VERSION,
  HEADER_SIZE,
  MAX_PAYLOAD_DEFAULT,
  type EnvelopeHeader,
  type ParseError,
  ParseErrorKind,
} from "@noh/acsip-shared-types";

function validateHeader(bytes: Uint8Array): EnvelopeHeader | ParseError {
  if (bytes.length < HEADER_SIZE) {
    return {
      kind: ParseErrorKind.Truncated,
      need: HEADER_SIZE,
      got: bytes.length,
    };
  }
  // ...
}
```

## Design notes

- **No dependencies.** This package must be consumable by the React
  client bundle without adding weight.
- **No crypto.** It defines the shape, not the operations. The crypto
  lives in `react-zero-knowledge-intake` and `airgap-review-cli`.
- **Versioned with the spec.** A breaking change to the envelope
  requires a major version bump here and a format-version bump in
  `bin-format.md`.

## License

MIT. See [LICENSE](LICENSE).
