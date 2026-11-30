#!/usr/bin/env bash
# PostToolUse hook (Edit|Write|MultiEdit): format the edited file with the
# project's formatter, only if the project configures that formatter.
# Never fails the tool call: always exits 0.
file=$(jq -r '.tool_input.file_path // empty')
[ -f "$file" ] || exit 0
dir=$(dirname "$file")

# Nearest ancestor directory containing one of the given files.
find_up() {
    local d="$1"; shift
    while [ "$d" != "/" ]; do
        for f in "$@"; do [ -e "$d/$f" ] && { echo "$d"; return 0; }; done
        d=$(dirname "$d")
    done
    return 1
}

case "$file" in
    *.py|*.pyi)
        # Project uses ruff: ruff.toml/.ruff.toml, or [tool.ruff] in the nearest pyproject.toml.
        root=$(find_up "$dir" ruff.toml .ruff.toml pyproject.toml) || exit 0
        if [ ! -e "$root/ruff.toml" ] && [ ! -e "$root/.ruff.toml" ]; then
            grep -q '^\[tool\.ruff' "$root/pyproject.toml" 2>/dev/null || exit 0
        fi
        ruff=""
        for c in "$root/.venv/bin/ruff" "$(command -v ruff)" "$HOME/.local/share/nvim/mason/bin/ruff"; do
            [ -n "$c" ] && [ -x "$c" ] && { ruff="$c"; break; }
        done
        [ -n "$ruff" ] || exit 0
        # Tracked file whose committed version is not ruff-formatted: skip, so a
        # small edit does not reformat the whole file (noisy diff).
        rel="HEAD:./$(basename "$file")"
        if (cd "$dir" && git cat-file -e "$rel" 2>/dev/null); then
            (cd "$dir" && git show "$rel") | (cd "$root" && "$ruff" format --check --quiet --stdin-filename "$file" -) >/dev/null 2>&1 || exit 0
        fi
        (cd "$root" && "$ruff" format --quiet "$file") >/dev/null 2>&1
        ;;
    *.c|*.cc|*.cpp|*.cxx|*.h|*.hh|*.hpp|*.hxx)
        find_up "$dir" .clang-format _clang-format >/dev/null || exit 0
        command -v clang-format >/dev/null && clang-format -i --style=file "$file" >/dev/null 2>&1
        ;;
esac
exit 0
