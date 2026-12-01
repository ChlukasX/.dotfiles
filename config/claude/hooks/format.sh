#!/usr/bin/env bash
# PostToolUse hook (Edit|Write|MultiEdit): format the edited file with the
# project's formatter (only if the project configures it), then run a fast
# check for the file type. Formatting never fails the tool call; check errors
# are printed to stderr with exit 2 so Claude sees and fixes them.
# Every tool is optional: a missing tool skips its step.
# Hooks run outside the Bash sandbox, so checks must only read files, never
# run project code (no ansible-lint, no Lua Hyprland config, no project scripts).
file=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -f "$file" ] || exit 0
[[ $file = /* ]] || file="$PWD/$file"
dir=$(dirname "$file")
have() { command -v "$1" >/dev/null 2>&1; }

# Nearest ancestor directory containing one of the given files.
find_up() {
    local d="$1"; shift
    while [ "$d" != "/" ]; do
        for f in "$@"; do [ -e "$d/$f" ] && { echo "$d"; return 0; }; done
        d=$(dirname "$d")
    done
    return 1
}

errors=""
check() {  # check <label> <command...>: record output if the command fails
    local label="$1" out; shift
    out=$("$@" 2>&1) || errors+="$label failed:"$'\n'"$out"$'\n'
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
        have clang-format && clang-format -i --style=file "$file" >/dev/null 2>&1
        ;;
    *.nix)
        # Parse errors only; lints (statix/deadnix) belong to a full check, not every edit.
        have nix-instantiate && check "nix-instantiate --parse" nix-instantiate --parse "$file"
        ;;
    *.typ)
        # Compile the document's main.typ if there is one (chapter files often
        # do not compile alone), else the edited file.
        if have typst; then
            # Search for main.typ only inside the git repo, never above it.
            top=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null)
            main=$(find_up "$dir" main.typ) && main="$main/main.typ" || main="$file"
            [ -n "$top" ] && [[ $main != "$top"/* ]] && main="$file"
            root=${top:-$(dirname "$main")}
            check "typst compile $main" typst compile --root "$root" --format pdf "$main" /dev/null
        fi
        ;;
    *.sh|*.bash)
        have shellcheck && check shellcheck shellcheck -S warning "$file"
        ;;
    *.zsh)
        have zsh && check "zsh -n" zsh -n "$file"
        ;;
    *.plist)
        have plutil && check "plutil -lint" plutil -lint "$file"
        ;;
esac
case "$(basename "$file")" in
    .zshrc*|zshrc*|.zshenv*|zshenv*|.zprofile*|zprofile*)
        case "$file" in *.md|*.txt) ;; *) have zsh && check "zsh -n" zsh -n "$file" ;; esac
        ;;
esac

if [ -n "$errors" ]; then
    printf '%s' "$errors" >&2
    exit 2
fi
exit 0
