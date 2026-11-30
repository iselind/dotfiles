---
name: prepare-pr
description: Use when a branch's work is finished and what its sessions taught has to be promoted into the repository's docs before a pull request is created.
---

# Prepare a branch for its pull request

The knowledge of a branch is spread over the sessions that worked on it, and their transcripts are the record. Before a pull request, that knowledge has to end up in the repository's docs. This skill runs the `consolidate-docs` agent, which reads the transcripts and promotes what deserves it, handles what it hands back, and then deletes the consolidated transcripts, and reviews the branch.

The agent cannot ask anything while it runs. It ends with a report: `Status`, what it `Reached`, what it needs from the user, what it decided inside the fence, discrepancies, the transcripts it read, and what it changed. You are the session the user talks to, so you put the questions to them and carry the answers back.

---

## 1. Check the state

Run from the repository's worktree. Note the current branch and the default branch (`git symbolic-ref --short refs/remotes/origin/HEAD`).

## 2. Consolidate

Start the `consolidate-docs` agent in this repository. It reads the transcripts of the branch's sessions in `~/.claude/projects/<this directory>/` (those newer than where the branch left the default branch, or all of them on the default branch, and the active session's, which is read as far as it goes), promotes what deserves promotion into the repository's docs, and commits that.

Its report may hand back items for the user: proposed cross-project rules for `~/.claude/rules`, candidate ADRs, choices outside the fence. Put them to the user. For what they approve, write the rule or run the `extract-adr` skill, and then start the agent again so it can finish. Repeat until its status is done.

## 3. Review

Run the `review` skill on the branch, after consolidation. Its fixes are made inside the fence and reported together. If a fix teaches something that belongs in the repo's docs, put it there and commit it.

## 4. Delete the transcripts

When the status is done, delete the files under "Transcripts read". Never delete the active session's transcript, which is the most recently modified one in the folder and is marked "(active)" in the list. It stays, and the next run reads it again. If the report lists none, delete none.

## 5. Check

- The promoted docs and the review's fixes are committed.
- The transcripts that were read are gone, and the active one is still there.

Report what was promoted and where, and what the user decided. Say that the branch is ready for a pull request.

Creating the pull request, and pushing to a branch that already has one, still need the user's approval, and the push and the creation are separate commands.
