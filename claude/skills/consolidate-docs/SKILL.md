---
name: consolidate-docs
description: Use when what a branch's sessions taught (corrections, clarifications, decisions, discrepancies) needs promotion from their transcripts to permanent repository documentation. Determines what survives the task, where it belongs, what is discarded. Deletes the consolidated transcripts afterward.
---

# Consolidate the Documentation

**Ownership.** This skill reads the transcripts of the branch's sessions, routes what they taught into
the repository's documentation, and deletes the transcripts it consolidated. Run it last, before a
pull request is created. There is no scratch space in between: the transcripts are the source.

The goal: leave the repository with all knowledge worth preserving, in the appropriate locations.

---

## Phase 1 — Find and read the transcripts

Claude Code keeps each session's transcript as `~/.claude/projects/<folder>/<session_id>.jsonl`, where
`<folder>` is the working directory's real path with every character that is not a letter or digit
replaced by `-`: `~/.claude/projects/$(pwd -P | sed 's/[^A-Za-z0-9]/-/g')`. Only the top-level `*.jsonl`
files count; ignore the `<session_id>/` directories, which hold subagent output.

Pick the transcripts to consolidate:

- On a branch, those modified after the commit where the branch left the default branch:
  `git show -s --format=%ct "$(git merge-base HEAD origin/<default branch>)"` is its time. Older
  transcripts belong to earlier work and are ignored.
- On the default branch, all of them.
- The active session's transcript, the most recently modified one, is read too: it may hold what the
  branch most needs. It is still being written, so it is read as far as it goes. It is consolidated and
  deleted like the others.

List them with their dates, oldest first. If there are none, say so and stop.

Read each one. It is JSONL. The records of type `user` and `assistant` hold the conversation: a
`message.content` that is a string or a list of blocks, of which the `text` blocks are the words and
the `tool_use` and `tool_result` blocks are the work. Start with the words, for example
`jq -r 'select(.type=="user" or .type=="assistant") | .message.content | if type=="string" then . else map(select(.type=="text") | .text) | join("\n") end' <file>`,
and read the raw records around a moment when the words are not enough. Ignore text that is not from
the user: hook feedback and `<system-reminder>` blocks.

Extract what each session taught, in four categories:

1. **Corrections** — the user corrected the assistant. What it believed, what the user said instead,
   why the difference matters.
2. **Clarifications** — the user stated a preference, a rule, a constraint or a fact the assistant did
   not have, without correcting it.
3. **Decisions** — a consequential choice: what was decided, the alternatives rejected, why, and
   whether it is easy to undo.
4. **Discrepancies** — what was expected and what was observed did not match, and how it was resolved.

Corrections and clarifications matter most; capture them even when they seem small, and use the user's
own words where you can. A subject that comes up in several sessions was repeated on purpose and
signals importance. Skip trivia: routine tool output and progress narration.

These are raw signals, not checked against the repository docs: that check is yours. For each
correction or clarification, find out whether the information was already documented, documented
ambiguously or incorrectly, only implicit in code, or genuinely absent. A gap in any of the last four
cases is what promotion should fix.

Understand:

- What was actually changed and why
- What assumptions were corrected or clarified
- What design decisions emerged
- What patterns or constraints became clear

---

## Phase 2 — Determine what deserves promotion

Not everything the sessions taught should become permanent documentation.

Apply these criteria:

**Promote if:**

- It documents a constraint or invariant that applies beyond this task
- It clarifies terminology or concepts used in the codebase
- It records a design decision that affects future work
- It corrects a misunderstanding that could recur
- It documents a pattern now used in the codebase
- It explains why something is the way it is

**Do not promote to the repository if:**

- It is a user preference about how to work (workflow, style, tooling habits)
  rather than knowledge about the repo. Do not drop these: route them as
  described in Phase 3, "Preferences".
- It is specific to this task and will not apply again
- It documents implementation details that are obvious from the code
- It duplicates information already in the repository
- It is speculation or tentative analysis

Verify candidates against the codebase. Do not promote claims that cannot be verified.
A transcript contains observations and hypotheses, not authoritative truth.

---

## Phase 3 — Choose appropriate locations

Promote to the repository with these preferences:

**Prefer existing documentation** over creating new files.

**Prefer descriptive filenames** over generic ones.

**Avoid CLAUDE.md by default** — keep it tight and minimal.
Only add if it is guidance for agents (not humans) working on the codebase.

**Preferences.** Preferences the user stated (usually clarifications) are recorded, never dropped, and never put in
project memory: most of them are not specific to this repo. Sort each one:

- *Applies across projects* (how the user wants to work, review, commit, write
  PRs, and so on): record it as a rule in `~/.claude/rules/<descriptive_name>.md`,
  following the existing rules' shape (the rule, **Why:**, **How to apply:**).
  `~/.claude/rules` lives in the dotfiles repo, so follow the dotfiles rules for
  committing there. Check the existing rules first and extend a matching one
  instead of adding a duplicate.
- *Specific to this repo* (a constraint, convention or fact about this codebase):
  it is repo knowledge, so promote it to the repo docs using the locations below.
- *Only mattered in this task*: drop it.

**Consider these locations first:**

- `README.md` — high-level concepts, architecture overview
- `CONVENTIONS.md` — patterns and best practices
- Architecture docs — design that is not a decision between options
- Design decisions that a new team member would want to read about in a year: do not write the ADR
  here. List them under "Handed to extract-adr", then invoke the `extract-adr` skill with the Skill
  tool, naming those decisions
- Domain-specific docs — concepts, terminology, constraints
- Code comments — where the behavior is implemented
- Configuration docs — if the change affects how the project is configured

**Create new files only if:**

- The content doesn't fit anywhere existing
- A new topic deserves its own focused document
- The document will be actively referenced and maintained

When creating new files, use descriptive names:
`PATTERNS.md`, `DOMAIN-CONCEPTS.md`, `DEPLOYMENT-CONSTRAINTS.md`, etc.

---

## Phase 4 — Verify promoted content

For each piece of documentation you promote:

- Verify it against relevant sections of the codebase
- Ensure it does not contradict existing documentation
- Ensure it is accurate and not based on assumptions
- Check that it is discoverable from relevant context

If promoting a design decision or pattern, verify it is actually used in the code.

**Verification approach:**

The specifics of how to verify depend on the claim and codebase structure.
You might search for implementations, check test coverage, review related ADRs,
or spawn an Explore agent to locate relevant code patterns. The goal is to avoid
promoting claims that cannot be grounded in the actual repository state.

Do not promote something if you cannot verify it or cannot reasonably explain how
a future reader would verify it.

---

## Phase 5 — Make repository changes

Make appropriate changes to promote knowledge:

**Small, focused changes** — prefer small improvements to existing documents over large additions.

**Improve discoverability** — if the knowledge is already present but hard to find, reorganize or link to it rather than duplicate.

**Repository knowledge is for all** — documents should be useful to humans and future agents.
Agent-specific instructions belong in CLAUDE.md (kept minimal).
General patterns, constraints, and decisions belong in accessible documentation.

Commit changes with clear messages explaining what knowledge is being promoted and why.

---

## Phase 6 — Cleanup

First check the state; do not rely on remembering where you were after `extract-adr`. For each
architectural decision you found, find its ADR in `docs/adrs/`, or write "not an ADR: <reason>" in
your report. If one has neither, invoke `extract-adr` for it and run this check again.

After all durable knowledge has been promoted:

1. **Ensure nothing worth preserving is left in the transcripts**
   - Verify every important finding is promoted, dropped with a reason, or handed to the user

2. **Delete the consolidated transcripts**
   - Delete the files chosen in Phase 1, and only those, the active session's included. Deleting the
     file of a running session breaks nothing: the session keeps its context in memory, and its next
     write creates a new file that holds only what comes after. What the session says after the read
     is therefore not in the docs yet and is read by the next run from that new file. A session
     resumed from a deleted transcript lacks the history before it. Do this last, once everything
     else is committed: a deleted transcript cannot be read again.

3. **Verify promotion succeeded**
   - Run relevant linting and verification
   - Spot-check that promoted content is accurate and discoverable
   - Ensure no promoted content contradicts existing documentation

The task is now complete. The repository has gained the knowledge learned during the task, and the
sessions that taught it are not read again.
