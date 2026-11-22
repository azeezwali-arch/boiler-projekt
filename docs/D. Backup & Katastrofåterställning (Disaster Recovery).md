# Windows

Windows Server Backup (WSB) används för backup av systemfiler och sparas i \\192.168.50.50\backups  

# Linux

## Backup
En separat disk som ska användas för att spara backupfiler är skapad med namn `ubuntu-backup.vdi` genom Virtual Media Manager i VirtualBox, och sedan ansluten till VM:ens lagringsstyrenhet.
Partition skapad `/dev/sdb` och formaterad som `/dev/sdb1` & monterad på skapad katalog `/mnt/backup`.
Automatisk montering vid uppstart UUID i `/etc/fstab`.
Checksum genereras före backup (SHA256) för att kunna verifiera att återställningen var 100% exakt.
 Backup tas med `tar`

# Backup & återställning rutin
RTO & RPO? 2026-11-5+6 mer info samt 2026-11-10 verifiering & återställning