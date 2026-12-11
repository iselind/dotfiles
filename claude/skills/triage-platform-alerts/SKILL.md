---
name: triage-platform-alerts
description: >
  Use when the user wants the platform's resource alerts (containers over- or under-provisioned, CPU throttling, memory near limit, node memory requests too high, requests or limits missing) turned into CORE Jira tickets in the NOW sprint, grouped by the repository that owns each workload.
argument-hint: "[plan]"
user-invocable: true
---

# Triage platform alerts into tickets

The input is the alerts firing in the clusters, the output is a small number of CORE tickets in the user's NOW sprint, one per owning repository, each carrying the measured usage that says what the requests and limits should be. Show the plan first and write to Jira only after the user confirms it.

With the argument `plan`, do steps 1 to 5 and show the plan from step 6, then stop: a dry run that writes nothing and does not ask for confirmation. It still reads Mimir, the clusters, Slack and Jira (the search for existing tickets), so the plan shows which tickets would be created, which would only get a comment, and which would be skipped as duplicates.

## Gotchas

- **Mimir is the source, Slack is not.** The alerts firing now come from `ALERTS{alertstate="firing"}` and the usage that sizes a request or limit comes from the same Mimir, reached through a port-forward (see [queries.md](queries.md), which also has the script). The Slack posts are Alertmanager messages that carry only a mean over the alert's window, never the peak or p95, and a long message is cut off. Use Slack for the permalink the ticket cites, and as the fallback when a cluster cannot be reached.
- **Read-only, and every cluster.** `kubectl` is limited to `get`, `describe` and the port-forward to `monitoring/mimir-query-frontend`, in the contexts `dev`, `md-dev`, `pm-dev`, `pi-dev`, `stage` and `production`. Never change anything. A context that is refused, or a login that has expired, is reported and skipped (ask the user to log in), never worked around.
- **A request reserves cluster capacity, a limit only caps bursts.** The waste the alerts are about is in the requests. A limit is judged by throttling and near-limit alerts. Say in a ticket which of the two is wrong, and never propose removing a CPU limit.
- **Alert percentages are of the limit, over a window that depends on the alert** (the text says which). Compare only values from the same alert name, and size from the measured peak and p95, not from them.
- **Pod names carry a rollout hash, and dev has preview deployments** (`-pr-NNN-` in the name). Strip the hash to get the workload. A preview deployment is its own workload and is never merged with the main one.
- **Environments differ.** Compare per cluster, never a maximum over a tier: a value shared by environments has to fit the busiest and still be sensible for the quietest.

### When Slack is the only source

Use it when Mimir cannot be reached, with these limits in mind. The posts read `FIRING|RESOLVED (severity) [env] | AlertName`, then one `*Summary:*` line per container or node, in the channels core-platform-dev, core-platform-stage and core-platform-production. The `[env]` part is `dev`, `md-dev`, `pm-dev` or `pi-dev` in the dev channel, and `core` or nothing in stage and production.

- `slack_read_channel` and `slack_read_thread` cut a long message after about six `*Summary:*` lines, ending in `...`. A channel with few alerts is read whole this way. `slack_search_public_and_private` with `in:#<channel>` returns more of each message but still cuts the largest, ending in `…` (the alphabetically last containers are lost). Work from the rows that come through intact, never reconstruct a cut line, and say in one line that the plan covers the readable rows only.
- Search results carry `Context before:` and `Context after:` blocks holding neighbouring messages, which are other alerts. Drop everything from those markers on, or pass `include_context: false`.
- `after:YYYY-MM-DD` excludes that day.
- Search for both `FIRING` and `RESOLVED`: throttling alerts flap for hours, so a firing message alone reports a resolved alert as open. A RESOLVED message lists only some of the containers, so a container's state is its latest mention in its channel and alert name.

## 1. Collect

For each cluster, start the port-forward and list the firing alerts with `mimir.py <port> firing`. Classify each alert by name:

- **Over-provisioned:** names containing `OverProvisioned`.
- **Under-provisioned:** `ThrottlingHigh`, `NearLimit` and `NodeMemoryRequestsHigh`, with their `Warning` and `Critical` forms.
- **Missing request or limit:** an alert about a container with no request or limit set. No such alert had been seen when this skill was written, so match on the alert's own wording and say in the plan if something unexpected shows up.

**Ignore every missing request/limit alert while any over- or under-provisioned alert is firing anywhere.** They only count in a run with no sizing alerts at all, and then they are tickets worded as "no request/limit set", never mixed into over or under.

Find the permalink of the latest Slack post for each alert name and channel, for the ticket. When Slack has no post for an alert, say so in the row instead of leaving it out.

## 2. Find the repository

Follow the pod up through whatever owns it until something carries a `source-repo` annotation; that is the repository. The path varies, since not everything is a Helm chart, so do not assume one. Most objects on the way carry no annotation: it is mostly on the pod itself or on the Flux object that deployed the workload, which the workload's `helm.toolkit.fluxcd.io/*` or `kustomize.toolkit.fluxcd.io/*` labels point to. Resolve all pods of a cluster in one pass (a script over `kubectl get ... -o json`) instead of one call per alert.

Resolve every workload against the dev tier's clusters, whichever tier the alert came from: what a repository deploys in stage and production is reflected in dev. A workload found in none of the dev clusters, which happens for a few that exist only in stage or production, is reported as not found in dev and gets the fallback below as a stated assumption.

If nothing on the way up has `source-repo` and `app.kubernetes.io/managed-by`, read on the object where the walk stops, is not `gitops`, the repository is `corero-eng/core-platform`.

Anything else, meaning `managed-by` is `gitops` but there is no usable `source-repo` (absent or `unknown`), goes in an **unresolved** group. That group should never exist: its presence is the finding, so it gets its own ticket that says the annotation or the ownership chain is broken and names the workloads.

## 3. Measure

For every repository that has a firing alert, run `mimir.py <port> usage --namespace '<regex of its namespaces>'` in every cluster where it runs (in the background, in parallel; see [queries.md](queries.md)). A row is one workload, container and resource (CPU or memory), with, per environment, the request, the limit, the 7-day mean, p95 and peak, and the throttling ratio for CPU.

- **Direction.** Over-provisioned when the request or limit is far above the p95 and peak. Under-provisioned when the container is throttled or its peak is close to the limit. Say whether the request, the limit or both are wrong.
- **Environments that differ** are one row flagged as diverging, with each environment's numbers, since a value shared by the environments has to fit all of them. A cluster with no workload is left out.
- **Node-level alerts** have no workload: group them by cluster under `core-platform`.
- A burst is not visible in a 5-minute rate. Check the throttling ratio before proposing a lower CPU limit, and for a JVM or other slow-start container say whether the data contains a start-up at all.

## 4. Check the alert before the workloads

If an over-provisioned alert fires for most containers in the fleet, or for a container that cannot be sized to satisfy it, the finding is the alert rule, not the repositories. Check with the whole-fleet recipe in [queries.md](queries.md): count how many containers across all namespaces the alert fires for, and whether a limit that covers the container's peak can also keep its mean above the alert's threshold. If not, do not make per-repository tickets for those rows. Say so in the plan, with the numbers, and leave the decision to the user.

## 5. Keep the number of tickets small

- **One ticket per repository, never per alert, container or environment.** The rows go in a table in that ticket.
- **At most 5 open tickets from this skill at any time, counting the ones that already exist.** Count the open tickets that carry the label below, whatever their number of rows. The number of tickets to create is 5 minus that count, and zero when it is already 5 or more. If more repositories qualify, order them critical first, then under before over, then by number of rows, then alphabetically by repository name, create that many and list the rest in the plan as not created.
- **No duplicate for an alert that already has a ticket.** Find the open ticket for the repository by label. The labels are this skill's own mechanism for finding its tickets again, not something the CORE project already uses: every ticket this skill creates carries `platform-alerts` and `alerts-repo-<repository name without the organisation>`. Search for open tickets with both labels in any sprint. If one exists, create nothing: add a comment with only the rows that are new or whose numbers have moved noticeably, and when there are none, post nothing and say so in the report. An existing ticket outside NOW is reported, not moved.
- A ticket that is finished does not suppress a new one: the alert still firing means the fix did not hold. Create a new ticket and link it to the old one with `Relates to`. Finished means Done, Closed, Resolved or Complete by status name: `Resolved` sits in the status category In Progress, so a `statusCategory != Done` filter counts it as open.
- **Tickets made by hand are not found by the label.** Also search the open CORE tickets for the repository and the words of the alert, and list what turns up in the plan as related, so the user decides. Do not link or comment on them.
- **Preview deployments (`-pr-NNN-`) are transient.** Leave them out of the tickets and list how many were left out per repository, since they vanish when the pull request merges.

## 6. Plan, confirm, create

Show the plan: per repository, the ticket to create or the comment to add, its rows, and any repository that hit the cap, any unresolved workload and any alert rule found wrong in step 4. Create nothing before the user confirms.

Tickets follow the CORE conventions in `~/.claude/rules/jira_core_project.md`: Story, project CORE, component Platform, assignee the user, in the sprint named `NOW`. Look up the sprint field with `discover` and do not guess its id. The description holds:

- what is observed, as a table with one row per workload and resource, labelled **over-provisioned**, **under-provisioned** or **no request/limit set**, naming whether the request, the limit or both are wrong, and with the measured request, limit, p95 and peak per environment (and the throttling ratio for CPU);
- a Slack permalink to the latest alert for each row;
- done when: the requests and limits of the listed containers fit their measured usage in every environment (headroom over the peak, no throttling, a request near the p95), and any alert that still fires for them is explained, for instance by the alert rule rather than the sizing. Silence is not the goal: an alert that correctly points at a wrong value stays.

Write it as a dated snapshot of what the alerts and the usage said, and leave out anything that is not likely to stay true.

## What this skill does not do

- It does not change manifests, resources or limits.
- It does not post to Slack or resolve alerts.
- It does not change the alert rules; a wrong rule is reported, and the user decides on a ticket for it.
- It does not start work on the tickets; `coordinate` picks them up from the sprint.
