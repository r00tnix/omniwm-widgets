-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix

return {
    version = "1.0.0",
    api = 1,
    minOmniWM = "0.9.5",
    license = "MIT",
    title = "Tailscale",
    summary = "Tailscale status and devices in the OmniShell bar.",
    description = "Shows whether Tailscale is connected. Open the popout for this Mac's address, the devices on your tailnet, and connect and disconnect actions, and click a device to copy its address. Requires the companion tailscale OmniFlex recipe in this collection. Not affiliated with Tailscale Inc.",
    author = "r00tnix",
    tags = { "Tailscale", "VPN", "network" },
    previews = { "preview.png" },
    icon = "network",
    views = { "compact", "expanded" },
    category = "Network",
}
