---
name: example-skill
description: One sentence saying exactly when to use this skill and when not to. Example - prepare a release note from the merged commits since the last tag. Not for writing commit messages.
metadata:
  version: 0.1.0
  reads: [docs/release-notes-style.md]
  scripts: [scripts/collect_commits.py]
  mcp: []
  requires: []
---

# Example skill

Only the `name` and `description` above load at session start. The rest of this
file loads when a task matches, so the description must be specific enough to
fire on the right prompts and stay quiet on the wrong ones.

## Steps
1. Run `python3 scripts/collect_commits.py --since <tag>` (read-only; `--help` explains flags).
2. Group the commits by user-visible change. Drop internal-only changes.
3. Draft the note in the style file named in `reads`.
4. Stop and show the draft. Publishing is the owner's decision.

## Rules
- Put repeated logic in a script inside this folder instead of having the agent
  re-write it each time.
- Point to the file that owns a rule; do not copy the rule here.
- Never send, publish, push or deploy from this skill.

## Evals
Keep trigger cases in `evals/`: five prompts that should fire this skill, five
that should not, and at least one graded output check. Run them in a fresh
session after any change to this file.

## Supporting files
- `scripts/collect_commits.py`: lists commits since a tag (sketch; not included).
- `evals/triggers.md`: trigger cases (sketch; not included).
