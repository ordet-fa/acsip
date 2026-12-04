# GitHub setup

**Audience:** Lead maintainer
**Once per repo, at bootstrap.**

## 1. Prerequisites

```bash
gh --version          # install: https://cli.github.com/
gh auth status        # must be authenticated
```

If not authenticated: `gh auth login` (HTTPS, browser).

## 2. Choose visibility

See the trade-off table in the chat / plan. Pick one:

- `private` — matches the original plan. No Pages on free tier.
- `public` — publish now. Pages free. Use this if you accept that
  the repo is public before 1.0.

The script takes `VISIBILITY` from the environment.

## 3. Run the setup script

```bash
VISIBILITY=public bash scripts/github-setup.sh
```

Or `VISIBILITY=private` for the cautious path.

The script:

1. Verifies `gh` is authenticated and the working tree is clean.
2. Creates `NoH/acsip` (or your user namespace if NoH org does not
   yet exist — the script detects this and prompts).
3. Pushes `main` with upstream tracking.
4. Applies repo settings via `gh api`:
   - Default branch: `main`
   - Merge: rebase only (matches CONTRIBUTING: linear history, DCO
     signatures must survive)
   - Auto-delete head branches: on
   - Wiki: off
   - Projects: off
   - Discussions: on (SUPPORT.md points here)
   - Issues: on
   - Actions default token permissions: read-only
   - Allow Actions to create/approve PRs: off
5. Applies branch protection on `main` via `gh api`:
   - Require pull request before merging
   - Require 1 approving review
   - Dismiss stale reviews
   - Require review from Code Owners
   - Require status checks: `Preflight`, `CI Gate`
   - Require conversation resolution
   - Require signed commits
   - Require linear history
   - Do not allow bypass
6. Attempts to enable Pages via GitHub Actions workflow source:
   `gh api repos/{o}/{r}/pages -X POST -f build_type=workflow`
   If the plan does not permit Pages (private + free), prints a
   warning and continues. The docs workflow (`.github/workflows/docs.yml`)
   will skip the deploy job in that case — expected, not a bug.
7. Verifies the first CI run will trigger, and prints the URL.

## 4. First CI run — expected to fail

The first push triggers CI. It will fail at the `Preflight` job
with:

```
::error::Missing required files: pnpm-lock.yaml apps/stateless-intake-fastapi/uv.lock Cargo.lock packages/react-zero-knowledge-intake/package.json
::error::This repo is pre-scaffold. Run ticket T1.1 first.
```

**This is correct behavior.** The lockfiles and the first source
files are produced by T1.1. CI is designed to fail cleanly with a
pointer to the ticket until then.

Confirm the failure message is the one above. If it is any other
failure (YAML syntax error, missing action), stop and fix it —
that is a real problem, not the pre-scaffold gate.

## 5. After T1.1

When T1.1 lands the lockfiles, the next push to `main` will run the
full CI pipeline. Expect a green run except for any real issues.
From that point on, branch protection will require `CI Gate` to
pass.

## 6. If branch protection returns 403

On a **private free-tier repo**, some branch protection features
require a paid plan. `gh api` returns 403 with
`"Upgrade to GitHub Pro or make this repository public to enable
this feature."`

Options:

- Switch to `public` visibility (`gh repo edit --visibility public`).
- Upgrade to Pro.
- Apply what protections are available; document the gap in
  `HANDOFF.md §4`.

The setup script reports which protections succeeded and which
failed. Do not silently ignore a 403 — record it.

## 7. Adding the NoH org later (T7.4)

At 1.0, transfer the repo to the NoH organization:

```bash
gh repo transfer <owner>/acsip NoH
```

The script does not do this. It is a T7.4 step, done with the
maintainer team.

## 8. Verifying settings

Any time you want to check the current state:

```bash
gh repo view --json visibility,defaultBranchRef,hasIssuesEnabled,hasWikiEnabled,hasProjectsEnabled,hasDiscussionsEnabled
gh api repos/{owner}/{repo}/branches/main/protection | jq
gh api repos/{owner}/{repo}/actions/permissions/workflow | jq
```

Compare against the values the setup script set. If they drift,
re-run the relevant `gh api` calls.
