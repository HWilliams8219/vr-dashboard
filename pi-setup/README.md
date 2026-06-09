# Pi Remote Access Setup

This folder sets up persistent remote SSH access to your Raspberry Pi using [Tailscale](https://tailscale.com) — a zero-config VPN that works through NAT without port forwarding.

## How it works

1. You run `setup.sh` on the Pi once.
2. Tailscale gives the Pi a stable private IP (e.g. `100.x.x.x`) and a hostname.
3. From any device on your Tailscale account — Mac, phone, another Pi — you can `ssh` straight in, no matter where either device is.

## Quick start

### On your Raspberry Pi

```bash
curl -fsSL https://raw.githubusercontent.com/HWilliams8219/vr-dashboard/claude/house-pi-connection-y4m42w/pi-setup/setup.sh | sudo bash
```

Or clone the repo and run locally:

```bash
git clone https://github.com/HWilliams8219/vr-dashboard.git
cd vr-dashboard
sudo bash pi-setup/setup.sh
```

The script will print a Tailscale login URL — open it in a browser to link the Pi to your account.

### On your other devices

1. Install Tailscale: <https://tailscale.com/download>
2. Sign in with the same account.
3. Copy `ssh-config` into your `~/.ssh/config`.
4. Connect:

```bash
ssh house-pi
```

## Verify it's working

On the Pi:

```bash
tailscale status        # see all connected devices
tailscale ip -4         # get the Pi's Tailscale IP
```

## Tailscale SSH (optional)

The setup script runs `tailscale up --ssh`, which enables Tailscale's built-in SSH — this means you don't even need to copy SSH keys; Tailscale handles auth. You can disable it later with `tailscale up --ssh=false` if you prefer key-only SSH.
