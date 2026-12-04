#!/usr/bin/env bash
# Tear down the ACSIP staging environment.
#
# This script is a STUB. It is implemented at ticket T5.6.
#
# When implemented, it must:
#   - Confirm with the operator (interactive prompt; requires typing
#     the staging domain to confirm)
#   - SSH to the host
#   - docker compose -f compose/docker-compose.yml down
#   - Remove the LUKS volume (require explicit confirmation)
#   - Revoke WireGuard peers except the maintainer's break-glass peer
#   - Print the residual state (what was NOT removed)
#
# It must NOT:
#   - Destroy the LUKS volume without explicit confirmation.
#   - Remove the host's SSH access (break-glass).
#   - Delete DNS records (leave to the operator).
#
# Implementation is tracked at:
#   docs/tickets/phase-5/T5.6-example-deployments.md

set -euo pipefail

cat >&2 <<'EOF'
scripts/teardown-staging.sh is not implemented yet.

It will be implemented at ticket T5.6:
  docs/tickets/phase-5/T5.6-example-deployments.md

Until then, tear down the staging environment manually using:
  docker compose down
  (and destroy the LUKS volume by hand, with a witness)

This stub fails loudly so a hurried operator cannot mistake it for a
working teardown.
EOF
exit 1
