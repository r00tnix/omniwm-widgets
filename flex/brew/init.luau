-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Brew recipe: runs `brew outdated --verbose` and publishes the result to
-- OmniShell for the `brew` widget, as runtime variables:
--   brew.outdated  one "name<TAB>installed<TAB>latest<TAB>kind" line per package
--                  (kind is "formula" or "cask"), cut to fit 4,000 bytes
--   brew.count     number of outdated packages (the full count, even if cut)
--   brew.checked   Unix time of the last successful check
--   brew.error     the last failure, unset after a success
--
-- OmniWM stops a launched program after 30 seconds, and `brew outdated`
-- auto-updates Homebrew first, which can take longer. So a full check (with
-- auto-update) runs at startup and every 12 hours, falling back to a local
-- check when it times out; a quick local check (HOMEBREW_NO_AUTO_UPDATE=1,
-- a second or two) runs every 15 minutes, so the widget catches up soon after
-- you upgrade in a terminal.
--
-- Load it from ~/.config/omniwm/init.luau with:
--     require("./recipes/brew/init")

local BREWS = { "/opt/homebrew/bin/brew", "/usr/local/bin/brew" }
local QUICK_EVERY = 15 * 60
local FULL_EVERY = 12 * 60 * 60
local LIMIT = 4000

local running = false

local function publish(stdout: string)
    local lines, count, size = {}, 0, 0
    for line in string.gmatch(stdout, "[^\n]+") do
        -- "yt-dlp (2026.12.6) < 2026.12.12" (formula), "app (1.0) != 1.1" (cask)
        local name, installed, op, latest = string.match(line, "^(%S+) %((.-)%) ([<!]=?) (%S+)")
        if name then
            count += 1
            local entry = table.concat({ name, installed, latest, if op == "!=" then "cask" else "formula" }, "\t")
            if size + #entry + 1 <= LIMIT then
                lines[#lines + 1] = entry
                size += #entry + 1
            end
        end
    end
    omniwm.dispatch("shell", "set", "brew.outdated", table.concat(lines, "\n"))
    omniwm.dispatch("shell", "set", "brew.count", tostring(count))
    if os and os.time then
        omniwm.dispatch("shell", "set", "brew.checked", tostring(os.time()))
    end
    omniwm.dispatch("shell", "unset", "brew.error")
end

local function fail(message: string)
    omniwm.log("brew recipe: " .. message)
    omniwm.dispatch("shell", "set", "brew.error", string.sub(message, 1, 300))
end

local function run(full: boolean, index: number?)
    index = index or 1
    local brew = BREWS[index]
    if not brew then
        running = false
        fail("Homebrew not found in /opt/homebrew or /usr/local")
        return
    end
    running = true
    local argv = if full
        then { brew, "outdated", "--verbose" }
        else { "/usr/bin/env", "HOMEBREW_NO_AUTO_UPDATE=1", "HOMEBREW_NO_ENV_HINTS=1", brew, "outdated", "--verbose" }
    local ok, err = pcall(omniwm.launch, argv, function(result)
        if result.status == "launch-failed" or (result.status == "exited" and result.code == 127) then
            run(full, index + 1)
            return
        end
        if result.status == "timed-out" and full then
            run(false, index) -- auto-update took too long: check what's installed locally
            return
        end
        running = false
        -- brew outdated exits 1 when something is outdated; both 0 and 1 are results.
        if result.status == "exited" and (result.code == 0 or result.code == 1) and not result.stdoutTruncated then
            publish(result.stdout)
        else
            fail(tostring(result.error or result.status) .. " " .. string.sub(result.stderr or "", 1, 200))
        end
    end)
    if not ok then
        -- OmniWM caps concurrent capturing jobs at 4; the next check retries.
        running = false
        omniwm.log("brew recipe: launch refused: " .. tostring(err))
    end
end

local function check(full: boolean)
    if not running then
        run(full)
    end
end

omniwm.timer({ afterSeconds = 20 }, function() check(true) end)
omniwm.timer({ everySeconds = FULL_EVERY }, function() check(true) end)
omniwm.timer({ everySeconds = QUICK_EVERY }, function() check(false) end)
omniwm.command("Check Homebrew Updates", function() check(false) end, { fromWidgets = true })

return {}
