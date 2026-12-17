-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- CleanShot: CleanShot X's menu bar icon on the bar, with a popout of its
-- capture actions right under it. Each row runs a command from CleanShot's
-- URL scheme API (https://cleanshot.com/docs/api), so the app's own menu at
-- the far end of the menu bar never has to open. Needs CleanShot X 4.7+.

local look = require("@self/look")
local SECTIONS = require("@self/actions")

-- Let the popout close before CleanShot's capture overlay appears, so the
-- menu isn't in the screenshot.
local DELAY = 0.25

function render(ctx)
    local size = 18 * look.scale(ctx)
    return look.bar(ctx, { onClick = ui.popout, help = "CleanShot X",
        look.barGlyph(ctx, { name = "viewfinder", size = size }) })
end

local function action(command: string)
    return function(ctx, event)
        ui.popout(ctx, event) -- close the popout
        omniwm.after(DELAY, function()
            omniwm.open("cleanshot://" .. command)
        end)
    end
end

function popout(ctx)
    local width = 240
    local items = { w = width + 28, look.heading("CleanShot", width) }
    for _, section in SECTIONS do
        local rows = { w = width }
        for _, entry in section do
            rows[#rows + 1] = ui.row{ w = width - 4, gap = 10, pad = 5, radius = look.radius(6), hover = look.hover,
                onClick = action(entry[3]),
                look.glyph{ name = entry[2], w = 16, h = 16, color = "secondaryForeground" },
                look.text{ text = entry[1], size = 13, grow = 1 } }
        end
        items[#items + 1] = look.group(rows)
    end
    return look.panel(ctx, items)
end
