-- Keybindings
-- https://wiki.hypr.land/configuring/core/binds/

local apps = require("conf.apps")
local mod  = "SUPER"

local function b(keys, dispatcher, opts)
    hl.bind(keys, dispatcher, opts)
end
local exec = hl.dsp.exec_cmd

-- Apps
b(mod .. " + RETURN", exec(apps.terminal))
b(mod .. " + B",      exec(apps.browser))
b(mod .. " + U",      exec(apps.chat))
b(mod .. " + E",      exec(apps.fileManager))
b(mod .. " + D",      exec(apps.menu))
b(mod .. " + A",      exec(apps.mixer))

-- Session
b(mod .. " + ESCAPE",    exec(apps.lock))
b(mod .. " + M",         exec(apps.powerMenu))      -- lock / suspend / logout / reboot / shutdown
b(mod .. " + SHIFT + P", exec("pkill -SIGUSR1 waybar")) -- show/hide bar (OLED)

-- Clipboard + notifications
b(mod .. " + SHIFT + V", exec(apps.clipboard))
b(mod .. " + N",         exec("dunstctl history-pop"))
b(mod .. " + SHIFT + N", exec("dunstctl close-all"))

-- Windows
b(mod .. " + SHIFT + Q", hl.dsp.window.close())
b(mod .. " + V",         hl.dsp.window.float({ action = "toggle" }))
b(mod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen" }))
b(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized" }))
b(mod .. " + P",         hl.dsp.window.pseudo())
b(mod .. " + T",         hl.dsp.layout("togglesplit"))
b(mod .. " + TAB",       hl.dsp.focus({ last = true }))

-- Focus / move with vim keys
local dirs = { H = "left", J = "down", K = "up", L = "right" }
for key, dir in pairs(dirs) do
    b(mod .. " + " .. key,         hl.dsp.focus({ direction = dir }))
    b(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- Resize mode: SUPER+R, then hjkl, ESC/RETURN to leave
b(mod .. " + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
    hl.bind("H", hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
    hl.bind("L", hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
    hl.bind("K", hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
    hl.bind("J", hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })
    hl.bind("ESCAPE", hl.dsp.submap("reset"))
    hl.bind("RETURN", hl.dsp.submap("reset"))
end)

-- Workspaces 1-10
for i = 1, 10 do
    local key = i % 10
    b(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    b(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad
b(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
b(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Mouse
b(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
b(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))
b(mod .. " + mouse:272",  hl.dsp.window.drag(),   { mouse = true })
b(mod .. " + mouse:273",  hl.dsp.window.resize(), { mouse = true })

-- Screenshots (hyprshot). Plain Print = clipboard only, SUPER+Print = also save file.
local shots = "~/Pictures/Screenshots"
b("Print",                   exec("hyprshot -m region --clipboard-only"))
b("SHIFT + Print",           exec("hyprshot -m window --clipboard-only"))
b(mod .. " + Print",         exec("hyprshot -m region -o " .. shots))
b(mod .. " + SHIFT + Print", exec("hyprshot -m output -o " .. shots))

-- Media keys (work on the lock screen too)
local locked_rep = { locked = true, repeating = true }
b("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), locked_rep)
b("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      locked_rep)
b("XF86AudioMute",        exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })
b("XF86AudioMicMute",     exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true })
b("ALT + Page_Up",        exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), locked_rep)
b("ALT + Page_Down",      exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      locked_rep)

b("XF86AudioNext",  exec("playerctl next"),       { locked = true })
b("XF86AudioPrev",  exec("playerctl previous"),   { locked = true })
b("XF86AudioPlay",  exec("playerctl play-pause"), { locked = true })
b("XF86AudioPause", exec("playerctl play-pause"), { locked = true })
