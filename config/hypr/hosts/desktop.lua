-- Desktop (gaming PC, AMD RX 9070, MSI MAG322CQP 1440p165 HDR)
--
-- The port rule below adds 10 bit + VRR. If the cable moves to another port,
-- the fallback in conf/monitors.lua still gives highest refresh rate.

hl.monitor({
    output   = "DP-1",
    mode     = "2560x1440@165",
    position = "0x0",
    scale    = 1,
    bitdepth = 10,
    vrr      = 2,       -- fullscreen only, matches misc.vrr
})

-- Always-on HDR for the desktop too (usually not wanted on this panel):
-- hl.monitor({ output = "DP-2", mode = "2560x1440@165", position = "0x0", scale = 1,
--              bitdepth = 10, cm = "hdr", sdrbrightness = 1.2, sdrsaturation = 1.0 })
