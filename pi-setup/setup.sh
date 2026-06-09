#!/usr/bin/env bash
# Run this script on your Raspberry Pi to set up remote access via Tailscale.
# Usage: bash setup.sh

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log()  { echo -e "${GREEN}[setup]${NC} $*"; }
warn() { echo -e "${YELLOW}[warn]${NC}  $*"; }
die()  { echo -e "${RED}[error]${NC} $*" >&2; exit 1; }

[[ $EUID -ne 0 ]] && die "Run as root: sudo bash setup.sh"

# ── 1. System update ────────────────────────────────────────────────────────
log "Updating package list..."
apt-get update -qq

# ── 2. Ensure SSH server is installed and enabled ───────────────────────────
log "Ensuring SSH is installed and enabled..."
apt-get install -y -qq openssh-server
systemctl enable --now ssh
log "SSH is running on port 22"

# ── 3. Install Tailscale ────────────────────────────────────────────────────
if command -v tailscale &>/dev/null; then
  log "Tailscale already installed ($(tailscale version))"
else
  log "Installing Tailscale..."
  curl -fsSL https://tailscale.com/install.sh | sh
fi

# ── 4. Enable IP forwarding (optional but useful for subnet routing) ─────────
log "Enabling IP forwarding..."
echo 'net.ipv4.ip_forward = 1' > /etc/sysctl.d/99-tailscale.conf
echo 'net.ipv6.conf.all.forwarding = 1' >> /etc/sysctl.d/99-tailscale.conf
sysctl -p /etc/sysctl.d/99-tailscale.conf -q

# ── 5. Enable Tailscale service ─────────────────────────────────────────────
systemctl enable --now tailscaled

# ── 6. Connect to Tailscale network ─────────────────────────────────────────
log "Bringing Tailscale up — a browser link will appear. Open it to authenticate."
tailscale up --ssh

# ── 7. Report status ────────────────────────────────────────────────────────
PI_IP=$(tailscale ip -4 2>/dev/null || echo "(not yet assigned)")
HOSTNAME=$(hostname)

echo
log "Setup complete!"
echo -e "  Tailscale IP : ${GREEN}${PI_IP}${NC}"
echo -e "  Hostname     : ${GREEN}${HOSTNAME}${NC}"
echo
echo "From any device on your Tailscale network you can now SSH with:"
echo -e "  ${YELLOW}ssh $(logname)@${PI_IP}${NC}"
echo -e "  ${YELLOW}ssh $(logname)@${HOSTNAME}${NC}  (once MagicDNS propagates)"
echo
warn "If you haven't installed Tailscale on your other devices yet, visit https://tailscale.com/download"
