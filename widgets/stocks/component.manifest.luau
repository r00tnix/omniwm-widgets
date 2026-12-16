return {
    version = "1.0.0",
    api = 1,
    minOmniWM = "0.9.5",
    license = "MIT",
    title = "Stocks",
    summary = "Stock quotes and intraday charts in the OmniShell bar.",
    description = "Shows configured ticker prices and daily change in the bar. Open the popout for price, day change, session, range, and an intraday sparkline. Quotes are fetched from Yahoo Finance's unofficial chart endpoint.",
    author = "r00tnix",
    tags = { "stocks", "finance", "Yahoo Finance" },
    previews = { "previews/preview.svg" },
    category = "Other",
    capabilities = {
        network = { "query1.finance.yahoo.com" },
        purpose = "Fetches stock prices and intraday charts for your ticker symbols from Yahoo Finance.",
    },
}
