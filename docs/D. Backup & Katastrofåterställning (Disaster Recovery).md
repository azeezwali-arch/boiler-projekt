# Windows

Windows Server Backup (WSB) används för backup av systemfiler och sparas på \\192.168.50.50\backups som skapad på disken `winbackup` i `Ubuntu-Server`. Ett WSB schema sparar dessa systemfiler varje dag 00:00.

# Linux

En separat virtuell disk `ubuntu-backup.vdi` används för att spara backupfiler  
Partition skapad med fdisk `/dev/sdb` och formaterad med mkfs.ext4 som `/dev/sdb1` & monterad på `/mnt/backup`.  
Automatisk montering vid uppstart med diskens UUID som hittas med `blkid` inlagt i `/etc/fstab`.  
Verifieras med `sudo mount -a` att inga felmeddelanden visas.

## Tar & Checksum
```
# 1. Generera checksum för filerna inuti mappen
sha256sum /home/hjalmar/viktig_data/* > /mnt/backup/viktig_data.sha256

# 2. Skapa komprimerad tar-fil (observera mellanslaget före viktig_data)
tar -czvf /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz -C /home/hjalmar viktig_data

# 3. Simulera dataförlust
rm -rf /home/hjalmar/viktig_data

# 4. Återställ arkivet till /home/hjalmar (mappen viktig_data återskapas där)
tar -xzvf /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz -C /home/hjalmar

# 5. Verifiera integriteten med checksumma
sha256sum -c /mnt/backup/viktig_data.sha256

# 6. Förväntat resultat
/home/hjalmar/viktig_data/fil1.txt: OK
/home/hjalmar/viktig_data/fil2.txt: OK
/home/hjalmar/viktig_data/fil3.txt: OK
```

