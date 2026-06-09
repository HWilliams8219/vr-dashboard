#!/usr/bin/env bash
# Deploys the VR dashboard to a remote server over SSH.
# Requires ssh-setup.sh to have been run first (or equivalent SSH access).
# Usage: ./scripts/ssh-deploy.sh [host] [user] [remote-path]

set -euo pipefail

HOST="${1:-vr-dashboard}"        # defaults to the SSH alias created by ssh-setup.sh
USER="${2:-ubuntu}"
REMOTE_PATH="${3:-/var/www/vr-dashboard}"
PORT="${4:-3000}"

echo "Deploying VR dashboard to $USER@$HOST:$REMOTE_PATH ..."
rsync -avz --delete \
  --exclude '.git' \
  --exclude 'scripts' \
  ./ \
  "$USER@$HOST:$REMOTE_PATH/"

echo "Installing dependencies and restarting server ..."
ssh "$USER@$HOST" bash <<EOF
  cd $REMOTE_PATH
  npm install --omit=dev 2>/dev/null || true
  if command -v pm2 &>/dev/null; then
    pm2 restart vr-dashboard 2>/dev/null || pm2 start server.mjs --name vr-dashboard -- $PORT
  else
    pkill -f 'node.*server.mjs' 2>/dev/null || true
    nohup node server.mjs $PORT &>/dev/null &
  fi
EOF

echo "Deploy complete. Dashboard running on port $PORT."
