# Lagringsöversikt (Ubuntu-Server)

Båda backupdiskarna är anslutna som virtuella diskar i VirtualBox till `Ubuntu-Server` och monteras automatiskt vid uppstart via diskarnas UUID i `/etc/fstab` (verifierat med `sudo mount -a`).

| Syfte | VirtualBox-fil | Storlek | Enhet & Partition | Filsystem | Monteringspunkt i Ubuntu | Nätverksutdelning (Samba) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Windows-backup** | `winbackup.vdi` | 25GB | `/dev/sdc1` | `ext4` | `/srv/samba/backups` | `\\192.168.50.50\backups` |
| **Linux-backup** | `ubuntu-backup.vdi` | 10GB | `/dev/sdb1` | `ext4` | `/mnt/backup` | *Ingen (lokal montering)* |

---

# Windows

Windows Server Backup (WSB) används för automatisk daglig backup av systemtillstånd (**System state**) och utvalda filer till en nätverksutdelning (Samba) på `Ubuntu-Server`. Båda delarna paketeras i samma `.vhdx`-avbild under `WindowsImageBackup`.

* **Källa:** **System state** samt mappen `C:\Users\Administrators\Documents\TestBackup\`
* **Mål:** `\\192.168.50.50\backups` (monterad på `/srv/samba/backups` via `/dev/sdc1`)
* **Schema:** Dagligen kl. **00:00**

## Backup, verifiering & återställning (WSB)

### 1. Skapa schemalagd backup
1. Öppna **Server Manager** > **Tools** > **Windows Server Backup** > **Local Backup**.
2. Välj **Backup Schedule** i högerpanelen och klicka **Next**.
3. Välj **Custom** > klicka på **Add Items**, kryssa i **System state** samt mappen `C:\Users\Administrators\Documents\TestBackup\` och klicka **OK** > **Next**.
4. Ange tidpunkt till **Once a day** kl. **00:00**.
5. Välj **Back up to a shared network folder** och ange sökvägen `\\192.168.50.50\backups` samt autentisera med Samba-användaren.
6. Slutför med **Finish**.

### 2. Verifiera backupen (inbyggd VHDX-integritetskontroll)
WSB utför en automatisk block- och metadatakontroll av hela `.vhdx`-avbilden (som omfattar både *System state* och `TestBackup`), vilket gör separat checksumma överflödig i daglig drift.

1. **I Windows:** Kontrollera under **Status / Messages** i Windows Server Backup att jobbet markerats som **Successful** samt att både *System state* och filerna listas under *Items*.
2. **Verifiera katalog & integritet via PowerShell:** Kontrollera att backupversionen är läsbar och utan fel:  
`wbadmin get versions -backupTarget:\192.168.50.50\backups`  

### 3. Simulera dataförlust & återställ filer
1. **Simulera förlust:** Radera innehållet i `C:\Users\Administrators\Documents\TestBackup\`.
2. **Starta återställning:** Öppna **Windows Server Backup** > klicka på **Recover...** i högerpanelen.
3. **Välj plats:** Markera **A backup stored on another location** > **Remote shared folder** > ange `\\192.168.50.50\backups`.
4. **Välj datum & typ:** Välj önskat backupdatum i kalendern och markera **Files and folders** *(välj **System state** här vid systemåterställning)*.
5. **Välj filer & destination:** Bläddra fram till `TestBackup`, välj **Original location** och klicka **Recover** (WSB verifierar automatiskt `.vhdx`-integriteten under återställningen).
6. **Verifiera återställning:** Kontrollera i PowerShell att filerna är tillbaka och intakta:  
`Get-ChildItem C:\Users\Administrators\Documents\TestBackup\`

*(För filkontroll med SHA256 vid test: kör `Get-FileHash C:\Users\Administrators\Documents\TestBackup\* -Algorithm SHA256` före radering och jämför hash-värdena efter återställning.)*

# Linux

För lokal backup av filer på `Ubuntu-Server` används disken `ubuntu-backup.vdi` (`/dev/sdb1`), monterad på `/mnt/backup`.

## Tar & Checksum (Backup, verifiering & återställning)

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

