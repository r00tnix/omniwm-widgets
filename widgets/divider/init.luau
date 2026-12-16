-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
-- Divider: a spacer or separator for the workspace bar (no popout, no clicks).
-- style "line" draws a thin rule, "dot" a small dot, "space" an empty gap.
local look = require("@self/look")

local function setting(ctx, key: string, fallback)
    local value = ctx.select("settings", key)
    if value == nil then
        return fallback
    end
    return value
end

function render(ctx)
    local scale = look.scale(ctx)
    local style = setting(ctx, "style", "line")
    local width = (tonumber(setting(ctx, "width", 16)) or 16) * scale
    local length = (tonumber(setting(ctx, "length", 14)) or 14) * scale
    local color = setting(ctx, "color", "mutedForeground")
    local vertical = ctx.select("bar", "style", "vertical") == true

    local mark
    if style == "dot" then
        local d = 4 * scale
        mark = ui.box{ w = d, h = d, radius = d / 2, fill = color }
    elseif style == "line" then
        mark = if vertical
            then ui.box{ w = length, h = 1, fill = color }
            else ui.box{ w = 1, h = length, fill = color }
    end

    if vertical then
        return ui.column{ h = width, w = length, mark }
    end
    return ui.row{ w = width, h = length, mark }
end
