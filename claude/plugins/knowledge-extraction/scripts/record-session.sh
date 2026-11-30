#!/usr/bin/env bash
# UserPromptSubmit hook.
#
# Records the session id in the repository's .task/sessions, one id per line,
# once per session, and commits .task/ on its own when an id was added. No commit
# on the default branch or a detached HEAD, nor during a merge, rebase or
# cherry-pick. Never blocks. Every failure mode (no jq, no id, not a repo, a
# failed commit) exits 0, and a skipped or failed commit prints a warning.
set -uo pipefail

if ! command -v jq >/dev/null 2>&1; then
    echo "knowledge-extraction: jq not found" >&2
    printf '{"systemMessage": "knowledge-extraction: session NOT recorded, jq not found"}\n'
    exit 0
fi

input="$(cat)"
sid="$(jq -r '.session_id // empty' <<<"$input")"
cwd="$(jq -r '.cwd // empty' <<<"$input")"
[ -n "$sid" ] && [ -n "$cwd" ] || exit 0
root="$(git -C "$cwd" rev-parse --show-toplevel 2>/dev/null)" || exit 0

mkdir -p "$root/.task" 2>/dev/null || exit 0
sessions="$root/.task/sessions"
# A short single-line append is atomic, so concurrent sessions cannot lose an id.
grep -qxF -- "$sid" "$sessions" 2>/dev/null && exit 0
echo "$sid" >>"$sessions"

warn() {
    echo "knowledge-extraction: $*" >&2
    jq -n --arg m "knowledge-extraction: $*" '{systemMessage: $m}'
}

branch="$(git -C "$root" symbolic-ref --short -q HEAD || true)"
# .task/ must never reach the default branch, so it is not committed there.
{ [ -n "$branch" ] && [ "$branch" != "main" ] && [ "$branch" != "master" ]; } || exit 0

# --absolute-git-dir: the marker paths below must not depend on the cwd.
gitdir="$(git -C "$root" rev-parse --absolute-git-dir)"
for marker in MERGE_HEAD CHERRY_PICK_HEAD REVERT_HEAD rebase-merge rebase-apply; do
    if [ -e "${gitdir}/${marker}" ]; then
        warn ".task/ NOT committed, a git operation is in progress"
        exit 0
    fi
done

ticket=""
if [[ "$branch" =~ ^(feature|fix)/(CORE-[0-9]+)- ]]; then
    ticket="${BASH_REMATCH[2]}: "
fi

# Stage and commit only .task/; --only leaves every other path as it was.
if ! git -C "$root" add -A -- .task >/dev/null 2>&1; then
    warn ".task/ NOT committed, staging failed"
    exit 0
fi
if ! git -C "$root" commit --only -q -m "${ticket}record session" -- .task >/dev/null 2>&1; then
    warn ".task/ commit FAILED, left staged"
fi
exit 0
