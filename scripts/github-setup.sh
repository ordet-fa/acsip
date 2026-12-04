#!/usr/bin/env bash
# Create the GitHub repo and apply settings.
#
# Usage:
#   VISIBILITY=public  bash scripts/github-setup.sh
#   VISIBILITY=private bash scripts/github-setup.sh
#
# See docs/runbooks/github-setup.md for what this does and why.

set -euo pipefail

VISIBILITY="${VISIBILITY:-}"
REPO_NAME="${REPO_NAME:-acsip}"
OWNER="${OWNER:-}"

# ---------------------------------------------------------------- preflight

if ! command -v gh >/dev/null 2>&1; then
    echo "ERROR: gh CLI not installed. https://cli.github.com/" >&2
    exit 1
fi

if ! gh auth status >/dev/null 2>&1; then
    echo "ERROR: gh not authenticated. Run: gh auth login" >&2
    exit 1
fi

case "$VISIBILITY" in
    public|private) ;;
    "")
        echo "ERROR: set VISIBILITY=public or VISIBILITY=private" >&2
        exit 1
        ;;
    *)
        echo "ERROR: VISIBILITY must be 'public' or 'private', got '$VISIBILITY'" >&2
        exit 1
        ;;
esac

if [ -n "$(git status --porcelain)" ]; then
    echo "ERROR: working tree is not clean. Commit or stash first." >&2
    git status --short >&2
    exit 1
fi

if ! git log -1 >/dev/null 2>&1; then
    echo "ERROR: no commits on this branch. Commit the scaffold first." >&2
    exit 1
fi

# ------------------------------------------------------------------ detect owner

if [ -z "$OWNER" ]; then
    # Prefer NoH org if it exists and we are a member; else use the
    # authenticated user.
    if gh api user/orgs --jq '.[].login' 2>/dev/null | grep -qx 'NoH'; then
        OWNER="NoH"
        echo "Using existing NoH organization."
    else
        OWNER="$(gh api user --jq .login)"
        echo "NoH org not found; using personal account: $OWNER"
        echo "  (The repo can be transferred to NoH later — see runbook §7.)"
    fi
fi

FULL_REPO="$OWNER/$REPO_NAME"
echo "Target repo: $FULL_REPO ($VISIBILITY)"
echo ""

# --------------------------------------------------------------- create repo

if gh repo view "$FULL_REPO" >/dev/null 2>&1; then
    echo "Repo already exists: $FULL_REPO"
    echo "Skipping creation. Will apply settings."
else
    echo "Creating repo..."
    gh repo create "$FULL_REPO" \
        --"$VISIBILITY" \
        --source=. \
        --remote=origin \
        --description="Anonymous Citizen & Stateless Ingestion Protocol — NoH" \
        --disable-wiki \
        --push
fi

# Ensure origin is set
if ! git remote get-url origin >/dev/null 2>&1; then
    git remote add origin "https://github.com/$FULL_REPO.git"
fi

# Ensure main is pushed
git push -u origin main || true

# -------------------------------------------------------- repo-level settings

echo ""
echo "Applying repo settings..."

# Merge strategy: rebase only (linear history, DCO survives)
gh api -X PATCH "repos/$FULL_REPO" \
    -F allow_squash_merge=false \
    -F allow_merge_commit=false \
    -F allow_rebase_merge=true \
    -F delete_branch_on_merge=true \
    -F has_wiki=false \
    -F has_projects=false \
    -F has_discussions=true \
    -F has_issues=true \
    >/dev/null

# Default Actions token: read-only; do not allow PR creation
gh api -X PUT "repos/$FULL_REPO/actions/permissions/workflow" \
    -f default_workflow_permissions=read \
    -F can_approve_pull_request_reviews=false \
    >/dev/null

echo "  ✓ merge strategy (rebase only)"
echo "  ✓ auto-delete head branches"
echo "  ✓ wiki/projects off, discussions/issues on"
echo "  ✓ Actions default token read-only"

# --------------------------------------------------- branch protection

echo ""
echo "Applying branch protection on main..."

BRANCH_PROTECTION=$(cat <<'JSON'
{
  "required_status_checks": {
    "strict": true,
    "contexts": ["Preflight", "CI Gate"]
  },
  "enforce_admins": true,
  "required_pull_request_reviews": {
    "dismiss_stale_reviews": true,
    "require_code_owner_reviews": true,
    "required_approving_review_count": 1
  },
  "restrictions": null,
  "required_linear_history": true,
  "allow_force_pushes": false,
  "allow_deletions": false,
  "required_conversation_resolution": true
}
JSON
)

if echo "$BRANCH_PROTECTION" | gh api -X PUT "repos/$FULL_REPO/branches/main/protection" --input - >/dev/null 2>/tmp/bp.err; then
    echo "  ✓ branch protection applied"
else
    if grep -q "Upgrade to GitHub Pro\|make this repository public" /tmp/bp.err; then
        echo "  ⚠ branch protection requires Pro or public repo"
        echo "    → see docs/runbooks/github-setup.md §6"
    else
        echo "  ✗ branch protection failed:"
        cat /tmp/bp.err
    fi
fi
rm -f /tmp/bp.err

# Signed commits are a separate endpoint
gh api -X POST "repos/$FULL_REPO/branches/main/protection/required_signatures" >/dev/null 2>&1 \
    && echo "  ✓ signed commits required" \
    || echo "  ⚠ signed commits requirement skipped (requires Pro or public)"

# ---------------------------------------------------------------- pages

echo ""
echo "Configuring GitHub Pages (Actions source)..."

if gh api -X POST "repos/$FULL_REPO/pages" -f build_type=workflow >/dev/null 2>/tmp/pages.err; then
    echo "  ✓ Pages enabled (GitHub Actions source)"
else
    if grep -q "Upgrade to GitHub Pro\|make this repository public" /tmp/pages.err; then
        echo "  ⚠ Pages requires Pro or public repo on free tier"
        echo "    Docs build still runs in CI; deploy step will be skipped"
    else
        echo "  ✗ Pages setup failed:"
        cat /tmp/pages.err
    fi
fi
rm -f /tmp/pages.err

# ------------------------------------------------------------ done

echo ""
echo "================================================================"
echo "Setup complete."
echo "Repo:     https://github.com/$FULL_REPO"
echo "Actions:  https://github.com/$FULL_REPO/actions"
echo ""
echo "Next: the first CI run will fail at Preflight with"
echo "  \"Missing required files ... Run ticket T1.1 first\""
echo "That is expected. See docs/runbooks/github-setup.md §4."
echo "================================================================"
