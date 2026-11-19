-- Hyprland entry point (Hyprland >= 0.57, Lua config)
-- https://wiki.hypr.land/configuring/
--
-- Layout:
--   conf/host.lua       detects desktop vs laptop (override: ~/.config/hypr/host.override)
--   conf/apps.lua       programs used everywhere (terminal, launcher, ...)
--   conf/*.lua          shared config, identical on every machine
--   hosts/<kind>.lua    machine-specific bits (monitors, laptop extras, ...)
--
-- Validate after editing:  Hyprland --verify-config -c ~/.config/hypr/hyprland.lua

local host = require("conf.host")

require("conf.env")
require("conf.monitors")
require("conf.look")      -- includes OLED burn-in mitigations
require("conf.input")
require("conf.autostart")
require("conf.binds")
require("conf.rules")
require("conf.gaming")

require("hosts." .. host.kind)
