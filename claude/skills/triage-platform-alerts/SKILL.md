---
name: triage-platform-alerts
description: >
  Use when the user wants the resource alerts posted in the Slack channels core-platform-dev, core-platform-stage and core-platform-production (containers over- or under-provisioned, CPU throttling, memory near limit, node memory requests too high, requests or limits missing) turned into CORE Jira tickets in the NOW sprint, grouped by the repository that owns each workload.
argument-hint: "[plan]"
user-invocable: true
---

# Triage platform alerts into tickets

The input is the three channels, the output is a small number of CORE tickets in the user's NOW sprint, one per owning repository. Show the plan first and write to Jira only after the user confirms it.

With the argument `plan`, do steps 1 to 4 and show the plan from step 5, then stop: a dry run that writes nothing and does not ask for confirmation. It still reads Slack, the clusters and Jira (the search for existing tickets), so the plan shows which tickets would be created, which would only get a comment, and which would be skipped as duplicates.

## Gotchas

- **The posts are Alertmanager bot messages.** Each reads `FIRING|RESOLVED (severity) [env] | AlertName`, then one `*Summary:*` line per container or node. The `[env]` part is `dev`, `md-dev`, `pm-dev` or `pi-dev` in the dev channel, and `core` or nothing in stage and production.
- **`slack_read_channel` truncates long messages with `...`.** Read the full text through the thread or a search before counting anything. If a message stays truncated, say which one and do not reconstruct the missing lines.
- **Pod names carry a rollout hash, and dev has preview deployments** (`-pr-NNN-` in the name). Strip the hash to get the workload. A preview deployment is its own workload and is never merged with the main one.
- **A RESOLVED message lists only some of the containers.** A container's state is its latest mention in its channel and alert name, not the latest message as a whole.
- **Percentages are of the limit, over a window that depends on the alert** (the text says which). Compare only values from the same alert name.
- **`kubectl` is read-only here.** Only `get` and `describe`. The tier-to-context mapping is `dev`, `md-dev`, `pm-dev` and `pi-dev` to the contexts of the same name, stage to `stage`, and production to `production`. A context that is refused is reported and skipped, never worked around.

## 1. Collect

Read each channel back far enough to see the latest mention of every alert still open. Classify each alert by name:

- **Over-provisioned:** names containing `OverProvisioned`.
- **Under-provisioned:** `ThrottlingHigh`, `NearLimit` and `NodeMemoryRequestsHigh`, with their `Warning` and `Critical` forms.
- **Missing request or limit:** an alert about a container with no request or limit set. No such alert had been seen when this skill was written, so match on the alert's own wording and say in the plan if something unexpected shows up.

**Ignore every missing request/limit alert while any over- or under-provisioned alert is open anywhere in the three channels.** They only count in a run with no sizing alerts at all, and then they are tickets worded as "no request/limit set", never mixed into over or under.

## 2. Find the repository

Follow the pod up through whatever owns it until something carries a `source-repo` annotation; that is the repository. The path varies, since not everything is a Helm chart, so do not assume one. For a pod that no longer exists, start from its workload in the cluster the alert came from.

If nothing on the way up has `source-repo` and `app.kubernetes.io/managed-by` is not `gitops`, the repository is `corero-eng/core-platform`.

Anything else, meaning `managed-by` is `gitops` but there is no usable `source-repo` (absent or `unknown`), goes in an **unresolved** group. That group should never exist: its presence is the finding, so it gets its own ticket that says the annotation or the ownership chain is broken and names the workloads.

## 3. Merge across tiers

Two alerts are the same issue when they agree on repository, workload, container, resource (CPU or memory) and direction (over or under), and their percentages are within 5 percentage points of each other.

- Same issue in several tiers: one row, with each tier's value.
- A tier with no alert is "no alert", never zero.
- Values further apart than the tolerance, or opposite directions in different tiers (over in dev, under in production): still one row, flagged as diverging with each tier's value, since a limit shared by the tiers cannot be set from one of them.
- Node-level alerts have no workload: group them by cluster and tier under `core-platform`.

## 4. Keep the number of tickets small

- **One ticket per repository, never per alert, container or tier.** The rows go in a table in that ticket.
- **At most 10 new tickets per run.** If more repositories qualify, order them critical first, then under before over, create the first 10 and list the rest in the plan as not created.
- **No duplicate for an alert that already has a ticket.** Find the open ticket for the repository by label: every ticket this skill creates carries `platform-alerts` and `alerts-repo-<repository name without the organisation>`. Search for open tickets with both labels in any sprint. If one exists, create nothing: add a comment with only the rows that are new or have moved outside the tolerance, and when there are none, post nothing and say so in the report. An existing ticket outside NOW is reported, not moved.
- A ticket that is Done does not suppress a new one: the alert still firing means the fix did not hold. Create a new ticket and link it to the old one with `Relates to`.

## 5. Plan, confirm, create

Show the plan: per repository, the ticket to create or the comment to add, its rows, and any repository that hit the cap or any unresolved workload. Create nothing before the user confirms.

Tickets follow the CORE conventions in `~/.claude/rules/jira_core_project.md`: Story, project CORE, component Platform, assignee the user, in the sprint named `NOW`. Look up the sprint field with `discover` and do not guess its id. The description holds:

- what is observed, as a table with one row per workload and resource, labelled **over-provisioned**, **under-provisioned** or **no request/limit set**, with the value per tier;
- a Slack permalink to the latest alert for each row;
- done when: none of the listed alerts fires in any tier.

Write it as a dated snapshot of what the alerts said, and leave out anything that is not likely to stay true.

## What this skill does not do

- It does not change manifests, resources or limits.
- It does not post to Slack or resolve alerts.
- It does not start work on the tickets; `coordinate` picks them up from the sprint.
