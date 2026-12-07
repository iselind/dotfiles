Run the `prepare-pr` skill before creating a pull request, never after. It consolidates what the branch's sessions taught into the repository's docs and reviews the branch.

**Why:** User said, after a PR was opened without it and `prepare-pr` was run afterwards: "run prepare-pr, that should have been done before we created the PR". Run afterwards, its fixes land as extra commits on a branch that already has reviewers and an automated review.

**How to apply:** When asked to open a PR, run `prepare-pr` first, then create the PR from the finished branch. If a PR is already open, run it anyway, then update the PR description and post any comments before pushing its commits, as in [[pr_text_before_push]]. Pushing to a branch with an open PR still needs the user's approval (see [[work_inside_the_fence]]).
