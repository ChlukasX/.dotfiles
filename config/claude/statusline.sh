#!/bin/bash
# Status line: model | dir (git branch) | context used %
in=$(cat)
model=$(jq -r '.model.display_name // "?"' <<<"$in")
dir=$(jq -r '.workspace.current_dir // .cwd // ""' <<<"$in")
ctx=$(jq -r '.context_window.used_percentage // empty' <<<"$in")
branch=$(git -C "$dir" branch --show-current 2>/dev/null)
out="$model | ${dir/#$HOME/~}"
[ -n "$branch" ] && out+=" ($branch)"
[ -n "$ctx" ] && out+=" | ctx ${ctx%.*}%"
printf '%s' "$out"
