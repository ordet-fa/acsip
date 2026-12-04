#!/usr/bin/env bash
# Emit context for a new chat session.
#
# See prompt.md for how to use. The output of this script is what the
# human pastes to the assistant to re-orient it.

set -euo pipefail

emit() {
    local f="$1"
    echo ""
    echo "================================================================"
    echo "=== FILE: $f"
    echo "================================================================"
    if [ -f "$f" ]; then
        cat "$f"
    else
        echo "MISSING ON DISK: $f"
    fi
}

echo "=== ACSIP CONTEXT SNAPSHOT ==="
echo "Generated:  $(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "Branch:     $(git branch --show-current 2>/dev/null || echo 'not a git repo')"
echo "Last commit: $(git log -1 --format='%h %s (%ad)' --date=short 2>/dev/null || echo 'no commits')"
echo "Dirty:      $([ -z "$(git status --porcelain 2>/dev/null)" ] && echo 'no' || echo 'yes')"
echo ""

emit HANDOFF.md
emit docs/tickets/README.md
emit docs/adr/README.md

echo ""
echo "================================================================"
echo "=== TICKET FILES (all phases)"
echo "================================================================"
find docs/tickets -name 'T*.md' -type f 2>/dev/null | sort || echo "MISSING: docs/tickets/"

echo ""
echo "================================================================"
echo "=== REPO TREE (tracked files, depth <= 3)"
echo "================================================================"
git ls-files 2>/dev/null | awk -F/ 'NF<=3' | sort || echo "MISSING: no tracked files"

echo ""
echo "=== END OF CONTEXT ==="
