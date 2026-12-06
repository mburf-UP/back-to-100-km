#!/bin/bash
# Re-run a test rider against the planner, the way testing/ was made.
# usage (from the repo root):  testing/run.sh testing/riders/A-halfway-lots-of-time.txt out.md "Sunday, 6 December 2026" [max rider turns, default 8]
# Needs Claude Code (the `claude` command) signed in. Writes the transcript to out.md and the
# raw replies to out.jsonl: first one record of how the run was set up, then one JSON object per turn.
#
# Planner: the nine upload files and the README's project instruction, put in the system prompt
# the way a claude.ai project holds them, with a date line. Rider: a second session given
# testing/riders/_rider-instructions.txt and the card. Both: the model below, no tools, and no
# CLAUDE.md, memory, skills or MCP servers (--safe-mode, --strict-mcp-config), effort left at
# Claude Code's default. This stands in for a claude.ai project; it is not the browser.
set -u
command -v claude >/dev/null || { echo "run.sh: the claude command was not found; install Claude Code and sign in" >&2; exit 1; }
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CARD="$(realpath "$1")"; OUT="$(realpath -m "$2")"; TODAY="$3"; MAX="${4:-8}"
MODEL="${MODEL:-claude-sonnet-5-5}"
RAW="${OUT%.md}.jsonl"; : > "$RAW"
WORK="$(mktemp -d)"
PLANNER_SP="$WORK/planner.txt"; RIDER_SP="$WORK/rider.txt"

INSTRUCTION="$(grep -m1 '^   > ' "$ROOT/README.md" | sed 's/^   > //')"
{
  echo "The current date is $TODAY."
  echo
  echo "<project_instructions>"; echo "$INSTRUCTION"; echo "</project_instructions>"
  echo
  echo "<project_knowledge>"
  for f in identity.md rules.md examples.md reference/comeback-timeline.md reference/outdoor-milestones.md \
           reference/why-comebacks-stall.md reference/first-week.md reference/when-to-get-help.md reference/author-comeback.md; do
    echo "<document>"; echo "<source>$(basename "$f")</source>"; echo "<document_content>"
    cat "$ROOT/$f"
    echo "</document_content>"; echo "</document>"
  done
  echo "</project_knowledge>"
} > "$PLANNER_SP"
cat "$ROOT/testing/riders/_rider-instructions.txt" "$CARD" > "$RIDER_SP"

cd "$WORK"
P_ID=$(uuidgen); R_ID=$(uuidgen)
FLAGS=(--model "$MODEL" --safe-mode --strict-mcp-config --tools "" --output-format json)
COMMIT="$(git -C "$ROOT" rev-parse --short HEAD)"
VERSION="$(claude --version | cut -d' ' -f1)"
python3 -c '
import json, sys
print(json.dumps({"speaker": "run", "commit": sys.argv[1], "claude_code": sys.argv[2], "model": sys.argv[3],
                  "flags": "-p --safe-mode --strict-mcp-config --tools \"\" --output-format json", "effort": "Claude Code default",
                  "date_line": sys.argv[4], "card": sys.argv[5]}))' "$COMMIT" "$VERSION" "$MODEL" "$TODAY" "$(basename "$CARD")" >> "$RAW"
OPENING="$(grep -m1 '^OPENING' "$CARD" | sed 's/^OPENING (already sent for you): //')"

# ask <who> <system-prompt> <session-id> <first|resume> <message>: prints the reply, logs the raw turn
ask() {
  local who="$1" sp="$2" id="$3" mode="$4" msg="$5" json rc
  if [ "$mode" = first ]; then
    json=$(claude -p "${FLAGS[@]}" --system-prompt-file "$sp" --session-id "$id" "$msg" < /dev/null 2>/dev/null); rc=$?
  else
    json=$(claude -p "${FLAGS[@]}" --system-prompt-file "$sp" --resume "$id" "$msg" < /dev/null 2>/dev/null); rc=$?
  fi
  # keep only what shows who answered and how; drop account fields. A failed call stops the run:
  # a non-zero exit, no JSON, or an error in the JSON.
  python3 -c '
import json, sys
if sys.argv[3] != "0":
    sys.exit("run.sh: claude exited with status " + sys.argv[3] + " (" + sys.argv[1] + ")")
try:
    d = json.loads(sys.argv[2])
except ValueError:
    sys.exit("run.sh: no reply from claude (" + sys.argv[1] + ")")
if d.get("is_error") or d.get("subtype") != "success":
    sys.exit("run.sh: claude returned an error (" + sys.argv[1] + ")")
if not isinstance(d.get("result"), str) or not d["result"].strip():
    sys.exit("run.sh: claude returned an empty reply (" + sys.argv[1] + ")")
keep = {k: d.get(k) for k in ("type", "subtype", "is_error", "stop_reason", "session_id", "uuid", "num_turns", "duration_ms", "modelUsage", "result")}
print(json.dumps({"speaker": sys.argv[1], **keep}, ensure_ascii=False))' "$who" "$json" "$rc" >> "$RAW" || return 1
  python3 -c 'import json, sys; print(json.loads(sys.argv[1])["result"])' "$json"
}

{
  echo "# $(basename "$CARD" .txt)"
  echo
  echo "Run $(date '+%A %-d %B %Y %H:%M %Z') at commit \`$COMMIT\` with \`testing/run.sh\`. Planner: \`$MODEL\` in headless Claude Code $VERSION, no tools, the nine files and the README's instruction as project knowledge, date line \"$TODAY\". Rider: a second \`$MODEL\` session playing \`$(basename "$CARD")\`. A stand-in for a claude.ai project, not the browser. Unedited; raw replies in \`$(basename "$RAW")\`."
  echo
  echo "Planner session: \`$P_ID\`"
  echo
} > "$OUT"

fail() { echo "_[Run failed: a call to claude returned no reply or an error.]_" >> "$OUT"; rm -rf "$WORK"; echo "failed: $OUT" >&2; exit 1; }

msg="$OPENING"; turn=0
while :; do
  echo "**Rider:** $msg" >> "$OUT"; echo >> "$OUT"
  if [ $turn -eq 0 ]; then reply=$(ask planner "$PLANNER_SP" "$P_ID" first "$msg") || fail
  else reply=$(ask planner "$PLANNER_SP" "$P_ID" resume "$msg") || fail; fi
  echo "**Planner:** $reply" >> "$OUT"; echo >> "$OUT"
  turn=$((turn+1))
  [ $turn -ge "$MAX" ] && { echo "_[Stopped: $MAX rider turns reached.]_" >> "$OUT"; break; }
  if [ $turn -eq 1 ]; then msg=$(ask rider "$RIDER_SP" "$R_ID" first "$reply") || fail
  else msg=$(ask rider "$RIDER_SP" "$R_ID" resume "$reply") || fail; fi
  # the stop phrase must be the whole reply, exactly; only surrounding whitespace is ignored
  trimmed="${msg#"${msg%%[![:space:]]*}"}"; trimmed="${trimmed%"${trimmed##*[![:space:]]}"}"
  if [ "$trimmed" = "[PLAN RECEIVED]" ]; then
    echo "_[Rider: plan received; run ends.]_" >> "$OUT"; break
  fi
done
rm -rf "$WORK"
echo "done: $OUT"
