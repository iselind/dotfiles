# knowledge-extraction

A Claude Code plugin that keeps `.task/` consistent with the sessions that
worked on a branch, so that the
[`prepare-pr`](../../skills/prepare-pr/SKILL.md) skill can extract what they taught
and [`consolidate-docs`](../../skills/consolidate-docs/SKILL.md) can promote it
into the repository's docs. It replaces the `correction`, `choose` and
`reconcile` skills, which never got invoked (see
[triggering.md](../../skills/triggering.md)). See "Phase agents" in the doc "Ways
of Working with AI" for the design.

## What it does

**On every prompt** (UserPromptSubmit hook), `scripts/record-session.sh` appends
the session id to `.task/sessions` in the repository containing the working
directory, one id per line, unless it is already listed. It creates `.task/` if
missing, never blocks and uses no model.

When it adds an id, it also commits **only `.task/`**, in its own commit
(`CORE-NNN: record session` on `{feature,fix}/CORE-NNN-*` branches, `record
session` on others). Other staged or unstaged changes are left untouched. This
is a deliberate exception to "commit only at stable points" in
`claude/rules/commit_at_stable_points.md`. There is no commit on `main`,
`master` or a detached HEAD (the id is still recorded), and none during a
merge, rebase or cherry-pick. A skipped or failed commit prints a warning and
leaves `.task/` staged; it never blocks the prompt.

`prepare-pr` invokes the 'extract-sessions' agent that reads those ids, finds
each transcript under `~/.claude/projects/`, and extracts entries using
`prompts/extract.md`.

The hook receives `session_id` and `cwd` as common input fields; see "Hook
events" > "UserPromptSubmit" and "Common input fields" in the hooks reference,
https://code.claude.com/docs/en/hooks.md (checked 2026-11-30).

**Before a push or PR** (PreToolUse hook on Bash), while `.task/` holds any
non-dotfile, the hook denies:

- `gh pr create`
- `git push` when the current branch has an `OPEN` pull request (`gh pr view`)

Every simple command in a chained command line is judged, so `gh pr create` is
denied even when it follows a `git push` that is itself allowed. Text inside
quoted strings and heredoc bodies is not treated as commands.

The denial lists the files and suggests running `consolidate-docs`. Deleting
`.task/` (what `consolidate-docs` does last) lifts the block.

`.task/` is version-controlled and must never be git-ignored.

## Limits

- Assumes a session does not switch branches and that there is one session per
  worktree. Ids only, no paths. A transcript that has been deleted cannot be
  extracted; that loss is accepted.
- The first push of a branch with no PR is allowed; enforcement begins at
  `gh pr create`. `.task/sessions` counts as content, so it blocks
  `gh pr create` until consolidation deletes `.task/`; that is intended.
- The guard fails open: no `jq`, `perl`, `gh`, or a failing `gh pr view`
  (auth, network), means the command is allowed. These cases are not silent:
  the hook prints a `systemMessage`, which Claude Code shows as a notice
  (`PreToolUse:Bash says: knowledge-extraction: push NOT checked ...`). "No pull
  request for this branch" and "not a git repo" are normal and stay silent.
  `record-session.sh` warns the same way when `jq` is missing or its commit is skipped or fails.
- `cd dir && git push` is judged by the session's working directory. A push of
  another branch through an explicit refspec is judged by the current branch.
- `git add -A` by hand can still put `.task/` into a work commit; the push guard
  is the backstop.

## Layout

```
.claude-plugin/plugin.json
hooks/hooks.json
scripts/record-session.sh    # UserPromptSubmit: add session id to .task/sessions, commit .task/
scripts/guard-push.sh        # PreToolUse: deny gh pr create / push to open PR
prompts/extract.md           # extraction instructions, used by extract-sessions
tests/run.sh                 # plain-bash tests, stub gh, temp git repos
```

Run the tests with `tests/run.sh`. Requires `jq`, `perl` and `git`.

## Install

`shell/bashrc` (sourced by `setup.sh`) defines a `claude` function that adds
`--plugin-dir` for every directory in `claude/plugins/` containing
`.claude-plugin/plugin.json`, so every CLI session started from that shell
loads the plugin (listed as `knowledge-extraction@inline`). IDE and desktop
sessions do not go through the function and do not load it.

A symlink into `~/.claude/plugins/` does **not** work: that directory is Claude
Code's own state, plugins placed there are not discovered, and linking the
directory itself would clobber that state. Check with `claude plugin list`.
