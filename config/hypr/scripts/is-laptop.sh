#!/usr/bin/env bash
# Exit 0 on laptops, 1 otherwise. Same logic as conf/host.lua.
override="$HOME/.config/hypr/host.override"
if [ -f "$override" ]; then
    [ "$(head -n1 "$override")" = laptop ]
    exit
fi

case "$(cat /sys/class/dmi/id/chassis_type 2>/dev/null)" in
    8|9|10|11|14|30|31|32) exit 0 ;;
esac
compgen -G "/sys/class/power_supply/BAT*" >/dev/null
