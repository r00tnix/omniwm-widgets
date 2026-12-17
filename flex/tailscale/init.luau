-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Tailscale recipe: reads `tailscale status --json` and publishes a short
-- summary to OmniShell for the `tailscale` widget, as runtime variables:
--   tailscale.status  first line: state, this Mac's name, its IPv4 address,
--                     exit node name, first health warning; then one line per
--                     device: name, OS, IPv4 address, 1 if online, last seen
--                     (Unix time or empty). Fields are tab-separated.
--   tailscale.count   "online/total" devices, before the list is cut to fit
--   tailscale.error   the last failure, unset after a success
--
-- Turn it on in OmniWM if you installed it from Community. For a manual copy,
-- load it from ~/.config/omniwm/init.luau with:
--     require("./recipes/tailscale/init")

local EVERY = 15 -- seconds between readings
local LIMIT = 4000 -- shell variables hold at most 4,096 bytes

-- Finds the CLI: the Standalone app's link, Homebrew, then the app itself.
local FIND = [[
for t in /usr/local/bin/tailscale /opt/homebrew/bin/tailscale /Applications/Tailscale.app/Contents/MacOS/Tailscale; do
  [ -x "$t" ] && break
done
[ -x "$t" ] || { echo "Tailscale isn't installed" >&2; exit 127; }
export TAILSCALE_BE_CLI=1
]]

local STATUS = FIND .. [[
set -o pipefail
"$t" status --json | /usr/bin/jq -r '
  def clean: (. // "") | tostring | gsub("[\t\r\n]+"; " ");
  def name: (((.DNSName // "") | split(".")[0]) // "") as $n | (if $n == "" then .HostName else $n end) | clean;
  def ip: ([(.TailscaleIPs // [])[] | select(contains(":") | not)][0]) | clean;
  def seen: (.LastSeen // "") | if . == "" or startswith("0001") then ""
    else (try (sub("\\.[0-9]+"; "") | fromdateiso8601 | tostring) catch "") end;
  # Mullvad exit nodes are listed as hundreds of devices; keep only one in use.
  [(.Peer // {})[] | select((((.DNSName // "") | test("mullvad\\.ts\\.net\\.?$")) | not) or .ExitNode)] as $peers
  | "\([$peers[] | select(.Online)] | length)/\($peers | length)",
    ([(.BackendState | clean), (.Self // {} | name), (.Self // {} | ip),
      ([$peers[] | select(.ExitNode) | name][0] // ""), ((.Health // [])[0] | clean | .[0:200])] | join("\t")),
    ($peers | sort_by([(.Online | not), (name | ascii_downcase)])[]
      | [name, (.OS | clean), ip, (if .Online then "1" else "0" end), seen] | join("\t"))'
]]

local running, queued = false, false
local published = {}
local refresh

-- Only send changes, so the widget redraws only when something is different.
local function set(key: string, value: string?)
    if published[key] == value then
        return
    end
    published[key] = value
    if value then
        omniwm.dispatch("shell", "set", key, value)
    else
        omniwm.dispatch("shell", "unset", key)
    end
end

local function fail(message: string)
    message = string.sub(string.gsub(message, "%s+$", ""), 1, 300)
    if published["tailscale.error"] ~= message then
        omniwm.log("tailscale recipe: " .. message)
    end
    set("tailscale.error", message)
end

local function describe(result): string
    local stderr = result.stderr or ""
    return if stderr ~= "" then stderr else tostring(result.error or result.status)
end

local function publish(stdout: string)
    local count, body = string.match(stdout, "^(%d+/%d+)\n(.+)$")
    if not count then
        fail("Unexpected output from tailscale status")
        return
    end
    local lines, size = {}, 0
    for line in string.gmatch(body, "[^\n]+") do
        if size + #line + 1 > LIMIT then
            break
        end
        lines[#lines + 1] = line
        size += #line + 1
    end
    set("tailscale.count", count)
    set("tailscale.status", table.concat(lines, "\n"))
    set("tailscale.error", nil)
end

function refresh()
    if running then
        queued = true
        return
    end
    running = true
    -- OmniWM runs at most 4 output-capturing jobs at once and throws when full;
    -- the next reading retries.
    local ok, err = pcall(omniwm.launch, { "/bin/bash", "-c", STATUS }, function(result)
        running = false
        if result.status == "exited" and result.code == 0 and not result.stdoutTruncated then
            publish(result.stdout)
        else
            fail(describe(result))
        end
        if queued then
            queued = false
            refresh()
        end
    end)
    if not ok then
        running = false
        omniwm.log("tailscale recipe: launch refused: " .. tostring(err))
    end
end

local function change(subcommand: string)
    return function()
        local ok, err = pcall(omniwm.launch, { "/bin/bash", "-c", FIND .. 'exec "$t" ' .. subcommand }, function(result)
            if result.status ~= "exited" or result.code ~= 0 then
                omniwm.log("tailscale recipe: " .. subcommand .. " failed: " .. describe(result))
            end
            refresh()
        end)
        if not ok then
            fail("Busy, try again: " .. tostring(err))
        end
    end
end

-- One timer with an early first run: OmniWM allows 16 timers across all recipes.
omniwm.timer({ everySeconds = EVERY }, refresh).rearm(2)
omniwm.command("Tailscale: Refresh", refresh, { fromWidgets = true })
-- `up` without flags reconnects and leaves every Tailscale setting alone.
omniwm.command("Tailscale: Connect", change("up"), { fromWidgets = true })
omniwm.command("Tailscale: Disconnect", change("down"), { fromWidgets = true })
omniwm.command("Tailscale: Open App", function()
    -- The Standalone and App Store versions have different bundle IDs.
    local ok, err = pcall(omniwm.launch, { "/bin/sh", "-c",
        "/usr/bin/open -b io.tailscale.ipn.macsys 2>/dev/null || /usr/bin/open -b io.tailscale.ipn.macos" },
        function(result)
            if result.status ~= "exited" or result.code ~= 0 then
                omniwm.log("tailscale recipe: couldn't open the app: " .. describe(result))
            end
        end)
    if not ok then
        omniwm.log("tailscale recipe: launch refused: " .. tostring(err))
    end
end, { fromWidgets = true })

return {}
