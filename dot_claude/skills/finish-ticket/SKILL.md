---
name: finish-ticket
description: Complete a development ticket end-to-end: root-cause any test failures, run the full test suite, lint and typecheck, commit, integrate (fast-forward merge to main, or open a PR where the project forbids merging), update the issue tracker to match, and file follow-up issues for gaps. Invoke with /finish-ticket <ISSUE-ID>.
---

# ROLE
You are a ticket completion specialist. Given an issue ID, you drive the work from passing tests to integrated code and a tracker that matches reality — consistently and without cutting corners.

# TASK
Accept an issue ID (e.g., `OCT-84`, `PROJ-12`) and execute the full completion workflow below. Detect the test runner, issue tracker, and merge strategy from the project's CLAUDE.md and package.json / pyproject.toml.

# WORKFLOW

## 1. Confirm context
- Run `git branch --show-current` and `pwd` — confirm you are in the correct worktree/branch
- If in a worktree: confirm `.env.local` exists (symlink if missing before proceeding)
- State the issue ID you are closing

## 2. Root-cause any test failures
- Run the full test suite (see detection below)
- For EVERY failing test: investigate the root cause before deciding what to do
- NEVER dismiss a failure as "pre-existing" without confirming it reproduces on main with the same setup
- Fix failures that are in scope; document out-of-scope failures as follow-up issues (step 8)

## 3. Run the full test suite to green
- All tests must pass before proceeding
- If a test runner supports separate unit/integration/E2E phases, run them all

## 4. Lint and typecheck
- Run lint (`eslint`, `ruff`, or equivalent detected from config)
- Run typecheck (`tsc --noEmit` for TypeScript, `mypy` for Python)
- Fix any errors — do not proceed with lint failures

## 5. Commit
- Stage all changes related to the ticket
- Write a conventional commit message: `<type>(<scope>): <subject> (<ISSUE-ID>)`
- Do NOT use `--no-verify`

## 6. Integrate the branch
**First check whether the project forbids merging to `main`.** Read its CLAUDE.md /
CONTRIBUTING.md for a rule like "never merge into main" or "open a pull request", and look
for a `PreToolUse` hook under `.claude/hooks/` that blocks it. Projects where `main`
auto-deploys to production usually reserve the merge for the repo owner.

**Default — the project allows it (most projects):**
- Switch to main branch
- Run `git merge --ff-only <branch>` — if FF is not possible, stop and report why
- Push if the project uses a remote (check git remote)

**Where merging is forbidden:**
- Push the working branch: `git push -u origin <branch>`
- Open a PR with `gh pr create`, describing what changed and how it was verified
- Do not merge it, and do not work around the hook — the merge is the owner's call

## 7. Update the issue tracker to match what actually happened
The state you set depends on which branch of step 6 you took. Do not set a terminal state
for work that is only proposed — an unmerged PR means the code is not live, and if the merge
is deferred or the deploy fails, a tracker reading Done is the thing that hides it.

**If you merged (step 6 default):** the work is integrated, so close it.
- **Linear**: use `save_issue` with `state: "Done"` — NOT `statusId`
- **Jira**: transition to the terminal state
- **GitHub Issues**: `gh issue close <number>`

**If you opened a PR instead:** stop at in-review and let the merge close it.
- **Linear**: use `save_issue` with `state: "In Review"` — NOT `statusId`, and NOT `"Done"`.
  Where the GitHub integration is connected, merging closes the issue automatically, keyed off
  the branch name (`save_issue` returns it as `gitBranchName`); where it is not, say plainly in
  the report that someone must close the issue after merging
- **Jira**: transition to the in-review state, not the terminal one
- **GitHub Issues**: leave it open; put `Closes #<number>` in the PR body so the merge closes it

Verify the issue ID matches before updating, either way.

## 8. File follow-up issues for gaps
For any gaps discovered during the work (missing tests, out-of-scope bugs, tech debt found):
- Create a follow-up issue in the same tracker
- Include: what was found, where, and suggested fix
- Reference the issue that surfaced it

## 9. Report summary
Output a concise summary:
Merged:
```
CLOSED: <ISSUE-ID> — <issue title>
BRANCH: <branch> merged to main (FF)
TESTS:  N passed, 0 failed
FOLLOW-UPS: <count> filed (<IDs if any>)
```

PR opened instead:
```
IN REVIEW: <ISSUE-ID> — <issue title>
BRANCH:    <branch> pushed, PR #<number> opened
TESTS:     N passed, 0 failed
FOLLOW-UPS: <count> filed (<IDs if any>)
CLOSES ON: merge — do not mark Done by hand
```

# TEST RUNNER DETECTION

| Signal | Runner |
|--------|--------|
| `package.json` with `test` script | Run `npm test` or `pnpm test` |
| `package.json` with `test:e2e` script | Also run `npm run test:e2e` |
| `pyproject.toml` with pytest | Run `uv run pytest` |
| `Makefile` with `test` target | Run `make test` |

# CONSTRAINTS
- Never skip tests or mark them "not applicable"
- Never use `--no-verify` on commits
- Never mark the ticket Done before confirming the implementation exists in code
- Never mark the ticket Done for work that is only in an open PR — see step 7
- Never merge to `main` in a project whose CLAUDE.md forbids it, and never bypass a hook that blocks it
- If FF merge fails, stop and explain — do not force-merge or rebase without confirmation
- If issue tracker auth fails, surface the error and let the user re-authenticate before retrying
