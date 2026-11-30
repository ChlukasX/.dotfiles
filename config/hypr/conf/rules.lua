-- Window rules
-- https://wiki.hypr.land/configuring/core/rules/

hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Anything fullscreen (games, videos) blocks hypridle. Windowed video players
-- and Steam games also send idle inhibitors themselves.
hl.window_rule({
    name  = "idle-inhibit-fullscreen",
    match = { class = ".*" },
    idle_inhibit = "fullscreen",
})

-- App -> workspace
local appWorkspaces = {
    wezterm     = 1,
    zen         = 2,
    firefox     = 2,
    thunderbird = 3,
    vesktop     = 5,
    discord     = 5,
    steam       = 6,
    zoom        = 7,
    spotify     = 8,
}
for class, ws in pairs(appWorkspaces) do
    hl.window_rule({
        name      = "ws-" .. class,
        match     = { class = "^(" .. class .. ")$" },
        workspace = tostring(ws),
    })
end

-- Floating utilities
local floating = {
    { name = "float-wiremix",   match = { class = "^(wiremix)$" },                       size = "900 600" },
    { name = "float-blueman",   match = { class = "^(blueman-manager)$" },               size = "800 500" },
    { name = "float-nm",        match = { class = "^(nm-connection-editor)$" },          size = "800 500" },
    { name = "float-keepassxc", match = { class = "^(org.keepassxc.KeePassXC)$", title = "^(Unlock|KeePassXC -  Access Request).*" } },
    { name = "float-thunar-op", match = { class = "^(thunar)$", title = "^(File Operation Progress|Confirm to replace files)$" } },
    { name = "float-polkit",    match = { class = "^(hyprpolkitagent)$" } },
    { name = "float-portal",    match = { class = "^(xdg-desktop-portal-gtk)$" } },
}
for _, r in ipairs(floating) do
    r.float  = true
    r.center = true
    hl.window_rule(r)
end

-- Picture-in-Picture: pinned top-right on whichever monitor
hl.window_rule({
    name  = "pip",
    match = { title = "^(Picture-in-Picture)$" },
    float = true,
    pin   = true,
    size  = "720 420",
    move  = "monitor_w-750 60",
})

-- Steam friends list
hl.window_rule({
    name  = "steam-friends",
    match = { class = "^(steam)$", title = "^(Friends List)$" },
    float = true,
    size  = "320 820",
    move  = "monitor_w-350 60",
})
