#!/bin/sh
# Tests for the two hook scripts. Run from the repository root:
#
#     sh tests/hooks.sh
#
# Everything happens in a temporary folder that is removed afterwards.

here=$(cd "$(dirname "$0")/.." && pwd)
P="$here/guard/scripts"
T=$(mktemp -d "${TMPDIR:-/tmp}/seven hours test.XXXXXX") || exit 1   # a space in the path, on purpose
trap 'chmod -R u+w "$T" 2>/dev/null; rm -rf "$T"' EXIT
CLAUDE_PROJECT_DIR="$T"; export CLAUDE_PROJECT_DIR

pass=0; fail=0
ok() { pass=$((pass + 1)); echo "PASS  $1"; }
no() { fail=$((fail + 1)); echo "FAIL  $1"; }
check() { if [ "$1" = "$2" ]; then ok "$3"; else no "$3 (got: $1)"; fi; }

# A Stop event for session $1. Its last message quotes a session id, which must never count.
stop() { printf '{"session_id":"%s","hook_event_name":"Stop","stop_hook_active":false,"last_assistant_message":"said \\"session_id\\": \\"quoted\\""}' "${1:-sess-1}" | sh "$P/keep-going.sh"; }
blocks() { case "$1" in *'"decision":"block"'*) echo yes ;; '') echo no ;; *) echo odd ;; esac; }
tool() { printf '%s' "$1" | sh "$P/ledger.sh"; }
status() { awk 'NR > 1 && /^---/ { exit } /^status:/ { sub(/^status:[ \t]*/, ""); print }' "$T/night/brief.md"; }
brief() {   # brief <status line> <session line or empty> <until_epoch line or empty>
  mkdir -p "$T/night"
  {
    echo "---"; echo "$1"
    [ -n "$2" ] && echo "$2"
    [ -n "$3" ] && echo "$3"
    echo "slip_confirmed: yes"; echo "---"; echo "# Tonight"; echo "- [ ] a"
  } > "$T/night/brief.md"
  rm -f "$T/night/.nudges" "$T/night/.time-is-up"
}
future=$(( $(date +%s) + 3600 ))
past=$(( $(date +%s) - 60 ))
CALL='{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"ls"}}'

# --- nothing happens outside a night
check "$(blocks "$(stop)")" no "no night folder: stop is not blocked"
tool "$CALL"
[ ! -e "$T/night/ledger.tsv" ] && ok "no night folder: ledger writes nothing" || no "no night folder: ledger wrote"

# --- an active night keeps its own session going
brief "status: active" "session: sess-1" "until_epoch: $future"; echo "started" > "$T/night/log.md"
out=$(stop sess-1)
check "$(blocks "$out")" yes "active night: stop is blocked"
case "$out" in '{"decision":"block","reason":"'*'"}') ok "active night: output is one JSON object" ;; *) no "active night: output shape" ;; esac
check "$(cat "$T/night/.nudges")" 1 "active night: first nudge counted"
check "$(blocks "$(stop sess-2)")" no "another session in the same folder is left alone"
brief "status: active" "session: quoted" "until_epoch: $future"
check "$(blocks "$(stop sess-1)")" no "a session id quoted inside a message does not count"

# --- nudges: three in a row without progress, then let go
brief "status: active" "session: sess-1" "until_epoch: $future"
a=$(stop); b=$(stop); c=$(stop); d=$(stop)
check "$(blocks "$a")$(blocks "$b")$(blocks "$c")$(blocks "$d")" yesyesyesno "lets go after three nudges without progress"
stop > /dev/null; sleep 1; echo "## did a thing" >> "$T/night/log.md"; stop > /dev/null
check "$(cat "$T/night/.nudges")" 1 "progress in the log resets the count"

# --- how the brief is read
brief "status: active" 'session: ${CLAUDE_SESSION_ID}' "until_epoch: $future"
check "$(blocks "$(stop whoever)")" yes "placeholder session line: applies to any session"
brief "status: active" "" "until_epoch: $future"
check "$(blocks "$(stop whoever)")" yes "no session line: applies to any session"
brief 'status: "active"' "session: sess-1" "until_epoch: \"$future\""
check "$(blocks "$(stop)")" yes "quoted values are read"
brief "status: active" "session: sess-1" ""
check "$(blocks "$(stop)")" no "no return time: the guard does nothing"
brief "status: active" "session: sess-1" "until_epoch: 2026-12-24T07:00:00"
check "$(blocks "$(stop)")$(status)" noactive "a return time that is not ten digits: the guard does nothing"
brief "status: done" "session: sess-1" "until_epoch: $future"; echo "status: active (this is body text)" >> "$T/night/brief.md"
check "$(blocks "$(stop)")" no "only the frontmatter is read"
brief "status: active" "session: sess-1" "until_epoch: $future"
awk '{ printf "%s\r\n", $0 }' "$T/night/brief.md" > "$T/night/b.tmp" && mv "$T/night/b.tmp" "$T/night/brief.md"
check "$(blocks "$(stop)")" yes "a brief with Windows line endings is read"

# --- the report ends the night, but only a report from this night
brief "status: active" "session: sess-1" "until_epoch: $future"
echo "# old report" > "$T/night/report.md"; sleep 1; touch "$T/night/brief.md"
check "$(blocks "$(stop)")" yes "a report older than the brief does not end the night"
sleep 1; echo "# Morning report" > "$T/night/report.md"
check "$(blocks "$(stop)")" no "a report newer than the brief ends the night"
rm -f "$T/night/report.md"

# --- done and paused
brief "status: done" "session: sess-1" "until_epoch: $future"; check "$(blocks "$(stop)")" no "status done: stop is not blocked"
brief "status: paused" "session: sess-1" "until_epoch: $future"; check "$(blocks "$(stop)")" no "status paused: stop is not blocked"
tool "$CALL"
[ ! -e "$T/night/ledger.tsv" ] && ok "status paused: ledger writes nothing" || no "status paused: ledger wrote"

# --- the return time
brief "status: active" "session: sess-1" "until_epoch: $past"
out=$(stop)
case "$out" in *'"decision":"block"'*'has passed'*) ok "past the return time: asks once for the report" ;; *) no "past the return time: first stop (got: $out)" ;; esac
check "$(status)" active "past the return time: still active while the report is written"
tool "$CALL"
[ -s "$T/night/ledger.tsv" ] && ok "past the return time: the ledger keeps recording" || no "past the return time: ledger stopped"
check "$(blocks "$(stop)")" no "past the return time: the second stop is not blocked"
check "$(status)" expired "past the return time: the brief is then marked expired"
grep -q '^# Tonight' "$T/night/brief.md" && ok "marking expired keeps the rest of the brief" || no "marking expired damaged the brief"
rm -f "$T/night/ledger.tsv"

# --- a night folder that cannot be written never holds a session
brief "status: active" "session: sess-1" "until_epoch: $future"
chmod a-w "$T/night"
check "$(blocks "$(stop)")" no "unwritable night folder: stop is not blocked"
chmod u+w "$T/night"

# --- ledger
brief "status: active" "session: sess-1" "until_epoch: $future"
tool '{"session_id":"sess-1","cwd":"/x","hook_event_name":"PostToolUse","tool_name":"Bash","tool_input":{"command":"git status","description":"Show status"},"tool_response":{"stdout":"clean \"tool_name\":\"Fake\" here"}}'
tool '{"session_id":"sess-2","hook_event_name":"PostToolUse","tool_name":"Bash","tool_input":{"command":"other session"}}'
tool '{
  "session_id": "sess-1",
  "hook_event_name": "PostToolUseFailure",
  "tool_name": "mcp__mail__create_draft",
  "tool_input": {
    "to": "a@b.example",
    "body": "hi	there"
  },
  "error": "denied"
}'
L="$T/night/ledger.tsv"
check "$(wc -l < "$L" | tr -d ' ')" 2 "ledger: one line per call of this session, other sessions skipped"
check "$(sed -n 1p "$L" | cut -f2)" Bash "ledger: tool name"
check "$(sed -n 1p "$L" | cut -f3)" '{"command":"git status","description":"Show status"}' "ledger: input, without the response"
check "$(sed -n 2p "$L" | cut -f2)" "mcp__mail__create_draft (failed)" "ledger: failed calls are marked"
check "$(sed -n 2p "$L" | awk -F '\t' '{print NF}')" 3 "ledger: a tab inside the input does not add a column"
case "$(sed -n 1p "$L" | cut -f1)" in 20[0-9][0-9]-[0-9][0-9]-[0-9][0-9]T[0-9][0-9]:[0-9][0-9]:[0-9][0-9]Z) ok "ledger: UTC timestamp" ;; *) no "ledger: timestamp" ;; esac
check "$(cat "$T/night/.gitignore")" '*' "ledger: night/ gets its own .gitignore"

big=$(awk 'BEGIN { s = ""; for (i = 0; i < 20000; i++) s = s "AAAAAAAAAA"; print s }')
tool "{\"session_id\":\"sess-1\",\"tool_name\":\"Write\",\"tool_input\":{\"file_path\":\"/x/y\",\"content\":\"$big\"},\"tool_response\":\"ok\"}"
len=$(tail -n 1 "$L" | wc -c | tr -d ' ')
[ "$len" -lt 700 ] && ok "ledger: a large input is cut short ($len characters)" || no "ledger: large input not cut ($len)"

# --- secrets are masked
: > "$L"
tool '{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"curl -H \"Authorization: Bearer abc.DEF-123_xyz\" https://api.example/x?token=tok12345&page=2"}}'
tool '{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"export OPENAI=sk-abcdefghijklmnopqrstuvwx GH=ghp_abcdefghijklmnopqrstuv PASSWORD=hunter2 api_key: \"k-99\""}}'
tool '{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"curl -u sk_live_51HxAbCdEf: https://pay.example && STRIPE_SECRET_KEY=sk_test_9ZyXwVu run"}}'
tool '{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"curl -H \"Authorization: Basic dXNlcjpwYXNzd29yZDEyMw==\" -u admin:s3cretPw https://x.example"}}'
tool '{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"mysql --password hunterTwo --host db && git clone https://bob:clonePw9@git.example/r.git"}}'
tool '{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"PASSWORD=\"correct horse battery\" ./deploy --token=tk_7788"}}'
leaks=$(grep -c 'abc.DEF-123_xyz\|tok12345\|abcdefghijklmnopqrstuvwx\|abcdefghijklmnopqrstuv\|hunter2\|k-99\|51HxAbCdEf\|9ZyXwVu\|dXNlcjpwYXNzd29yZDEyMw\|s3cretPw\|hunterTwo\|clonePw9\|horse\|battery\|tk_7788' "$L")
check "$leaks" 0 "ledger: tokens, keys, passwords and address credentials are masked"
grep -q 'page=2' "$L" && grep -q 'git.example/r.git' "$L" && grep -q 'deploy' "$L" && ok "ledger: text around a masked value is kept" || no "ledger: masking ate too much"
: > "$L"
tool '{"session_id":"sess-1","tool_name":"Bash","tool_input":{"command":"run task-list --max_tokens 100 --note \"secret santa list\" on the basic plan"}}'
check "$(sed -n 1p "$L" | cut -f3)" '{"command":"run task-list --max_tokens 100 --note \"secret santa list\" on the basic plan"}' "ledger: ordinary text is left alone"

echo
echo "$pass passed, $fail failed"
[ "$fail" -eq 0 ]
