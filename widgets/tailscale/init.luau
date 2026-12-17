-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Tailscale: connection state in the bar, and a popout with this Mac's
-- address, a connect switch and the devices on your tailnet. Data and actions
-- come from the tailscale recipe (flex/tailscale in this collection).

local look = require("@self/look")
local status = require("@self/status")

interval = 60 -- keeps "seen N min ago" current

local ROW_LIMIT = 8 -- the device list scrolls past this many
local LIST_HEIGHT = 330
local COPIED_FOR = 1.5 -- seconds the "Copied" mark stays

local function setting(ctx, key: string, fallback)
    local value = ctx.select("settings", key)
    if value == nil then
        return fallback
    end
    return value
end

function render(ctx)
    local scale = look.scale(ctx)
    local m = status.read(ctx)
    local color = if m.exitNode then "accent" elseif m.warning then "warning" else "foreground"
    local props = { gap = 5 * scale, onClick = ui.popout,
        help = "Tailscale: " .. m.label .. (if m.connected and m.exitNode then " through " .. m.exitNode else ""),
        status.mark(15 * scale, m.connected, color, "foreground/0.3") }
    if m.connected and setting(ctx, "showCount", false) then
        props[#props + 1] = look.text{ text = tostring(m.online), size = 13 * scale, weight = "medium" }
    end
    return look.bar(ctx, props)
end

-- Copies an address, then marks it as copied (or failed) for a moment.
local function copy(text: string)
    return function(ctx)
        local state = ctx.state
        local function show(ok: boolean)
            if state.copyTimer then
                state.copyTimer:cancel()
            end
            state.copied, state.copyFailed = text, not ok
            state.copyTimer = omniwm.after(COPIED_FOR, function()
                state.copied, state.copyTimer = nil, nil
            end)
        end
        local request = omniwm.clipboard.copy(text, function(result)
            show(result.ok)
        end)
        if not request then
            show(false)
        end
    end
end

-- An address, or the result of copying it.
local function address(ctx, ip: string, suffix: string, maxWidth: number)
    if ip == "" or ctx.state.copied ~= ip then
        return look.text{ text = ip .. suffix, size = 11, color = "secondaryForeground", maxWidth = maxWidth }
    end
    local failed = ctx.state.copyFailed
    local color = if failed then "error" else "success"
    return ui.row{ gap = 4,
        look.glyph{ name = if failed then "xmark" else "checkmark", size = 10, weight = "semibold", color = color },
        look.text{ text = if failed then "Couldn't copy" else "Copied", size = 11, weight = "medium", color = color } }
end

local function ago(now: number, seen: number?): string
    if not seen then
        return "Offline"
    end
    local minutes = math.max(0, math.floor((now - seen) / 60))
    if minutes < 60 then
        return string.format("Seen %d min ago", minutes)
    elseif minutes < 48 * 60 then
        return string.format("Seen %d hr ago", math.floor(minutes / 60))
    end
    return string.format("Seen %d days ago", math.floor(minutes / 1440))
end

local OS = { linux = "Linux", windows = "Windows", macOS = "macOS", iOS = "iOS", android = "Android", tvOS = "tvOS" }

local function device(ctx, entry, width: number)
    local os = OS[entry.os] or entry.os
    local detail = if entry.online then os else os .. " · " .. ago(ctx.data.seconds, entry.seen)
    return ui.row{ key = entry.name .. entry.ip, w = width - 24, gap = 10, pad = 4, radius = look.radius(8), hover = look.hover,
        onClick = if entry.ip ~= "" then copy(entry.ip) else nil, help = "Copy " .. entry.ip,
        ui.box{ w = 8, h = 8, radius = 4, fill = if entry.online then "success" else "foreground/0.25" },
        ui.column{ gap = 2, center = false, grow = 1,
            look.text{ text = entry.name, size = 13, maxWidth = width - 160,
                color = if entry.online then "foreground" else "secondaryForeground" },
            look.text{ text = detail, size = 11, color = "secondaryForeground", maxWidth = width - 160 } },
        address(ctx, entry.ip, "", 120) }
end

local function action(symbol: string, text: string, width: number, run)
    return ui.row{ w = width, gap = 8, pad = 6, radius = look.radius(8), hover = look.hover, onClick = run,
        look.glyph{ name = symbol, w = 16, h = 16, color = "secondaryForeground" },
        look.text{ text = text, size = 13 } }
end

local function flex(command: string)
    return function()
        omniwm.invokeFlexCommand(command)
    end
end

function popout(ctx)
    local width = look.width
    local m = status.read(ctx)
    local items = { w = width + 28,
        ui.row{ w = width,
            look.text{ text = "Tailscale", size = 14, weight = "semibold", grow = 1 },
            look.text{ text = m.label, size = 13, color = "secondaryForeground" } } }

    if m.connected then
        items[#items + 1] = look.group{ w = width,
            ui.row{ w = width - 24, gap = 12, onClick = copy(m.ip), help = "Copy " .. m.ip,
                ui.stack{ w = 36, h = 36, radius = look.radius(18), fill = "accent",
                    status.mark(18, true, "accentForeground", "accentForeground/0.35") },
                ui.column{ gap = 3, center = false,
                    look.text{ text = m.name, size = 13, weight = "medium", maxWidth = width - 72 },
                    address(ctx, m.ip, if m.exitNode then " · via " .. m.exitNode else "", width - 72) } } }
        if #m.devices > 0 then
            local list = { w = width, gap = 4,
                ui.row{ w = width - 24,
                    look.text{ text = "Devices", size = 11, weight = "medium", color = "secondaryForeground", grow = 1 },
                    look.text{ text = string.format("%d of %d online", m.online, m.total), size = 11,
                        color = "secondaryForeground" } } }
            for _, entry in m.devices do
                list[#list + 1] = device(ctx, entry, width)
            end
            if m.total > #m.devices then
                list[#list + 1] = look.text{ text = string.format("and %d more", m.total - #m.devices), size = 11,
                    color = "secondaryForeground" }
            end
            local group = look.group(list)
            items[#items + 1] = if #m.devices > ROW_LIMIT
                then ui.column{ w = width, h = LIST_HEIGHT, scroll = true, center = false, group }
                else group
        end
    end

    local note = m.error or (if m.connected then m.warning else nil)
    if note then
        items[#items + 1] = look.text{ text = note, size = 11, color = "warning", maxWidth = width, lines = 3 }
    elseif m.state == nil then
        items[#items + 1] = look.text{ text = "No data yet. The tailscale recipe must be loaded from OmniWM's init.luau.",
            size = 11, color = "secondaryForeground", maxWidth = width, lines = 3 }
    end

    if m.connected then
        items[#items + 1] = action("pause.circle", "Disconnect", width, flex("Tailscale: Disconnect"))
    elseif m.state == "Stopped" and not m.error then
        items[#items + 1] = action("play.circle", "Connect", width, flex("Tailscale: Connect"))
    end
    items[#items + 1] = action("macwindow", "Open Tailscale", width, flex("Tailscale: Open App"))
    items[#items + 1] = action("globe", "Admin Console", width, function()
        omniwm.open("https://login.tailscale.com/admin/machines")
    end)
    return look.panel(ctx, items)
end
