-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Reads the variables published by the tailscale recipe, and draws the mark.

local status = {}

-- A 3 x 3 grid of dots. Lit dots form a T when connected.
local function dots(list): string
    local out = {}
    for _, at in list do
        out[#out + 1] = string.format("M%g %g a2.6 2.6 0 1 0 5.2 0 a2.6 2.6 0 1 0 -5.2 0 Z", at[1] - 2.6, at[2])
    end
    return table.concat(out, " ")
end
local LIT = dots({ { 4, 12 }, { 12, 12 }, { 20, 12 }, { 12, 20 } })
local DIM = dots({ { 4, 4 }, { 12, 4 }, { 20, 4 }, { 4, 20 }, { 20, 20 } })
local VIEW = table.freeze({ 0, 0, 24, 24 })

function status.mark(size: number, on: boolean, color: string, dim: string)
    return ui.stack{ w = size, h = size,
        ui.path{ w = size, h = size, viewBox = VIEW, d = DIM, fill = dim },
        ui.path{ w = size, h = size, viewBox = VIEW, d = LIT, fill = if on then color else dim } }
end

function status.read(ctx)
    local text = ctx.select("vars", "tailscale.status")
    local m = { error = ctx.select("vars", "tailscale.error"), devices = {}, online = 0, total = 0 }
    local online, total = string.match(ctx.select("vars", "tailscale.count") or "", "^(%d+)/(%d+)$")
    m.online, m.total = tonumber(online) or 0, tonumber(total) or 0
    for line in string.gmatch(text or "", "[^\n]+") do
        local f = string.split(line, "\t")
        if not m.state then
            m.state, m.name, m.ip = f[1], f[2], f[3]
            m.exitNode = if f[4] ~= "" then f[4] else nil
            m.warning = if f[5] ~= "" then f[5] else nil
        else
            m.devices[#m.devices + 1] = { name = f[1], os = f[2], ip = f[3], online = f[4] == "1", seen = tonumber(f[5]) }
        end
    end
    -- After a failed read the last status is out of date, so don't show it as connected.
    m.connected = m.state == "Running" and not m.error
    m.label = if m.error then "Unavailable"
        elseif m.state == nil then "Checking…"
        elseif m.state == "Running" then "Connected"
        elseif m.state == "NeedsLogin" then "Signed out"
        elseif m.state == "NeedsMachineAuth" then "Waiting for approval"
        elseif m.state == "Starting" then "Connecting…"
        else "Disconnected"
    return m
end

return table.freeze(status)
