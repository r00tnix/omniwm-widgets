-- Divider: a spacer or separator for the workspace bar.
-- Place several with instance names, e.g. "divider@1", "divider@2", and set each one's
-- options under profiles.<profile>.widgets["divider@1"] in shell/shell.luau.
return {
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
            default = "mutedForeground",
        },
    },
}
