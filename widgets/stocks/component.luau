-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Stock prices for a Dynamic Island. The Workspace Bar uses init.luau instead.
-- Islands are black in every theme, so text colors are fixed.

local quotes = require("@self/quotes")

local TEXT, CAPTION, HOVER = "#ffffff", "#a1a1aa", "#ffffff18"
local TICK = 15 -- seconds between checks for symbols that are due

local function money(value: number?): string
    return if type(value) == "number" then string.format("%.2f", value) else "—"
end

local function percent(q): number?
    if not q or type(q.previous) ~= "number" or q.previous == 0 then
        return nil
    end
    return (q.price - q.previous) / q.previous * 100
end

local function percentText(value: number?): string
    if value == nil then
        return "—"
    end
    return string.format("%s%.2f%%", if value >= 0 then "+" else "−", math.abs(value))
end

local function tint(symbol: string, change: number?): string
    if change == nil or quotes.stale(symbol, os.time()) then
        return CAPTION
    end
    return if change >= 0 then "success" else "error"
end

local function poll(instance, force: boolean?)
    -- Instances share the quotes module, so name this one's symbols each time.
    quotes.want(quotes.normalize(instance.options.symbols), os.time(), instance.state)
    quotes.poll(force)
end

local function stop(instance)
    if instance.state.timer then
        instance.state.timer:cancel()
        instance.state.timer = nil
    end
    quotes.forget(instance.state)
end

local function start(instance)
    stop(instance)
    local function tick()
        -- Each island instance has its own timer budget and deinit cancels
        -- this, so a per-instance loop is safe here (unlike the bar).
        local handle, err = omniwm.after(TICK, tick)
        instance.state.timer = handle
        if not handle then
            quotes.error = tostring(err)
        end
        poll(instance)
    end
    tick()
end

local function compact(ctx)
    local _ = ctx.instance.state.revision -- redraw when quotes arrive
    local props = ctx.view.props or {}
    local options = ctx.instance.options
    local symbol = quotes.normalize(options.symbols)[1]
    local q = symbol and quotes.get(symbol)
    local change = percent(q)
    local value = if not q then "…" elseif options.barValue == "percent" then percentText(change) else money(q.price)
    return ui.row{ gap = 8, pad = 6,
        ui.text{ text = symbol or "Stocks", size = 11, weight = "semibold", color = TEXT, maxWidth = 64 },
        ui.box{ w = props.notchGap or 0, h = 1 },
        ui.text{ text = value, size = 11, weight = "semibold", maxWidth = 64,
            color = if q then tint(symbol, change) else CAPTION } }
end

local function expanded(ctx)
    local _ = ctx.instance.state.revision
    local props = ctx.view.props or {}
    local width = math.max(1, math.min(430, (ctx.view.w or 520) - 48))
    local rows = { gap = 7, align = "top", dy = props.top or 0 }
    local list = quotes.normalize(ctx.instance.options.symbols)
    for _, symbol in list do
        local q = quotes.get(symbol)
        local change = percent(q)
        rows[#rows + 1] = ui.row{ key = symbol, w = width, gap = 8,
            ui.text{ text = symbol, size = 13, weight = "semibold", color = TEXT, maxWidth = 80 },
            ui.text{ text = if q then tostring(q.name or "") else "Loading…", size = 11, color = CAPTION, grow = 1,
                maxWidth = math.max(1, width - 254) },
            ui.text{ text = if q then money(q.price) else "—", size = 13, weight = "medium", color = TEXT, maxWidth = 80 },
            ui.text{ text = percentText(change), size = 12, color = tint(symbol, change), maxWidth = 70 } }
    end
    if #list == 0 then
        rows[#rows + 1] = ui.text{ text = "Add ticker symbols in this widget's options.", size = 12, color = CAPTION }
    end
    if quotes.error then
        local text = if string.find(quotes.error, "network_", 1, true)
            then "Allow Yahoo Finance in Settings > Network & Permissions."
            else quotes.errorText()
        rows[#rows + 1] = ui.text{ text = text, size = 11, color = "warning", maxWidth = width }
    end
    rows[#rows + 1] = ui.box{ key = "refresh", pad = 5, radius = 7, hover = HOVER, pressScale = 0.97,
        onClick = function(next)
            poll(next.instance, true)
        end,
        ui.text{ text = "Refresh Now", size = 11, color = CAPTION } }
    return ui.column(rows)
end

return {
    init = start,
    options = start,
    deinit = stop,
    views = { compact = compact, expanded = expanded },
}
