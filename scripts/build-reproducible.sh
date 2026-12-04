#!/usr/bin/env bash
# Build the airgap-cli release binary reproducibly.
#
# This script is a STUB. It is implemented at ticket T4.6.
#
# When implemented, it must:
#   - Build in a pinned Docker image (rust:1.83-slim-bookworm)
#   - Use --locked --offline with a pre-fetched cargo cache
#   - Set deterministic RUSTFLAGS: -C debuginfo=0 -C strip=symbols
#   - Produce the binary at dist/airgap-cli-<target>-<version>
#   - Emit SHA256 of the binary to dist/SHA256SUMS
#   - Print the source tarball hash too, so the verifier can compare
#
# The CI reproducibility check runs this script twice, from a fresh
# cache, and diffs the resulting binaries. See .github/workflows/release.yml.
#
# Implementation is tracked at:
#   docs/tickets/phase-4/T4.6-reproducible-signing.md
#
# Background:
#   docs/adr/0018-reproducible-builds-cli.md
#   docs/runbooks/verify-release.md

set -euo pipefail

cat >&2 <<'EOF'
scripts/build-reproducible.sh is not implemented yet.

It will be implemented at ticket T4.6:
  docs/tickets/phase-4/T4.6-reproducible-signing.md

Until then, use:
  cargo build --release --locked

To verify a release, see:
  docs/runbooks/verify-release.md

This stub fails loudly so a release pipeline cannot mistake it for a
working reproducible build.
EOF
exit 1
