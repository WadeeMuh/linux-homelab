#!/usr/bin/env bash
# Reproducible baseline hardening, power care & headless setup for Ubuntu Server homelab
set -euo pipefail

echo "[1/6] Configuring default-deny UFW firewall (Tailscale-only access)..."
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on tailscale0
sudo ufw --force enable

echo "[2/6] Masking systemd sleep/suspend targets for headless lid-closed operation..."
sudo systemctl mask sleep.target suspend.target hibernate.target hybrid-sleep.target

echo "[3/6] Hardening OpenSSH configuration (disable root login)..."
sudo sed -i 's/^#*PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config
sudo systemctl restart ssh

echo "[4/6] Configuring zram compressed swap via systemd-zram-generator..."
sudo apt-get update -qq
sudo apt-get install -y -qq systemd-zram-generator
sudo tee /etc/systemd/zram-generator.conf > /dev/null <<'EOF'
[zram0]
zram-size = ram * 0.5
compression-algorithm = zstd
EOF
sudo systemctl daemon-reload
sudo systemctl start /dev/zram0

echo "[5/6] Enabling Lenovo battery conservation mode via TLP..."
sudo apt-get install -y -qq tlp
if grep -q '^#*STOP_CHARGE_THRESH_BAT0=' /etc/tlp.conf; then
    sudo sed -i 's/^#*STOP_CHARGE_THRESH_BAT0=.*/STOP_CHARGE_THRESH_BAT0=1/' /etc/tlp.conf
else
    echo "STOP_CHARGE_THRESH_BAT0=1" | sudo tee -a /etc/tlp.conf > /dev/null
fi
sudo systemctl enable --now tlp
sudo tlp start

echo "[6/6] Creating compressed backup of Docker stack definitions..."
BACKUP_DEST="/srv/homelab/backups/stacks-$(date +%Y-%m-%d).tar.gz"
sudo mkdir -p /srv/homelab/backups
sudo tar -czf "$BACKUP_DEST" /opt/stacks
echo "Setup and stack backup complete: $BACKUP_DEST"
