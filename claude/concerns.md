# Concerns

Open concerns about how Claude is set up to work: things felt to be missing or wrong that are not yet a rule, a skill change or a plan. Each entry says what the concern is and what has been tried, so that it can be picked up as a piece of work later. When one is resolved, remove it and point to where the resolution lives.

## Does `consolidate-docs` cover a whole transcript? (2026-11-30)

**Concern:** `consolidate-docs` now reads the session transcripts directly, with no intermediate `.task/` step, and `prepare-pr` deletes them afterwards. The earlier extraction agent skipped what had already been recorded by hand and did not read raw tool records, so it is not known whether one pass over a whole transcript finds what matters. A miss is final once the transcript is deleted. **Open:** a spot check on a real branch's transcripts, comparing what the agent promotes against what a manual read finds, and whether very long transcripts need splitting. When that is done, remove this entry.

## A coordinating session above a ticket's worktrees (2026-11-30)

**Concern:** Each session works in one repository's worktree, and its transcript is kept in that worktree's project folder, which is what `consolidate-docs` reads. A session started in the ticket's folder, `~/code/worktrees/<ticket>/`, to coordinate between the worktrees of a multi-repo ticket does not fit: its transcript lands in the ticket folder's project folder, and the folder is not a git repository. **Not decided:** whether such a coordinator is needed at all. **Open:** revisit when a real multi-repo ticket shows the need, and then decide how it hands work to the per-repo sessions (see `rules/one_session_per_repo.md`) and which repo's docs receive what it learned. When that is decided, remove this entry.
