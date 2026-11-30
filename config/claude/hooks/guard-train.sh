#!/usr/bin/env bash
# PreToolUse hook (Bash): force a user confirmation for training runs and
# commands that can move real hardware, even in auto/acceptEdits mode.
cmd=$(jq -r '.tool_input.command // empty')

# Command position: start of line, after ; & | ( , or after wrappers
# (bash, sh, nohup, exec, timeout N, uv run).
start='(^|[;&|(][[:space:]]*)((bash|sh|nohup|exec|timeout [^[:space:]]+|uv run) +)*'
target='(train|mjx train|(\./)?scripts/train\.sh|python[0-9.]* ([^;&|]* )?[^;&|[:space:]]*train[^/;&|[:space:]]*\.py|ros2 (launch|run))'
pattern="${start}${target}([[:space:]]|$)"

if printf '%s' "$cmd" | grep -Eq "$pattern"; then
    jq -n --arg r "Training run or hardware command detected. Confirm: expected duration under ~5 min, no real hardware moves, or explicitly approved." \
        '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:$r}}'
fi
exit 0
