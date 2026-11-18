#!/bin/bash


sudo apt update && sudo apt install -y samba

sudo groupadd ledning
sudo groupadd ekonomi
sudo groupadd it
sudo groupadd logistik

sudo mkdir -p /srv/samba/ledning
sudo mkdir -p /srv/samba/ekonomi
sudo mkdir -p /srv/samba/it
sudo mkdir -p /srv/samba/logistik
sudo mkdir -p /srv/samba/backups

sudo chown root:ledning /srv/samba/ledning
sudo chmod 2770 /srv/samba/ledning

sudo chown root:ekonomi /srv/samba/ekonomi
sudo chmod 2770 /srv/samba/ekonomi

sudo chown root:it /srv/samba/it
sudo chmod 2770 /srv/samba/it

sudo chown root:logistik /srv/samba/logistik
sudo chmod 2770 /srv/samba/logistik

sudo chown -R backupuser:backupuser /srv/samba/backups
sudo chmod -R 2770 /srv/samba/backups

sudo useradd -M -s /usr/sbin/nologin -G ekonomi eko_anna
sudo useradd -M -s /usr/sbin/nologin -G it it_david
sudo useradd -M -s /usr/sbin/nologin -G ledning ledning_adam
sudo useradd -M -s /usr/sbin/nologin -G logistik log_harry

sudo ufw allow 'Samba'