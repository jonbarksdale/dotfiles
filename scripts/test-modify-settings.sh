#!/bin/bash
# ABOUTME: Tests for dot_claude/modify_settings.json, the chezmoi modify_ script for ~/.claude/settings.json
# ABOUTME: Feeds sample settings on stdin and asserts which keys are enforced, seeded, or preserved

set -u

SCRIPT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." >/dev/null && pwd)/dot_claude/modify_settings.json"
CCS='bunx ccstatusline@latest'
COSMOS='~/.claude/bin/cosmos-statusline'
REX_HOOK="/bin/sh -c 'rex __internal session-start --agent claude 2>/dev/null || true'"
FAILURES=0

run() { printf '%s' "$1" | bash "$SCRIPT"; }

# assert <description> <json> <jq boolean expression>
assert() {
  if printf '%s' "$2" | jq -e "$3" >/dev/null; then
    echo "ok   - $1"
  else
    echo "FAIL - $1"
    echo "       expected: $3"
    FAILURES=$((FAILURES + 1))
  fi
}

ccs_hooks='([.hooks.PreToolUse[]?, .hooks.UserPromptSubmit[]?] | map(.hooks[].command) | any(. == "'"$CCS"' --hook"))'
notifier_hooks='(.hooks.Notification[0].hooks[0].command == "~/.claude/claude-code-notifier.sh" and .hooks.Stop[0].hooks[0].command == "~/.claude/claude-code-notifier.sh")'

# Fresh machine: no file yet
out="$(run '')"
assert "empty input seeds ccstatusline statusLine" "$out" ".statusLine.command == \"$CCS\""
assert "empty input seeds ccstatusline hooks" "$out" "$ccs_hooks"
assert "empty input enforces notifier hooks" "$out" "$notifier_hooks"
assert "empty input enforces base plugins" "$out" '.enabledPlugins["superpowers@claude-plugins-official"] == true'

# Existing file with no statusLine
out="$(run '{"effortLevel":"high"}')"
assert "missing statusLine is seeded" "$out" ".statusLine.command == \"$CCS\""
assert "missing statusLine seeds ccstatusline hooks" "$out" "$ccs_hooks"
assert "machine-specific keys are preserved" "$out" '.effortLevel == "high"'

# Machine with a different status line (work)
work_input="$(jq -n --arg c "$COSMOS" --arg rex "$REX_HOOK" '{
  statusLine: {type: "command", command: $c, padding: 0},
  hooks: {SessionStart: [{hooks: [{type: "command", command: $rex, timeout: 5}]}]}
}')"
out="$(run "$work_input")"
assert "custom statusLine is preserved" "$out" ".statusLine.command == \"$COSMOS\""
assert "custom statusLine gets no ccstatusline hooks" "$out" "($ccs_hooks) | not"
assert "custom statusLine still gets notifier hooks" "$out" "$notifier_hooks"
assert "SessionStart rex hook is preserved" "$out" ".hooks.SessionStart[0].hooks[0].command | test(\"rex __internal session-start\")"

# Machine already on ccstatusline: hooks are enforced
out="$(run "$(jq -n --arg c "$CCS" '{statusLine: {type: "command", command: $c, padding: 0}, hooks: {}}')")"
assert "ccstatusline statusLine keeps ccstatusline hooks" "$out" "$ccs_hooks"
assert "ccstatusline statusLine is unchanged" "$out" ".statusLine.command == \"$CCS\""

if [ "$FAILURES" -gt 0 ]; then
  echo "$FAILURES failure(s)"
  exit 1
fi
echo "all passed"
