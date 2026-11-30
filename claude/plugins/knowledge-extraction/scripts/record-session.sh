#!/usr/bin/env bash
# UserPromptSubmit hook.
#
# Records the session id in the repository's .task/sessions, one id per line,
# once per session. Makes no commit and never blocks. Every failure mode
# (no jq, no id, not a repo) exits 0.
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
grep -qxF -- "$sid" "$sessions" 2>/dev/null || echo "$sid" >>"$sessions"
exit 0
