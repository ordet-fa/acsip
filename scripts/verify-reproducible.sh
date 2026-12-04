#!/usr/bin/env bash
# Verify that the airgap-cli release binary is reproducible.
#
# This script is a STUB. It is implemented at ticket T4.6.
#
# When implemented, it must:
#   - Take two paths: published binary, fresh build
#   - Compare SHA256
#   - On mismatch, print the binary diff offsets (helps debug which
#     crate or flag introduced non-determinism)
#   - Return exit code 0 if identical, 1 if not
#
# Used by CI (.github/workflows/release.yml) and by operators who
# want to verify a download before running it (per
# docs/runbooks/verify-release.md §5).
#
# Implementation is tracked at:
#   docs/tickets/phase-4/T4.6-reproducible-signing.md
#
# Background:
#   docs/adr/0018-reproducible-builds-cli.md

set -euo pipefail

cat >&2 <<'EOF'
scripts/verify-reproducible.sh is not implemented yet.

It will be implemented at ticket T4.6:
  docs/tickets/phase-4/T4.6-reproducible-signing.md

Until then, to verify a release:
  docs/runbooks/verify-release.md

This stub fails loudly so an operator cannot mistake it for a working
verifier.
EOF
exit 1
