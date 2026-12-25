#!/usr/bin/env bash
# Reproducible baseline hardening & headless setup for Ubuntu Server homelab
set -euo pipefail

echo "[1/4] Configuring default-deny UFW firewall (Tailscale-only access)..."
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on tailscale0
sudo ufw --force enable

echo "[2/4] Masking systemd sleep/suspend targets for headless lid-closed operation..."
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target

echo "[3/4] Hardening OpenSSH configuration (disable root login)..."
sudo sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sudo systemctl restart ssh

echo "[4/4] Creating compressed backup of Docker stack definitions..."
BACKUP_DEST="/srv/homelab/backups/stacks-$(date +%Y-%m-%d).tar.gz"
sudo mkdir -p /srv/homelab/backups
sudo tar -czf "$BACKUP_DEST" /opt/stacks
echo "Setup and stack backup complete: $BACKUP_DEST"
