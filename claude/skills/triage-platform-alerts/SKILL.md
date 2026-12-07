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
- **`slack_read_channel` and `slack_read_thread` cut a long message after about six `*Summary:*` lines, ending in `...`.** Use `slack_search_public_and_private` with `in:#<channel>` instead: it returns far more of each message, but still cuts the largest ones, ending in `…` (the alphabetically last containers are the ones lost). Work from the rows that come through intact and do not chase the rest: there is no point in covering every alert, since the tickets are capped anyway. Never reconstruct a cut line, and say in one line that the plan covers the readable rows only.
- **Search results carry `Context before:` and `Context after:` blocks** holding neighbouring messages, which are other alerts. Drop everything from those markers on, or their lines get credited to the wrong alert. Pass `include_context: false` where the tool allows it.
- **`after:YYYY-MM-DD` in a search excludes that day.** For everything since the 7th, use `after:` the 6th.
- **Search for both `FIRING` and `RESOLVED`.** Throttling alerts flap, firing and resolving every 5 to 20 minutes for hours; reading only the firing ones reports a resolved alert as open. An alert that flaps is reported as recurring, with how long it has been doing so.
- **Pod names carry a rollout hash, and dev has preview deployments** (`-pr-NNN-` in the name). Strip the hash to get the workload. A preview deployment is its own workload and is never merged with the main one.
- **A RESOLVED message lists only some of the containers.** A container's state is its latest mention in its channel and alert name, not the latest message as a whole.
- **Percentages are of the limit, over a window that depends on the alert** (the text says which). Compare only values from the same alert name.
- **`kubectl` is read-only here, and only against the dev tier.** Only `get` and `describe`, in the contexts `dev`, `md-dev`, `pm-dev` and `pi-dev`, the contexts of the same name as the `[env]` labels. Never query the `stage` or `production` contexts. A context that is refused is reported and skipped, never worked around.

## 1. Collect

Read each channel back far enough to see the latest mention of every alert still open. Classify each alert by name:

- **Over-provisioned:** names containing `OverProvisioned`.
- **Under-provisioned:** `ThrottlingHigh`, `NearLimit` and `NodeMemoryRequestsHigh`, with their `Warning` and `Critical` forms.
- **Missing request or limit:** an alert about a container with no request or limit set. No such alert had been seen when this skill was written, so match on the alert's own wording and say in the plan if something unexpected shows up.

**Ignore every missing request/limit alert while any over- or under-provisioned alert is open anywhere in the three channels.** They only count in a run with no sizing alerts at all, and then they are tickets worded as "no request/limit set", never mixed into over or under.

## 2. Find the repository

Follow the pod up through whatever owns it until something carries a `source-repo` annotation; that is the repository. The path varies, since not everything is a Helm chart, so do not assume one. Most objects on the way carry no annotation: it is mostly on the pod itself or on the Flux object that deployed the workload, which the workload's `helm.toolkit.fluxcd.io/*` or `kustomize.toolkit.fluxcd.io/*` labels point to. Resolve all pods of a cluster in one pass (a script over `kubectl get ... -o json`) instead of one call per alert.

Resolve every workload against the dev tier's clusters, whichever tier the alert came from: what a repository deploys in stage and production is reflected in dev. A workload found in none of the dev clusters, which happens for a few that exist only in stage or production, is reported as not found in dev and gets the fallback below as a stated assumption.

If nothing on the way up has `source-repo` and `app.kubernetes.io/managed-by`, read on the object where the walk stops, is not `gitops`, the repository is `corero-eng/core-platform`.

Anything else, meaning `managed-by` is `gitops` but there is no usable `source-repo` (absent or `unknown`), goes in an **unresolved** group. That group should never exist: its presence is the finding, so it gets its own ticket that says the annotation or the ownership chain is broken and names the workloads.

## 3. Merge across tiers

A tier is one or more environments: dev is `dev`, `md-dev`, `pm-dev` and `pi-dev`, and stage and production have one each today but may get more. A tier's value for a row is the highest value among its environments and pods. Do not report the spread inside a tier.

Two alerts are the same issue when they agree on repository, workload, container, resource (CPU or memory) and direction (over or under), and their percentages are within 1 percentage point of each other: 10.0% and 10.1% are the same issue, 5.4% and 15.5% are not.

- Same issue in several tiers: one row, with each tier's value.
- A tier with no alert is "no alert", never zero.
- Values further apart than the tolerance, or opposite directions in different tiers (over in dev, under in production): still one row, flagged as diverging with each tier's value, since a limit shared by the tiers cannot be set from one of them.
- Node-level alerts have no workload: group them by cluster and tier under `core-platform`.

## 4. Keep the number of tickets small

- **One ticket per repository, never per alert, container or tier.** The rows go in a table in that ticket.
- **At most 5 open tickets from this skill at any time, counting the ones that already exist.** Count the open tickets that carry the label below, whatever their number of rows. The number of tickets to create is 5 minus that count, and zero when it is already 5 or more. If more repositories qualify, order them critical first, then under before over, then by number of rows, then alphabetically by repository name, create that many and list the rest in the plan as not created.
- **No duplicate for an alert that already has a ticket.** Find the open ticket for the repository by label. The labels are this skill's own mechanism for finding its tickets again, not something the CORE project already uses: every ticket this skill creates carries `platform-alerts` and `alerts-repo-<repository name without the organisation>`. Search for open tickets with both labels in any sprint. If one exists, create nothing: add a comment with only the rows that are new or have moved outside the tolerance, and when there are none, post nothing and say so in the report. An existing ticket outside NOW is reported, not moved.
- A ticket that is finished does not suppress a new one: the alert still firing means the fix did not hold. Create a new ticket and link it to the old one with `Relates to`. Finished means Done, Closed, Resolved or Complete by status name: `Resolved` sits in the status category In Progress, so a `statusCategory != Done` filter counts it as open.
- **Tickets made by hand are not found by the label.** Also search the open CORE tickets for the repository and the words of the alert, and list what turns up in the plan as related, so the user decides. Do not link or comment on them.
- **Preview deployments (`-pr-NNN-`) are transient.** Leave them out of the tickets and list how many were left out per repository, since they vanish when the pull request merges.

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
