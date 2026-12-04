#!/usr/bin/env bash
# Verify the scaffold is complete and correct.
#
# This script is the sanity check before T1.1. It proves that every
# file the plan references exists, counts match, modes are right,
# hooks are installed and working, and no forbidden files are present.
#
# It does NOT build or run the toolchains. That requires T1.1's
# lockfiles. See T1.1 acceptance criteria.
#
# Usage:
#   bash scripts/verify-scaffold.sh
#   bash scripts/verify-scaffold.sh --quiet   # only print failures
#
# Exit code: 0 if all checks pass, 1 if any fail.

set -uo pipefail

QUIET=0
if [ "${1:-}" = "--quiet" ]; then
    QUIET=1
fi

PASS=0
FAIL=0
FAILED_NAMES=()

ok() {
    PASS=$((PASS+1))
    if [ "$QUIET" -eq 0 ]; then
        printf 'PASS  %s\n' "$1"
    fi
}

bad() {
    FAIL=$((FAIL+1))
    FAILED_NAMES+=("$1")
    printf 'FAIL  %s\n' "$1"
    if [ -n "${2:-}" ]; then
        printf '      %s\n' "$2"
    fi
}

require_file() {
    if [ -f "$1" ]; then
        ok "file exists: $1"
    else
        bad "file missing: $1"
    fi
}

require_dir() {
    if [ -d "$1" ]; then
        ok "dir exists: $1"
    else
        bad "dir missing: $1"
    fi
}

check_count() {
    local label="$1" dir="$2" pattern="$3" expected="$4"
    local actual
    actual=$(find "$dir" -name "$pattern" -type f 2>/dev/null | wc -l | tr -d ' ')
    if [ "$actual" = "$expected" ]; then
        ok "$label: $actual (expected $expected)"
    else
        bad "$label: $actual (expected $expected)"
    fi
}

echo "======================================================================"
echo "NoH ACSIP - scaffold verification"
echo "======================================================================"
echo ""

# 1. Root directories
echo "== Directories =="
for d in packages apps infra docs scripts .github .github/workflows .github/ISSUE_TEMPLATE \
         docs/spec docs/spec/threat-model docs/adr docs/tickets docs/runbooks \
         docs/guides docs/guides/community docs/guides/operator \
         docs/modules docs/handoffs scripts/git-hooks; do
    require_dir "$d"
done
echo ""

# 2. Root files
echo "== Root files =="
for f in README.md CONTRIBUTING.md SECURITY.md GOVERNANCE.md \
         CODE_OF_CONDUCT.md MAINTAINERS.md SUPPORT.md CHANGELOG.md \
         LICENSE-NOTICE.md NOTICE.md HANDOFF.md prompt.md \
         Makefile turbo.json package.json pnpm-workspace.yaml \
         Cargo.toml rust-toolchain.toml tsconfig.base.json \
         .nvmrc .python-version .editorconfig .gitignore .dockerignore \
         .gitleaks.toml; do
    require_file "$f"
done
echo ""

# 3. ADRs
echo "== Architecture Decision Records =="
check_count "ADR count" "docs/adr" "0*.md" "18"
require_file "docs/adr/template.md"
if [ -f docs/adr/README.md ] || [ -f docs/adr/index.md ]; then
    ok "docs/adr/README.md or index.md present"
else
    bad "docs/adr/README.md or index.md missing"
fi
echo ""

# 4. Tickets
echo "== Tickets =="
check_count "ticket count" "docs/tickets" "T*.md" "52"
if [ -f docs/tickets/README.md ] || [ -f docs/tickets/index.md ]; then
    ok "docs/tickets/README.md or index.md present"
else
    bad "docs/tickets/README.md or index.md missing"
fi
echo ""

# 5. Spec
echo "== Specification =="
for f in acsip-v1.md bin-format.md crypto.md threat-model.md \
         audit-prep.md bounty-plan.md problem-solution.md index.md; do
    require_file "docs/spec/$f"
done
require_file "docs/spec/threat-model/iran.md"
require_file "docs/spec/threat-model/afghanistan.md"
echo ""

# 6. Runbooks
echo "== Runbooks =="
for f in airgap-workstation.md chain-of-custody.md key-ceremony.md \
         operator-onboarding.md red-team-checklist.md incident-response.md \
         disclosure.md operator-workflow.md troubleshooting.md \
         quick-reference.md verify-release.md github-setup.md index.md; do
    require_file "docs/runbooks/$f"
done
echo ""

# 7. Workflows
echo "== CI workflows =="
for f in ci.yml security.yml fuzz.yml docs.yml; do
    require_file ".github/workflows/$f"
done
echo ""

# 8. Issue templates
echo "== Issue templates =="
for f in config.yml bug_report.md feature_request.md security_adjacent.md; do
    require_file ".github/ISSUE_TEMPLATE/$f"
done
require_file ".github/PULL_REQUEST_TEMPLATE.md"
require_file ".github/CODEOWNERS"
echo ""

# 9. Module READMEs and docs pages
echo "== Modules =="
for f in packages/react-zero-knowledge-intake/README.md \
         packages/shared-types/README.md \
         apps/stateless-intake-fastapi/README.md \
         apps/airgap-review-cli/README.md \
         infra/hardened-intake-infra/README.md; do
    require_file "$f"
done
for f in react-zero-knowledge-intake stateless-intake-fastapi \
         airgap-review-cli hardened-intake-infra index; do
    require_file "docs/modules/$f.md"
done
echo ""

# 10. Guides
echo "== Guides =="
for f in index.md community/index.md community/submitter-guide.md \
         community/staying-safe-online.md community/translation.md \
         community/a11y-report.md operator/index.md \
         operator/training-curriculum.md operator/deploy-walkthrough.md; do
    require_file "docs/guides/$f"
done
echo ""

# 11. Scripts and modes
echo "== Scripts and modes =="
for f in scripts/git-hooks/prepare-commit-msg scripts/git-hooks/commit-msg \
         scripts/verify-kats.py scripts/deploy-staging.sh \
         scripts/teardown-staging.sh scripts/build-reproducible.sh \
         scripts/verify-reproducible.sh scripts/commit-fuzz-corpus.sh \
         scripts/gen-wg-client.sh scripts/context.sh \
         scripts/github-setup.sh scripts/verify-scaffold.sh; do
    if [ -f "$f" ]; then
        if [ -x "$f" ]; then
            ok "script present and executable: $f"
        else
            bad "script present but not executable: $f" "chmod +x $f"
        fi
    else
        bad "script missing: $f"
    fi
done

if git ls-files -s scripts/ 2>/dev/null | grep -q '^100755'; then
    BAD_MODES=$(git ls-files -s scripts/ | awk '$1 != "100755" && $1 != "100644" {print}')
    if [ -z "$BAD_MODES" ]; then
        ok "git index has only 100644/100755 modes in scripts/"
    else
        bad "git index has unexpected modes" "$BAD_MODES"
    fi
else
    bad "no executable bit recorded in git index for any script"
fi

NONEXEC=$(git ls-files -s scripts/ | awk '$1 == "100644" && ($4 ~ /\.(sh|py)$/ || $4 ~ /git-hooks\/(commit-msg|prepare-commit-msg)$/) {print $4}')
if [ -z "$NONEXEC" ]; then
    ok "all scripts have executable bit in git index"
else
    bad "scripts missing exec bit in git index: $NONEXEC"
fi
echo ""

# 12. Git hooks installed
echo "== Git hooks =="
HOOKSPATH=$(git config --get core.hooksPath 2>/dev/null || echo "")
if [ "$HOOKSPATH" = "scripts/git-hooks" ]; then
    ok "core.hooksPath = scripts/git-hooks"
else
    bad "core.hooksPath is '${HOOKSPATH:-unset}' (expected scripts/git-hooks)" \
        "git config core.hooksPath scripts/git-hooks"
fi

TMPMSG=$(mktemp)
echo "random bad message without prefix" > "$TMPMSG"
if scripts/git-hooks/commit-msg "$TMPMSG" >/dev/null 2>&1; then
    bad "commit-msg accepts a message with no prefix (should reject)"
else
    ok "commit-msg rejects a message with no prefix"
fi
rm -f "$TMPMSG"

TMPMSG=$(mktemp)
printf 'T1.1: scaffold hybrid monorepo\n\nBody line.\n\nSigned-off-by: Test <test@example.com>\n' > "$TMPMSG"
if scripts/git-hooks/commit-msg "$TMPMSG" >/dev/null 2>&1; then
    ok "commit-msg accepts a well-formed message"
else
    bad "commit-msg rejects a well-formed message (should accept)"
fi
rm -f "$TMPMSG"
echo ""

# 13. Forbidden files
echo "== Forbidden files =="
ENV_HITS=$(find . -name '.env' -not -path './node_modules/*' -not -path './.git/*' 2>/dev/null)
if [ -n "$ENV_HITS" ]; then
    bad ".env file present (should not be committed): $ENV_HITS"
else
    ok "no .env file in tree"
fi

PEM_HITS=$(find . -type f -name '*.pem' -not -path './node_modules/*' -not -path './.git/*' -not -path '*/test/*' -not -path '*/tests/*' -not -path '*/fixtures/*' 2>/dev/null)
KEY_HITS=$(find . -type f -name '*.key' -not -path './node_modules/*' -not -path './.git/*' -not -path '*/test/*' -not -path '*/tests/*' -not -path '*/fixtures/*' 2>/dev/null)
if [ -n "$PEM_HITS" ] || [ -n "$KEY_HITS" ]; then
    bad "private key or PEM outside test fixtures"
else
    ok "no private keys outside test fixtures"
fi

BIN_HITS=$(find . -type f -name '*.bin' -not -path './node_modules/*' -not -path './.git/*' -not -path '*/test/*' -not -path '*/tests/*' 2>/dev/null)
if [ -n "$BIN_HITS" ]; then
    bad ".bin envelope outside test fixtures (real submission data?)"
else
    ok "no .bin envelopes outside test fixtures"
fi
echo ""

# 14. PII smoke test
echo "== PII smoke test =="
if grep -rq '09120000000' docs/ tests/ 2>/dev/null || grep -rq 'نام ساختگی' docs/ tests/ 2>/dev/null; then
    ok "synthetic PII markers used in test-like content (expected)"
else
    ok "no synthetic PII markers yet (T2.3 adds them)"
fi
echo ""

# 15. Lockfiles - expected absent before T1.1
echo "== Lockfiles (expected absent before T1.1) =="
for f in pnpm-lock.yaml apps/stateless-intake-fastapi/uv.lock Cargo.lock; do
    if [ -f "$f" ]; then
        ok "lockfile present: $f (T1.1 has run)"
    else
        ok "lockfile absent: $f (expected; T1.1 produces it)"
    fi
done
echo ""

# 16. gitleaks (optional)
echo "== gitleaks (optional) =="
if command -v gitleaks >/dev/null 2>&1; then
    if gitleaks detect --no-git --redact --quiet 2>/dev/null; then
        ok "gitleaks: clean"
    else
        bad "gitleaks: findings present"
    fi
else
    ok "gitleaks not installed (skipped)"
fi
echo ""

# Summary
echo "======================================================================"
printf 'Results: %d passed, %d failed\n' "$PASS" "$FAIL"
if [ "$FAIL" -gt 0 ]; then
    echo ""
    echo "Failures:"
    for n in "${FAILED_NAMES[@]}"; do
        printf '  - %s\n' "$n"
    done
    echo "======================================================================"
    exit 1
fi
echo "======================================================================"
echo "Scaffold is complete. Ready for T1.1."
exit 0
