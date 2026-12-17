# Stocks

![Stocks screenshot](previews/preview.png)

*Illustrative mock screenshot; all ticker values are fictional.*

Shows stock prices in the OmniShell bar, green when up on the day and red when down. Click for a card per symbol with the change, an intraday sparkline, the day's range and the market session.

It needs [OmniWM](https://github.com/OmniNull/OmniWM) 0.9.5 or later.

## Data

Prices come from Yahoo Finance's chart endpoint (`query1.finance.yahoo.com`). It needs no key, but it's unofficial, so Yahoo can change or rate-limit it without notice. OmniWM asks once for permission to reach that host. The widget fetches each symbol every minute while a session (pre-market, regular or after hours) is on, and every 30 minutes otherwise. A price turns grey when a session is on but the last good update is over 10 minutes old. The last prices are saved, so they show right away after a restart.

## Options

Set them in **Settings > Styles & Widgets > Bar**, or in `shell.luau` (replace `default` with your profile):

```lua
return {
    profiles = {
        default = {
            trailing = { "stocks", "clock" },
            widgets = {
                stocks = { symbols = { "AAPL", "MSFT" }, barCount = 2, barValue = "price" },
            },
        },
    },
}
```

| Option | Default | Effect |
|---|---|---|
| `symbols` | `{ "AAPL" }` | Ticker symbols, up to 6, in Yahoo's format (`BRK-B`, `^GSPC`, `BTC-USD`) |
| `barCount` | `2` | How many of them the bar shows |
| `barValue` | `"price"` | `"price"`, `"percent"` (day change) or `"both"` |

## Licence

MIT. See [LICENSE](LICENSE).
