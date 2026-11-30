---
name: corrections_improve_repo_docs
description: When user corrects agent work, apply the correction AND update repo docs to prevent the disagreement recurring; consolidate-docs finds corrections in the session transcripts
metadata:
  type: feedback
---

**When you correct an agent's work,** that correction reveals something the repo docs didn't guide toward. Transform it from a one-off fix into lasting institutional knowledge.

**Full Workflow:**

1. **The correction stays in the conversation.** Nothing is recorded separately; the session transcript is the record (see [[commit_at_stable_points]])

2. **At stable point** (all verification passes):
   - Agent applies the correction to relevant repo files
   
3. **Identify the missing guidance** (the `consolidate-docs` skill does this from the transcripts before a PR):
   - Ask: "What repo docs would have prevented this disagreement?"
   - Examples: verification method, convention, constraint, gotcha, relationship
   - Add that guidance to repo docs (README, CONVENTION.md, ADRs, domain guides — rarely CLAUDE.md)
   
4. **Outcome:** The correction is now institutionalized. Future agents and teammates understand why that choice matters.

**Examples of missing guidance:**
- Verification tools (code needs tests, manifests need `kubectl explain` validation)
- Conventions (naming patterns, file organization, commit message format)
- Constraints (what not to do, what not to change, compatibility requirements)
- Gotchas (edge cases, common mistakes, non-obvious dependencies)
- Relationships (how components interact, when to coordinate with others)

**Why:** Repo docs are the source of truth for all agents and team members. Corrections only help in one conversation unless they update the shared knowledge. Each correction is a signal that docs are incomplete — fix them so the disagreement doesn't recur.

**How to apply:** After applying a correction at stable point, identify what guidance was missing. If it's a verification method, point to the tool. If it's a cross-project pattern that repo docs can't capture, *then* add it to `~/.claude/rules/` — but that's the exception, not the default. The default is: update the repo.
