---
name: task-master
description: >
  Use when starting or continuing work on a Jira ticket: understanding the task, confirming that understanding, and finding how much of the remaining gap can be done on the next branch before it reaches a PR boundary, implementing it, and preparing the pull request.
argument-hint: "[CORE-NNN]"
user-invocable: true
---

# Work a ticket, one branch at a time

Nothing is built until the user has confirmed the understanding of the task. The ticket holds the why, the what and the fence, so each branch starts by finding the gap between the ticket and the repos as they are now, and ends at a PR boundary. `refine` may or may not have touched the ticket; this skill does not assume it did.

State lives in three places. The ticket holds durable intent and progress across branches. The session transcripts hold the corrections and clarifications until consolidation. The repo's docs hold what survives, in the PR. Do not write the understanding or the gap to a file.

---

## 1. Build context

Use the ticket key from the argument, the conversation, or the branch name (`{feature,fix}/CORE-NNN-*`). Read the ticket in full with its comments, the epic if one is attached, and any earlier gap-analysis comment.

Name the repos the ticket concerns, from its text and the Jira development info, and ask if the choice is unclear. For each, `git fetch origin`, then read at `origin/main` (`git show origin/main:<path>`, `git log origin/main -- <paths>`), never the working tree. Look at the open PRs and ongoing workflows that touch the same paths: part of the ticket may already be on its way in.

Work happens in the ticket's worktrees under `~/code/worktrees/<ticket>/<repo>/`. If the session is not in one, say so before going further and ask whether to create them; `worktree add <ticket> <repo>` creates one, detached at the default branch.

## 2. Shape the ticket

Verify the ticket against its shape, and fix what is missing, as `~/.claude/skills/shape-ticket/SKILL.md` describes in steps 2 to 4, and post the assessment and the marker as its steps 5 and 6 describe, the marker once nothing is open. A ticket already in shape is left as it is, but still gets whichever of the two it lacks. Convert any how in the ticket into conventions, and mark assumptions as assumptions.

Answer what the repos can answer before asking the user. Ask only where an assumption still needs resolving, or where the answer cannot be found in the repos and different answers would change the scope.

## 3. Confirm the understanding

Present, briefly: the why, the what, the fence, the assumptions still standing, and the open questions. Wait for the user to confirm, correct or clarify. If the user does not confirm, rework the understanding and present it again.

Do not edit files or create branches before this confirmation. Reading is fine.

## 4. Find the gap

The gap is the difference between today and the goal. The ticket's "Done when" says how to tell it is empty: check each item it lists, and where it says the user judges, ask them. When the gap is empty, the task is done: say so and stop.

Compare what the ticket asks for with what the repos contain at the fetched `origin/main`, and with the open PRs found in step 1. An earlier analysis comment is stale if `git log <sha>..origin/main -- <paths>` is non-empty for any path it recorded. Do not use the Jira `updated` field, since our own writes change it.

Check each Done-when item with the method it names, and use only read-only access. Where the repos cannot answer it (state outside them, another team's system, a deployed result), say that the repos cannot settle it and either check the named source or say what was not checked. When something you observe is attributed to a component, take its owner from its own metadata (labels, annotations, source reference), not from a similar name. A partial or failed read is reported as partial and is not used to conclude.

When the gap includes removing or changing something that others may depend on, follow `~/.claude/rules/inventory_before_removing.md`. Include consumers that do not follow the default branch: per-engineer deployments, repositories that are not checked out, and anything built from an older revision. Say which kinds you could not check, and put that in the ticket comment so that the next branch starts from it.

## 5. Scope the branch

Find the PR boundary in each repo: the earliest point where changes have to be deployed before work can continue, or where the implementation is complete. A repo may document where its boundary falls; follow that. The branch covers the gap up to that boundary and no further.

Say what the branch will do, what is left for later branches and what they wait for. Draft a comment for the ticket that reports facts and findings, such as "X is done" or "while doing Z I found Y": what is true now, what was found, and what each remaining item waits for. Do not frame it around the branch. Leave out facts that will not stay true for long, unless the comment is a dated snapshot and says so. It is posted in step 6.

Show the proposed change and wait for approval before every change to a ticket's description. A comment is posted without showing it first, and what was posted is reported afterwards. Jira descriptions and comments are Markdown, not wiki markup. Do not put branch names in the ticket; the GitHub integration links them.

## 6. Confirm and give leave

Ask the user to confirm the scope of the branch, the repo's worktree it is done in, and that implementation may start. This is the go-ahead. Until it is given, nothing is implemented. Once it is given, the work inside the confirmed scope proceeds without further checkpoints, and the user is asked again only for what falls outside it.

After the go-ahead, post the ticket comment from step 5, and say afterwards what it says.

## 7. Implement

Start the `implement-branch` agent in the repo's worktree, so that the implementation stays out of this conversation's context. Its brief is all it has, so write it to stand alone: the ticket's why, what, done-when and fence, the confirmed scope of this branch, what is left for later branches and what they wait for, the PR boundary, and the ticket key.

It cannot ask anything while it runs and ends with a phase report. When its status is `stopped`, put what it needs to the user, in the report's words, and continue the same agent with the answers (`SendMessage`). Repeat until the status is `done`. Check the report's verification and docs lines: if the supporting test or document for a change is missing, or the docs a change touches were not looked at, send it back.

## 8. Prepare the pull request

Run the `prepare-pr` skill. It promotes what the sessions taught into the repo's docs, reviews the branch and reports it ready. Creating the pull request, and pushing to a branch that already has one, still need the user's approval, and the push and the creation are separate commands.

When the branch is merged and deployed, running this skill again starts the next one from the updated ticket.
