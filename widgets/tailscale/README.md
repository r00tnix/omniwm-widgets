# Tailscale

![Tailscale widget preview](previews/preview.png)

*Illustrative mock screenshot; device names and addresses are fictional.*

Shows whether Tailscale is connected in the OmniShell bar. The dots form a lit T when connected, turn the accent color while an exit node is in use, and go dim when disconnected. Click for this Mac's Tailscale address, the devices on your tailnet, and connect and disconnect actions. Click a device to copy its IPv4 address.

Requires OmniWM 0.9.5 or later and Tailscale.

## Companion recipe

Install and turn on [`flex/tailscale`](../../flex/tailscale) as well as this widget. It reads `tailscale status` every 15 seconds and runs the connect and disconnect actions. Add `tailscale` to your bar after installing the widget.

In a Dynamic Island, the widget shows status and devices only.

## Options

| Option | Default | Effect |
|---|---|---|
| `showCount` | `false` | Show how many devices are online beside the bar icon |

Not affiliated with Tailscale Inc.

## License

MIT. See [LICENSE](LICENSE).
