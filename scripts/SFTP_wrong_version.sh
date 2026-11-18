#!/bin/bash

sudo useradd -m -d /var/sftp/sftpuser -s /usr/sbin/nologin sftpuser
echo "sftpuser:SftpLosen123!" | sudo chpasswd

sudo mkdir -p /var/sftp/sftpuser/uploads
sudo chown sftpuser:sftpuser /var/sftp
sudo chmod 755 /var/sftp
sudo chown sftpuser:sftpuser /var/sftp/sftpuser
sudo chmod 755 /var/sftp/sftpuser

sudo chown sftpuser:sftpuser /var/sftp/sftpuser/uploads
sudo chmod 700 /var/sftp/sftpuser/uploads

sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.sftp.bak
echo "" | sudo tee -a /etc/ssh/sshd_config
echo "Match User sftpuser" | sudo tee -a /etc/ssh/sshd_config
echo "    ChrootDirectory /var/sftp/sftpuser" | sudo tee -a /etc/ssh/sshd_config
echo "    ForceCommand internal-sftp" | sudo tee -a /etc/ssh/sshd_config
echo "    AllowTcpForwarding no" | sudo tee -a /etc/ssh/sshd_config
echo "    X11Forwarding no" | sudo tee -a /etc/ssh/sshd_config

sudo sshd -t
sudo systemctl restart ssh
echo "SFTP Chroot är nu (fel)konfigurerat!"