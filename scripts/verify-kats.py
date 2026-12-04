#!/usr/bin/env python3
"""Verify known-answer test vectors for the ACSIP .bin envelope.

This script is a STUB. It is implemented at ticket T1.2.

When implemented, it must:
  1. Load every JSON file in docs/spec/test-vectors/.
  2. For each KAT, reconstruct the envelope from ephemeral_sk_hex,
     recipient_pk_hex, and plaintext_hex using PyNaCl.
  3. Compare byte-for-byte to the KAT's envelope_hex.
  4. Return exit code 0 if all match, 1 if any mismatch.
  5. Print a per-byte-offset diff on mismatch (helps debug where
     the client and the spec diverge).

This script is the independent check that the spec and libsodium
agree. It is run in CI. A failure here is a spec drift, not a bug
fix — coordinate with the crypto reviewer.

Implementation is tracked at:
  docs/tickets/phase-1/T1.2-bin-envelope-spec-kats.md

For background:
  docs/spec/bin-format.md  (normative)
  docs/spec/crypto.md      (normative)
"""

import sys

STUB_MESSAGE = """\
scripts/verify-kats.py is not implemented yet.

It will be implemented at ticket T1.2:
  docs/tickets/phase-1/T1.2-bin-envelope-spec-kats.md

Until then, this script fails loudly so it cannot be mistaken for a
working verifier. The KAT fixtures in docs/spec/test-vectors/ do not
exist yet either — T1.2 produces both the fixtures and this verifier.
"""

def main() -> int:
    print(STUB_MESSAGE, file=sys.stderr)
    return 1


if __name__ == "__main__":
    sys.exit(main())
