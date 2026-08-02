# Scripts

## ssh-setup.sh

Generates an SSH key pair and configures `~/.ssh/config` for passwordless access to your VR dashboard server.

```bash
bash scripts/ssh-setup.sh <server-ip-or-hostname> [user]
# Example
bash scripts/ssh-setup.sh 192.168.1.100 ubuntu
```

After running, connect with `ssh vr-dashboard`.

## ssh-deploy.sh

Deploys the dashboard files to the server via `rsync` over SSH and restarts `server.mjs`. Run `ssh-setup.sh` first.

```bash
bash scripts/ssh-deploy.sh [host] [user] [remote-path] [port]
# Example (uses 'vr-dashboard' alias by default)
bash scripts/ssh-deploy.sh
```
