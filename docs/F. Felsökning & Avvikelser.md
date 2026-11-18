# Felsökning & Avvikelsehantering

## Summering

- **Projekt:** Skämt & Sido Transport AB
- **Målmiljö:** Ubuntu Desktop 26.04.1 (`autolab`, `192.168.50.50`) & Windows Server 2025 (`SRV-DC01`, `192.168.50.100`).
- **Systematisk felsökningsmetodik:** Vid driftstörningar, installationsfel eller behörighetsproblem i hybridmiljön tillämpas följande arbetsflöde i ordning:
  1. **Verifiera symtom:** Identifiera exakt vad som inte fungerar och spara felmeddelandet innan ändringar görs.
  2. **Logganalys:** Kontrollera system- och tjänsteloggar (`sudo journalctl -xeu <tjänst>` i Linux eller *Event Viewer* i Windows).
  3. **Nätverk, portar och DNS:** Kontrollera IP-adress (`ip -br a` / `ipconfig /all`), lyssnande portar (`sudo ss -tulnp`) och namnuppslagning (`resolvectl status` / `nslookup chaslab.local`).
  4. **Brandvägg och behörigheter:** Kontrollera att trafik inte blockeras i brandväggen (`sudo ufw status verbose`) samt att fil- och mapprättigheter stämmer (`ls -la`).
  5. **Åtgärda och verifiera:** Säkerhetskopiera konfigurationsfiler före ändring, genomför åtgärden och verifiera att tjänsten fungerar.

---

### Installation, Nätverk & Webbserver (Linux)

#### Autoinstall-guiden startade innan VHD-disken monterades
- **Symtom:** Ubuntus installationsprogram (Subiquity) startade den manuella guiden innan den virtuella hårddisken (`autoinstall.vhd`) med `autoinstall.yaml` hann monteras i filsystemet.
- **Orsak:** VHD-enheten var inte färdigmonterad när installationsgränssnittet initierades.
- **Åtgärd:**
  1. Välj språk och tangentbordslayout i installationsguiden och stäng guiden tillfälligt.
  2. Montera VHD-enheten manuellt via terminalen.
  3. Starta om installationsprocessen med autoinstall aktivt.
- **Verifiering:** Installationen läste in `autoinstall.yaml` och slutfördes automatiskt med LVM-partitionering och rätt systemidentitet (`autolab`).

---

#### Konflikt mellan GNOME NetworkManager och Netplan (Statisk IP)
- **Symtom:** Nätverkskortet `ens33` tappade sin statiska IP-adress (`192.168.50.50/24`) eller fick dubbla konfigurationer via DHCP.
- **Orsak:** Eftersom **Ubuntu Desktop 26.04.1** användes i stället för Ubuntu Server försökte `GNOME NetworkManager` hantera gränssnittet parallellt med Netplan.
- **Åtgärd:** Kopplade bort `ens33` från NetworkManager så att Netplan med `renderer: networkd` fick ensam kontroll över nätverkskortet.
- **Verifiering:** `sudo netplan status` och `ip a show ens33` bekräftade statisk IP `192.168.50.50/24`, default gateway `192.168.50.2` och fungerande DNS (`8.8.8.8`).

---

#### YAML-indenteringsfel i Netplan
- **Symtom:** Vid test av nätverkskonfigurationen returnerade terminalen:
  `Error in network definition: /etc/netplan/00-installer-config.yaml: Invalid YAML: inconsistent indentation`
- **Orsak:** Felaktigt antal mellanslag (indentering) framför `addresses` i YAML-filen.
- **Åtgärd:**
  1. Säkerhetskopiera konfigurationsfilen (`.bak`) och korrigera indenteringen till konsekventa två mellanslag utan tabbar.
  2. Testkör ändringen säkert med 120 sekunders automatisk återställning:
     ```
     bash
     sudo netplan try
     ```
- **Verifiering:** Nedräkningen kördes utan syntaxfel och konfigurationen bekräftades med `Enter`.

> **OBS!** Använd alltid `sudo netplan try` i stället för `sudo netplan apply` vid fjärrstyrning via SSH – om du råkar låsa dig ute återställer Ubuntu automatiskt föregående nätverksinställning efter 120 sekunder.

---

#### NGINX standardsida kapade port 80
- **Symtom:** Vid surfning till `http://192.168.50.50` visades *Welcome to nginx!* i stället för företagets webbsida i `/projekt`.
- **Orsak:** Den symboliska länken `/etc/nginx/sites-enabled/default` låg kvar och fångade upp trafiken på port 80 före den egna konfigurationsfilen `my-site`.
- **Åtgärd:** Tog bort den symboliska länken i `sites-enabled` med `sudo unlink /etc/nginx/sites-enabled/default` och behöll enbart `/etc/nginx/sites-enabled/my-site`.
- **Verifiering:** Efter omladdning av NGINX visades `index.html` från `/projekt` på `192.168.50.50:80`.

---

### SSH, SFTP & Säkerhetshärdning (Linux)

#### Socket activation (`ssh.socket` vs. `ssh.service`)
- **Symtom:** Vid statuskontroll visade `systemctl status ssh` att `ssh.service` var `inactive (dead)` med raden `TriggeredBy: ssh.socket`.
- **Orsak:** Ubuntu 26.04.1 använder *systemd socket activation* där `ssh.socket` lyssnar på port 22 och startar `ssh.service` först vid en aktiv anslutning.
- **Åtgärd:** Validerade konfigurationen och aktiverade socket-tjänsten:
  ```
  bash
  sudo sshd -t
  sudo systemctl enable --now ssh.socket
  ```
- **Verifiering:** `systemctl status ssh.socket` visade `active (listening)` och SSH-inloggning mot `localhost` fungerade utan anmärkning.

---

#### SFTP `ChrootDirectory` nekade inloggning (`bad ownership or modes`)(AI-Fällan)
- **Symtom:** SFTP-användaren `sftpuser` kastades ut direkt vid inloggning och loggen (`sudo journalctl -xeu ssh -n 10`) visade:
  `fatal: bad ownership or modes for chroot directory "/var/sftp/sftpuser"`
- **Orsak:** Katalogen `/var/sftp/sftpuser` ägdes av `sftpuser:sftpuser`. OpenSSH kräver att hela chroot-sökvägen ägs av `root:root` och inte är skrivbar för andra användare.
- **Åtgärd:**
  1. Sätt `root:root` och `755` på hela chroot-sökvägen, samt skapa en skrivbar undermapp (`uploads`) för användaren:
     ```bash
     sudo chown root:root /var/sftp /var/sftp/sftpuser
     sudo chmod 755 /var/sftp /var/sftp/sftpuser
     sudo mkdir -p /var/sftp/sftpuser/uploads
     sudo chown sftpuser:sftpuser /var/sftp/sftpuser/uploads
     sudo chmod 700 /var/sftp/sftpuser/uploads
     ```
  2. Validera SSH-syntaxen och starta om tjänsten:
     ```
     bash
     sudo sshd -t && sudo systemctl restart ssh
     ```
- **Verifiering:** `ssh sftpuser@localhost` nekades skalåtkomst medan `sftp sftpuser@localhost` fungerade och låste användaren till sin chroot-miljö med skrivbar `uploads`-mapp.

---

#### Saknad `/var/log/auth.log` vid logganalys i Ubuntu 26.04.1
- **Symtom:** Sökning med `grep "Failed" /var/log/auth.log` misslyckades eftersom filen saknas i Ubuntu 26.04.1, och breda sökningar på `"Failed"` gav systembrus samt missade intrångsförsök mot ogiltiga konton (`Invalid user`).
- **Orsak:** Ubuntu 26.04.1 lagrar SSH-loggar i `systemd-journald` i stället för traditionella `rsyslog`-filer.
- **Åtgärd:** Skapade skriptet `check_failed_logins.sh` som filtrerar direkt ur journalen:
  ```
  bash
  sudo journalctl -t sshd --no-pager | awk '/Failed password|Invalid user/ {print $1, $2, $3, "->", substr($0, index($0,$6))}'
  ```
- **Verifiering:** Skriptet listade enbart misslyckade lösenords- och användarförsök med tidsstämpel samt summerade totalen med `grep -cE`.

---

#### Ubuntus telemetritjänst aktiv i bakgrunden
- **Symtom:** Ubuntus insamlingstjänst (`ubuntu-insights-collect`) fortsatte köras i bakgrunden trots att telemetri nekats vid installation.
- **Orsak:** Tjänsten och tillhörande timer är aktiverade på både användar- och systemnivå som standard.
- **Åtgärd:** Stoppade och maskerade både `.service` och `.timer` med `systemctl --user mask ...` och `sudo systemctl mask ...`.
- **Verifiering:** `systemctl --user status ubuntu-insights-collect.service` visade `Loaded: masked` och `Active: inactive (dead)`.

---

### Fildelning (Samba) & Backup (Windows Server 2025)

#### Windows Server Backup (WSB) nekade destination (`B:` vs. UNC-sökväg)
- **Symtom:** Windows Server Backup avbröt eller vägrade godkänna backupmålet när en monterad enhetsbokstav (`B:`) angavs eller när SMB-rättigheterna inte matchade.
- **Orsak:** WSB körs i bakgrunden under systemkontot `SYSTEM`, som saknar åtkomst till användarsessionens monterade enhetsbokstäver. Dessutom kräver Windows komplext lösenord och matchande Samba-rättigheter.
- **Åtgärd:**
  1. Byt destination i WSB till en ren UNC-sökväg utan enhetsbokstav: `\\192.168.50.50\backups`.
  2. Skapa `backupuser` med 14-teckens komplext lösenord (`Chassy1992!!..`), lägg till i `Administrators` och `Backup Operators` samt spara inloggningen i Windows:
     ```
     cmd
     cmdkey /add:192.168.50.50 /user:backupuser /pass:"Chassy1992!!.."
     ```
  3. Tvinga rätt ägarskap och SetGID (`2770`) i `/etc/samba/smb.conf` under `[backups]` med `force user = backupuser`, `force group = backupuser` och `force directory mode = 2770`.
- **Verifiering:** Backup genomfördes utan fel, mappen `WindowsImageBackup` skapades under `/srv/samba/backups` och teståterställning (*Recover*) verifierades med `Get-FileHash`.

---

#### Otillräckligt diskutrymme på Ubuntu-VM:en (`autolab`) inför backup
- **Symtom:** Kontroll med `df -h /srv/samba/backups` visade för lite ledigt diskutrymme (`Avail`) på rotpartitionen för att rymma en fullständig *System State*- och filbackup från Windows Server 2025.
- **Orsak:** Den ursprungliga virtuella systemdisken på Ubuntu-VM:en (`autolab`) var för liten, och efter utökning av disken i VMware behövde även partitionstabellen och LVM-volymen i Ubuntu expanderas.
- **Åtgärd:**
  1. **Utöka systemdisken i VMware:** Öka den virtuella hårddisken (*Hard Disk* $\rightarrow$ *Expand*) till **120 GB** i VMware-inställningarna för `autolab`.
  2. **Kontrollera LVM-poolen i Ubuntu:** Kör `sudo vgs` för att se ledigt utrymme i kolumnen `VFree` (visar `0` innan partitionen uppdaterats).
  3. **Expandera partitionen och LVM-volymen:** Identifiera rotpartitionen med `lsblk` (`/dev/sda3`) och utöka partitionen, den fysiska volymen och filsystemet i realtid:
     ```
     bash
     # Utöka partitionstabellen till slutet av den utökade VMware-disken
     sudo growpart /dev/sda 3

     # Uppdatera LVM:s fysiska volym
     sudo pvresize /dev/sda3

     # Tilldela allt ledigt utrymme (+100%FREE) och utöka filsystemet (-r)
     sudo lvextend -l +100%FREE /dev/mapper/ubuntu--vg-ubuntu--lv -r
     ```
- **Verifiering:** `df -h /srv/samba/backups` bekräftade att totalstorleken (`Size`) utökats till ~110+ GB och att tillräckligt ledigt utrymme (`Avail`) fanns tillgängligt före WSB-körningen.

---

#### Cachade SMB-inloggningar och signaturkrav på Windows-klienter
- **Symtom:** Vid byte mellan olika Samba-användarkonton under testning nekade Windows Utforskaren ny inloggning eller gav åtkomstfel.
- **Orsak:** Windows cachar aktiva SMB-anslutningar och Kerberos-biljetter i bakgrunden samt blockerar osäkra gästinloggningar.
- **Åtgärd:** Rensa aktiva nätverkskopplingar och biljetter i **PowerShell (Admin)** före ny anslutning:
  ```
  powershell
  net use * /delete /y
  klist purge
  ```
- **Verifiering:** Efter rensning visades Windows inloggningsruta på nytt och rätt avdelningsmapp öppnades.