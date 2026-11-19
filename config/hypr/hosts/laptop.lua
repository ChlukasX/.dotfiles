-- Laptop-only additions. Applied automatically when conf/host.lua detects a laptop.

-- Internal panel: native mode, let Hyprland pick the scale (HiDPI laptops)
hl.monitor({
    output   = "eDP-1",
    mode     = "preferred",
    position = "auto",
    scale    = "auto",
})

-- Touchpad gestures
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.config({
    input = {
        touchpad = {
            tap_to_click = true,
            clickfinger_behavior = true,
        },
    },
    misc = {
        vrr = 1,    -- most laptop panels: lower refresh when idle saves power
    },
})

-- Backlight keys (brightnessctl; -e4 = perceptual curve, -n2 = never fully off)
local locked_rep = { locked = true, repeating = true }
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), locked_rep)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), locked_rep)

-- Lid closed while an external monitor is connected: turn the internal panel off
-- (logind ignores the lid when docked, so this is the only thing that happens).
-- Lid closed without external monitor: logind suspends, hypridle locks first.
hl.bind("switch:on:Lid Switch", function()
    if #hl.get_monitors() > 1 then
        hl.monitor({ output = "eDP-1", disabled = true })
    end
end, { locked = true })
hl.bind("switch:off:Lid Switch", function()
    hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = "auto" })
end, { locked = true })

-- Low battery warnings via notifications
hl.on("hyprland.start", function()
    hl.exec_cmd("batsignal -b -w 20 -c 10 -d 5")
end)
