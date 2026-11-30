---
name: prepare-pr
description: >
  Use when a branch's work is finished and what its sessions taught has to be extracted and promoted into the repository's docs before a pull request is created.
user-invocable: true
---

# Prepare a branch for its pull request

The knowledge of a branch is spread over the sessions that worked on it. Before a pull request, that knowledge has to end up in the repository's docs, and `.task/` has to be gone, because a pull request never contains `.task/`. This skill runs the two phases in order, each as an agent with a clean context, and handles what they hand back.

The phase agents cannot ask anything while they run. Each ends with a report: `Status`, what it `Reached`, what it needs from the user, what it decided inside the fence, discrepancies, and what it changed. You are the session the user talks to, so you put the questions to them and carry the answers back.

---

## 1. Check the state

Run from the repository's worktree. Note the current branch and the default branch (`git symbolic-ref --short refs/remotes/origin/HEAD`). If `.task/sessions` is missing or empty and `.task/` holds nothing else, say there is nothing to prepare and stop.

## 2. Extract

Start the `extract-sessions` agent in this repository. It reads the sessions listed in `.task/sessions`, finds each transcript by session id, and appends corrections, clarifications, decisions and discrepancies to `.task/`. It does not commit or promote anything.

If its report has items under "Needs from the user", put them to the user, and start the agent again with their answers. A listed session whose transcript is gone is reported as a discrepancy; mention it to the user and go on.

## 3. Consolidate

Start the `consolidate-docs` agent in this repository. It promotes what deserves promotion into the repository's docs, commits that, and deletes `.task/` once every entry is promoted, dropped with a reason, or handed back.

Its report may hand back items for the user: proposed cross-project rules for `~/.claude/rules`, candidate ADRs, choices outside the fence. Put them to the user. For what they approve, write the rule or run the `extract-adr` skill, and then start the `consolidate-docs` agent again so it can finish and delete `.task/`. Repeat until its status is done.

## 4. Check

- `.task/` is gone from the working tree.
- `git diff origin/<default branch>...HEAD --stat -- .task` is empty.
- The promoted docs are committed.

Report what was extracted, what was promoted and where, and what the user decided. Say that the branch is ready for a pull request.

Creating the pull request, and pushing to a branch that already has one, still need the user's approval, and the push and the creation are separate commands.
