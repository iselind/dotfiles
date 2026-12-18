Run the `prepare-pr` skill before creating a pull request, never after. It consolidates what the branch's sessions taught into the repository's docs and reviews the branch.

**Why:** User said, after a PR was opened without it and `prepare-pr` was run afterwards: "run prepare-pr, that should have been done before we created the PR". Run afterwards, its fixes land as extra commits on a branch that already has reviewers and an automated review.

**How to apply:** When asked to open a PR, run `prepare-pr` first, then create the PR from the finished branch. If a PR is already open, run it anyway, then update the PR description and post any comments before pushing its commits, as in [[pr_text_before_push]]. Pushing to a branch with an open PR still needs the user's approval (see [[work_inside_the_fence]]).

Write the pull request text once, at the end, when the user and you both consider the work done, and do not keep a draft up to date while the branch changes.

**Why:** User said, when a draft of the PR description had been written before the branch was finished: "we don't have to maintain the PR draft. We should create that when we consider ourselves done, both of us." A draft written early goes stale with every later change and costs an edit each time.

**How to apply:** Do not write the PR description before the user says the work is done. When it is, write it fresh from the branch as it stands, after `prepare-pr`. This does not forbid noting a fact that a later PR description will need, such as a value a mocked tool supplied, in the commit message where it belongs.
