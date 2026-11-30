-- Fallback for any monitor without a specific rule (hosts/*.lua add those):
-- highest refresh rate at native resolution, placed automatically.
-- This is what makes the config work on unknown machines / docks / projectors.
-- https://wiki.hypr.land/configuring/core/monitors/

hl.monitor({
    output   = "",
    mode     = "highrr",
    position = "auto",
    scale    = "auto",
})
