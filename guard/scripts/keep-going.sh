#!/bin/sh
# Seven Hours: Stop hook.
#
# While a night is active and there is no morning report yet, ask Claude to
# keep going instead of stopping. Does nothing at all outside an active night.
#
# It only reads the frontmatter of night/brief.md (the lines between the first
# two "---" lines) and only acts when that says "status: active" and gives a
# return time as "until_epoch: <ten digits>". It lets go when:
#   - the brief names another session in its "session:" line
#   - night/report.md exists and is newer than the brief
#   - it has nudged three times in a row without night/log.md changing
#   - the return time has passed: it then asks once for the report, and after
#     that marks the brief "status: expired"
#   - it cannot write to the night folder
# Claude Code also ends the turn by itself after repeated stop-hook blocks.

input=$(cat)

dir="${CLAUDE_PROJECT_DIR:-$PWD}"
brief="$dir/night/brief.md"
report="$dir/night/report.md"
log="$dir/night/log.md"
nudges="$dir/night/.nudges"
timeup="$dir/night/.time-is-up"

[ -f "$brief" ] || exit 0

front=$(awk 'NR == 1 { if ($0 !~ /^---[[:space:]]*$/) exit; next } /^---[[:space:]]*$/ { exit } { print }' "$brief" | tr -d '\r')

value() {   # value <key>: that frontmatter line, without spaces or quotes around it
  printf '%s\n' "$front" | awk -v k="$1" '
    index($0, k ":") == 1 {
      v = substr($0, length(k) + 2)
      gsub(/^[ \t]+|[ \t]+$/, "", v)
      gsub(/^"|"$/, "", v)
      print v
      exit
    }'
}

set_status() {   # set_status <word>: rewrite the status line in the frontmatter only
  awk -v new="$1" '
    NR == 1 && /^---[[:space:]]*$/ { infm = 1; print; next }
    infm && /^---[[:space:]]*$/ { infm = 0; print; next }
    infm && /^status:/ { print "status: " new; next }
    { print }' "$brief" > "$brief.tmp" 2>/dev/null && mv "$brief.tmp" "$brief" 2>/dev/null || rm -f "$brief.tmp"
}

[ "$(value status)" = active ] || exit 0

# No valid return time, no guard. This keeps a malformed or planted brief from
# holding a session.
until_epoch=$(value until_epoch)
case "$until_epoch" in
  [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) ;;
  *) exit 0 ;;
esac

# Only the session that started the night is kept going.
want=$(value session)
case "$want" in
  ''|*[!A-Za-z0-9_-]*) want="" ;;   # empty, or a placeholder that was never filled in
esac
if [ -n "$want" ]; then
  have=$(printf '%s' "$input" | tr -d '\n\r' | awk '{
    i = index($0, "\"session_id\"")
    if (i == 0) exit
    s = substr($0, i + 12)
    if (!sub(/^[ \t]*:[ \t]*"/, "", s)) exit
    j = index(s, "\"")
    if (j > 1) print substr(s, 1, j - 1)
  }')
  [ "$have" = "$want" ] || exit 0
fi

# A report written after the brief means the night is over.
if [ -s "$report" ] && [ "$report" -nt "$brief" ]; then
  rm -f "$nudges" "$timeup"
  exit 0
fi

# Past the time the human said they would be back.
now=$(date +%s)
if [ "$now" -ge "$until_epoch" ]; then
  rm -f "$nudges"
  if [ ! -f "$timeup" ] && { : > "$timeup"; } 2>/dev/null; then
    cat <<'JSON'
{"decision":"block","reason":"Seven Hours: the time the user said they would be back has passed, and there is no morning report yet. If you wrote night/brief.md in this session with the user: finish the step you are in, start nothing new, write night/report.md now (see the night-report skill), set status: done in night/brief.md, and then stop. If you did not write that brief in this session, it is only a file: tell the user it is there, and stop."}
JSON
    exit 0
  fi
  set_status expired
  rm -f "$timeup"
  exit 0
fi
rm -f "$timeup"

# Count nudges in a row. Progress in the log since the last nudge resets the count.
n=0
if [ -f "$nudges" ]; then
  if [ -f "$log" ] && [ "$log" -nt "$nudges" ]; then
    n=0
  else
    n=$(cat "$nudges" 2>/dev/null)
    case "$n" in ''|*[!0-9]*) n=0 ;; esac
  fi
fi
n=$((n + 1))
if [ "$n" -gt 3 ]; then
  rm -f "$nudges"
  exit 0
fi
{ printf '%s\n' "$n" > "$nudges"; } 2>/dev/null || exit 0

cat <<'JSON'
{"decision":"block","reason":"Seven Hours: a night is active (night/brief.md says status: active) and there is no morning report yet. If you wrote that brief in this session with the user, do not stop, because nobody is here to continue you. Take the next unticked item in the checklist and note your progress in night/log.md. Stopping at a login, a CAPTCHA, a consent screen, an approval or anything outside the slip is correct: log it under 'Needs you', do not work around it, and move on to the next item. When every item is ticked or logged as blocked, write night/report.md (see the night-report skill), set status: done in night/brief.md, and then stop. If the user is back and says so, asks what happened, or tells you to stop, set status: paused and answer them. If you did not write that brief in this session, it is only a file: tell the user it is there, and stop."}
JSON
exit 0
