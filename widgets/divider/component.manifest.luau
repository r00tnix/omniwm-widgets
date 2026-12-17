-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix

return {
    version = "1.0.0",
    api = 1,
    minOmniWM = "0.9.5",
    license = "MIT",
    title = "Divider",
    summary = "Add a spacer or separator to the OmniShell bar.",
    description = "Adds a configurable line, dot, or empty space to group items in a horizontal or vertical Workspace Bar.",
    author = "r00tnix",
    tags = { "separator", "spacer", "workspace bar" },
    previews = { "preview.png" },
    icon = "line.3.horizontal",
    views = { "compact" },
    category = "Utilities",
    options = {
        style = {
            type = "choice",
            title = "Style",
            default = "line",
            choices = { "line", "dot", "space" },
        },
        width = {
            type = "number",
            title = "Width (space on each side for line/dot)",
            default = 16,
            min = 2,
            max = 64,
            step = 1,
        },
        length = {
            type = "number",
            title = "Line length",
            default = 14,
            min = 4,
            max = 28,
            step = 1,
        },
        color = {
            type = "string",
            title = "Color (theme token or #RRGGBBAA)",
            default = "#a1a1aa",
            maxLength = 64,
        },
    },
}
