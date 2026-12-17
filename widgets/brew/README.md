# Homebrew Updates

![Homebrew Updates screenshot](previews/preview.png)

*Illustrative mock screenshot; package names and versions are fictional.*

Shows how many Homebrew packages are outdated in the OmniShell bar. Click for the list, installed and latest versions, last check time, and a **Check Now** action.

Requires OmniWM 0.9.5 or later and Homebrew in `/opt/homebrew` or `/usr/local`.

## Companion recipe

Install and turn on [`flex/brew`](../../flex/brew) as well as this widget. The recipe runs `brew outdated --verbose` and publishes results as shell variables for this widget. It performs a full check at startup and every 12 hours, and a local no-auto-update check every 15 minutes. **Check Now** requests an immediate local check.

Add `brew` to your bar after installing the widget. The recipe stays off until you turn it on.

## Options

| Option | Default | Effect |
|---|---|---|
| `hideWhenCurrent` | `false` | Hide the bar item when nothing is outdated |

## License

MIT. See [LICENSE](LICENSE).
