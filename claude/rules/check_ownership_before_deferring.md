Before treating a consumer as a constraint, or moving work to a later branch or ticket because of it, check whether the repository you are in owns that consumer (its chart, its release) and can change it now.

**Why:** In CORE-955 the agent chose a design around a consumer it took for fixed, and then moved that consumer's switch to a ticket of its own. The user corrected it twice, "but for Authentik we do own the helm authentik-config" and "Authentik is kept in core-platform so we should be able to make that adjustment inline, right?". The switch fitted the branch, and the new ticket was not needed.

**How to apply:** Read where the consumer's chart and release come from before naming it as the reason for a design or a split. What waits for no deployment goes into the branch at hand (see [[branch_never_crosses_the_pr_boundary]]).
