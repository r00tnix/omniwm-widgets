# Tailscale recipe

Companion to the [`widgets/tailscale`](../../widgets/tailscale) widget. When turned on, it runs `tailscale status --json` every 15 seconds and publishes a summary for the widget. Device names and addresses stay on your Mac.

It looks for the Tailscale CLI in `/usr/local/bin`, then `/opt/homebrew/bin`, then inside `/Applications/Tailscale.app`. It uses the Tailscale you already have and doesn't include any Tailscale software.

## Commands

- **Tailscale: Connect** runs `tailscale up` without flags, which keeps your settings.
- **Tailscale: Disconnect** runs `tailscale down`.
- **Tailscale: Refresh** reads the status now.
- **Tailscale: Open App** opens the Tailscale app.

The recipe stays off until you turn it on in OmniWM.

Not affiliated with Tailscale Inc.

## License

MIT. See [LICENSE](LICENSE).
