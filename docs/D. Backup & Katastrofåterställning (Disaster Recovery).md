# Windows

Windows Server Backup (WSB) används för backup av systemfiler och sparas i \\192.168.50.50\backups  

# Linux

## Backup
En separat disk som ska användas för att spara backupfiler är skapad med namn `ubuntu-backup.vdi` genom Virtual Media Manager i VirtualBox, och sedan ansluten till VM:ens lagringsstyrenhet.
Partition skapad `/dev/sdb` och formaterad som `/dev/sdb1` & monterad på skapad katalog `/mnt/backup`.
Automatisk montering vid uppstart UUID i `/etc/fstab`.

## Tar & Checksums
```
# 1. Skapa kontrollsummor för alla filer i katalogen
sha256sum /home/hjalmar/viktig_data/* | sudo tee /mnt/backup/checksums.sha256

# 2. Skapa backup-arkivet (med korrekt datumformat %Y%m%d)
sudo tar -cvzf /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz -C /home/hjalmar viktig_data

# 3. Simulera dataförlust
rm -rf /home/hjalmar/viktig_data

# 4. Återställ arkivet (utan sudo så att hjalmar behåller ägarskapet)
tar -xvzf /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz -C /home/hjalmar

# 5. Verifiera att filernas innehåll matchar originalet
sha256sum -c /mnt/backup/checksums.sha256
```

