#!/usr/bin/env bash
# Generates an SSH key pair and configures ~/.ssh/config for the VR dashboard server.
# Usage: ./scripts/ssh-setup.sh <server-host> [server-user]

set -euo pipefail

HOST="${1:?Usage: $0 <server-host> [server-user]}"
USER="${2:-ubuntu}"
KEY_NAME="vr_dashboard_deploy"
KEY_PATH="$HOME/.ssh/$KEY_NAME"

if [[ ! -f "$KEY_PATH" ]]; then
  echo "Generating SSH key pair at $KEY_PATH ..."
  ssh-keygen -t ed25519 -C "vr-dashboard-deploy" -f "$KEY_PATH" -N ""
else
  echo "Key $KEY_PATH already exists, skipping generation."
fi

echo "Copying public key to $USER@$HOST ..."
ssh-copy-id -i "${KEY_PATH}.pub" "$USER@$HOST"

CONFIG_BLOCK="Host vr-dashboard\n  HostName $HOST\n  User $USER\n  IdentityFile $KEY_PATH\n  ServerAliveInterval 60"

if ! grep -q "Host vr-dashboard" "$HOME/.ssh/config" 2>/dev/null; then
  echo "Adding vr-dashboard entry to ~/.ssh/config ..."
  printf "\n%b\n" "$CONFIG_BLOCK" >> "$HOME/.ssh/config"
  chmod 600 "$HOME/.ssh/config"
else
  echo "~/.ssh/config already has a vr-dashboard entry, skipping."
fi

echo ""
echo "Done. Connect with: ssh vr-dashboard"
