# Concerns

Open concerns about how Claude is set up to work: things felt to be missing or wrong that are not yet a rule, a skill change or a plan. Each entry says what the concern is and what has been tried, so that it can be picked up as a piece of work later. When one is resolved, remove it and point to where the resolution lives.

## The knowledge-extraction Stop hook shows as an error and floods the CLI (2026-11-12)

**Concern:** The turn-end re-prompt of the knowledge-extraction plugin is a Stop block. Claude Code labels any Stop block "Stop hook error", which the hook cannot change, and the whole prompt is sent as the `reason`, so the CLI shows it in full and pushes the useful output off the screen.

User, 2026-11-12: "the hook having executed and found stuff in .task/ would show up as a stop hook error. Calling it an error seem strange to me" and "the prompt produced on that 'error' is displayed in full in the CLI UI, which kind of obscures the UI's 'useful' output forcing me to scroll to see it."

**Idea:** Send a short `reason` that points at `prompts/extract.md`, so the CLI shows a line instead of the whole prompt. In `claude/plugins/knowledge-extraction/scripts/extract-on-stop.sh` the whole prompt file is passed to `jq` as the `reason`.

**Why it is here and not in the plugin's README:** Auto mode's classifier gave no verdict on any edit under `claude/plugins/knowledge-extraction/`, for a subagent, the main session and a user-typed skill alike, so the limit could not be added to the plugin's own "Known limits". Edits elsewhere in the repo went through. Move this into that README when edits there work.

**Not decided:** whether a short `reason` is enough, and whether the label can be avoided some other way, such as moving extraction to `SessionEnd` (see the "Phase agents" section of the doc "Ways of Working with AI").

## The knowledge-extraction hook commits `.task/` on `master` (2026-11-30)

**Concern:** `scripts/extract-on-stop.sh` skips committing `.task/` only when the branch is named `main`. This repository's default branch is `master`, so the hook commits `.task/` there at every turn end. Pushes of `master` then carry those commits to `origin/master`: on 2026-11-30 `origin/master` held 11 "record task knowledge" commits and a tracked `.task/` with four files. The way of working says `.task/` must never reach `origin/{main,master}`.

**Done:** the hook now skips both `main` and `master`, with a test for each. **Not decided:** whether the check should follow the repository's actual default branch instead of two names, and whether the history that carries `.task/` needs any treatment (the doc's caveat says squash-merging hides it, and a deleting commit leaves it). The tracked `.task/` files are gone from the tip of `origin/master` (deleted with a normal commit); the earlier "record task knowledge" commits stay in its history.
