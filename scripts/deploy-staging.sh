#!/usr/bin/env bash
# Deploy the ACSIP staging environment.
#
# This script is a STUB. It is implemented at ticket T5.6.
#
# When implemented, it must:
#   - Read STAGING_HOST, STAGING_DOMAIN from .env.staging
#   - SSH to the host (port from STAGING_SSH_PORT)
#   - git pull (or rsync from local checkout; see T5.6 scope)
#   - docker compose -f compose/docker-compose.yml up -d --build
#   - Run alembic upgrade head (if the backend has migrations)
#   - Smoke test: curl https://$STAGING_DOMAIN/health, expect 200
#   - Smoke test: submit a synthetic envelope, verify .bin written
#   - Print the smoke test results
#
# Idempotent: running twice produces the same working state.
#
# Implementation is tracked at:
#   docs/tickets/phase-5/T5.6-example-deployments.md
#
# Related:
#   docs/guides/operator/deploy-walkthrough.md
#   docs/runbooks/airgap-workstation.md
#
# Bypass: do not bypass. If the script fails, the deployment is not
# verified. Fix the cause.

set -euo pipefail

cat >&2 <<'EOF'
scripts/deploy-staging.sh is not implemented yet.

It will be implemented at ticket T5.6:
  docs/tickets/phase-5/T5.6-example-deployments.md

Until then, deploy the staging environment manually using:
  docs/guides/operator/deploy-walkthrough.md

This stub fails loudly so CI or a hurried operator cannot mistake it
for a working deploy script.
EOF
exit 1
