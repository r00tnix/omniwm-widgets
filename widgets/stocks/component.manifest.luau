-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix

return {
    version = "1.0.1",
    api = 1,
    minOmniWM = "0.9.5",
    license = "MIT",
    title = "Stocks",
    summary = "Stock quotes and intraday charts in the OmniShell bar.",
    description = "Shows configured ticker prices and daily change in the bar. Open the popout for price, day change, session, range, and an intraday sparkline. Quotes are fetched from Yahoo Finance's unofficial chart endpoint.",
    author = "r00tnix",
    tags = { "stocks", "finance", "Yahoo Finance" },
    previews = { "preview.png" },
    icon = "chart.line.uptrend.xyaxis",
    views = { "compact", "expanded" },
    category = "Other",
    capabilities = {
        network = { "query1.finance.yahoo.com" },
        purpose = "Fetches stock prices and intraday charts for your ticker symbols from Yahoo Finance.",
    },
    options = {
        symbols = {
            type = "strings",
            title = "Ticker symbols (up to 6)",
            default = { "AAPL" },
        },
        barValue = {
            type = "choice",
            title = "Compact view shows",
            default = "price",
            choices = { "price", "percent" },
        },
    },
}
