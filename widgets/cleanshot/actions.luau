-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- CleanShot's capture actions, shared by the bar popout and the island view.
-- Each entry is { label, SF Symbol, URL scheme command }.

local SECTIONS = {
    {
        { "Capture Area", "viewfinder", "capture-area" },
        { "Capture Previous Area", "arrow.counterclockwise", "capture-previous-area" },
        { "Capture Fullscreen", "rectangle.dashed", "capture-fullscreen" },
        { "Capture Window", "macwindow", "capture-window" },
        { "Self-Timer", "timer", "self-timer" },
        { "Scrolling Capture", "arrow.up.and.down.text.horizontal", "scrolling-capture" },
        { "All-In-One", "square.grid.2x2", "all-in-one" },
    },
    {
        { "Record Screen", "record.circle", "record-screen" },
        { "Capture Text", "text.viewfinder", "capture-text" },
    },
    {
        { "Annotate Clipboard Image", "doc.on.clipboard", "open-from-clipboard" },
        { "Open in Annotate…", "pencil.tip.crop.circle", "open-annotate" },
        { "Pin Screenshot…", "pin", "pin" },
        { "Restore Recently Closed", "arrow.uturn.backward", "restore-recently-closed" },
    },
    {
        { "Toggle Desktop Icons", "eye.slash", "toggle-desktop-icons" },
        { "Capture History", "clock.arrow.circlepath", "open-history" },
        { "CleanShot Settings…", "gearshape", "open-settings" },
    },
}

return table.freeze(SECTIONS)
