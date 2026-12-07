---
name: coordinate
description: >
  Use when the user wants to work on several of their CORE tickets in parallel: reads the NOW sprint, orders the unfinished tickets, and starts a background session per ticket and repository, a shaping session for a ticket that is not shaped and a task-master session for one that is, at most three at a time.
argument-hint: "[plan | status]"
user-invocable: true
---

# Coordinate parallel sessions

This session chooses tickets and starts and watches the sessions that work them. It does not work a ticket itself, and it does not answer a session's questions for the user: the sessions it starts hold the gates (understanding, branch scope, changes to a ticket's description, pull request creation), and those stay with the user.

One session works one ticket in one repository, in that ticket's worktree (`~/code/worktrees/<ticket>/<repo>/`), so its transcript lands in that worktree's project folder for `prepare-pr` and `consolidate-docs`. Parallelism is separate sessions, not subagents.

Starting a session and removing a worktree go through `worktree` (`shell/bin/worktree`): `worktree claude <ticket> <repo> [prompt]` creates the worktree if needed and starts a background session named `<ticket>-<repo>`, refusing when one of that name runs; `worktree rm <ticket> <repo>` removes a worktree that holds nothing unpushed. A ticket has at most one worktree per repository, so a second branch of a ticket in the same repository waits until the earlier branch's worktree is gone.

With no argument, or `plan`, do steps 1 to 4. `status` does step 5 only.

---

## 1. Read the NOW sprint

The input is the user's NOW sprint: their personal sprint, which accumulates finished items. Query it with JQL scoped to `assignee = currentUser()` and the sprint, and filter by status: finished means Done, Closed or Resolved. Everything else is unfinished.

An epic in the sprint stands for its unfinished children. Expand it with a `parent = <epic>` query and leave out the finished ones. Do not rank: the sprint is already the user's choice of what matters now.

## 2. Order

Read each unfinished ticket's issue links, using both link types named `Block` and `5 - Block` (the team uses both). A ticket blocked by an unfinished ticket does not start until that one is finished, and a ticket that is not blocked can start now. Where the direction or the order is unclear, for example a chain of children with no links, put the question to the user and do not guess.

## 3. Classify

For each ticket that can start now, find:

- **Repository.** From the ticket's latest comment beginning "Assessment as of" (written by `shape-ticket`), else from the ticket's text and its Jira development info. Most tickets are in `core-platform`, so that is the default when nothing points elsewhere. Repositories listed as sources are not repositories the work changes. A ticket that clearly concerns several repositories is one session per repository, and the user links them by hand.
- **Shaped or not.** Read the ticket's comments for the marker comment "Shaped by <owner> shape-ticket" (written by `shape-ticket`). A ticket with the marker is shaped. A ticket without it is not, whatever its description looks like.
- **Already running.** A session named `<ticket>-<repo>` in `claude agents --json` that is not done. Leave it alone.
- **Waiting on a pull request.** An earlier branch of the ticket with an open pull request, or a worktree for the ticket and repository that already exists with no running session. Report it; do not start a second worktree.
- **Repository busy.** One session that changes a repository at a time: while a `task-master` session, or any session the user started by hand, is running in a repository, no other `task-master` session starts in that repository, whatever the ticket's size. Sessions that change one repository edit the same files and meet at merge, and most tickets in `core-platform` also deploy. Such a ticket waits, and the plan says what it waits for. A `shape-ticket` session changes nothing in the repository, since it reads it at `origin/main` and writes only to Jira, so it is not held back by a busy repository. The user may allow an exception when confirming the plan, for example for a ticket that only changes documentation.
- **Deploying.** One at a time: when a pull request that deploys to the dev cluster is open, no other deploying pull request starts until the user says so (see the next section). The deploy paths are those listed in `deploy-pr-to-dev.yml` in core-platform. The assessment comment says whether a cluster-affecting change is expected; without one, ask the user when the ticket plausibly changes cluster state. Nothing reports yet whether a branch's diff touches the paths.

## 4. Present the plan, then start

Show the plan and change nothing before the user confirms it: the tickets in order, and for each the repository, the session it would start (`shape-ticket` or `task-master`), what it waits for, and any deploy conflict. At most three sessions are active at once, counting the ones already running, and at most one `task-master` session per repository; the rest wait in the list.

On confirmation, start each session with `worktree claude <ticket> <repo> "<prompt>"`, the prompt being `/shape-ticket <ticket>` or `/task-master <ticket>`. A shaping session runs ahead as a background session that waits for the user, so shaping can finish before its ticket is reached. When a ticket is shaped, its `task-master` session is the next one for that ticket, started the same way.

A started session stops at its own first gate and waits for the user. Do not attach to it, answer for it or confirm anything for it.

## 5. Status

Show which sessions run, from `claude agents --json` and `ListAgents`: name, state (`busy`, `idle`, `done`, `blocked`) and what each waits for (`waitingFor`). Say which need the user, and offer to start the next ticket in the list when a slot is free. In the agent view (`claude agents`), the left arrow jumps between sessions.

A session that has finished its branch is cleaned up with `worktree rm <ticket> <repo>` once its pull request is merged and the user agrees; the command refuses when work would be lost.

## What this skill does not do

- It does not write to Jira, create pull requests or merge anything.
- It does not read Slack or Aikido; alerts become tickets in a separate skill and enter through the sprint.
- It does not start a session for an existing pull request's branch; `worktree` has no mode for that yet.
