#!/bin/sh
# Seven Hours: PostToolUse and PostToolUseFailure hook.
#
# While a night is active, append one line per command, web request, file edit
# and connector call to night/ledger.tsv:
#
#     time (UTC) <tab> tool <tab> the start of what it was called with
#
# The morning report is checked against this file. It stays on this computer.
# Some common secret formats are masked, which is a courtesy and no guarantee,
# so night/ gets its own .gitignore. Does nothing at all outside an active night.

dir="${CLAUDE_PROJECT_DIR:-$PWD}"
brief="$dir/night/brief.md"

if [ ! -f "$brief" ]; then
  cat > /dev/null
  exit 0
fi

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

if [ "$(value status)" != active ]; then
  cat > /dev/null
  exit 0
fi

want=$(value session)
case "$want" in
  ''|*[!A-Za-z0-9_-]*) want="" ;;
esac
[ -f "$dir/night/.gitignore" ] || { printf '*\n' > "$dir/night/.gitignore"; } 2>/dev/null
ts=$(date -u +%Y-%m-%dT%H:%M:%SZ)

tr -d '\n\r' | awk -v ts="$ts" -v want="$want" '
function field(line, key,   i, s, j) {
  i = index(line, "\"" key "\"")
  if (i == 0) return ""
  s = substr(line, i + length(key) + 2)
  if (!sub(/^[ \t]*:[ \t]*"/, "", s)) return ""
  j = index(s, "\"")
  if (j < 2) return ""
  return substr(s, 1, j - 1)
}
function rep(c, n,   s, i) {
  s = ""
  for (i = 0; i < n; i++) s = s c
  return s
}
function ci(word,   s, i, c) {          # "key" becomes "[Kk][Ee][Yy]"
  s = ""
  for (i = 1; i <= length(word); i++) {
    c = substr(word, i, 1)
    s = s "[" toupper(c) tolower(c) "]"
  }
  return s
}
function balanced(s,   i, c, depth, instr, esc, n) {   # the JSON value at the start of s
  n = length(s); depth = 0; instr = 0; esc = 0
  for (i = 1; i <= n; i++) {
    c = substr(s, i, 1)
    if (instr) {
      if (esc) esc = 0
      else if (c == "\\") esc = 1
      else if (c == "\"") instr = 0
    } else if (c == "\"") instr = 1
    else if (c == "{" || c == "[") depth++
    else if (c == "}" || c == "]") {
      depth--
      if (depth == 0) return substr(s, 1, i)
    }
  }
  return s
}
function maskafter(s, re, seps,   out, m, rs, rl, p) {   # keep each match up to its first separator
  out = ""
  while (match(s, re)) {
    rs = RSTART; rl = RLENGTH
    m = substr(s, rs, rl)
    p = match(m, "[" seps "]")
    if (p == 0) p = length(m)
    out = out substr(s, 1, rs - 1) substr(m, 1, p) "***"
    s = substr(s, rs + rl)
  }
  return out s
}
function mask(s,   keys, val) {
  # credentials inside an address, and well-known token shapes
  gsub("://[^/ :@\"\\\\]+:[^@ /\"\\\\]+@", "://***:***@", s)
  gsub("[Bb]earer +[A-Za-z0-9._~+/=-]+", "Bearer ***", s)
  gsub("[Bb]asic +" rep("[A-Za-z0-9+/=]", 16) "[A-Za-z0-9+/=]*", "Basic ***", s)
  gsub("(sk|rk|pk)_(live|test)_[A-Za-z0-9]+", "sk_***", s)
  gsub("whsec_[A-Za-z0-9]+", "whsec_***", s)
  gsub("sk-" rep("[A-Za-z0-9_-]", 16) "[A-Za-z0-9_-]*", "sk-***", s)
  gsub("gh[pousr]_" rep("[A-Za-z0-9]", 16) "[A-Za-z0-9]*", "gh*_***", s)
  gsub("github_pat_" rep("[A-Za-z0-9_]", 16) "[A-Za-z0-9_]*", "github_pat_***", s)
  gsub("xox[abprs]-" rep("[A-Za-z0-9-]", 10) "[A-Za-z0-9-]*", "xox*-***", s)
  gsub("AKIA" rep("[0-9A-Z]", 16), "AKIA***", s)

  keys = "(" ci("password") "|" ci("passwd") "|" ci("secret") "|" ci("token") "|" ci("api") "[_-]?" ci("key") "|" ci("access") "[_-]?" ci("key") "|" ci("authorization") ")[A-Za-z0-9_-]*"
  val = "(\\\\?\"[^\"\\\\]*\\\\?\"|\047[^\047]*\047|[^ \\\\\"\047&,}]+)"

  s = maskafter(s, "(^|[ ])(-u|--user)[ =]+[^ :\"\\\\]+:[^ \"\\\\]+", ":")      # -u name:password
  s = maskafter(s, "--" keys "[ =]+" val, " =")                                  # --password value
  s = maskafter(s, keys "[\\\\\"\047]*[ ]*[=:][ ]*" val, "=:")                    # password=value, "token": "value"
  return s
}
{
  line = substr($0, 1, 400000)
  if (want != "" && field(line, "session_id") != want) next

  tool = field(line, "tool_name")
  if (tool == "") tool = "unknown"
  if (field(line, "hook_event_name") == "PostToolUseFailure") tool = tool " (failed)"

  inp = ""
  k = index(line, "\"tool_input\"")
  if (k > 0) {
    inp = substr(line, k + 12, 6000)
    sub(/^[ \t]*:[ \t]*/, "", inp)
    inp = balanced(inp)
  }
  gsub(/\t/, " ", inp)
  gsub(/  +/, " ", inp)
  inp = substr(mask(inp), 1, 600)

  printf "%s\t%s\t%s\n", ts, tool, inp
}' >> "$dir/night/ledger.tsv" 2>/dev/null

exit 0
