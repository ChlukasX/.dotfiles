#!/bin/bash

set -euo pipefail

DOTFILES="$HOME/.dotfiles"
CONFIG="$HOME/.config"

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; BLUE='\033[0;34m'; NC='\033[0m'
info()  { echo -e "${GREEN}[info]${NC}  $*"; }
warn()  { echo -e "${YELLOW}[warn]${NC}  $*"; }
error() { echo -e "${RED}[error]${NC} $*"; }
plan()  { echo -e "${BLUE}[plan]${NC}  $*"; }

# Prebuilt binaries installed on Ubuntu/Debian (apt) instead of the outdated
# apt packages. Bump the URLs here when a new version is released.
LOCAL_BIN="$HOME/.local/bin"
LOCAL_OPT="$HOME/.local/opt"
NVIM_URL="https://github.com/neovim/neovim/releases/download/v0.12.6/nvim-linux-x86_64.tar.gz"
TREESITTER_URL="https://github.com/tree-sitter/tree-sitter/releases/download/v0.27.2/tree-sitter-linux-x64.gz"
LAZYGIT_URL="https://github.com/jesseduffield/lazygit/releases/download/v0.66.3/lazygit_0.66.3_linux_x86_64.tar.gz"
NODE_URL="https://nodejs.org/dist/v26.13.0/node-v26.13.0-linux-x64.tar.xz"

OS=""
WM=""
NVIDIA=false
GREETD=false
HOST=""
DRY_RUN=false
EXCLUDE=()

usage() {
    cat <<EOF
Usage: $0 [--linux | --macos] [options]

OS is auto-detected via uname; flags override:
  --linux                      Configure for Linux
  --macos                      Configure for macOS

Options:
  --wm=<i3|hypr|sway>          Window manager to link (Linux only)
  --nvidia                     Install sway-nvidia session (Linux + --wm=sway only)
  --greetd                     Switch login manager to greetd + tuigreet (Linux + --wm=hypr only, sudo)
  --host=<desktop|laptop>      Override machine detection (default: from DMI chassis / battery)
  --exclude=<name>[,<name>…]   Skip named steps/links (repeatable, comma-separated)
  --dry-run, -n                 Print what would run without making changes
  -h, --help                    Show this help

Excludable names:
  shared:  repo, packages, nvim, wezterm, tmux, zsh, claude
  linux:   binaries (apt only), i3, i3status, hypr, waybar, sway, swaylock, wofi, fuzzel, dunst, nvidia,
           wm-packages, host-packages, greetd
  macos:   homebrew, aerospace
EOF
}

is_excluded() {
    local name="$1" e
    for e in "${EXCLUDE[@]:-}"; do
        [ "$e" = "$name" ] && return 0
    done
    return 1
}

while [ $# -gt 0 ]; do
    case "$1" in
        --linux)
            [ -n "$OS" ] && { error "Only one of --linux/--macos may be set."; exit 1; }
            OS="linux"
            ;;
        --macos)
            [ -n "$OS" ] && { error "Only one of --linux/--macos may be set."; exit 1; }
            OS="macos"
            ;;
        --wm=*)     WM="${1#--wm=}" ;;
        --nvidia)   NVIDIA=true ;;
        --greetd)   GREETD=true ;;
        --host=*)   HOST="${1#--host=}" ;;
        --exclude=*)
            IFS=',' read -ra parts <<< "${1#--exclude=}"
            EXCLUDE+=("${parts[@]}")
            ;;
        --dry-run|-n) DRY_RUN=true ;;
        -h|--help)  usage; exit 0 ;;
        *)
            error "Unknown option: $1"
            usage
            exit 1
            ;;
    esac
    shift
done

if [ -z "$OS" ]; then
    case "$(uname -s)" in
        Darwin) OS="macos" ;;
        Linux)  OS="linux" ;;
        *)      error "Unsupported OS: $(uname -s). Pass --linux or --macos."; exit 1 ;;
    esac
    info "Detected OS: $OS"
fi

if [ -n "$WM" ] && [ "$OS" != "linux" ]; then
    error "--wm is only valid with --linux"
    exit 1
fi

if [ "$WM" != "" ] && [ "$WM" != "i3" ] && [ "$WM" != "hypr" ] && [ "$WM" != "sway" ]; then
    error "Unknown --wm value: $WM (expected i3, hypr, or sway)"
    exit 1
fi

if $NVIDIA && { [ "$OS" != "linux" ] || [ "$WM" != "sway" ]; }; then
    error "--nvidia is only valid with --linux --wm=sway"
    exit 1
fi

if $GREETD && { [ "$OS" != "linux" ] || [ "$WM" != "hypr" ]; }; then
    error "--greetd is only valid with --linux --wm=hypr"
    exit 1
fi

if [ -n "$HOST" ] && [ "$HOST" != "desktop" ] && [ "$HOST" != "laptop" ]; then
    error "Unknown --host value: $HOST (expected desktop or laptop)"
    exit 1
fi

# Same logic as config/hypr/conf/host.lua and config/hypr/scripts/is-laptop.sh
detect_host() {
    case "$(cat /sys/class/dmi/id/chassis_type 2>/dev/null)" in
        8|9|10|11|14|30|31|32) echo laptop; return ;;
    esac
    if compgen -G "/sys/class/power_supply/BAT*" >/dev/null; then echo laptop; else echo desktop; fi
}

if [ "$OS" = "linux" ] && [ -z "$HOST" ]; then
    HOST="$(detect_host)"
fi

safe_link() {
    local name="$1" src="$2" dst="$3"

    if is_excluded "$name"; then
        info "Excluded: $name ($dst)"
        return
    fi

    if $DRY_RUN; then
        plan "link   [$name] $dst -> $src"
        return
    fi

    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
        info "Already linked: $dst"
        return
    fi

    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        local backup="${dst}.backup.$(date +%Y%m%d%H%M%S)"
        warn "Backing up: $dst → $backup"
        mv "$dst" "$backup"
    fi

    if [ -L "$dst" ]; then
        warn "Removing stale symlink: $dst"
        rm "$dst"
    fi

    mkdir -p "$(dirname "$dst")"
    ln -sf "$src" "$dst"
    info "Linked: $dst → $src"
}

run_step() {
    local name="$1" desc="$2"; shift 2

    if is_excluded "$name"; then
        info "Excluded: $name"
        return
    fi

    if $DRY_RUN; then
        plan "step   [$name] $desc"
        return
    fi

    "$@"
}

update_repo() {
    info "Updating dotfiles..."
    cd "$DOTFILES"
    git fetch --quiet
    git pull --quiet --ff-only || warn "Could not fast-forward; skipping pull."
}

detect_pkg_manager() {
    if command -v pacman &>/dev/null; then echo "pacman"
    elif command -v apt &>/dev/null;   then echo "apt"
    elif command -v dnf &>/dev/null;   then echo "dnf"
    else echo "unknown"; fi
}

# install_packages_linux [list]  ->  packages/pkgs[.list].<pacman|apt|dnf>
install_packages_linux() {
    local list="${1:-}"
    local mgr
    mgr=$(detect_pkg_manager)

    if [ "$mgr" = "unknown" ]; then
        warn "Unknown package manager, skipping package install."
        return
    fi

    local pkgfile="$DOTFILES/packages/pkgs${list:+.$list}.$mgr"

    if [ ! -f "$pkgfile" ]; then
        warn "No package list found at $pkgfile — skipping."
        return
    fi

    # Strip comments (full-line and inline) and blank lines
    local pkgs
    pkgs=$(sed -e 's/#.*//' -e 's/[[:space:]]*$//' -e '/^[[:space:]]*$/d' "$pkgfile")

    info "Installing packages via $mgr..."
    case "$mgr" in
        pacman) echo "$pkgs" | sudo pacman -S --needed - ;;
        apt)    sudo apt update && echo "$pkgs" | xargs sudo apt install -y ;;
        dnf)    echo "$pkgs" | xargs sudo dnf install -y ;;
    esac
}

install_greetd() {
    info "Installing greetd config to /etc/greetd/config.toml (sudo)"
    sudo install -Dm644 "$DOTFILES/config/greetd/config.toml" /etc/greetd/config.toml
    local current
    current=$(basename "$(readlink /etc/systemd/system/display-manager.service 2>/dev/null)" 2>/dev/null || true)
    if [ -n "$current" ] && [ "$current" != "greetd.service" ]; then
        info "Disabling current display manager: $current"
        sudo systemctl disable "$current"
    fi
    sudo systemctl enable greetd.service
    info "greetd enabled — takes effect on next boot"
}

# Installs nvim, tree-sitter and lazygit from prebuilt release binaries into
# ~/.local (no sudo). Used on apt systems where the packaged versions are too old.
install_binaries_apt() {
    local tmp
    tmp=$(mktemp -d)
    mkdir -p "$LOCAL_BIN" "$LOCAL_OPT"

    info "Installing neovim from $NVIM_URL"
    curl -fsSL "$NVIM_URL" -o "$tmp/nvim.tar.gz"
    rm -rf "$LOCAL_OPT/nvim-linux-x86_64"
    tar -xzf "$tmp/nvim.tar.gz" -C "$LOCAL_OPT"
    ln -sf "$LOCAL_OPT/nvim-linux-x86_64/bin/nvim" "$LOCAL_BIN/nvim"

    info "Installing tree-sitter from $TREESITTER_URL"
    curl -fsSL "$TREESITTER_URL" | gunzip > "$tmp/tree-sitter"
    install -m755 "$tmp/tree-sitter" "$LOCAL_BIN/tree-sitter"

    info "Installing lazygit from $LAZYGIT_URL"
    curl -fsSL "$LAZYGIT_URL" | tar -xz -C "$tmp" lazygit
    install -m755 "$tmp/lazygit" "$LOCAL_BIN/lazygit"

    info "Installing node from $NODE_URL"
    rm -rf "$LOCAL_OPT/node-linux-x64"
    mkdir -p "$LOCAL_OPT/node-linux-x64"
    curl -fsSL "$NODE_URL" | tar -xJ -C "$LOCAL_OPT/node-linux-x64" --strip-components=1
    for b in node npm npx; do ln -sf "$LOCAL_OPT/node-linux-x64/bin/$b" "$LOCAL_BIN/$b"; done

    rm -rf "$tmp"
    info "Installed: $("$LOCAL_BIN/nvim" --version | head -1), $("$LOCAL_BIN/tree-sitter" --version), lazygit $("$LOCAL_BIN/lazygit" --version | sed -n 's/.*, version=\([^,]*\),.*/\1/p'), node $("$LOCAL_BIN/node" --version)"
    case ":$PATH:" in
        *":$LOCAL_BIN:"*) ;;
        *) warn "$LOCAL_BIN is not on PATH; add it in your shell rc." ;;
    esac
}

install_homebrew() {
    if command -v brew &>/dev/null; then
        info "Homebrew already installed. Updating..."
        brew update --quiet
    else
        info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

        if [ -f "/opt/homebrew/bin/brew" ]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        elif [ -f "/usr/local/bin/brew" ]; then
            eval "$(/usr/local/bin/brew shellenv)"
        fi
    fi
}

install_brew_packages() {
    local brewfile="$DOTFILES/packages/Brewfile"
    if [ -f "$brewfile" ]; then
        info "Installing packages from Brewfile..."
        brew bundle install --file="$brewfile"
    else
        warn "No Brewfile found at $brewfile — skipping."
        warn "Run: brew bundle dump --file=$brewfile"
    fi
}

install_sway_nvidia() {
    info "Installing sway-nvidia launcher to /bin for greeter PATH access (sudo)"
    sudo cp "$DOTFILES/config/sway/nvidia/start.sh" "/bin/sway-nvidia"
    sudo chmod +x "/bin/sway-nvidia"
    info "Installing sway-nvidia desktop entry to /usr/share/wayland-sessions (sudo)"
    sudo cp "$DOTFILES/config/sway/nvidia/sway-nvidia.desktop" \
        /usr/share/wayland-sessions/sway-nvidia.desktop
    info "Removing leftover local session entry"
    rm -f "$HOME/.local/share/wayland-sessions/sway-nvidia.desktop"
    info "NVIDIA Sway session added"
}

link_wm() {
    case "$WM" in
        i3)
            safe_link "i3"       "$DOTFILES/config/i3"       "$CONFIG/i3"
            safe_link "i3status" "$DOTFILES/config/i3status" "$CONFIG/i3status"
            ;;
        hypr)
            run_step "wm-packages" "install packages/pkgs.hypr.<mgr>" install_packages_linux hypr
            safe_link "hypr"   "$DOTFILES/config/hypr"   "$CONFIG/hypr"
            safe_link "waybar" "$DOTFILES/config/waybar" "$CONFIG/waybar"
            safe_link "fuzzel" "$DOTFILES/config/fuzzel" "$CONFIG/fuzzel"
            safe_link "dunst"  "$DOTFILES/config/dunst"  "$CONFIG/dunst"

            if $GREETD; then
                run_step "greetd" "install greetd config, switch display manager to greetd" install_greetd
            fi
            ;;
        sway)
            safe_link "sway"     "$DOTFILES/config/sway"     "$CONFIG/sway"
            safe_link "waybar"   "$DOTFILES/config/waybar"   "$CONFIG/waybar"
            safe_link "swaylock" "$DOTFILES/config/swaylock" "$CONFIG/swaylock"
            safe_link "wofi"     "$DOTFILES/config/wofi"     "$CONFIG/wofi"
            safe_link "dunst"    "$DOTFILES/config/dunst"    "$CONFIG/dunst"

            if $NVIDIA; then
                run_step "nvidia" "install sway-nvidia launcher + wayland session entry" install_sway_nvidia
            fi
            ;;
        "")
            warn "No WM specified (--wm=i3|hypr|sway). Skipping WM config."
            ;;
    esac
}

link_configs() {
    info "Linking configs..."
    safe_link "nvim"    "$DOTFILES/config/nvim"            "$CONFIG/nvim"
    safe_link "wezterm" "$DOTFILES/config/wezterm"         "$CONFIG/wezterm"
    safe_link "tmux"    "$DOTFILES/config/tmux/tmux.conf"   "$HOME/.tmux.conf"
    safe_link "zsh"     "$DOTFILES/config/zsh/zshrc"       "$HOME/.zshrc"
    safe_link "claude"  "$DOTFILES/config/claude/settings.json" "$HOME/.claude/settings.json"
    safe_link "claude"  "$DOTFILES/config/claude/statusline.sh" "$HOME/.claude/statusline.sh"
    safe_link "claude"  "$DOTFILES/config/claude/agents"        "$HOME/.claude/agents"
    safe_link "claude"  "$DOTFILES/config/claude/rules"         "$HOME/.claude/rules"
    safe_link "claude"  "$DOTFILES/config/claude/hooks"         "$HOME/.claude/hooks"
    safe_link "claude"  "$DOTFILES/config/claude/skills/handoff" "$HOME/.claude/skills/handoff"

    if [ "$OS" = "macos" ]; then
        safe_link "aerospace" "$DOTFILES/config/aerospace/aerospace.toml" "$HOME/.aerospace.toml"
    fi
}

main() {
    if $DRY_RUN; then
        plan "Dry run — no changes will be made."
        plan "OS=$OS HOST=${HOST:-n/a} WM=${WM:-none} NVIDIA=$NVIDIA GREETD=$GREETD EXCLUDE=(${EXCLUDE[*]:-none})"
    fi

    run_step "repo" "git fetch + pull --ff-only" update_repo

    if [ "$OS" = "linux" ]; then
        run_step "packages" "install packages via detected package manager (pacman/apt/dnf)" install_packages_linux
        info "Machine type: $HOST"
        run_step "host-packages" "install packages/pkgs.$HOST.<mgr>" install_packages_linux "$HOST"
        if [ "$(detect_pkg_manager)" = "apt" ]; then
            run_step "binaries" "install nvim, tree-sitter, lazygit, node prebuilt binaries into ~/.local" install_binaries_apt
        fi
        link_wm
    else
        run_step "homebrew" "install/update Homebrew" install_homebrew
        run_step "packages" "brew bundle install from Brewfile" install_brew_packages
    fi

    link_configs

    if $DRY_RUN; then
        info "Dry run complete — no changes made."
    else
        info "Done!"
    fi
}

main
