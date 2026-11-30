# Concerns

Open concerns about how Claude is set up to work: things felt to be missing or wrong that are not yet a rule, a skill change or a plan. Each entry says what the concern is and what has been tried, so that it can be picked up as a piece of work later. When one is resolved, remove it and point to where the resolution lives.

## The knowledge-extraction hook commits `.task/` on `master` (2026-11-30)

**Concern:** The knowledge-extraction plugin's former turn-end hook skipped committing `.task/` only when the branch was named `main`. This repository's default branch is `master`, so it committed `.task/` there at every turn end. Pushes of `master` then carry those commits to `origin/master`: on 2026-11-30 `origin/master` held 11 "record task knowledge" commits and a tracked `.task/` with four files. The way of working says `.task/` must never reach `origin/{main,master}`.

**Done:** the hook skipped both `main` and `master`, with a test for each, until it was retired in favour of the session index (`scripts/record-session.sh`), which also skips both and commits only when it adds a session id. **Not decided:** whether the check should follow the repository's actual default branch instead of two names, and whether the history that carries `.task/` needs any treatment (the doc's caveat says squash-merging hides it, and a deleting commit leaves it). The tracked `.task/` files are gone from the tip of `origin/master` (deleted with a normal commit); the earlier "record task knowledge" commits stay in its history.

## Does `extract-sessions` cover a whole transcript? (2026-11-30)

**Concern:** The first real run of the `extract-sessions` agent (`claude/agents/extract-sessions.md`) skipped everything already recorded by hand and wrote only the earlier part of the session, so it is not known whether it replaces per-turn extraction. It also did not read raw tool records. **Tried:** one run, 44 s and 45k tokens. **Open:** a spot check of a run on a session with no hand-written `.task/` entries, comparing what it finds against the transcript. When that is done, remove this entry.
