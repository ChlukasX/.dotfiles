#!/usr/bin/env bash
# Power menu via fuzzel. Replaces the old "SUPER+M exits instantly" bind.
set -u

choice=$(printf '%s\n' lock suspend logout reboot shutdown |
    fuzzel --dmenu --prompt 'power> ' --lines 5 --width 20) || exit 0

case "$choice" in
    lock)     loginctl lock-session ;;
    suspend)  systemctl suspend ;;
    logout)   hyprctl dispatch 'hl.dsp.exit()' ;;
    reboot)   systemctl reboot ;;
    shutdown) systemctl poweroff ;;
esac
