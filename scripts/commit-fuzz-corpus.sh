#!/usr/bin/env bash
# Commit new fuzz corpus entries to the repo.
#
# This script is a STUB. It is implemented at ticket T6.3.
#
# When implemented, it must:
#   - Compare the nightly-fuzz working corpus against the committed
#     corpus (crates/*/fuzz/corpus/ and apps/stateless-intake-fastapi/fuzz/corpus/)
#   - Copy any new coverage-increasing entries into the committed corpus
#   - Create a branch and open a PR via gh CLI
#   - The PR description lists new files and their sizes
#   - Label the PR "fuzz-corpus" (not "security"; corpus growth is
#     routine, not a finding)
#
# A crash discovered by fuzzing is NOT committed by this script. Crashes
# are surfaced as workflow artifacts and trigger an issue with the
# "security" label. See .github/workflows/fuzz.yml.
#
# Implementation is tracked at:
#   docs/tickets/phase-6/T6.3-fuzz-corpus.md
#
# Background:
#   docs/adr/0008-no-audit-compensating-controls.md  (control #3)

set -euo pipefail

cat >&2 <<'EOF'
scripts/commit-fuzz-corpus.sh is not implemented yet.

It will be implemented at ticket T6.3:
  docs/tickets/phase-6/T6.3-fuzz-corpus.md

Until then, the nightly fuzz job (.github/workflows/fuzz.yml) uploads
crash artifacts and opens issues for any finding. Corpus growth is
not committed automatically — it is left to manual addition after
review, in the same PR that lands the fuzz target.

This stub fails loudly so it cannot be mistaken for a working
corpus-commit script.
EOF
exit 1

