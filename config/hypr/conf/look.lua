-- Look & feel, tuned for OLED panels (also fine on LCD):
--   * pure black background: OLED pixels are off, nothing to burn in
--   * no bright static elements: borders are dim, no gradients
--   * inactive windows dimmed, cursor hides itself
--   * screen dimming / DPMS off is handled by hypridle (hypridle.conf)
-- https://wiki.hypr.land/configuring/core/config-options/

local c = require("conf.colors")

hl.config({
    general = {
        gaps_in  = 0,
        gaps_out = 0,

        border_size = 1,
        col = {
            active_border   = c.border_active,
            inactive_border = c.border_inactive,
        },

        resize_on_border = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding = 0,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        -- OLED: lowers the luminance of everything you are not looking at
        dim_inactive = true,
        dim_strength = 0.12,

        shadow = { enabled = false },
        blur   = { enabled = false },
    },

    animations = {
        enabled = false,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    misc = {
        -- OLED: no wallpaper, true black behind everything
        background_color        = c.black,
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_splash_rendering = true,

        -- wake screens from DPMS off on any input
        key_press_enables_dpms   = true,
        mouse_move_enables_dpms  = true,

        focus_on_activate = false,
    },

    cursor = {
        -- OLED: a parked cursor is a static bright element
        inactive_timeout  = 5,
        hide_on_key_press = true,
    },
})
