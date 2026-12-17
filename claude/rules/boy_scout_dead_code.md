When the work turns up dead code in a file it is already changing, and the user says to remove it, remove it on the same branch as its own commit. Do not open a cleanup ticket for it.

**Why:** In CORE-1534 the agent found two Terraform locals that nothing referenced, and proposed leaving them and filing a one-line Story. The user said: "kill those dead locals. Let's call it boy scouting". A ticket for a few lines costs more to write, triage and review than the removal, and the code is already in front of the author.

**How to apply:**
- The rule applies once the user has said to remove the code; until then, report what was found and offer the removal, as in [[work_inside_the_fence]].
- Verify first that nothing references it, with a grep over code, scripts, workflows and tests, and look at the consumption side as well (see [[inventory_before_removing]]).
- Put the removal in its own commit, say in the message how it was checked, and remove any doc note that describes the dead code (see [[fix_the_trigger]]).
- Verify as for any change of its type (see [[commit_at_stable_points]]): for Terraform, `terraform validate` and the format check, and a plan where the removed code could feed a resource.
- One request covers that one removal. It is a single data point, not permission to remove other dead code found later.
