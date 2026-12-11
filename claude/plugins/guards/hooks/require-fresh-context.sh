#!/usr/bin/env bash
# UserPromptSubmit hook: refuses a `/task-master` prompt typed into a session that already
# has history. The skill reads the ticket and the repositories itself and records what it
# understood in the ticket, so earlier conversation can only colour that understanding.
#
# A session counts as fresh while its transcript holds no assistant turn: what `/clear`
# leaves behind is the command's own record, which has none. Exit code 2 blocks the prompt
# and shows stderr to the user. Anything this hook cannot read lets the prompt through.
set -uo pipefail

input="$(cat)"
prompt="$(jq -r '.prompt // ""' <<<"$input" 2>/dev/null)" || exit 0

[[ "$prompt" =~ ^[[:space:]]*/task-master([[:space:]]|$) ]] || exit 0

transcript="$(jq -r '.transcript_path // ""' <<<"$input" 2>/dev/null)" || exit 0
[ -f "$transcript" ] || exit 0

if jq -r 'select(.type == "assistant") | "x"' "$transcript" 2>/dev/null | grep -q x; then
    {
        echo "task-master starts on a fresh context. Run /clear, then repeat:"
        echo "  ${prompt}"
    } >&2
    exit 2
fi
