# Windows

# Linux

## Backup
En separat disk som ska användas för att spara backupfiler är skapad med namn ubuntu-backup.vdi genom Virtual Media Manager i VirtualBox, och sedan ansluten till VM:ens lagringsstyrenhet.
Partition skapad `/dev/sdb` och formateras som `/dev/sdb1` & monterad på skapad katalog `/mnt/backup`.
Automatisk montering i `/etc/fstab`.
Checksum genereras före backup (SHA256) för att kunna verifiera att återställningen var 100% exakt.
 Backup tas med `tar`