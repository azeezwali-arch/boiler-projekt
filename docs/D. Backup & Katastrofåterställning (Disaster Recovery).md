# Backup & Katastrofåterställning

## Linux

### Backup och återställning med `tar`
Test av arkivering, komprimering och återställning av en datakatalog med `tar`:

```
bash
# Paketera och komprimera katalogen med dagens datum i filnamnet
sudo tar -cvzf /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz ~/viktig_data

# Simulera dataförlust genom att radera källkatalogen
rm -rf ~/viktig_data/

# Lista tillgängliga backup-arkiv
ls -l /mnt/backup/viktig_data_*.tar.gz

# Skapa målkatalogen och packa upp arkivet
mkdir -p ~/viktig_data
sudo tar -xvzf /mnt/backup/viktig_data_*.tar.gz -C ~/viktig_data --strip-components=2

# Verifiera att underkatalogerna är återställda
ls ~/viktig_data
# Utdata: bilder  musik  video
```

### Integritetskontroll med SHA-256 Checksum
Verifiering av att en säkerhetskopierad fil inte har skadats eller manipulerats under lagring och återställning:

```
bash
# Skapa en testfil och generera en SHA-256-kontrollsumma
auto@ubuntu-lab:~$ echo "Kritisk data" > /tmp/kritisk.txt
auto@ubuntu-lab:~$ sha256sum /tmp/kritisk.txt > /tmp/kritisk.txt.sha256

# Paketera filen i ett tar.gz-arkiv och radera originalfilen
auto@ubuntu-lab:~$ tar -czf /tmp/backup.tar.gz -C /tmp kritisk.txt
auto@ubuntu-lab:~$ rm /tmp/kritisk.txt

# Återställ filen från arkivet
auto@ubuntu-lab:~$ tar -xzf /tmp/backup.tar.gz -C /tmp

# Verifiera filens integritet mot den sparade kontrollsumman
auto@ubuntu-lab:~$ sha256sum -c /tmp/kritisk.txt.sha256
/tmp/kritisk.txt: OK
```

---

## Windows

### Förberedelser och felsökning (Samba & Behörigheter)
Windows Server Backup (WSB) ställer strikta krav på lösenordspolicy och filrättigheter mot nätverksutdelningen:
1. Kontot `backupuser` skapades med ett lösenord som uppfyller *Default Domain Policy* (`Chassy1992!!..`, 14 tecken med versal, siffror och specialtecken) och lades till i den lokala gruppen `Administrators`.
2. Inloggningsuppgifterna sparades i Windows Credential Manager för Samba-servern:
   ```cmd
   cmdkey /add:192.168.50.50 /user:backupuser /pass:"Chassy1992!!.."
   ```
3. På Linux-servern säkerställdes ägarskap, SetGID-behörighet (`2770`) samt tvingande användar- och grupprättigheter i `/etc/samba/smb.conf`:

```
bash
sudo chown -R backupuser:backupuser /srv/samba/backups
sudo chmod -R 2770 /srv/samba/backups
```

```
ini
# /etc/samba/smb.conf
[backups]
   path = /srv/samba/backups
   valid users = backupuser
   read only = no
   browsable = yes
   force user = backupuser
   force group = backupuser
   create mask = 0660
   force create mode = 0660
   directory mask = 2770
   force directory mode = 2770
```

---

### Test av säkerhetskopiering med Windows Server Backup (WSB)
För att verifiera backup- och återställningsflödet skapades tre testfiler i `C:\Users\Administrator\Documents\BackupTest`:

![BackupTest](../img/Backuptest.png)

Innan körning tilldelades `backupuser` nödvändiga rättigheter via PowerShell, och serverns viloläge/inaktivitetslås stängdes av så att körningen inte avbröts:

```
powershell
# Tilldela administratörs- och backuprättigheter
Add-ADGroupMember -Identity "Administrators" -Members "backupuser"
Add-ADGroupMember -Identity "Backup Operators" -Members "backupuser"

# Förhindra att servern går i viloläge eller låser sessionen under backup
powercfg /change monitor-timeout-ac 0
powercfg /change standby-timeout-ac 0
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "InactivityTimeoutSecs" -Value 0
```

Efter att testfilerna skapats raderades de manuellt för att simulera dataförlust (kontrollsummefilerna behölls för efterföljande verifiering):

![Raderade testfiler](../img/poff.png)

---

### Genomförande av Backup (`Backup Once`)
1. Öppna **Windows Server Backup** och välj **Backup Once...** i menyn till höger:

![WSB Dashboard](../img/WSB_Dash.png)

![Backup Once](../img/backup_once.png)

2. Välj **Custom** för att specificera vilka filer som ska säkerhetskopieras:

![Custom WSB](../img/Custom_WSB.png)

3. Markera mappen `C:\Users\Administrator\Documents\BackupTest`:

![Select WSB](../img/Select_WSB.png)

![Selected WSB](../img/Selected_WSB.png)

4. Välj **Remote shared folder** som mål och ange UNC-sökvägen `\\192.168.50.50\backups` (autentisera med `backupuser` vid inloggningsprompt):

![Destination WSB](../img/dest_wsb.png)

![Remote WSB](../img/Remote_WSB.png)

5. Starta säkerhetskopieringen och invänta status **Completed**:

![Done WSB](../img/Done_WSB.png)

![WSB Progress](../img/WSB_Progress.png)

---

### Återställning (`Recover`) och integritetskontroll
1. När backupen är slutförd (`2026-11-11 16:20`), välj **Recover...** i Windows Server Backup:

![Recover WSB Dashboard](../img/Recover_WSBDASH.png)

2. Välj **A backup stored on another location** $\rightarrow$ **Remote shared folder** och ange `\\192.168.50.50\backups`:

![Recovery location](../img/Recovery_location.png)

![Recovery share](../img/Recovery_share.png)

![Recovery pathway](../img/recovery_pathway.png)

3. Välj aktuellt backupdatum och markera de filer som ska återställas under `C:\Users\Administrator\Documents\BackupTest`:

![Recovery date](../img/Recovery_date.png)

![Select recovery](../img/Select_recovery.png)

4. Bekräfta återställningsalternativen och starta återställningen:

![Recovery options](../img/Recovery_options.png)

![Recovery confirm](../img/Recovery_confirm.png)

![Recovery progress](../img/recovery_progress.png)

5. När återställningen är klar verifieras att filerna är tillbaka i målmappen:

![Recovery success](../img/Recovery_success.png)

6. Öppna PowerShell i mappen och verifiera filernas SHA-256-hashvärden mot den sparade kontrollsummefilen för att bekräfta att ingen data förändrats:

![Öppna i Terminal](../img/Terminalen_powershell.png)

```
powershell
Get-FileHash *.txt | Format-Table -AutoSize
```

![Checksum Windows](../img/Checksum_windows.png)