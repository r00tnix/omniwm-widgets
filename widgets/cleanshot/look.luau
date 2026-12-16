-- SPDX-License-Identifier: MIT
-- Small UI helpers used by these widgets; kept local so each published package
-- installs without relying on a user's private shell/lib/look.luau.
local look = { width = 320, hover = "foreground/0.08" }

function look.scale(ctx)
    return ctx.select("bar", "style", "height") / 32
end

function look.radius(value)
    return value
end

function look.text(props)
    return ui.text(props)
end

function look.glyph(props)
    return ui.symbol(props)
end

function look.barGlyph(ctx, props)
    if not ctx.select("bar", "style", "vertical") then
        props.size = props.size or 16 * look.scale(ctx)
        props.weight = props.weight or "semibold"
    end
    return look.glyph(props)
end

function look.bar(ctx, props)
    local scale = look.scale(ctx)
    local height = ctx.select("bar", "style", "height")
    local vertical = ctx.select("bar", "style", "vertical")
    props.gap = props.gap or 5 * scale
    props.pad = props.pad or 4 * scale
    props.radius = props.radius or 6 * scale
    if props.onClick or props.onRightClick then
        props.hover = props.hover or look.hover
    end
    if props.symbol then
        table.insert(props, 1, look.barGlyph(ctx, { name = props.symbol, color = props.tint }))
    end
    if ctx.select("bar", "style", "backgrounds") then
        props.fill = props.fill or "foreground/0.06"
    end
    props.symbol = nil
    props.tint = nil
    props.hue = nil
    props.joined = nil
    if vertical then
        props.w = props.w or height - 4
        return ui.column(props)
    end
    props.h = props.h or height - 4
    return ui.row(props)
end

function look.panel(ctx, props)
    props.pad = props.pad or 14
    props.gap = props.gap or 12
    props.radius = 20
    props.material = "glass"
    props.center = false
    return ui.column(props)
end

function look.group(props)
    props.pad = props.pad or 12
    props.gap = props.gap or 8
    props.radius = props.radius or 12
    props.fill = props.fill or "surface"
    props.center = false
    return ui.column(props)
end

function look.heading(text, width)
    return ui.row{ w = width, look.text{ text = text, size = 14, weight = "semibold" } }
end

return table.freeze(look)
