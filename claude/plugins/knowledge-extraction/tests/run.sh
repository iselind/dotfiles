#!/usr/bin/env bash
# Plain-bash tests for the hook scripts. Usage: tests/run.sh
set -uo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GUARD="${HERE}/../scripts/guard-push.sh"
RECORD="${HERE}/../scripts/record-session.sh"

pass=0
fail=0
check() { # check <name> <condition-exit-status>
    if [ "$2" -eq 0 ]; then pass=$((pass + 1)); echo "ok   - $1"; else fail=$((fail + 1)); echo "FAIL - $1"; fi
}

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# Stub gh: `gh pr view ...` prints $GH_STATE, or fails when GH_STATE=error.
mkdir -p "$TMP/bin"
cat >"$TMP/bin/gh" <<'EOF'
#!/usr/bin/env bash
[ "${GH_STATE:-}" = "error" ] && { echo "HTTP 401: Bad credentials" >&2; exit 1; }
[ "${GH_STATE:-}" = "none" ] && { echo 'no pull requests found for branch "x"' >&2; exit 1; }
echo "${GH_STATE:-OPEN}"
EOF
chmod +x "$TMP/bin/gh"
export PATH="$TMP/bin:$PATH"

new_repo() { # new_repo <branch>
    local d
    d="$(mktemp -d -p "$TMP")"
    git -C "$d" init -q -b main
    git -C "$d" config user.email t@example.com
    git -C "$d" config user.name t
    echo base >"$d/base.txt"
    git -C "$d" add base.txt
    git -C "$d" commit -q -m base
    git -C "$d" checkout -q -b "$1"
    echo "$d"
}

guard_cmd() { # guard_cmd <dir> <command>
    jq -n --arg cwd "$1" --arg c "$2" '{cwd: $cwd, tool_name: "Bash", tool_input: {command: $c}}' | "$GUARD"
}
has_warning() { # has_warning <output> <substring>: valid JSON with a matching systemMessage
    jq -e --arg s "$2" '.systemMessage | contains($s)' <<<"$1" >/dev/null 2>&1
}
# restricted_path <omit...>: a PATH directory with every tool the hooks need except the omitted ones.
restricted_path() {
    local d tool omit
    d="$(mktemp -d -p "$TMP")"
    for tool in jq perl git sed find sort grep cat env bash dirname gh; do
        for omit in "$@"; do [ "$tool" = "$omit" ] && continue 2; done
        if [ "$tool" = gh ]; then ln -s "$TMP/bin/gh" "$d/gh"; else ln -s "$(command -v "$tool")" "$d/$tool"; fi
    done
    echo "$d"
}
denied() { grep -q '"permissionDecision": "deny"' <<<"$1"; }

# ---- Guard hook ------------------------------------------------------------
repo="$(new_repo feature/CORE-9-x)"

export GH_STATE=OPEN
out="$(guard_cmd "$repo" "git push")"
[ -z "$out" ]; check "guard: missing .task/ allows push" $?

mkdir -p "$repo/.task"
touch "$repo/.task/.gitkeep"
out="$(guard_cmd "$repo" "git push")"
[ -z "$out" ]; check "guard: .gitkeep only allows push" $?

echo x >"$repo/.task/corrections.md"
out="$(guard_cmd "$repo" "git push origin HEAD")"
denied "$out"; check "guard: push with open PR is denied" $?
grep -q 'consolidate-docs' <<<"$out"; check "guard: deny reason suggests consolidate-docs" $?
grep -q 'corrections.md' <<<"$out"; check "guard: deny reason lists the files" $?

out="$(guard_cmd "$repo" "git -C $repo push")"
denied "$out"; check "guard: git -C push is denied" $?
out="$(guard_cmd "$repo" "make test && git push")"
denied "$out"; check "guard: push after && is denied" $?
out="$(guard_cmd "$repo" "FOO=1 git push")"
denied "$out"; check "guard: env-prefixed push is denied" $?

out="$(guard_cmd "$repo" 'git commit -m "docs: explain git push and gh pr create"')"
[ -z "$out" ]; check "guard: push text inside a commit message is ignored" $?
out="$(guard_cmd "$repo" "git commit -m \"\$(cat <<'EOF'
note about
git push
EOF
)\"")"
[ -z "$out" ]; check "guard: multi-line quoted text is ignored" $?
out="$(guard_cmd "$repo" "cat >notes.md <<'EOF'
it's recorded: run x && gh pr create
git push
EOF")"
[ -z "$out" ]; check "guard: unquoted heredoc body is ignored" $?
out="$(guard_cmd "$repo" "cat >notes.md <<-EOF
	git push
	EOF
git push")"
denied "$out"; check "guard: a push after a <<- heredoc is still denied" $?
out="$(guard_cmd "$repo" "cat >notes.md <<'EOF'
body
EOF
gh pr create --title x")"
denied "$out"; check "guard: PR creation after a heredoc is still denied" $?
out="$(guard_cmd "$repo" "cat <<< \"x\" && git push")"
denied "$out"; check "guard: a here-string is not mistaken for a heredoc" $?
out="$(guard_cmd "$repo" "git status")"
[ -z "$out" ]; check "guard: unrelated command is allowed" $?

out="$(guard_cmd "$repo" "gh pr create --title x")"
denied "$out"; check "guard: gh pr create is denied" $?

GH_STATE=none out="$(guard_cmd "$repo" "git push -u origin x && gh pr create --title x")"
denied "$out"; check "guard: push then gh pr create in one command is denied" $?
GH_STATE=none out="$(guard_cmd "$repo" "git push -u origin x
gh pr create --title x")"
denied "$out"; check "guard: push then gh pr create on two lines is denied" $?
GH_STATE=none out="$(guard_cmd "$repo" "git -C $repo push -u origin x; gh pr create")"
denied "$out"; check "guard: git -C push then gh pr create is denied" $?
GH_STATE=none out="$(guard_cmd "$repo" "git push -u origin x && git status")"
[ -z "$out" ]; check "guard: chained push without a PR creation is still allowed" $?

GH_STATE=CLOSED out="$(guard_cmd "$repo" "git push")"
[ -z "$out" ]; check "guard: closed PR allows push" $?
GH_STATE=none out="$(guard_cmd "$repo" "git push")"
[ -z "$out" ]; check "guard: no PR allows push" $?
GH_STATE=error out="$(guard_cmd "$repo" "git push" 2>/dev/null)"
! denied "$out"; check "guard: gh failure allows push" $?

rm "$repo/.task/corrections.md"
out="$(guard_cmd "$repo" "gh pr create")"
[ -z "$out" ]; check "guard: empty .task/ allows gh pr create" $?

# ---- Warnings are visible (systemMessage) ---------------------------------------
repo="$(new_repo feature/CORE-77-warn)"
mkdir -p "$repo/.task"
echo x >"$repo/.task/corrections.md"
input_push="$(jq -n --arg cwd "$repo" '{cwd: $cwd, tool_input: {command: "git push"}}')"

GH_STATE=error out="$(guard_cmd "$repo" "git push" 2>/dev/null)"
has_warning "$out" "gh pr view failed"; check "warn: gh failure shows a systemMessage" $?
! denied "$out"; check "warn: gh failure still allows the push" $?
GH_STATE=none out="$(guard_cmd "$repo" "git push" 2>/dev/null)"
[ -z "$out" ]; check "warn: no PR for the branch stays silent" $?

out="$(PATH="$(restricted_path gh)" "$GUARD" <<<"$input_push" 2>/dev/null)"
has_warning "$out" "gh not found"; check "warn: missing gh shows a systemMessage" $?
out="$(PATH="$(restricted_path jq)" "$GUARD" <<<"$input_push" 2>/dev/null)"
has_warning "$out" "DISABLED, jq not found"; check "warn: guard without jq shows valid JSON systemMessage" $?
out="$(PATH="$(restricted_path perl)" "$GUARD" <<<"$input_push" 2>/dev/null)"
has_warning "$out" "DISABLED, perl not found"; check "warn: guard without perl shows a systemMessage" $?
out="$(GH_STATE=OPEN guard_cmd "$repo" "git status" 2>/dev/null)"
[ -z "$out" ]; check "warn: unrelated command stays silent" $?
rm -r "$repo/.task"
GH_STATE=error out="$(guard_cmd "$repo" "git push" 2>/dev/null)"
[ -z "$out" ]; check "warn: empty .task/ stays silent even if gh would fail" $?

# ---- Session index ---------------------------------------------------------
record_in() { # record_in <dir> <session_id>
    jq -n --arg cwd "$1" --arg s "$2" '{cwd: $cwd, session_id: $s}' | "$RECORD"
}
repo="$(new_repo feature/CORE-5-sessions)"
head_before="$(git -C "$repo" rev-parse HEAD)"
out="$(record_in "$repo" sess-a)"
[ "$(cat "$repo/.task/sessions")" = "sess-a" ] && [ -z "$out" ]; check "record: adds the session id, silently" $?
record_in "$repo" sess-a
[ "$(wc -l <"$repo/.task/sessions")" -eq 1 ]; check "record: same id again is idempotent" $?
record_in "$repo" sess-b
record_in "$repo" sess-a
[ "$(cat "$repo/.task/sessions")" = "$(printf 'sess-a\nsess-b')" ]; check "record: a second id is appended in order" $?
mkdir -p "$repo/sub"
record_in "$repo/sub" sess-c
grep -qx sess-c "$repo/.task/sessions"; check "record: a subdirectory resolves to the repo root" $?
[ "$(git -C "$repo" rev-parse HEAD)" = "$head_before" ] && [ -z "$(git -C "$repo" log --format=%s -- .task)" ]; check "record: makes no commit" $?
plain="$(mktemp -d -p "$TMP")"
out="$(record_in "$plain" sess-a)"; rc=$?
[ "$rc" -eq 0 ] && [ -z "$out" ] && [ ! -e "$plain/.task" ]; check "record: outside a repo does nothing" $?
echo '{"cwd": "'"$repo"'"}' | "$RECORD"
[ "$(wc -l <"$repo/.task/sessions")" -eq 3 ]; check "record: no session_id records nothing" $?
payload="$(jq -n --arg cwd "$repo" '{cwd: $cwd, session_id: "sess-z"}')"
out="$(PATH="$(restricted_path jq)" "$RECORD" <<<"$payload" 2>/dev/null)"
has_warning "$out" "jq not found"; check "record: warns when jq is missing" $?
! grep -qx sess-z "$repo/.task/sessions"; check "record: nothing recorded when jq is missing" $?

echo
echo "passed: $pass, failed: $fail"
[ "$fail" -eq 0 ]
