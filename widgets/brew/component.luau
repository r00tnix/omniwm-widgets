-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Outdated Homebrew packages for a Dynamic Island. The Workspace Bar uses
-- init.luau instead. Data comes from the companion brew recipe. Islands can't
-- run Flex commands, so "Check Now" is only in the bar popout. Islands are
-- black in every theme, so text colors are fixed.

local TEXT, CAPTION = "#ffffff", "#a1a1aa"
local MAX_ROWS = 6

local function appearance(n: number?): (string, string)
    if n == nil then
        return "shippingbox", CAPTION
    elseif n == 0 then
        return "shippingbox", "success"
    end
    return "shippingbox.fill", "warning"
end

local function compact(ctx)
    local props = ctx.view.props or {}
    local n = tonumber(ctx.select("vars", "brew.count"))
    local icon, color = appearance(n)
    return ui.row{ gap = 8, pad = 6,
        ui.symbol{ name = icon, size = 15, color = color },
        ui.box{ w = props.notchGap or 0, h = 1 },
        ui.text{ text = if n == nil then "—" elseif n == 0 then "Current" else tostring(n), size = 11,
            weight = "semibold", color = TEXT, maxWidth = 64 } }
end

local function expanded(ctx)
    local props = ctx.view.props or {}
    local width = math.max(1, math.min(430, (ctx.view.w or 520) - 48))
    local n = tonumber(ctx.select("vars", "brew.count"))
    local list = ctx.select("vars", "brew.outdated")
    local err = ctx.select("vars", "brew.error")
    local icon, color = appearance(n)
    local summary = if n == nil then "Waiting for the brew recipe"
        elseif n == 0 then "Everything is up to date"
        elseif n == 1 then "1 package can be upgraded"
        else string.format("%d packages can be upgraded", n)
    local rows = { gap = 8, align = "top", dy = props.top or 0,
        ui.row{ w = width, gap = 8,
            ui.symbol{ name = icon, size = 16, color = color },
            ui.text{ text = summary, size = 14, weight = "semibold", color = TEXT, maxWidth = width - 28 } } }
    local shown = 0
    for line in string.gmatch(if type(list) == "string" then list else "", "[^\n]+") do
        local name, installed, latest = string.match(line, "^([^\t]+)\t([^\t]*)\t([^\t]*)\t[^\t]*$")
        if name then
            shown += 1
            rows[#rows + 1] = ui.row{ w = width, gap = 8,
                ui.text{ text = name, size = 12, color = TEXT, grow = 1, maxWidth = math.max(1, width - 168) },
                ui.text{ text = installed .. " → " .. latest, size = 11, color = CAPTION, maxWidth = 160 } }
            if shown == MAX_ROWS then
                break
            end
        end
    end
    if n and n > shown and shown > 0 then
        rows[#rows + 1] = ui.text{ text = string.format("and %d more", n - shown), size = 11, color = CAPTION }
    end
    if err then
        rows[#rows + 1] = ui.text{ text = "Last check failed: " .. err, size = 11, color = "warning", maxWidth = width }
    end
    return ui.column(rows)
end

return { views = { compact = compact, expanded = expanded } }
