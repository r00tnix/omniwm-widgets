-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 r00tnix

return {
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
        barCount = {
            type = "number",
            title = "Symbols shown in the bar",
            default = 2,
            min = 1,
            max = 6,
            step = 1,
        },
        barValue = {
            type = "choice",
            title = "Bar shows",
            default = "price",
            choices = { "price", "percent", "both" },
        },
    },
}
