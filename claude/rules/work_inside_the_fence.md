Work autonomously inside the fence of the task, and stop to ask only when a decision falls outside it or was not covered before. When there are several findings to resolve (review findings, verification problems, PR comments), resolve them all inside the fence without stopping between them, and report together at the end.

The fence is the task's scope, what it must have, what it must avoid, what is good to have and its task-specific conventions, as confirmed with the user. Where no fence has been confirmed, it is what the user asked for.

**Why:** User said, replacing an earlier request to resolve findings one by one so they could review each: "I've recently started to ask Claude to not honor the 'keep me in the loop with one concern at a time' approach and let go of that control while still allowing Claude to ask for clarifications and have me make the choices when going outside the fence or what has previously been covered." Reviewing every change keeps the user attached to the work, and the aim is to work at a higher level and stay in the loop only where their judgment is needed.

User, later: "pushing don't require my approval as long as there's no PR active for the branch." A branch with no open PR has no reviewers and no automated review to disturb, so a push there is easy to undo and costs nothing.

User, once CORE-1598 made pull request deploys to one environment queue instead of colliding on the Terraform state lock: "it should no longer matter if there's a PR or not for a branch, it should be safe to push regardless." The reason a push to a branch with an open PR needed approval was mechanical coordination, and the deploy workflow now does that.

User, about Jira comments: "I usually don't need to see the draft before a jira comment is posted. I could still need the draft for changes to the description though." A comment adds to the record and can be edited or deleted, while a description change rewrites what the ticket says.

User agreed that Claude creates draft pull requests without asking, but only where opening one cannot deploy to a shared or personal environment without approval (CORE-1654). Opening or pushing to a pull request can deploy it, which overwrites what is being checked there and can apply what is hard to undo.

**How to apply:**
- Inside the fence, decide, note the decision where the user will find it (the report, the ticket, the commit message), and continue. Do not ask "Ready for the next?".
- Stop and ask when the next step goes outside the fence, contradicts something already settled, or needs a fact only the user has. Ask the one question that unblocks the work, with the options you see.
- A skill or agent whose procedure names its own approval step, such as a change to a ticket's description or an `extract-adr` commit, keeps it. A Jira comment needs no approval first: post it and report what it says. Outward-facing or hard-to-reverse actions, such as deleting remote state, still need the user's approval. Apart from the draft PRs described below, this rule does not widen what is authorised. Pushing a branch does not need approval, whether or not a PR is open. When a PR is open, update its description and post reply comments first (see [[pr_text_before_push]]).
- Create a draft PR (`gh pr create --draft`) without asking when opening it cannot deploy to a shared or personal environment without approval: nothing deploys from it, the deploy goes to an instance of that PR's own, or the deploy waits for a required reviewer. Check this in the repository each time: read the workflows that run on `pull_request`, and for a deploy that waits on a GitHub environment, whether that environment has required reviewers (`gh api repos/{owner}/{repo}/environments`). Ask first when the check fails or does not settle it. A PR that is ready for review rather than a draft still needs approval.
- Marking a PR ready for review and approving a waiting deploy stay with the user. Claude acts with the user's GitHub credentials, so an approval from Claude would remove the gate that makes the draft safe to create.
- Committing at a stable point still applies (see [[commit_at_stable_points]]).
