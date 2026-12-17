# r00tnix OmniWM widgets

A collection of OmniShell widgets and companion OmniFlex recipes for OmniWM. Each package is in its own folder so Community can list them separately.

## Packages

- [`widgets/stocks`](widgets/stocks): stock quotes and intraday charts.
- [`widgets/divider`](widgets/divider): configurable separators and spacing for the bar.
- [`widgets/cleanshot`](widgets/cleanshot): CleanShot X capture and utility actions.
- [`widgets/brew`](widgets/brew): outdated Homebrew package status.
- [`widgets/tailscale`](widgets/tailscale): Tailscale status, devices, and connect and disconnect actions.
- [`flex/brew`](flex/brew): the recipe that supplies data to the Brew widget.
- [`flex/tailscale`](flex/tailscale): the recipe that supplies data to the Tailscale widget.

Packages require OmniWM 0.9.5 or later. Add the GitHub repository topic `omniwm-package` for Community discovery. Community checks tagged public repositories about once an hour.

Each widget includes its own manifest, license, README, and all Luau modules it imports. Install the Brew and Tailscale widgets together with their companion recipes, and turn the recipes on in OmniWM to supply their data.
