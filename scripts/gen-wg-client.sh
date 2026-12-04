#!/usr/bin/env bash
# Generate a WireGuard client configuration for an operator.
#
# This script is a STUB. It is implemented at ticket T5.4.
#
# When implemented, it must:
#   - Take one argument: the operator's name (used as the peer comment
#     and the config filename; not the operator's real name — use
#     their initials code)
#   - Load the WireGuard server config from /etc/wireguard/wg0.conf
#   - Generate a fresh peer keypair via wg genkey | wg pubkey
#   - Append the peer to wg0.conf with a unique AllowedIPs (10.66.0.X/32)
#   - Write a client config to stdout (never to a file on the server)
#   - Reload wg0 with wg syncconf (not wg-quick down/up — that would
#     interrupt existing sessions)
#   - Print instructions for the operator to install it
#
# The operator must receive the config over a pre-agreed secure
# channel, not email. The script prints this warning.
#
# Implementation is tracked at:
#   docs/tickets/phase-5/T5.4-wireguard-overlay.md
#
# Background:
#   docs/adr/0006-air-gap-operator-workflow.md

set -euo pipefail

if [ "$#" -ne 1 ]; then
    cat >&2 <<'EOF'
Usage: gen-wg-client.sh <operator-initials>

The operator-initials is the log code (e.g., "AB"), not the operator's
real name. See docs/runbooks/chain-of-custody.md.

This script is a stub (T5.4). It will fail loudly until implemented.
EOF
    exit 2
fi

cat >&2 <<'EOF'
scripts/gen-wg-client.sh is not implemented yet.

It will be implemented at ticket T5.4:
  docs/tickets/phase-5/T5.4-wireguard-overlay.md

Until then, generate the client config manually:
  1. On the host: wg genkey | tee client.key | wg pubkey > client.pub
  2. Append to /etc/wireguard/wg0.conf a [Peer] section with the
     client's public key and a unique AllowedIPs (10.66.0.X/32)
  3. Run: sudo wg syncconf wg0 <(wg-quick strip wg0)
  4. Write the client config by hand and deliver it to the operator
     over a pre-agreed secure channel (not email).

This stub fails loudly so an operator cannot mistake it for a working
config generator.
EOF
exit 1
