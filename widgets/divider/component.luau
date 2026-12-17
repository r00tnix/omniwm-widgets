-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Divider for a Dynamic Island. The Workspace Bar uses init.luau instead.

local function compact(ctx)
    local options = ctx.instance.options
    local length = options.length
    local mark
    if options.style == "dot" then
        mark = ui.box{ w = 4, h = 4, radius = 2, fill = options.color }
    elseif options.style == "line" then
        mark = ui.box{ w = 1, h = length, fill = options.color }
    end
    return ui.row{ w = options.width, h = length, mark }
end

return { views = { compact = compact } }
