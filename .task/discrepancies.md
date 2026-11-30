
## 2026-11-27 — Doc vs repo rules: "Round" and worktree layout
Expected: the doc "Ways of Working with AI" and the rules in `claude/rules/` to agree. Observed: the doc's glossary and Iterate section still say "Round" while `claude/rules/branch_never_crosses_the_pr_boundary.md` says to call it the branch. The doc puts worktrees at `~/code/worktrees/<ticket>/<repo>`, while `claude/rules/worktrees_outside_repos.md` suggests sibling `<repo>-<ticket>` directories; `~/code/worktrees` does not exist. Depends on: which wording and layout the new rules and start script adopt. Unresolved; raised with the user.

## 2026-11-27 — task-master location and its output target
Expected: the `task-master` skill to be absent from main, as the user said. Observed: absent on master; it exists as one commit (63ae144) on `origin/feature/task-master`, and an older version was deleted from master in history. It writes `.task/understanding.md` and `.task/gap.md`, while the doc says intent belongs in the ticket, so reviving it means changing its output target. Unresolved; raised with the user.

## 2026-11-27 — The consolidate-docs agent's Edit was blocked by auto mode
Expected: the agent, whose definition lists Edit and Write, could promote knowledge and commit. Observed: its Edit call was rejected because auto mode's classifier gave no verdict, so it stopped with nothing written. Depended on: the promotion, the commit and the `.task/` deletion. Not resolved: the user decides whether to allow the edit or apply it; the agent definition does not yet say how to report a blocked tool call.

## 2026-11-30 — The same Edit was blocked for the main session too
Expected: once the user allowed the edit to `claude/plugins/knowledge-extraction/README.md`, the main session could make it. Observed: auto mode's classifier gave no verdict on that Edit here as well, with the note that retrying gets the same answer, so it was not retried or done another way. Depended on: the commit, the `.task/` deletion and the `claude/concerns.md` cleanup. Not resolved: the user applies the bullet or changes the classifier setting for that path.

## 2026-11-30 — Running consolidate-docs directly did not avoid the blocked Edit
Expected (from the user: the skill "successfully did its job without any resistance from the classifier" before it became an agent): running the skill in the main session would get through. Observed: the same Edit to `claude/plugins/knowledge-extraction/README.md` was skipped again by auto mode's classifier (no verdict, "retrying will get the same answer"), so the block follows that edit and not the agent shape. Depended on: promoting the Stop-hook limit, the commit, the `.task/` deletion and the `claude/concerns.md` cleanup. Not resolved: the cause of the skip is unknown (path, wording of the bullet, or something else); the user applies the bullet, or it is left out.
