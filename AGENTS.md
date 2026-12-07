# Agent instructions

Claude Code, Codex and Cursor all read this file (Claude Code through
CLAUDE.md). Keep it short: rules every session needs, and links to files that
hold detail. Fill in the table, keep the shared block identical in every repo,
and add repo-specific notes below it.

| | |
|---|---|
| Repo | `<repo-name>` |
| Owner | `<the person who approves sends, spending, pushes and deploys>` |
| Production | `<hosting target, or "none">` |
| Tests | `<exact command>` |
| Preflight | `<exact command that reports current state>` |

<!-- BEGIN SHARED RULES (generated; edit the template, not this copy) -->
## Shared rules: these apply in every repo, in every editor

1. **Check the live source, not memory.** Before saying anything is broken,
   deployed or done, run the preflight and read the result in this session.
   Handoffs, memory files and earlier chats are leads, not proof.
2. **Research, plan, then implement.** A non-trivial change starts with a plan
   in `plans/` from `plans/TEMPLATE.md`: exact files, in and out of scope, and
   the commands that verify it. Nothing is edited until the owner approves the
   plan. Implement in a fresh session, in a Git worktree, not the primary
   checkout.
3. **Small sessions.** One task per session. Before the context fills or the
   task changes, write the objective, changed files, checks run, open approvals
   and next step to the repo's record, then continue in a new session.
4. **Five status words, and nothing else.** Planned, Implemented,
   Automated-verified, Device-verified, Production-live. Code existing is
   Implemented. Tests passing is Automated-verified. Only a person on the real
   device gives Device-verified. Only a check of the live system gives
   Production-live.
5. **Production deploys need the owner's explicit approval** for this repo and
   commit, given in the current session and recorded outside the agent. See
   `docs/deploy-gate.md`. After the deploy, confirm the live site serves the
   new build id; the CLI's success message is not enough. Preview deploys are fine.
6. **Preserve other people's work.** Never reset, rebase, force-push, discard or
   delete uncommitted changes you did not make. Stage only the files of your
   task. Merge, do not rebase, when a branch has diverged.
7. **Author code only in this repo.** Work another repo needs becomes a written
   task for that repo's session.
8. **Never commit a secret.** No keys, tokens or `.env` files in tracked files,
   including notes and docs. Credentials are injected per command, never
   exported into the shell, and never printed.
9. **Tests reproduce a bug before the fix.** Write the test, watch it fail on
   the old code, then fix.
10. **Ask before anything outward-facing.** Sending a message to a person,
    spending money, pushing, and deploying are the owner's decisions.

### Instruction-surface exception
A session may edit another repo's instruction files, and only these:
`AGENTS.md`, `CLAUDE.md`, `.claude/context/**`, `.claude/skills/**`. Anything
else in another repo (code, config, migrations, data) goes back to rule 7.
<!-- END SHARED RULES -->

## Repo-specific notes
- `<where the detailed docs live, e.g. docs/api.md>`
- `<anything a new session gets wrong in this repo>`
