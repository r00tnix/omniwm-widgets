-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Stocks: ticker prices in the bar, and a popout with each symbol's change,
-- intraday sparkline, day range and market session. Symbols are the widget's
-- `symbols` option. Data: Yahoo Finance via quotes.luau.

local look = require("@self/look")
local quotes = require("@self/quotes")

interval = 60 -- keeps ctx.data.seconds (session labels, staleness) current

local function setting(ctx, key: string, fallback)
    local value = ctx.select("settings", key)
    if value == nil then
        return fallback
    end
    return value
end

local function symbols(ctx): { string }
    return quotes.normalize(setting(ctx, "symbols", { "AAPL" }))
end

local function money(value: number?): string
    if type(value) ~= "number" then
        return "—"
    end
    return string.format("%.2f", value)
end

local function change(q)
    if not q or type(q.previous) ~= "number" or q.previous == 0 then
        return nil
    end
    local delta = q.price - q.previous
    return { delta = delta, percent = delta / q.previous * 100, up = delta >= 0 }
end

local function tint(q, stale: boolean): string
    if stale then
        return "secondaryForeground"
    end
    local c = change(q)
    if not c then
        return "foreground"
    end
    return if c.up then "success" else "error"
end

function trigger(ctx, event)
    if event.name == "reloaded" or event.name == "displayChanged" then
        quotes.want(symbols(ctx), ctx.data.seconds)
        quotes.start(ctx.state)
    elseif event.name == "refresh" then
        quotes.want(symbols(ctx), ctx.data.seconds)
        quotes.start(ctx.state)
        quotes.poll(true)
    end
end

function render(ctx)
    local _ = ctx.state.revision -- redraw when quotes arrive
    local scale = look.scale(ctx)
    local t = ctx.data.seconds
    local list = symbols(ctx)
    quotes.want(list, t)
    local count = math.clamp(tonumber(setting(ctx, "barCount", 2)) or 2, 1, quotes.MAX_SYMBOLS)
    local value = setting(ctx, "barValue", "price")

    local props = { gap = 10 * scale, onClick = ui.popout }
    if #list == 0 then
        props[#props + 1] = look.barGlyph(ctx, { name = "chart.line.uptrend.xyaxis" })
        props.help = "Stocks: add symbols in the widget's options"
        return look.bar(ctx, props)
    end
    local help = {}
    for i = 1, math.min(count, #list) do
        local symbol = list[i]
        local q = quotes.get(symbol)
        local stale = quotes.stale(symbol, t)
        local c = change(q)
        local text = "…"
        if q then
            if value == "percent" and c then
                text = string.format("%s%.2f%%", if c.up then "+" else "−", math.abs(c.percent))
            elseif value == "both" and c then
                text = string.format("%s %s%.2f%%", money(q.price), if c.up then "+" else "−", math.abs(c.percent))
            else
                text = money(q.price)
            end
            help[#help + 1] = symbol .. " " .. money(q.price)
        end
        props[#props + 1] = ui.row{ gap = 5 * scale,
            look.text{ text = symbol, size = 12 * scale, weight = "semibold", color = "secondaryForeground" },
            look.text{ text = text, size = 13 * scale, weight = "medium", color = if q then tint(q, stale) else "secondaryForeground" } }
    end
    props.help = if #help > 0 then table.concat(help, " · ") else "Stocks: loading"
    return look.bar(ctx, props)
end

local function sparkline(q, w: number, h: number)
    local points = q.points
    if type(points) ~= "table" or #points < 2 then
        return ui.box{ w = w, h = h }
    end
    local low, high = points[1], points[1]
    for _, v in points do
        low = math.min(low, v)
        high = math.max(high, v)
    end
    local span = if high > low then high - low else 1
    local line = {}
    for i, v in points do
        local x = (i - 1) / (#points - 1) * w
        local y = h - ((v - low) / span * 0.8 + 0.1) * h
        line[#line + 1] = string.format("%s%.1f %.1f", if i == 1 then "M" else "L", x, y)
    end
    local d = table.concat(line, " ")
    local c = change(q)
    local color = if c == nil then "accent" elseif c.up then "success" else "error"
    return ui.stack{ w = w, h = h,
        ui.path{ w = w, h = h, viewBox = { 0, 0, w, h }, d = d .. string.format(" L%.1f %.1f L0 %.1f Z", w, h, h),
            fill = color .. "/0.14" },
        ui.path{ w = w, h = h, viewBox = { 0, 0, w, h }, d = d, fill = "background/0", border = color, borderWidth = 1.5 } }
end

local function rangeBar(q, w: number)
    local low, high, price = q.low, q.high, q.price
    local mark = 0
    if type(low) == "number" and type(high) == "number" and high > low then
        mark = math.clamp((price - low) / (high - low), 0, 1)
    end
    return ui.stack{ w = w, h = 8,
        ui.box{ w = w, h = 3, radius = 1.5, fill = "foreground/0.15" },
        ui.box{ align = "leading", dx = mark * (w - 8), w = 8, h = 8, radius = 4, fill = "foreground" } }
end

local function card(ctx, symbol: string, width: number)
    local q, at = quotes.get(symbol)
    local inner = width - 24
    if not q then
        return look.group{ w = width,
            ui.row{ w = inner, gap = 8,
                look.text{ text = symbol, size = 14, weight = "semibold", grow = 1 },
                look.text{ text = if quotes.error then "Unavailable" else "Loading…", size = 13, color = "secondaryForeground" } } }
    end
    local t = ctx.data.seconds
    local c = change(q)
    local stale = quotes.stale(symbol, t)
    local changeText = if c
        then string.format("%s%.2f · %.2f%%", if c.up then "+" else "−", math.abs(c.delta), math.abs(c.percent))
        else "—"
    local updated = if at then ctx.format.date(at, "jmm") else nil
    return look.group{ w = width, gap = 8,
        ui.row{ w = inner, gap = 8,
            ui.column{ gap = 2, center = false, grow = 1,
                look.text{ text = symbol, size = 14, weight = "semibold" },
                look.text{ text = tostring(q.name or symbol), size = 11, color = "secondaryForeground", maxWidth = inner - 110 } },
            look.text{ text = money(q.price), size = 20, weight = "medium", color = tint(q, stale) } },
        sparkline(q, inner, 40),
        ui.row{ w = inner, gap = 8,
            look.text{ text = changeText, size = 12, weight = "semibold", color = tint(q, stale), grow = 1 },
            look.text{ text = quotes.session(q, t) .. (if updated then " · " .. updated else ""), size = 11,
                color = "secondaryForeground" } },
        rangeBar(q, inner),
        ui.row{ w = inner,
            look.text{ text = "Day low " .. money(q.low), size = 11, color = "secondaryForeground", grow = 1 },
            look.text{ text = "Day high " .. money(q.high), size = 11, color = "secondaryForeground" } } }
end

function popout(ctx)
    local _ = ctx.state.revision
    local width = look.width
    local list = symbols(ctx)
    quotes.want(list, ctx.data.seconds, ctx.state)
    local items = { w = width + 28, look.heading("Stocks", width) }
    if #list == 0 then
        items[#items + 1] = look.group{ w = width,
            look.text{ text = "Add ticker symbols in Settings > Styles & Widgets > Bar > stocks.", size = 13,
                color = "secondaryForeground", maxWidth = width - 24, lines = 3 } }
    end
    for _, symbol in list do
        items[#items + 1] = card(ctx, symbol, width)
    end
    local problem = quotes.errorText()
    if problem then
        local updated = quotes.updatedAt(list)
        if updated then
            problem ..= " Prices are from " .. (ctx.format.date(updated, "MMMdjmm") or "earlier") .. "."
        end
        items[#items + 1] = look.text{ text = problem, size = 11, color = "warning", maxWidth = width, lines = 4 }
    end
    items[#items + 1] = ui.row{ w = width, gap = 8, pad = 6, radius = look.radius(8), hover = look.hover,
        onClick = function(next)
            quotes.want(symbols(next), next.data.seconds, next.state)
            quotes.start(next.state)
            quotes.poll(true)
        end,
        look.glyph{ name = "arrow.clockwise", w = 16, h = 16, color = "secondaryForeground" },
        look.text{ text = "Refresh Now", size = 13 } }
    return look.panel(ctx, items)
end
