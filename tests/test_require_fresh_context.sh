#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK="$SCRIPT_DIR/../claude/plugins/guards/hooks/require-fresh-context.sh"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fail=0
check() {
    local desc="$1" expected="$2" prompt="$3" transcript="$4" code=0
    jq -n --arg p "$prompt" --arg t "$transcript" \
        '{hook_event_name: "UserPromptSubmit", prompt: $p, transcript_path: $t}' \
        | "$HOOK" >/dev/null 2>&1 || code=$?
    if [[ "$code" == "$expected" ]]; then echo "PASS: $desc"; else echo "FAIL: $desc (exit $code, expected $expected)"; fail=1; fi
}

# What /clear leaves in a new session's transcript: its own record, no assistant turn.
cat > "$TMP/fresh.jsonl" <<'J'
{"type":"user","message":{"role":"user","content":"<local-command-caveat>x</local-command-caveat>"}}
{"type":"user","message":{"role":"user","content":"<command-name>/clear</command-name>"}}
J
cp "$TMP/fresh.jsonl" "$TMP/used.jsonl"
echo '{"type":"assistant","message":{"role":"assistant","content":[{"type":"text","text":"hi"}]}}' >> "$TMP/used.jsonl"

check "task-master in a fresh session passes" 0 "/task-master CORE-955" "$TMP/fresh.jsonl"
check "task-master in a used session is blocked" 2 "/task-master CORE-955" "$TMP/used.jsonl"
check "task-master without arguments in a used session is blocked" 2 "/task-master" "$TMP/used.jsonl"
check "another prompt in a used session passes" 0 "work on CORE-955" "$TMP/used.jsonl"
check "a skill whose name starts with task-master passes" 0 "/task-master-lite x" "$TMP/used.jsonl"
check "an unreadable transcript passes" 0 "/task-master CORE-955" "$TMP/missing.jsonl"

exit "$fail"
