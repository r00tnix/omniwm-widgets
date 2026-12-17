-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix
--
-- Quote fetching for the stocks widget. Data comes from Yahoo Finance's chart
-- endpoint (no key; unofficial, so it can change or rate-limit without
-- notice). One response per symbol has the name, price, previous close, day
-- range, intraday points and trading session hours.
--
-- Shared by every instance of the widget (one per display): quotes live in
-- this module, each instance runs a 15 s tick, and a symbol is fetched only
-- when due, so several displays don't multiply requests.

local quotes = {}

local HOST = "query1.finance.yahoo.com"
local TICK = 15            -- seconds between due-checks
local OPEN_AGE = 60        -- fetch interval while a session (pre, regular, post) is on
local CLOSED_AGE = 1800    -- fetch interval otherwise
local RETRY_AGE = 120      -- after a failed fetch
local POINTS = 60          -- sparkline points kept per symbol
quotes.STALE_AGE = 600     -- older than this during a session: shown grey
quotes.MAX_SYMBOLS = 6     -- OmniWM allows 6 outstanding HTTP requests per widget
local STORE_KEY = "quotes"

local data = {}            -- symbol -> quote
local fetchedAt = {}       -- symbol -> unix seconds of the last successful fetch
local failedAt = {}        -- symbol -> unix seconds of the last failure
local pending = {}         -- symbol -> true while a request runs
local states = setmetatable({}, { __mode = "k" }) -- ctx.state tables to redraw
local wanted = {}          -- symbols the latest render asked for
local loaded = false
local clock = 0            -- last known time, from render, for callbacks without os.time
quotes.error = nil         -- last error text, nil when the last fetch worked

local function now(): number
    if os and os.time then
        return os.time()
    end
    return clock
end

function quotes.normalize(list): { string }
    local out, seen = {}, {}
    if type(list) == "table" then
        for _, raw in list do
            local symbol = string.upper((string.gsub(tostring(raw), "%s", "")))
            if symbol ~= "" and not seen[symbol] and #out < quotes.MAX_SYMBOLS
                and string.match(symbol, "^[%w%.%-%^=]+$") then
                seen[symbol] = true
                out[#out + 1] = symbol
            end
        end
    end
    return out
end

local function redraw()
    for state in states do
        state.revision = (state.revision or 0) + 1
    end
end

local function inSession(q, t: number): boolean
    local p = q and q.periods
    return p ~= nil and p.preStart ~= nil and t >= p.preStart and t < (p.postEnd or p.regularEnd or 0)
end

function quotes.session(q, t: number): string
    local p = q and q.periods
    if not p then
        return "Market closed"
    end
    if p.regularStart and t >= p.regularStart and t < p.regularEnd then
        return "Market open"
    elseif p.preStart and t >= p.preStart and t < p.preEnd then
        return "Pre-market"
    elseif p.postStart and t >= p.postStart and t < p.postEnd then
        return "After hours"
    end
    return "Market closed"
end

local function resample(values, count: number)
    local n = #values
    if n <= count then
        return values
    end
    local out = {}
    for i = 1, count do
        out[i] = values[1 + math.floor((i - 1) * (n - 1) / (count - 1))]
    end
    return out
end

local function parse(body)
    local result = body and body.chart and body.chart.result and body.chart.result[1]
    local meta = result and result.meta
    if type(meta) ~= "table" or type(meta.regularMarketPrice) ~= "number" then
        return nil
    end
    local closes = {}
    local quote = result.indicators and result.indicators.quote and result.indicators.quote[1]
    if quote and type(quote.close) == "table" then
        for _, v in quote.close do
            if type(v) == "number" then
                closes[#closes + 1] = v
            end
        end
    end
    local period = meta.currentTradingPeriod or {}
    local function field(name, key)
        local entry = period[name]
        return if type(entry) == "table" and type(entry[key]) == "number" then entry[key] else nil
    end
    local previous = meta.chartPreviousClose or meta.previousClose
    return {
        symbol = meta.symbol,
        name = meta.longName or meta.shortName or meta.symbol,
        price = meta.regularMarketPrice,
        previous = if type(previous) == "number" then previous else nil,
        low = meta.regularMarketDayLow,
        high = meta.regularMarketDayHigh,
        currency = meta.currency,
        points = resample(closes, POINTS),
        periods = {
            preStart = field("pre", "start"), preEnd = field("pre", "end"),
            regularStart = field("regular", "start"), regularEnd = field("regular", "end"),
            postStart = field("post", "start"), postEnd = field("post", "end"),
        },
    }
end

local function save()
    local snapshot = {}
    for symbol, q in data do
        snapshot[symbol] = { quote = q, at = fetchedAt[symbol] }
    end
    omniwm.store.set(STORE_KEY, snapshot)
end

local function load()
    if loaded then
        return
    end
    loaded = true
    local snapshot = omniwm.store.get(STORE_KEY)
    if type(snapshot) == "table" then
        for symbol, entry in snapshot do
            if type(entry) == "table" and type(entry.quote) == "table" then
                data[symbol] = entry.quote
                fetchedAt[symbol] = entry.at
            end
        end
    end
end

local function due(symbol: string, t: number): boolean
    if pending[symbol] then
        return false
    end
    if failedAt[symbol] and t - failedAt[symbol] < RETRY_AGE then
        return false
    end
    local at = fetchedAt[symbol]
    if not at or not data[symbol] then
        return true
    end
    return t - at >= (if inSession(data[symbol], t) then OPEN_AGE else CLOSED_AGE)
end

local function fetch(symbol: string)
    pending[symbol] = true
    local request, err = omniwm.http({
        url = "https://" .. HOST .. "/v8/finance/chart/" .. symbol .. "?range=1d&interval=5m",
        headers = { ["User-Agent"] = "Mozilla/5.0" },
        response = "json",
        timeout = 15,
    }, function(result)
        pending[symbol] = nil
        local q = result.ok and parse(result.json)
        if q then
            data[symbol] = q
            fetchedAt[symbol] = now()
            failedAt[symbol] = nil
            quotes.error = nil
            save()
        else
            failedAt[symbol] = now()
            quotes.error = if result.error then tostring(result.error) else "unexpected response"
        end
        redraw()
    end)
    if not request then
        pending[symbol] = nil
        failedAt[symbol] = now()
        quotes.error = tostring(err)
    end
end

-- Fetch every wanted symbol that is due. `force` ignores the age rules.
function quotes.poll(force: boolean?)
    load()
    local t = now()
    for _, symbol in wanted do
        if force then
            failedAt[symbol] = nil
            if not pending[symbol] then
                fetch(symbol)
            end
        elseif due(symbol, t) then
            fetch(symbol)
        end
    end
end

-- Starts an instance's tick loop. Call from a trigger handler.
function quotes.start(state)
    states[state] = true
    if state.timer then
        return
    end
    local function tick()
        state.timer = omniwm.after(TICK, tick)
        quotes.poll(false)
    end
    load()
    redraw()
    tick()
end

-- Called from render/popout: remember what to fetch and the current time.
function quotes.want(symbols: { string }, seconds: number?, state)
    wanted = symbols
    if seconds then
        clock = seconds
    end
    if state then
        states[state] = true
    end
end

-- Stop redrawing an instance that is being removed.
function quotes.forget(state)
    states[state] = nil
end

function quotes.get(symbol: string)
    return data[symbol], fetchedAt[symbol]
end

function quotes.stale(symbol: string, t: number): boolean
    local q, at = data[symbol], fetchedAt[symbol]
    return q ~= nil and at ~= nil and inSession(q, t) and t - at > quotes.STALE_AGE
end

return quotes
