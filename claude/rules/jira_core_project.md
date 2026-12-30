---
name: jira-core-project
description: Context about the CORE Jira project — primary source of work, shared across company teams
metadata:
  type: reference
---

The CORE project in Jira (corero-cns.atlassian.net) is the primary source of work. It is shared across many company teams. The main teams active in CORE are:
- Patrik Iselind's team (currently a team of one — all filtering should use `currentUser()`)
- The CORElet team
- The chief architect, who has a significant number of tickets

Branches for CORE work follow the pattern `{feature,fix}/CORE-NNN-descriptive-title`. A single ticket may span multiple branches — not all work is done in one go.

Commit titles should be prefixed with the ticket key: `CORE-NNN: description`. This links the commit in Jira via the GitHub–Jira integration. Branch names and PRs are also linked automatically — never mention branch names in ticket descriptions.

**Why:** Helps avoid querying CORE as if it were a single-team project — always scope to currentUser() or a specific team rather than listing everything.

When creating tickets related to the user or their work, always set:
- `project`: CORE
- `customfield_10032` (Product/Component, cascading select): `{"value": "CORE", "child": {"value": "Platform"}}`

CORE has no `Task` issue type. The valid types are Epic, Story, Bug, Sub-task, Docs Story and Vulnerability; use Story for ordinary work and cleanup tickets. A Bug also requires Severity (`customfield_10033`), Where Found (`customfield_10039`) and Affects versions, and the field-options call returns no options for the first two, so their values cannot be looked up. When those values are unknown, create a Story. User: "just do a story if it's tricky with a bug".

**How to apply:** When listing CORE tickets, default to `assignee = currentUser()` unless asked for a broader view. When creating tickets, pre-fill project=CORE and component=Platform unless told otherwise. When planning a branch, check whether the ticket scope fits in one branch or needs scoping down first.

**Progress reports on a ticket** say what is true and what was found, not where the work sits in a branch or pull request. Shape them as "X is done", "Y turned out to be Z", or "while doing Z I found Y strange or in need of work". Do not write "this branch contributes" or similar: that framing goes stale quickly, and the GitHub–Jira integration already links the work. Leave out facts that do not live long, such as whether a resource is currently suspended, unless the report is a dated snapshot and says so.

**Why:** User said, about a draft comment that said what "this branch" contributes: "The 'this branch' framing will get outdated quickly", and later: "I stand by that being the wrong framing. That does not mean we shouldn't update Jira with progress reports." Before keeping a fact in a ticket or a doc, ask how long it stays true and valuable; a suspension status, in the user's words, "is just not long-lived enough".

**How to apply:** Write progress comments as a dated list of facts, findings and what each remaining item waits for. See [[intent_lives_in_the_ticket]] for what a ticket holds.

Closing a CORE ticket ("Complete") requires Fix Version and Fixed in Build #, also when no work was done on it. Set the build number to `0`, always. The fix version is `CORE-YY.RN`, where YY is the two-digit year and N the half of the year: `CORE-26.R2` is the second half of 2026.

An "Aikido Bug" has no "Complete" transition: close it through "Resolved" and then "Closed". Set Fix Version, Fixed in Build # (`0`) and Development Resolution ("Done/Fixed") on the "Resolved" step, since the screen of a direct "Closed" transition offers only Development Resolution. Seen on this issue type only (CORE-1538), so list the transitions with their fields before closing.
