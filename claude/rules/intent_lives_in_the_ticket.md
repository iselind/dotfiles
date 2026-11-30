Keep the why, the what and the fence of a task in its ticket, not in a `docs/plans/*.md` file. The ticket holds the durable intent and the progress across branches, and each branch starts by finding the gap between the ticket and the repositories as they are now.

**Why:** User said, in the doc "Ways of Working with AI": updating the ticket "might be enough instead of a `docs/plans/*.md` file. Those markdown files may be part of the reason I focus so much on the how." A plan file invites writing the how in detail, and a ticket that already holds the why, what and fence lets work be picked up after any branch by finding the new gap. It also cannot be assumed that `refine` has touched a ticket first, so a ticket may need reshaping before work starts.

**How to apply:**
- When starting or continuing work on a ticket, check that it holds the why, what, scope, must have, must avoid, good to have, conventions and sources, and fix what is missing before anything else (the `shape-ticket` skill defines this shape).
- Do not create a plan file to hold intent. Scratch that disappears with the task belongs in `.task/`, and what survives goes to the repository's docs through `consolidate-docs`.
- After a merge, update the ticket description or add a comment that says what the pull request contributed and what remains (see [[branch_never_crosses_the_pr_boundary]]).
- Whether a ticket can fully replace plan files is still an open question in the doc, so an existing plan file stays until the user decides.
