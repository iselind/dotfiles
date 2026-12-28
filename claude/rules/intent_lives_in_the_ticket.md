Keep the why, the what and the fence of a task in its ticket, not in a `docs/plans/*.md` file. The ticket holds the durable intent and the progress across branches, and each branch starts by finding the gap between the ticket and the repositories as they are now.

**Why:** User said, in the doc "Ways of Working with AI": updating the ticket "might be enough instead of a `docs/plans/*.md` file. Those markdown files may be part of the reason I focus so much on the how." A plan file invites writing the how in detail, and a ticket that already holds the why, what and fence lets work be picked up after any branch by finding the new gap. It also cannot be assumed that `refine` has touched a ticket first, so a ticket may need reshaping before work starts.

**How to apply:**
- When starting or continuing work on a ticket, check that it holds the why, what, done when, scope, must have, must avoid, good to have, conventions and sources, and fix what is missing before anything else (the `shape-ticket` skill defines this shape).
- Do not create a plan file to hold intent. What the sessions teach goes to the repository's docs through `consolidate-docs`.
- After a merge, update the ticket description or add a comment that says what the pull request contributed and what remains (see [[branch_never_crosses_the_pr_boundary]]).
- Whether a ticket can fully replace plan files is still an open question in the doc, so an existing plan file stays until the user decides.

When part of a ticket's work moves to another ticket, such as a sub-task, comment on the original ticket saying what moved, what stays and what is next.

**Why:** After the corelet docs work of CORE-955 moved to a sub-task, the user asked whether CORE-955 showed that, so that a fresh `/task-master` run on it would pick up the next piece of work and not the moved one. It did not say so clearly, and a comment had to be added. A session that starts from the ticket has only what the ticket says.

**How to apply:** Post the comment when creating the other ticket, and name the earlier statements on the original that it replaces.
