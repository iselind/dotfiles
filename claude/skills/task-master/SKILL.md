---
name: task-master
description: >
  Use when starting or continuing work on a Jira ticket: understanding the task, stating that understanding, and finding how much of the remaining gap can be done on the next branch before it reaches a PR boundary, implementing it, and preparing the pull request.
argument-hint: "[CORE-NNN]"
user-invocable: true
---

# Work a ticket, one branch at a time

This skill starts on a fresh context: `/clear`, then `/task-master <ticket>`. The `guards` plugin blocks the command in a session that already has history, and the skill reads the ticket and the repos itself, so nothing from earlier conversation is needed.

Nothing is built until the understanding of the task has been stated and checked against the ticket and the repos. The skill does not wait for the user: the understanding is put on record in the ticket, where the user can correct it, and the skill runs on. The ticket holds the why, the what and the fence, so each branch starts by finding the gap between the ticket and the repos as they are now, and ends at a PR boundary. `refine` may or may not have touched the ticket; this skill does not assume it did.

State lives in three places. The ticket holds durable intent and progress across branches. The session transcripts hold the corrections and clarifications until consolidation. The repo's docs hold what survives, in the PR. Do not write the understanding or the gap to a file.

---

## 1. Build context

Use the ticket key from the argument, the conversation, or the branch name (`{feature,fix}/CORE-NNN-*`). Read the ticket in full with its comments, the epic if one is attached, and any earlier gap-analysis comment.

Name the repos the ticket concerns, from its text and the Jira development info, and ask if the choice is unclear. For each, `git fetch origin`, then read at `origin/main` (`git show origin/main:<path>`, `git log origin/main -- <paths>`), never the working tree. Look at the open PRs and ongoing workflows that touch the same paths: part of the ticket may already be on its way in.

Work happens in the ticket's worktrees under `~/code/worktrees/<ticket>/<repo>/`. If the session is not in one of them, offer to hand the ticket to a new session, as `~/.claude/rules/worktrees_outside_repos.md` describes under "Starting work on a ticket", and wait for the answer: on a yes, run `worktree task <ticket> <repo>` for the ticket's primary repo, say which session was started, and stop. On a no, and for any further repo the ticket needs, create the worktree without asking: `worktree add <ticket> <repo>` creates one, detached at the default branch.

### Related signals

Before the understanding is stated, look for what Aikido and the environments' alerts already say about what the ticket touches. They show concerns the ticket's author may not have seen, and they bear on the why, the what and the fence stated in step 3. The two sources reach different things, so each applies to different tickets:

- **Aikido** looks at the repositories and the cloud resources they describe, not at a running cluster: a ticket can concern an image, a dependency, Terraform, code or a workflow, for example, and Aikido may have findings on it. Use it for a ticket that changes anything a repository holds, whether or not a cluster workload is involved.
- **Alerts in Mimir** cover what runs in the clusters. Use them for a ticket that touches a workload there.

Skip a source for a ticket it does not reach, such as documentation or tooling, since unscoped results are only noise. The search is read-only, and what it finds is a dated snapshot for the ticket comment of step 5. A finding does not widen the fence by itself, but it can challenge it. One the ticket does not cover goes in the comment as a finding. A high or critical one that bears on what the ticket changes (a critical vulnerability in the image the ticket hardens, a high finding on the Terraform module it edits, an alert firing on the workload it changes) is put to the user as a question about the fence, in the words of step 3's "stop and ask", before the branch is scoped: the ticket's fence may be too narrow for it, or the work may be worth doing differently or not at all. The user decides whether it moves the fence.

Scope each search by what the ticket touches, taken from the repos after the ticket is read: for Aikido the repository, the changed paths (a finding names its file in `issue_file`), images, packages and modules; for Mimir the namespaces and workloads.

- **Aikido.** Use the plugin's issue list, in the CORE workspace (`workspace_name`), not the plugin's default one.
  - A number in an `app.aikido.dev/issues/<id>/detail` link is an issue group id, not an issue id. Match it against `issue_group_id`; looking it up as an issue id returns "not found".
  - Search every issue type the tool offers (its `issue_types` parameter lists them), not only vulnerabilities: an end-of-life finding is a type of its own. Filter by `repo_name` or `container_name` where the ticket gives one, match `issue_file` against the paths it touches, and filter by severity to keep a long list readable.
  - If the sign-in fails, say so and carry on without it. Do not report the step as done.
- **Alerts in Mimir.** The ruler writes every alert it evaluates to the `ALERTS` series, so a range query finds alerts that fired and resolved within the window, which a look at what is firing now would miss. Port-forward `monitoring/mimir-gateway` in each of `dev`, `stage` and `production` that the ticket concerns, query with `X-Scope-OrgID: corero-operations`, and look at the last hour: `sum by (alertname,namespace,severity) (count_over_time(ALERTS{alertstate="firing"}[1h]))`, narrowed to the ticket's namespaces and workloads. A rarely firing alert needs a longer window, so state the window used. Production needs the `production` AWS profile; if a cluster cannot be reached, say which and go on. Where an alert is already a ticket, link it, and leave turning alerts into tickets to `triage-platform-alerts`. Stop every port-forward you started.

Report in the comment what was searched (workspace, environments, window) and what was not, besides what was found. The values of any secret that turns up are not copied into the ticket.

## 2. Shape the ticket

Verify the ticket against its shape, and fix what is missing, as `~/.claude/skills/shape-ticket/SKILL.md` describes in steps 2 to 4. A ticket already in shape is left as it is. Convert any how in the ticket into conventions, and mark assumptions as assumptions.

Answer what the repos can answer before asking the user, their docs (README, `CONVENTIONS.md`, ADRs, `docs/`) included. Ask only as the "When to ask" section of `~/.claude/skills/shape-ticket/SKILL.md` allows.

## 3. State the understanding

State, briefly: the why, the what, the fence, the assumptions still standing, and the open questions. This is the check that the task is understood before anything is built; it is not a gate on the user. Do not wait for a reply. Carry on, and put the statement into the ticket comment of step 5 so a correction can be made there.

Stop and ask only when an assumption still standing passes the test in the "When to ask" section of `~/.claude/skills/shape-ticket/SKILL.md` and neither the ticket nor the repos' docs can settle it, or when the next step falls outside the fence. A repo's documented guidance, such as where its PR boundary falls, is followed and cited, not asked about. Edits and branches still come only after steps 4 and 5, which are read-only.

## 4. Find the gap

The gap is the difference between today and the goal. The ticket's "Done when" says how to tell it is empty: check each item it lists, and where it says the user judges, ask them. When the gap is empty, the task is done: say so and stop. Do not move the ticket to "Complete" (see "Ticket status" below).

Compare what the ticket asks for with what the repos contain at the fetched `origin/main`, and with the open PRs found in step 1. An earlier analysis comment is stale if `git log <sha>..origin/main -- <paths>` is non-empty for any path it recorded. Do not use the Jira `updated` field, since our own writes change it.

Check each Done-when item with the method it names, and use only read-only access. Where the repos cannot answer it (state outside them, another team's system, a deployed result), say that the repos cannot settle it and either check the named source or say what was not checked. When something you observe is attributed to a component, take its owner from its own metadata (labels, annotations, source reference), not from a similar name. A partial or failed read is reported as partial and is not used to conclude.

When the gap includes removing or changing something that others may depend on, follow `~/.claude/rules/inventory_before_removing.md`. Include consumers that do not follow the default branch: per-engineer deployments, repositories that are not checked out, and anything built from an older revision. Say which kinds you could not check, and put that in the ticket comment so that the next branch starts from it.

## 5. Scope the branch

Find the PR boundary in each repo: the earliest point where changes have to be deployed before work can continue, or where the implementation is complete. A repo may document where its boundary falls; follow that. The branch covers the gap up to that boundary and no further.

Say what the branch will do, what is left for later branches and what they wait for. Draft a comment for the ticket that holds the understanding from step 3 and reports facts and findings, such as "X is done" or "while doing Z I found Y": what is true now, what was found, and what each remaining item waits for. Do not frame it around the branch. Leave out facts that will not stay true for long, unless the comment is a dated snapshot and says so. It is posted in step 6.

A change to the ticket's description or a comment is written without showing it first, and what was written is reported afterwards. Jira descriptions and comments are Markdown, not wiki markup. Do not put branch names in the ticket; the GitHub integration links them.

## 6. Record and go on

Post the ticket comment from step 5, say afterwards what it says, move the ticket to "In Progress" (see "Ticket status" below), and start implementing. There is no go-ahead to wait for. The work inside the scope stated in step 5 proceeds without checkpoints, and the user is asked only for what falls outside it. The pull request is created in step 8.

## 7. Implement

Start the `implement-branch` agent in the repo's worktree, so that the implementation stays out of this conversation's context. Its brief is all it has, so write it to stand alone: the ticket's why, what, done-when and fence, the confirmed scope of this branch, what is left for later branches and what they wait for, the PR boundary, and the ticket key.

It cannot ask anything while it runs and ends with a phase report. When its status is `stopped`, put what it needs to the user, in the report's words, and continue the same agent with the answers (`SendMessage`). Repeat until the status is `done`. Check the report's verification and docs lines: if the supporting test or document for a change is missing, or the docs a change touches were not looked at, send it back.

## 8. Prepare the pull request

Run the `prepare-pr` skill. It promotes what the sessions taught into the repo's docs, reviews the branch and reports it ready. Push the working branch to origin.

Create the pull request as a draft (`gh pr create --draft`), without asking where `~/.claude/rules/work_inside_the_fence.md` allows it and with the user's approval elsewhere. The user marks it ready for review when they want reviewers on it, and approves its deploy. A deploy that another branch cannot simply undo is flagged at the top of the description (`~/.claude/rules/flag_irreversible_deploys_in_prs.md`). Pushing to the branch needs no approval, whether or not a pull request is open; when one is open, update its description and post reply comments first. Once the pull request exists, whether it was created in this session or was already open, move the ticket to "In Review" (see "Ticket status" below).

## 9. After the merge: deploy and verify

A merged pull request deploys in three tiers, one after the other: the dev tier (the environments whose `tier` in `env/*.tfvars` is `dev`, the `*dev` environments), then the stage tier, then the production tier. The stage and production deploys wait for the user's approval. The user says when each tier has deployed; until then do not poll the workflows or check the clusters, and do not start the next branch's work in that repository.

- When the user says a tier is done, run the deployment checks for it, read-only: the checks the ticket's Done-when and the pull request description name, in every environment of that tier. If a cluster login has expired, ask the user to run it (`! aws sso login ...`) instead of working around it. Production needs the `production` AWS profile. Say what was checked, what was not, and anything odd (for example a pod restart), as a message to the user.
- Do not post to the ticket per tier. Hold what each tier showed in the conversation, and post one comment when all three tiers have been checked: a dated snapshot of what is done, what was found, what was not checked, and what each remaining item waits for (see step 5). Post it without asking first, and report what it says. Leave the ticket's status to the user.
- When the three tiers are checked, running this skill again starts the next branch from the updated ticket.

---

## Ticket status

The ticket's status follows the work. It moves to "In Progress" when work starts on a branch (step 6) and to "In Review" when a pull request for it exists (step 8). A ticket that spans several branches because of PR boundaries moves back and forth between the two, once per branch. That is expected, not a sign of something wrong.

- Move it with `getTransitionsForJiraIssue` and `transitionJiraIssue`: look up the transition whose target is the wanted status, and do not guess its id. A ticket already in the wanted status is left as it is. If the workflow offers no such transition from the current status, say so in the report and carry on; do not work around it.
- Like a Jira comment, a transition needs no approval first: do it and report it.
- The skill never moves a ticket to "Complete" (the final status of the CORE workflow). Whether the ticket is done is the user's judgment, since the gap can be empty in the repos while state outside them, such as a deployed result or another team's work, is not. Say when the gap looks empty and leave the status to the user.
