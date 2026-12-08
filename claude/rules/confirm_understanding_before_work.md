Do not start work on a task, meaning editing files, creating branches or changing external state, until the user has confirmed the understanding of it. Read the ticket, the epic if there is one, and the relevant repositories with their open PRs first. Then state the why, the what, the fence and the assumptions still standing, and wait for the user to confirm, correct or clarify. If the user does not confirm, rework the understanding and present it again.

**Exception: the `task-master` skill.** It states the understanding and records it in the ticket, but does not wait for the user. The user decided this when they said "let task-master run without waiting", having judged that the check that matters is the agent attempting to understand the task before implementing, and not their sign-off. Stop and ask there only where a standing assumption would change the scope, or the next step falls outside the fence. Outside that skill the gate below stands.

**Why:** User said, in the doc "Ways of Working with AI": the gate "is the one point where I stay in the loop. If I don't confirm, the understanding is reworked." Everything after it can run with little supervision only because the understanding was anchored with the user and not assumed. A rule is advisory, so it is a weak guarantee for this gate on its own; a hook that blocks edits until confirmation is optional until the user decides it must be enforced mechanically.

**How to apply:**
- Reading, searching and asking questions are fine before the confirmation. Edits, branches, commits and writes to Jira or other systems wait for it.
- Keep the statement short and checkable: why, what, done when, scope, must have, must avoid, good to have, conventions, assumptions, open questions (see [[separate_why_what_and_how]]).
- Answer what the repositories can answer before asking the user. Ask only where an assumption still needs resolving, or where different answers would change the scope.
- Once the understanding is confirmed, work inside its fence and ask only when something falls outside it (see [[work_inside_the_fence]]).
