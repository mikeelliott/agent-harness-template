# Agent harness template

A small, copyable set of files for running AI coding agents (Claude Code, Codex,
Cursor) across one or more repos with one person in charge. It is a starting
point, not a framework: plain Markdown and one shell script.

Home: https://github.com/mikeelliott/agent-harness-template

It accompanies the white paper "A Production Harness for AI Coding Agents: One
Operator, Many Repos" (version 1.0, December 7, 2026), which explains why each
piece exists and what it changed in practice. Read it in
[`docs/whitepaper/`](docs/whitepaper/) (Markdown) or as a
[PDF](docs/whitepaper/whitepaper-v1.0.pdf).

## What is here

| File | Purpose |
|---|---|
| `AGENTS.md` | Shared rules every editor reads, plus a repo table to fill in |
| `CLAUDE.md` | Imports AGENTS.md so Claude Code reads the same rules |
| `plans/TEMPLATE.md` | Research, plan, then implement: the plan every non-trivial change starts from |
| `.claude/skills/example-skill/SKILL.md` | Shape of a skill: specific trigger description, steps, scripts, evals |
| `docs/deploy-gate.md` | Design for gating production deploys behind an approval made outside the agent |
| `docs/orchestrator.md` | One orchestrator session, one worker per repo and task |
| `bin/verify-served-build.sh` | Checks that the live site serves the build id you just deployed |
| `docs/whitepaper/` | The white paper, version 1.0: Markdown (README.md) and PDF |
| `LICENSE` | MIT |

## Adopt it in an afternoon

1. **Shared rules (30 minutes).** Copy `AGENTS.md` and `CLAUDE.md` into each
   repo. Fill in the table: tests command, preflight command, production target.
   Keep the shared block identical everywhere; if you have many repos, render it
   from one template with a script and add a check that reports drift.
2. **Plans (15 minutes).** Copy `plans/TEMPLATE.md`. For the next non-trivial
   change, have the agent write the plan read-only, approve it, then implement
   in a fresh session in a worktree.
3. **Cheaper defaults (15 minutes).** Set medium reasoning effort as the
   default, turn off plugins a repo does not use, and compact context earlier.
   Count loaded skills and the size of always-loaded instruction files before
   and after.
4. **Deploy gate (1 to 2 hours).** Implement the design in `docs/deploy-gate.md`
   as a pre-tool-use hook in each editor you use. Test that it blocks without an
   approval and allows exactly once with one. Use `bin/verify-served-build.sh`
   after every deploy.
5. **Orchestrator (when you have two or more repos in play).** Work from one
   session that writes worker briefs and reads their reports, per
   `docs/orchestrator.md`.

## Measure before claiming
Record before-and-after numbers: owner minutes spent relaying and approving,
tokens per completed task, deploys where the served id did not match on the
first check, bugs reopened after a fix. Until those exist, call savings
estimates.

## What this does not include
- A deploy gate implementation. The design is here; the code depends on your
  editors and hosting.
- Credential tooling. The rule is: inject credentials per command, scoped to
  the repo, and never export them into the shell.
- Any business rules, voice or pricing. Keep those in their own files, one set
  per business, and never let one business's rules load in another's repo.
