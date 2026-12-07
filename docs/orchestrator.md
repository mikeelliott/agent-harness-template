# Orchestrator and workers

One person, several repos, several agents. Without a structure, the person
becomes the message bus: writing every instruction by hand and carrying every
report to the next session.

## Roles
- **Owner.** Makes the decisions that are theirs: sending messages to people,
  spending money, pushing code, deploying to production. Works in one window.
- **Orchestrator.** One session that does not write product code. It reads
  current state, opens a worker per repo and task, writes the worker's brief,
  reads the report, and brings the owner only the decisions that are theirs.
- **Worker.** One repo, one task, one session. Follows the plan-first rule,
  writes its result to the repo's record (not just its chat), and stops at any
  owner decision.

## A worker brief contains
- The objective and why it matters, in two or three sentences.
- The repo, branch or worktree, and the exact files in scope.
- What is out of scope (other repos, push, deploy, sends).
- The verify commands and what passing looks like.
- Any owner approval that applies, quoted with session and date.
- Where to write the result and what the report must include.

## A worker report contains
- What changed, file by file.
- The checks run and their actual output (pass counts, ids).
- Status in the five words.
- Open decisions for the owner, and the next step.

## Approvals
A worker should not accept an approval relayed as a chat message from another
agent; it cannot prove the owner said it. Give the owner a way to make
approvals that a worker can read and check, such as a file or command created
outside the agent with scope and expiry, as the deploy gate does.

## Model and effort
Default workers to a capable model at medium reasoning effort; raise it for a
task that needs more. Keep the orchestrator's own context small: it reads
reports, not full diffs.

## Handoffs
Before the orchestrator's context fills, it writes the state of every worker
(objective, branch, status, open decisions, next step) to a file and continues
in a fresh session from that file.
