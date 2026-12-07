# Deploy gate: design

A production deploy is the one action where a confident, wrong agent costs the
most. A rule in an instruction file is a request. A gate in the tool-call path
is a control. This page describes the design. It does not describe an
implementation, and it should not describe how to get around one.

## Design requirements

1. **In the tool-call path.** A hook runs before the agent's shell command and
   inspects it. A production deploy command is blocked unless a valid approval
   exists. Register the hook in every editor that can run shell commands.
2. **Approval made outside the agent.** The owner creates the approval from
   their own terminal or tool, not from inside the agent's session. A "yes"
   typed into a chat, or relayed by another agent, is not an approval by
   itself.
3. **Narrow scope.** Each approval names one repo and one commit, expires after
   a short window (for example 30 minutes), and is limited in how many times it
   can be used.
4. **Logged.** Each approval and each use is recorded with time, repo, commit
   and result.
5. **Fail closed.** If the hook cannot read the approval or the command, it
   blocks.
6. **Verified after the fact.** The deploy is not done when the CLI says so.
   It is done when the live site serves the new build's id. Compare the id in
   the served response with the one just deployed (`bin/verify-served-build.sh`).
   A build can be ready but not serving while production stays on the old one.

## Before a deploy
- Working tree clean, nothing unpushed. Some CLIs upload the directory, not the
  commit, so a dirty tree ships whatever is in it.
- Where the platform allows, probe the database from the new build before
  pointing a domain at it.

## After a deploy, report
- The commit range shipped.
- The build id confirmed from the served response.
- The rollback target.

## Testing the gate
Test the gate's behavior, not its existence: a deploy with no approval is
blocked; an expired approval is blocked; an approval for another commit or repo
is blocked; a valid one is allowed once and logged. Run these after any change
to the hook.
