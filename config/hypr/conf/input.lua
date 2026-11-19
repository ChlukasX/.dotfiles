-- Input (keyboard + generic pointer settings). Touchpad gestures live in hosts/laptop.lua.
-- https://wiki.hypr.land/configuring/core/config-options/#input

hl.config({
    input = {
        kb_layout  = "us,de",
        kb_options = "grp:shifts_toggle, ctrl:nocaps",

        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll       = true,
            disable_while_typing = true,
        },
    },
})
