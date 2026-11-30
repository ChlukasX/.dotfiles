-- Session services started once with Hyprland.
-- https://wiki.hypr.land/configuring/core/autostart/

hl.on("hyprland.start", function()
    -- core session plumbing
    hl.exec_cmd("systemctl --user start hyprpolkitagent")   -- password prompts (polkit)
    hl.exec_cmd("hypridle")                                 -- dim / lock / screen off (OLED!)
    hl.exec_cmd("dunst")                                    -- notifications

    -- bar + tray applets
    hl.exec_cmd("waybar")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --tray")                           -- automount USB drives

    -- secrets: KeePassXC provides the Secret Service (enable it in KeePassXC settings)
    hl.exec_cmd("keepassxc")

    -- clipboard history
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- dark mode for GTK/libadwaita apps and the portal
    hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
end)
