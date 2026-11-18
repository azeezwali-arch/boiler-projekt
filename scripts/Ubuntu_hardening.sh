#!/bin/bash

sudo apt update && sudo apt install -y ufw
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 'OpenSSH'
sudo ufw allow 'Nginx Full'
sudo ufw allow 'Samba'
sudo ufw allow 'Wsdd'
sudo ufw --force enable


systemctl --user stop ubuntu-insights-collect.service
systemctl --user mask ubuntu-insights-collect.service
systemctl --user stop ubuntu-insights-collect.timer
systemctl --user mask ubuntu-insights-collect.timer

sudo systemctl stop ubuntu-insights-collect.service 2>/dev/null || true
sudo systemctl mask ubuntu-insights-collect.service 2>/dev/null || true
sudo systemctl stop ubuntu-insights-collect.timer 2>/dev/null || true
sudo systemctl mask ubuntu-insights-collect.timer 2>/dev/null || true


chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
chmod 600 ~/.ssh/id_* 2>/dev/null || true
chmod 644 ~/.ssh/*.pub 2>/dev/null || true

sudo chown root:shadow /etc/shadow
sudo chmod 600 /etc/shadow


sudo apt install -y unattended-upgrades update-notifier-common
sudo dpkg-reconfigure --priority=low unattended-upgrades

sudo ufw status verbose