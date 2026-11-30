-- Detects which kind of machine we are on, so one config works everywhere.
-- Result: { kind = "desktop" | "laptop", name = <hostname> }
--
-- Override by writing "desktop" or "laptop" into ~/.config/hypr/host.override
-- (gitignored), e.g. for a laptop that reports a weird DMI chassis type.

local function read_line(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local line = f:read("*l")
    f:close()
    return line
end

local function has_battery()
    local p = io.popen("ls -d /sys/class/power_supply/BAT* 2>/dev/null")
    if not p then return false end
    local out = p:read("*a") or ""
    p:close()
    return out ~= ""
end

-- SMBIOS chassis types that are portable machines
local portable = {
    ["8"] = true, ["9"] = true, ["10"] = true, ["11"] = true, ["14"] = true,
    ["30"] = true, ["31"] = true, ["32"] = true,
}

local home = os.getenv("HOME") or ""
local kind = read_line(home .. "/.config/hypr/host.override")

if kind ~= "desktop" and kind ~= "laptop" then
    local chassis = read_line("/sys/class/dmi/id/chassis_type")
    kind = (portable[chassis or ""] or has_battery()) and "laptop" or "desktop"
end

return {
    kind = kind,
    name = read_line("/etc/hostname") or "unknown",
}
