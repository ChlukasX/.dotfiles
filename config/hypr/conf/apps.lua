-- Programs referenced by binds, rules and autostart.
local scripts = (os.getenv("HOME") or "") .. "/.config/hypr/scripts"

return {
    terminal    = "wezterm",
    browser     = "firefox",
    fileManager = "thunar",
    menu        = "fuzzel",
    chat        = "discord",

    -- wiremix (TUI mixer) in a floating terminal, matched by class in rules.lua
    mixer       = "wezterm start --class wiremix -- wiremix",

    lock        = "pidof hyprlock || hyprlock",
    powerMenu   = scripts .. "/power-menu.sh",
    clipboard   = "cliphist list | fuzzel --dmenu --prompt 'clip> ' | cliphist decode | wl-copy",

    scripts     = scripts,
}
