-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Tailscale status for a Dynamic Island. The Workspace Bar uses init.luau
-- instead. Data comes from the companion tailscale recipe. Islands can't run
-- Flex commands, so connecting and disconnecting are only in the bar popout.
-- Islands are black in every theme, so text colors are fixed.

local status = require("@self/status")

local TEXT, CAPTION, DIM = "#ffffff", "#a1a1aa", "#ffffff4d"
local MAX_ROWS = 6

local function compact(ctx)
    local props = ctx.view.props or {}
    local m = status.read(ctx)
    return ui.row{ gap = 8, pad = 6,
        status.mark(15, m.connected, if m.warning then "warning" else TEXT, DIM),
        ui.box{ w = props.notchGap or 0, h = 1 },
        ui.text{ text = if m.connected then string.format("%d online", m.online) elseif m.state or m.error then "Off" else "—",
            size = 11, weight = "semibold", color = TEXT, maxWidth = 64 } }
end

local function expanded(ctx)
    local props = ctx.view.props or {}
    local width = math.max(1, math.min(430, (ctx.view.w or 520) - 48))
    local m = status.read(ctx)
    local title = if m.connected and m.exitNode then m.label .. " via " .. m.exitNode else m.label
    local rows = { gap = 8, align = "top", dy = props.top or 0,
        ui.row{ w = width, gap = 10,
            status.mark(18, m.connected, TEXT, DIM),
            ui.text{ text = title, size = 14, weight = "semibold", color = TEXT, grow = 1,
                maxWidth = math.max(1, width - 160) },
            ui.text{ text = if m.connected then m.ip else "", size = 11, color = CAPTION } } }
    if m.connected then
        for i = 1, math.min(MAX_ROWS, #m.devices) do
            local entry = m.devices[i]
            rows[#rows + 1] = ui.row{ key = entry.name .. entry.ip, w = width, gap = 8,
                ui.box{ w = 7, h = 7, radius = 3.5, fill = if entry.online then "success" else DIM },
                ui.text{ text = entry.name, size = 12, color = if entry.online then TEXT else CAPTION, grow = 1,
                    maxWidth = math.max(1, width - 140) },
                ui.text{ text = entry.ip, size = 11, color = CAPTION } }
        end
        if m.total > math.min(MAX_ROWS, #m.devices) then
            rows[#rows + 1] = ui.text{ text = string.format("and %d more", m.total - math.min(MAX_ROWS, #m.devices)),
                size = 11, color = CAPTION }
        end
    end
    local note = m.error or (if m.connected then m.warning else nil)
        or (if m.state == nil then "Turn on the companion tailscale recipe." else nil)
    if note then
        rows[#rows + 1] = ui.text{ text = note, size = 11, color = "warning", maxWidth = width }
    end
    return ui.column(rows)
end

return { views = { compact = compact, expanded = expanded } }
