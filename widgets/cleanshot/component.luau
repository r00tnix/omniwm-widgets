-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- CleanShot X actions for a Dynamic Island. The Workspace Bar uses init.luau
-- instead. Islands are black in every theme, so text colors are fixed.

local SECTIONS = require("@self/actions")

local TEXT, CAPTION, HOVER = "#ffffff", "#a1a1aa", "#ffffff22"
local DELAY = 0.25 -- let the click finish before CleanShot's overlay appears
local COLUMNS = 2

local function compact(ctx)
    local props = ctx.view.props or {}
    return ui.row{ gap = 8, pad = 6,
        ui.symbol{ name = "viewfinder", size = 15, color = TEXT },
        ui.box{ w = props.notchGap or 0, h = 1 },
        ui.text{ text = "CleanShot", size = 11, weight = "semibold", color = TEXT, maxWidth = 64 } }
end

local function button(entry, width: number)
    return ui.row{ key = entry[3], w = width, gap = 8, pad = 4, radius = 6, hover = HOVER,
        onClick = function()
            omniwm.after(DELAY, function()
                omniwm.open("cleanshot://" .. entry[3])
            end)
        end,
        ui.symbol{ name = entry[2], w = 16, h = 14, size = 12, color = CAPTION },
        ui.text{ text = entry[1], size = 12, color = TEXT, grow = 1, maxWidth = width - 32 } }
end

local function expanded(ctx)
    local props = ctx.view.props or {}
    local width = math.max(1, math.min(460, (ctx.view.w or 520) - 48))
    local entries = {}
    for _, section in SECTIONS do
        for _, entry in section do
            entries[#entries + 1] = entry
        end
    end
    local perColumn = math.ceil(#entries / COLUMNS)
    local columns = { gap = 12, align = "top", dy = props.top or 0 }
    for c = 1, COLUMNS do
        local column = { gap = 1 }
        for i = (c - 1) * perColumn + 1, math.min(c * perColumn, #entries) do
            column[#column + 1] = button(entries[i], (width - 12) / COLUMNS)
        end
        columns[c] = ui.column(column)
    end
    return ui.row(columns)
end

return { views = { compact = compact, expanded = expanded } }
