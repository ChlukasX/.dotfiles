-- Gaming: low latency + adaptive sync + auto HDR.
-- Harmless on laptops; matters most on the desktop.
-- https://wiki.hypr.land/configuring/extra/tearing/

hl.config({
    general = {
        -- allow games (and only games, see rule below) to tear for lowest latency
        allow_tearing = true,
    },

    misc = {
        -- VRR/FreeSync only for fullscreen windows: no desktop flicker on VA/OLED panels
        vrr = 2,
    },

    render = {
        -- fullscreen games skip compositing entirely
        direct_scanout = 2,
        -- switch the monitor to HDR when a fullscreen app asks for it,
        -- desktop stays SDR (no washed-out colors)
        cm_auto_hdr = 1,
    },
})

-- Steam games (Proton + native) and gamescope sessions
local games = "^(steam_app_.*|gamescope|cs2|.*\\.exe)$"

hl.window_rule({
    name      = "games-tearing",
    match     = { class = games },
    immediate = true,
})

hl.window_rule({
    name      = "games-no-idle",
    match     = { class = games },
    idle_inhibit = "focus",
})
