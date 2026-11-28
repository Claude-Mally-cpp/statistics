# Agents

## Change Loop

1. Identify the next scoped task from the requested source.
2. Create a short local note if the task needs temporary tracking.
3. Decide whether a new branch is needed.
4. Implement the smallest coherent change.
5. Run the verification steps that match the change type.
6. Stage only files relevant to that task.
7. Commit with a concise message when the user wants a commit or when the pass is complete and self-contained.
8. Report the branch name, commit SHA, verification status, and next suggested task.

## Task Sources

Tasks may come from:

- `worklist.md`
- GitHub issues
- PR review comments
- failing CI
- direct user requests
- local notes or scratch files created for the current task

## Issue Before Pull Request

- Before opening a pull request, find and reuse the GitHub issue for the scoped task. If none exists, create a short issue describing the problem, intended outcome, and relevant verification.
- Record the issue number when starting the pass when practical; do not create duplicate issues for the same task.
- Link the issue in the PR description. Use `Closes #<number>` only when the PR fully resolves it; otherwise use `Refs #<number>`.
- Follow this workflow for code, CI, and documentation changes unless the user explicitly asks to skip the issue.

## Verification Policy

Default policy:

1. Choose verification that matches the files changed.
2. Prefer the smallest targeted check that exercises the edited behavior.
3. Escalate to broader verification only when the change or risk justifies it.

Typical mapping:

- code changes: targeted build/test first, then broader repo checks if warranted
- workflow changes: YAML sanity review and, when practical, the smallest local validation available
- coverage changes: one instrumented toolchain, one clear report artifact, and a short local reproduction path
- docs-only changes: proofread, link/path checks, and no compile/test unless the docs affect executable examples
- CI-failure follow-ups: reproduce or patch the reported failure first before running unrelated checks
- preset/toolchain changes: verify the intended configure/build/test path end-to-end and check sibling debug/release variants when the issue is about preset usability rather than a single build type

If full verification is blocked by environment, permissions, network limits, sandbox limits, or missing tools, report the blocker and use the best local fallback.
If an important configure/build/test command hangs or fails only inside the sandbox, rerun it with escalation before treating the toolchain or preset as broken.

## Scoping Rules

- Keep each pass narrow.
- Do not stage unrelated edits.
- Treat local task `.md` files as temporary unless the user wants them kept.
- Keep temporary local notes and PR scratch files untracked by default unless the user explicitly asks to commit them.
- Prefer local scratch names such as `*-note.local.md` or `*.local.md` for temporary notes to make their status obvious.
- Delete temporary local `.md` notes once the issue they describe is resolved.
- Prefer reusing existing helper aliases or policies over duplicating logic.
- Prefer staying on the user's current branch unless the user asks for a new branch or the task is clearly a separate, self-contained pass.
- If the previous branch was already merged, start follow-up fixes on a fresh branch from `main`.
- If a new branch is created, use a descriptive name and say whether it is based on the current branch or intended to be cleanly rebased from `main`.
- For temporary PR or scratch artifacts, create or update them only when requested and avoid committing them unless asked.

## Git State

- Check `git status` before assuming a conflict is from a rebase.
- If Git says all conflicts are fixed, report the exact next command based on repo state: `git rebase --continue` for rebases, `git commit` for merges.
- Do not run `git add`, `git commit`, `git push`, or other history-changing Git commands in parallel.
- Before any commit or push, verify that temporary `.md` scratch files are not staged unless the user explicitly asked to include them.
- Distinguish a merged PR from a merely closed PR before deciding whether to reuse a branch, replace a PR, or start from fresh `main`.

## Default Shortcuts

If the user says `next pass`, the default is:

- prepare the next task note if needed
- create a feature branch if the current branch is not already the intended work branch
- implement the change
- run verification
- stage and commit
