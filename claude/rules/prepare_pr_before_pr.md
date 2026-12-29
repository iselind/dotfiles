Run the `prepare-pr` skill before creating a pull request, never after. It consolidates what the branch's sessions taught into the repository's docs and reviews the branch.

**Why:** User said, after a PR was opened without it and `prepare-pr` was run afterwards: "run prepare-pr, that should have been done before we created the PR". Run afterwards, its fixes land as extra commits on a branch that already has reviewers and an automated review.

**How to apply:** Run `prepare-pr` first, then create the PR from the finished branch, whether the user asked for the PR or it is a draft created without asking (see [[work_inside_the_fence]]). If a PR is already open, run it anyway, then update the PR description and post any comments before pushing its commits, as in [[pr_text_before_push]]. Pushing to that branch then needs no approval (see [[work_inside_the_fence]]).

Write the pull request text once, when the branch's work is finished, and do not keep a draft up to date while the branch changes.

**Why:** User said, when a draft of the PR description had been written before the branch was finished: "we don't have to maintain the PR draft. We should create that when we consider ourselves done, both of us." A draft written early goes stale with every later change and costs an edit each time.

**How to apply:** Do not write the PR description while the branch is still being worked on. The work is finished when the user says so, or when the confirmed scope of the branch is implemented and `prepare-pr` has run, which is enough for a draft. Then write it fresh from the branch as it stands. This does not forbid noting a fact that a later PR description will need, such as a value a mocked tool supplied, in the commit message where it belongs.
