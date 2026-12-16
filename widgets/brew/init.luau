-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Brew: the number of outdated Homebrew packages in the bar, and a popout
-- listing them with installed and latest versions. Data comes from the brew
-- recipe (recipes/brew in the OmniWM config folder) through the shell
-- variables brew.outdated, brew.count, brew.checked and brew.error.

local look = require("@self/look")

interval = 60 -- keeps "checked N min ago" current

local COMMAND = "Check Homebrew Updates"
local MAX_ROWS = 25

local function setting(ctx, key: string, fallback)
    local value = ctx.select("settings", key)
    if value == nil then
        return fallback
    end
    return value
end

local function packages(text: string?)
    local list = {}
    if type(text) ~= "string" then
        return list
    end
    for line in string.gmatch(text, "[^\n]+") do
        local name, installed, latest, kind = string.match(line, "^([^\t]+)\t([^\t]*)\t([^\t]*)\t([^\t]*)$")
        if name then
            list[#list + 1] = { name = name, installed = installed, latest = latest, kind = kind }
        end
    end
    return list
end

local function count(ctx): number?
    return tonumber(ctx.select("vars", "brew.count"))
end

function render(ctx)
    local scale = look.scale(ctx)
    local n = count(ctx)
    local err = ctx.select("vars", "brew.error")
    if n == 0 and setting(ctx, "hideWhenCurrent", false) then
        return ui.box{ w = 0, h = 0 }
    end
    local props = { gap = 5 * scale, onClick = ui.popout }
    if n == nil then
        props[#props + 1] = look.barGlyph(ctx, { name = "shippingbox", color = "secondaryForeground" })
        props.help = if err then "Homebrew check failed: " .. err else "Homebrew: waiting for the first check"
    elseif n == 0 then
        props[#props + 1] = look.barGlyph(ctx, { name = "shippingbox", color = "success" })
        props[#props + 1] = look.glyph{ name = "checkmark", size = 10 * scale, color = "success" }
        props.help = "Homebrew: everything up to date"
    else
        props[#props + 1] = look.barGlyph(ctx, { name = "shippingbox.fill", color = "warning" })
        props[#props + 1] = look.text{ text = tostring(n), size = 13 * scale, weight = "medium" }
        props.help = string.format("Homebrew: %d outdated", n)
    end
    return look.bar(ctx, props)
end

local function ago(ctx, checked: number?): string?
    if not checked then
        return nil
    end
    local minutes = math.floor((ctx.data.seconds - checked) / 60)
    if minutes < 1 then
        return "Checked just now"
    elseif minutes < 60 then
        return string.format("Checked %d min ago", minutes)
    end
    return "Checked " .. (ctx.format.date(checked, "EEEjmm") or "")
end

function popout(ctx)
    local width = look.width
    local inner = width - 24
    local n = count(ctx)
    local list = packages(ctx.select("vars", "brew.outdated"))
    local err = ctx.select("vars", "brew.error")
    local checked = tonumber(ctx.select("vars", "brew.checked"))

    local summary = if n == nil then "Not checked yet"
        elseif n == 0 then "Everything is up to date"
        elseif n == 1 then "1 package can be upgraded"
        else string.format("%d packages can be upgraded", n)
    local items = { w = width + 28, look.heading("Homebrew", width),
        look.group{ w = width,
            ui.row{ w = inner, gap = 10,
                look.glyph{ name = if n and n > 0 then "shippingbox.fill" else "shippingbox", size = 22,
                    color = if n == nil then "secondaryForeground" elseif n > 0 then "warning" else "success" },
                ui.column{ gap = 2, center = false,
                    look.text{ text = summary, size = 14, weight = "semibold" },
                    look.text{ text = ago(ctx, checked) or "Runs brew outdated in the background", size = 11,
                        color = "secondaryForeground" } } } } }

    if #list > 0 then
        local rows = { w = width }
        for i, pkg in list do
            if i > MAX_ROWS then
                rows[#rows + 1] = look.text{ text = string.format("and %d more", (n or #list) - MAX_ROWS), size = 12,
                    color = "secondaryForeground" }
                break
            end
            rows[#rows + 1] = ui.row{ w = inner, gap = 8,
                look.glyph{ name = if pkg.kind == "cask" then "macwindow" else "terminal", size = 12,
                    color = "secondaryForeground" },
                look.text{ text = pkg.name, size = 13, grow = 1, maxWidth = inner - 150 },
                look.text{ text = pkg.installed .. " → " .. pkg.latest, size = 11, color = "secondaryForeground",
                    maxWidth = 130 } }
        end
        if n and n > #list and #list < MAX_ROWS then
            rows[#rows + 1] = look.text{ text = string.format("and %d more", n - #list), size = 12,
                color = "secondaryForeground" }
        end
        items[#items + 1] = look.group(rows)
    end
    if err then
        items[#items + 1] = look.text{ text = "Last check failed: " .. err, size = 11, color = "warning",
            maxWidth = width, lines = 3 }
    elseif n == nil then
        items[#items + 1] = look.text{ size = 11, color = "secondaryForeground", maxWidth = width, lines = 3,
            text = "No data yet. The brew recipe must be loaded from OmniWM's init.luau." }
    end
    items[#items + 1] = ui.row{ w = width, gap = 8, pad = 6, radius = look.radius(8), hover = look.hover,
        onClick = function()
            omniwm.invokeFlexCommand(COMMAND)
        end,
        look.glyph{ name = "arrow.clockwise", w = 16, h = 16, color = "secondaryForeground" },
        look.text{ text = "Check Now", size = 13 } }
    return look.panel(ctx, items)
end
