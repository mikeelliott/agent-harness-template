# Plan: <short task name> (<YYYY-MM-DD>)

Save as `plans/<task>-<YYYYMMDD>.md` in the repo that owns the change.
Research, plan, then implement: nothing is edited until the owner approves this file.

## Task
What is changing and why, in two or three sentences. Name the owning repo.

## Research findings
What was read or run, and what it showed. Mark each one observed, inferred or
untested. Cite files as `path:line`.

## Exact files
Every file to be created, edited or deleted, one per line. Anything not listed
is out of scope.

## In scope
-

## Out of scope
- Push, deploy and other repos, unless named here and approved.

## Worktree
Implement in a fresh session in a worktree, never the primary checkout:

```
git worktree add ../<repo>-<task> -b <branch> origin/main
```

Remove it with `git worktree remove` after merge.

## Verify commands
The exact commands that prove the change works, and what passing output looks like.
For a bug fix, first the test that fails on the current code.

## Approval
The owner's approval, quoted with session and date:
> "<their words>" (<session>, <date and time>)
