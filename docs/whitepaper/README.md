# A Production Harness for AI Coding Agents: One Operator, Many Repos

Version 1.0, December 7, 2026. Mike Elliott, AlphaForge USA.

## Executive summary

I run a small software and services business on my own, with AI coding agents doing most of the hands-on engineering. The agents work in Claude Code, Codex and Cursor across 17 registered repositories: a CRM and sales app, a public website, a content studio, a shared rules and tooling repo, a brand and policy repo, and several client operations centers that firms pay for every month.

The agents are fast and well read. They are also missing the business context, and they will report a task done when it is not. The work of running them is less about prompting and more about the harness around them: what each session is told, what it is allowed to do, what it must prove, and what only a human may approve.

On December 7, 2026, I audited that harness against a five-part agentic engineering framework and closed most of the gaps in one day. This paper describes the result:

- **One orchestrator session.** I work in one window. It opens a worker session per repo and task, writes the worker's instructions, reads its report, and brings me only the decisions that are mine: sends, spending, pushes and production deploys.
- **One shared rules block** rendered into every repo's AGENTS.md, so all three editors read the same text, with detail moved into linked files and skills that load only when needed.
- **Controls in code, not in prose.** Production deploys pass through a hook that needs a human approval made outside the agent, scoped to one repo and commit for a short window, and every deploy is checked against the build the live site actually serves.
- **Evidence discipline.** Five status words, tests that reproduce a bug before the fix, and a hard line between what was measured, what was observed, and what is only estimated.

Measured that day: a slow page in the CRM went from 10.4 seconds to 0.2 seconds, and another from 5.9 to 0.2; the CRM's sessions load 116 skills instead of 142; 56 dead Git worktree entries were pruned; the rules repo's 427 unit tests and the website's 903 tests pass; the policy repo's context audit went from 15 critical findings to 0; and the check for drifted skill copies reports 0. Time and token savings are estimates, labeled as such, with a plan to measure them.

Three things are still open, and this paper says so: approvals relayed between agents are still refused, the shared-rules rollout waits in 10 repos, and the hosting provider's command-line deploy needed a manual promote again.

## 1. The problem

One person, many agents, many repos. Each AI coding session starts with no memory of the business. It reads whatever instruction files the repo gives it, explores, and acts. With one repo and one agent, that is manageable. With a dozen sessions open across three editors and 17 repos, the failure modes stop being about code quality and start being about coordination, cost and trust.

These are the symptoms I lived with before December 7:

- **Pasting prompts between tabs.** I was the message bus. Each worker needed instructions written by hand, and each report had to be carried to the next session.
- **A default model that silently burned usage.** The default model and effort settings spent usage I never decided to spend, and sessions compacted their context late, at 280,000 tokens for Claude Code and 250,000 for Codex.
- **Previews I could not open.** Reviewing a change meant a hosted preview behind a sign-in I did not have.
- **A production deploy that said it worked and didn't.** The hosting provider's command-line tool reported success while production stayed on the old build. This had happened twice on a single earlier day.
- **Approvals refused between agents.** When I said yes in one session, a worker in another session correctly refused to treat a relayed message as my approval. The safety rule was right; the workflow around it was missing.
- **A bug that kept coming back.** A lead kept returning to the top of the call list, because nothing stopped a past date from being saved as the next call date, and no test reproduced it.

The audit that morning, run read-only by an agent against the framework, found the structural causes:

- No research, plan, implement boundary. None of the five main repos had a `plans/` directory, and task files named scope but not exact files or verification commands.
- A broken check: the CRM's preflight script crashed on dated directories in the task folder and its instructions quoted a stale test count.
- No agent-readable API documentation for the CRM: 161 route files and 11 migrations, and three lines about schema, tests and build in its AGENTS.md.
- Shared checkouts carrying other sessions' uncommitted work: 97 dirty paths in the CRM's primary checkout, 333 in the content studio, and 56 dead worktree entries across three repos (16, 5 and 35).
- Heavy boot payloads: about 46 KB of instruction files loaded at the start of every CRM session, about 36 KB in the content studio, 32 KB in the policy repo and 22 KB in the rules repo.
- Global tool and skill overhead: about 150 skills visible to every session, including dozens from plugins irrelevant to most repos and skills that belong to other businesses I run. That last one breaks my own rule that each business's policies stay separate.
- Approvals for deploys were per repo and per commit and could only come from me, but every other yes had to be typed in the tab that needed it.

A separate pass over the last 30 days of my prompts (keyword counts, so signals rather than exact numbers) showed where time went: about 3,276 prompts about deploys and releases, 2,857 about client and prospect email, 2,797 about video production, and 2,505 one-off Python scripts written by agents in the content studio alone. Repeated work that an agent re-derives each time is the clearest sign that a reusable skill is missing.

## 2. Design principles, mapped to current practice

None of these ideas is new. What follows is how each one shows up in a working setup, in plain words.

**Context engineering.** An agent's context window is resent on every turn, and quality drops as it fills with stale or mixed material. The practice: keep the always-loaded instructions small, move detail into files the agent reads only when the task needs them, and hand a summary to a fresh session instead of dragging a long one along. In my setup the shared rules block was shrunk with detail moved to linked files, skills load only their name and description at start, and sessions compact at 200,000 tokens.

**Research, then plan, then implement.** Agents jump to code. The practice separates a read-only research step, a written plan with exact files, in-scope and out-of-scope lines and verification commands, and an implementation step done in a fresh, low-context session. In my setup this is now a shared rule with a `plans/` template in every repo that has received the update.

**Human-in-the-loop gates, enforced in code.** A rule written in an instruction file is a request. A hook in the tool-call path is a control. The practice puts the decisions that matter, such as production deploys, behind a mechanism the agent cannot satisfy by itself. In my setup the deploy gate is a hook that runs before the agent's command, in both Claude Code and Codex.

**Verification against live evidence.** An agent's report, a CLI's success message, or a file existing proves very little. The practice checks the actual outcome. In my setup every production deploy is confirmed by reading the deployment id the live site serves and comparing it with the one just built.

**Least-privilege credentials.** Agents should hold only the secrets the current command needs. In my setup agent shells start with no secrets loaded; one wrapper command runs a single command with the scoped credentials for that repo.

**Small, single-task sessions.** One task per session, isolated work in Git worktrees, and a written checkpoint before switching. In my setup this is a shared rule, and the orchestrator opens a fresh worker for each repo and task.

**Status words that mean something.** Five words, used everywhere: Planned, Implemented, Automated-verified, Device-verified, Production-live. Code existing is Implemented. Tests passing is Automated-verified. Only a person on the real device gives Device-verified. Only a check of the live system gives Production-live.

## 3. Architecture

### 3.1 Orchestrator and workers

I work in one window, the orchestrator. It does not write product code. It reads the current state, opens a worker session for each repo and task, writes that worker's instructions, reads the worker's report, and brings me only the decisions that are mine.

Each worker gets one repo and one task. It runs on a capable model at medium reasoning effort, which is enough for most implementation work; a task that needs more can be given more. A worker that finishes writes its result to the repo's record, not just to its chat, so the next session can pick up from files.

What the orchestrator brings to me: anything that sends a message to a person, spends money, pushes code, or deploys to production. Everything else the workers handle and report.

```mermaid
flowchart TD
    Owner[Owner: one window] -->|decisions only| Orch[Orchestrator session]
    Orch -->|written brief| W1[Worker: CRM app]
    Orch -->|written brief| W2[Worker: website]
    Orch -->|written brief| W3[Worker: rules and tooling]
    W1 -->|report and evidence| Orch
    W2 -->|report and evidence| Orch
    W3 -->|report and evidence| Orch
    W1 --> Gate[Deploy gate hook]
    W2 --> Gate
    Owner -->|approval made outside the agent| Gate
    Gate --> Live[Production]
    Live -->|served build id| Verify[Verification]
```

### 3.2 Shared instruction layer

Claude Code reads CLAUDE.md. Codex and Cursor read AGENTS.md. If each repo keeps its own copy of the rules for each editor, they drift, and the same job gets different rules depending on which tool runs it.

The fix is one estate-managed block of rules, rendered from a template into every repo's AGENTS.md by a sync tool. Each repo's CLAUDE.md imports AGENTS.md. The sync tool never overwrites hand-written text outside the block, skips public repos, and has a check mode that reports drift.

On December 7 the block was shrunk, with detail moved to linked files, and one rule was added: research, plan, then implement, with a `plans/` template. The block holds the rules that apply in every repo:

- Check the live source before reporting anything broken, deployed or done.
- Author product code only in the repo the session is open in; cross-repo work becomes a written task for the owning repo.
- Use the five status words.
- Production deploys need explicit approval in the current session, plus four conditions: a clean tree, alias confirmed by the served response, the database probed before pointing a domain at a new build, and a report of what actually shipped.
- Never commit a secret.
- Keep each business's policies separate.
- Preserve other sessions' uncommitted work.
- Resume from files, not memory.
- Keep sessions small; research, plan, then implement.

One narrow exception lets a session edit another repo's instruction files only (AGENTS.md, CLAUDE.md, and the context and skills folders), never its code or configuration.

### 3.3 Skills

A skill is a folder with a SKILL.md file: a name, a one-line description of when to use it, the procedure, and optionally scripts and reference files. Only the name and description load at session start; the rest loads when the task matches. This is how the harness carries detailed procedures without bloating every session.

Two problems surfaced on December 7. First, the Claude Code copy and the Codex copy of the same skill had drifted in four skills, partly because an earlier find-and-replace had broken paths in the Codex copies. All four were reconciled and a sync tool now regenerates one copy from a declared master, with a drift check that fails when they differ. Second, plugins loaded skills that did not belong in a given repo. Scoping plugins per repo cut the CRM's loaded skills from 142 to 116.

The prompt-log counts picked the first five new skills: content production, release, firm interest with its paperwork, call logging, and episode publishing. Two were built and committed that day, content production and episode publishing, each with bundled read-only scripts in place of one-off agent code, and each with trigger cases written but not yet run.

### 3.4 Deploy gate

A production deploy is the one action where a confident, wrong agent costs the most. For a client operations center, a bad deploy can mean a firm's phone line or intake form stops working.

The gate's design:

- **A hook in the tool-call path.** Before the agent's shell command runs, the hook inspects it. A production deploy command is blocked unless a valid approval exists. The hook is registered in both Claude Code and Codex.
- **Approval made outside the agent.** The owner creates the approval outside the agent's session. A yes typed into a chat, or relayed by another agent, is not enough on its own.
- **Narrow scope.** Each approval names one repo and one commit, expires after 30 minutes, and is limited in how many times it can be used.
- **Logged.** Each approval and each use is recorded.
- **Verified after the fact.** The deploy is not done when the CLI says so. It is done when the live site serves the new build's id.

This paper describes the design only. It does not describe how the gate is implemented or how it could be bypassed.

### 3.5 Verification against live evidence

The rule is simple: claims about current state come from the current system, read in this session. A handoff note, a memory file, a previous chat, or a tool's success message is a lead to check, not proof.

For deploys this means reading the deployment id the production site actually serves and comparing it with the one just made, and recording the rollback target. For data changes it means probing the database before pointing a domain at a new build. For tests it means quoting the actual pass count. A preflight script in each repo gathers current state before any status report.

### 3.6 Credential scoping

Agent shells do not load the credential store. When one command needs credentials, it runs through a wrapper that injects only the scope the repo is registered for, for the life of that command. The agent can list the names of the keys in a scope, never the values. Exporting secrets into the shell is not allowed.

On December 7 the sync work found that one repo had no scope entry at all, which meant agents in that repo had no sanctioned way to run a credentialed command. The scope was added and committed.

### 3.7 Git sync control plane

Many sessions share checkouts. The worst outcome is one agent destroying another's uncommitted work with a reset, a rebase, or a forced checkout. The rules:

- Merge, never rebase or reset, when a branch has diverged.
- Before and after any sync, checksum the uncommitted files that belong to other sessions and confirm they did not change.
- Commit locally. Push only on the owner's yes, through one sync tool.
- The sync tool plans first and applies only on an explicit flag. It refuses force pushes and bulk resets, and it refuses to push a branch that would trigger a production deploy, because a push like that is a deploy and goes through the deploy rules.

On December 7 the tool's read-only plan sorted every repo into ahead-only, diverged, and no-upstream groups. Diverged repos were merged one per session, preserving both sides. Dead worktree entries, 56 of them, were pruned.

### 3.8 Local previews

Owners review changes on a local preview that needs no sign-in. The preview uses fixture data, and the fixture gate refuses to run on the hosting provider, so fixture data is not served from a hosted deployment.

### 3.9 Supporting practices

**Tests that reproduce the bug first.** The call-list bug got a test that fails on the old code and passes on the fix, written before the fix shipped. The fix itself prevents a website call from starting or saving a past next date.

**Agent-readable API docs.** One worker generated documentation of the CRM's 173 routes and 171 tables, so later agents look things up instead of exploring the codebase each time.

**A preflight that works.** The CRM's broken preflight check was fixed first, because every later status report depends on it.

## 4. Before and after

The table separates four kinds of claim. **Measured** means a number read from a tool, test run or timing on December 7. **Observed** means seen in use that day, not counted. **Estimated** means a judgment that still needs measuring. **Setting** means a configured value whose effect has not yet been observed.

| Area | Before | After | Kind |
|---|---|---|---|
| Slow CRM page load | 10.4 s | 0.2 s | Measured |
| Second CRM page load | 5.9 s | 0.2 s | Measured |
| CRM skills loaded | 142 | 116 | Measured |
| Dead worktree entries | 56 | 0, pruned | Measured |
| Compaction threshold | 280k tokens | 200k tokens | Setting |
| Policy repo audit, critical | 15 | 0 (49 warnings) | Measured |
| Drifted skill copies | 4 skills | 0 | Measured |
| Website boot instructions | 43,972 bytes | 31,021 bytes | Measured |
| Rules repo unit tests | not recorded | 427 of 427 pass | Measured |
| Website tests | not recorded | 903 pass | Measured |
| Repos with plans/ template | 0 of 5 main | 6 repos | Measured |
| CRM API docs | none | 173 routes, 171 tables | Measured |
| Call-list bug test | none | fails old, passes fix | Measured |
| Repos missing a credential scope | 1 | 0 | Measured |
| Pasting prompts between tabs | constant | worker briefs | Observed |
| Owner previews | sign-in blocked | local, no sign-in | Observed |
| False deploy success | happened | caught, promoted | Observed |
| Owner time saved | none yet | unknown | Estimated |
| Tokens saved | none yet | not measured | Estimated |

Notes on the table. The website's instruction files shrank 29.5% at session start. The drift check was also shown to fail on a deliberately edited copy. The compaction setting is for Claude Code, and it has not yet been seen to take effect in a new session; one earlier session compacted well past the old limit. The plans/ template went to the rules repo and five others. A false deploy success means the CLI reported success while production stayed on the old build; the served-id check caught it and a manual promote fixed it.

The page-load gains came from fixes in the CRM made during the same day's work. They show that the harness let workers ship real fixes safely; they are not a measure of the harness itself.

## 5. Failure modes and lessons

**The CLI lies by omission.** On December 7 the hosting provider's deploy command again left a build ready but not serving, and production needed a manual promote. The served-id check caught it. Lesson: a deploy rule that trusts the tool's exit status is not a deploy rule.

**A safety rule without a workflow becomes friction.** Workers refuse approvals relayed by message from the orchestrator, which is correct: a message from another agent is not proof that the owner said yes. But it means I still type some yeses in the worker's tab. Planned fix: a file-based approval, like the deploy gate's, created by the owner and readable by the worker.

**Copies drift quietly.** Two copies of the same skill, for two editors, had diverged in four places, and nothing noticed. Any rule that exists in two places needs a master, a generator, and a check that fails.

**Shared rollout stalls on dirty trees.** The shared-rules update still waits in 10 repos, because their AGENTS.md files had pending edits from other sessions. The sync tool correctly refused to overwrite them. Each one needs its pending edit committed first.

**Instructions are not enforcement.** Many rules in this harness are still text an agent is asked to follow. Only the deploy gate, the sync tool's refusals, the credential wrapper and the drift checks are enforced in code. The rest depends on the model reading and following them, which is why the next step is tests for the skills themselves.

**Not yet tested in real use.** The new settings and skills were committed on December 7 but had not yet been observed across a full day of normal sessions. The skill trigger cases are written but have not been run.

## 6. How to adopt it in stages

The files described here are available as a copyable template, with a README, the shared rules block, a plan template, an example skill and the deploy-gate design: https://github.com/mikeelliott/agent-harness-template

Smallest first. Each stage is useful on its own.

1. **Write one shared rules file.** Put the rules every session must follow in AGENTS.md, and make CLAUDE.md import it. Keep it short. Include the five status words and "check the live source before saying done."
2. **Add a plans/ template and use it.** For any non-trivial change: research read-only, write the plan with exact files and verification commands, approve it, then implement in a fresh session.
3. **Turn on cheaper defaults.** Medium reasoning effort by default, plugins scoped per repo, and earlier context compaction. Count your loaded skills before and after.
4. **Put the deploy rule in a hook.** Block the production deploy command unless an approval made outside the agent exists for this repo and commit, with an expiry. Then verify every deploy against the build the live site serves.
5. **Add an orchestrator.** Once two or three repos are in play, work from one session that writes worker briefs and reads their reports, and route only owner decisions back to you.

Then, as you go: scope credentials per repo, write a failing test before each bug fix, generate API docs for any app agents work on often, and run a drift check on anything that exists in two copies.

## 7. What to measure next

The December 7 numbers are a single day. To make claims about time and cost, I need two weeks of before-and-after data:

- **Owner time:** minutes per day spent pasting, relaying and approving, logged for one week before and after the orchestrator.
- **Tokens and cost:** usage per session and per completed task, from the editors' usage reports, comparing weeks before and after the boot-payload and skill changes.
- **Deploy outcomes:** deploys attempted, deploys where the served id did not match on the first check, and rollbacks.
- **Rework:** bugs reopened after a fix, before and after the failing-test-first rule.
- **Skill triggering:** for each new skill, the rate at which it loads on prompts that should fire it and stays out of prompts that should not.
- **Session size:** median and maximum context at session end, and how often a session hits compaction.

Until those exist, the time and token savings in this paper stay labeled as estimates.

## Appendix: sources and limits

All figures come from the owner's own task records, audit notes, test runs and checkpoints of December 7, 2026. Client and prospect names, private paths, deployment ids and account details are deliberately left out. Statuses follow the five status words; nothing in this paper is Device-verified. This is version 1.0, written the evening of the work, and it will be revised once the measurements in section 7 exist.
