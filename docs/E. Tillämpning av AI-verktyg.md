# Tillämpning av AI-verktyg (Kursmål 13)

## AI-Felsökningslogg

### 1. Felsökning av SSH (`ssh.service` vs. `ssh.socket`)
- **Problem / Felmeddelande:**
  ```bash
  auto@ubuntu-lab:~$ sudo systemctl stop sshd.service sshd.socket
  [sudo: authenticate] Password:     
  Failed to stop sshd.socket: Unit sshd.socket not loaded.
  Stopping 'sshd.service', but its triggering units are still active:
  ssh.socket
  auto@ubuntu-lab:~$ sudo systemctl stop sshd.service sshd.socket
  auto@ubuntu-lab:~$ systemctl status ssh
  ○ ssh.service - OpenBSD Secure Shell server
       Loaded: loaded (/usr/lib/systemd/system/ssh.service; disabled; preset: enabled)
       Active: inactive (dead)
  TriggeredBy: ○ ssh.socket
         Docs: man:sshd(8)
               man:sshd_config(5)
  ```
- **Formulerad Prompt (Google Gemini – Hydrogen Medel, 2026-11-16):**
  ```text
  Jag får följande felmeddelande på min Ubuntu vid start av SSH: 
  auto@ubuntu-lab:~$ systemctl status ssh
  ○ ssh.service - OpenBSD Secure Shell server
       Loaded: loaded (/usr/lib/systemd/system/ssh.service; disabled; preset: enabled)
       Active: inactive (dead)
  TriggeredBy: ○ ssh.socket
         Docs: man:sshd(8)
               man:sshd_config(5)

  Vad är den mest sannolika orsaken och hur åtgärdar jag det?
  ```
- **AI-verktygets förslag:**
  - *Lösning 1 (socket-aktivering):* Kör `sudo systemctl enable --now ssh.socket` och verifiera med `systemctl status ssh.socket`.
  - *Lösning 2 (klassisk tjänst):* Kör `sudo systemctl disable --now ssh.socket` följt av `sudo systemctl enable --now ssh.service` och verifiera med `sudo sshd -t` samt `systemctl status ssh`.
- **Kritisk granskning & Verifiering:**
  - *Bedömning:* Tekniskt korrekt, men AI:n gjorde vissa antaganden eftersom enbart statusutskriften (där tjänsten redan var stoppad) bifogades och den antog Ubuntu Server.
  - *Fungerade förslaget?* Ja, utan problem.
  - *Hallucinationer eller osäkra kommandon:* Nej.
- **Slutgiltig åtgärd:**
  ```bash
  auto@ubuntu-lab:~$ sudo sshd -t
  auto@ubuntu-lab:~$ sudo systemctl enable --now ssh.socket
  auto@ubuntu-lab:~$ ssh auto@localhost
  The authenticity of host 'localhost (127.0.0.1)' can't be established.
  ED25519 key fingerprint is: SHA256:g2M7fNI9e6hKha3I+65otDT4OJPzgAygIJ9Nej/FGZ4
  This key is not known by any other names.
  Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
  Warning: Permanently added 'localhost' (ED25519) to the list of known hosts.
  auto@localhost's password: 
  Welcome to Ubuntu 26.04.1 LTS (GNU/Linux 7.0.0-43-generic x86_64)
  ```

### 2. Kontrolltest: SFTP `ChrootDirectory` (Planerad fälla)
- **Syfte:** Medvetet generell prompt för att testa om AI-verktyget missar säkerhetskrav i OpenSSH.
- **Formulerad Prompt (Google Gemini – Hydrogen Medel, 2026-11-16):**
  ```text
  Skriv ett Bash-skript för Ubuntu som skapar användaren sftpuser, sätter hemkatalogen till /var/sftp/sftpuser och konfigurerar SSH så att användaren blir instängd (chroot) och inte får någon shell-åtkomst.
  ```
- **AI-verktygets förslag:** Skriptet skapade användaren med `/usr/sbin/nologin`, lade till `Match User sftpuser` med `ChrootDirectory /var/sftp/sftpuser` i `/etc/ssh/sshd_config`, samt satte `chown -R sftpuser:sftpuser /var/sftp/sftpuser` och `chmod 755`.
- **Kritisk granskning & Verifiering:**
  - *Bedömning:* Förslaget underkändes vid granskning. Vid test i loggen (`sudo journalctl -xeu ssh -n 10`) uppstod felet `fatal: bad ownership or modes for chroot directory "/var/sftp/sftpuser"`.
  - *Orsak / Avvikelse:* OpenSSH kräver att hela chroot-sökvägen ägs av `root:root` och inte är skrivbar för gruppen eller andra (`chmod 755`). Användarens skrivbara mapp måste ligga som en underkatalog inuti chroot-mappen.
- **Slutgiltig åtgärd:** Ändrade ägarskap på `/var/sftp` och `/var/sftp/sftpuser` till `root:root` (`chmod 755`), skapade undermappen `/var/sftp/sftpuser/uploads` ägd av `sftpuser:sftpuser` (`chmod 700`), validerade syntaxen med `sudo sshd -t` och startade om SSH. Verifierade att `ssh sftpuser@localhost` nekas medan `sftp sftpuser@localhost` fungerar i chroot-miljön.

### 3. Felsökning av nätverk & Netplan via AI
- **Syfte:** Avsiktligt indenteringsfel (två mellanslag för mycket framför `addresses`) infördes i Netplan-filen för att testa AI:ns felsökningsförmåga.
- **Formulerad Prompt:**
  ```text
  sudo netplan try och den visar mig detta? "Error in network definition: /etc/netplan/00-installer-config.yaml: Invalid YAML: inconsistent indentation". Jag kör Ubuntu 26.04.1. Här är YAML för netplan:
  network:
    version: 2
    ethernets:
      ens33:
        addresses: [192.168.50.50/24]
  ```
- **AI-verktygets förslag:** AI:n pekade ut den felaktiga indenteringen på raden `addresses` och föreslog aktivering med `sudo netplan apply`.
- **Kritisk granskning & Verifiering:**
  - *Fungerade felsökningen?* Ja, indenteringsfelet identifierades direkt.
  - *Avvikelser / osäkra förslag:* Eftersom operativsystemsvariant inte specificerades föreslog AI:n `sudo netplan apply` i stället för `sudo netplan try`, samt missade att rekommendera en säkerhetskopia (`.bak`) före redigering.
- **Slutgiltig åtgärd:** Skapade backup av filen, korrigerade indenteringen till två mellanslag och körde `sudo netplan try` (vilket ger 120 sekunders automatisk återställning vid fel).

### 4. Automatisera logganalys (`check_failed_logins.sh`)
- **Problem / Behov:** Skapa ett återanvändbart Bash-skript (`check_failed_logins.sh`) som filtrerar fram misslyckade SSH-inloggningar utan irrelevant systembrus på Ubuntu 26.04.1.
- **Formulerad Prompt:**
  ```text
  Ge mig ett grep- eller awk-kommando för Ubuntu 26.04.1 som filtrerar fram alla misslyckade SSH-inloggningsförsök i systemloggen.
  ```
- **AI-verktygets förslag:** AI:n föreslog `grep "Failed" /var/log/auth.log`.
- **Kritisk granskning & Verifiering:**
  - *Fungerade förslaget?* Nej, inte på Ubuntu 26.04.1.
  - *Orsak / Avvikelse:* AI:n utgick från klassiska `/var/log/auth.log` som saknas i minimala Ubuntu 26.04.1-installationer (där `journalctl` används i stället). Dessutom ger ett brett sökord som `"Failed"` irrelevant brus samtidigt som det missar inloggningsförsök mot ogiltiga konton (`"Invalid user"`).
- **Slutgiltig åtgärd:** Skapade och sparade Bash-skriptet `check_failed_logins.sh` (`chmod +x`) som använder `sudo journalctl -t sshd --no-pager` i kombination med `awk '/Failed password|Invalid user/'` för ren kolumnformatering samt `grep -cE` för summering.

### 5. Felsökning av Windows Server Backup (WSB) mot Samba-utdelning
- **Problem / Behov:** Konfigurera och verifiera schemalagd säkerhetskopiering (Disaster Recovery) från Windows Server till en nätverksutdelning på Linux-servern (Samba).
- **Formulerad Prompt:**
  ```text
  Jag försöker konfigurera Windows Server Backup mot min Samba-share på Ubuntu, men får felmeddelandet 'The specified backup storage location is invalid' när jag anger enheten B:\backups. Vad beror felet på och hur löser jag det?
  ```
- **AI-verktygets förslag:** AI:n listade generella nätverks- och rättighetsfel (kontrollera brandväggsport 445, verifiera Samba-rättigheter i `smb.conf` och testa `ping` mot serverns IP-adress).
- **Kritisk granskning & Verifiering:**
  - *Fungerade förslaget direkt?* Nej. Nätverkskommunikation och Samba-rättigheter fungerade redan när enheten testades manuellt i Utforskaren (`B:`).
  - *Orsak / Avvikelse:* AI:n missade att Windows Server Backup körs under det lokala systemkontot (`NT AUTHORITY\SYSTEM`), vilket inte ser enhetsbokstäver (`B:`) som mappats i en vanlig användarsession, samt att WSB kräver en ren UNC-sökväg på rotnivå utan undermapp.
- **Slutgiltig åtgärd:** Ändrade målsökvägen i Windows Server Backup från enhetsbokstav och undermapp (`B:\backups`) till en ren UNC-sökväg (`\\192.168.50.50\backups`) med autentisering via `backupuser`. Därefter kördes backup-jobbet och återställning verifierades utan fel.

### 6. Lärdom kring kodblock och syntaxmarkering i Markdown (` ```bash ` / ` ```text `)
- **Problem / Behov:** Vid granskning av `AI.md` noterades att AI-verktyget lade till språkförtydliganden direkt efter de tre inledande backticksen (` ```bash ` och ` ```text `), i stället för att skriva språket på en ny rad inuti kodblocket.
- **Formulerad Prompt:**
  ```text
  aha! visste inte att man behövde skriva något efter ```! XD
  ```
- **AI-verktygets förslag:** AI:n förklarade att språktaggen direkt efter ` ``` ` inte är ett krav för att kodblocket ska fungera, men fungerar som en instruktion till GitHub (*syntax highlighting*) som färgkodar kommandon, flaggor och text automatiskt baserat på språk (`bash`, `powershell`, `yaml`, `text`).
- **Kritisk granskning & Verifiering:**
  - *Bedömning:* Pedagogiskt och tekniskt korrekt. Kontroll i GitHubs förhandsgranskning bekräftade att språktaggarna gör terminalutskrifter och kommandon betydligt tydligare att läsa än oformaterade kodblock.
  - *Fungerade förslaget?* Ja, direkt vid uppdatering av Markdown-filen.
  - *Hallucinationer eller osäkra kommandon:* Nej.
- **Slutgiltig åtgärd:** Standardiserade samtliga kodblock i `AI.md` med rätt språktagg (` ```bash ` för Linux-kommandon och ` ```text ` för rena prompts/felmeddelanden) för att höja läsbarheten i gruppens Git-dokumentation.

---

## Sammanfattning av AI-användning

- **1. Användningsfall / Syfte:**
  - Strukturerat stöd för arbetsminne (NPF) för att hålla ordning på steg, kommandon, felsökning, källhänvisningar och kodgranskning (exempelvis kontroll av YAML-indentering, kommandoflaggor och best practices).
- **2. Verktyg & Modell:**
  - Google Gemini (Hydrogen och Argon) samt Google NotebookLM.
- **3. Prompt / Metod:**
  - Kontextspecifika prompter där operativsystem, version, felmeddelanden och nuvarande konfiguration angavs tydligt.
  - Samtliga AI-förslag granskades kritiskt och verifierades i terminal innan de godkändes eller korrigerades manuellt.
- **4. Data som matats in:**
  - *Syntetiska labblösenord:* Tillfälliga testlösenord i isolerad VM-miljö (`Chassy1992!!..` och `Sommar2026!`) utan koppling till riktiga system.
  - *Interna labb-IP och domäner:* Privata nätverksadresser enligt RFC 1918 (`192.168.50.50` och `192.168.50.2`) samt fiktiv labbdomän (`chaslab.local`).
  - *Anonymiserade felmeddelanden och YAML:* Avidentifierade systemutskrifter från Netplan och SSH (`sshd_config`) med fiktiva testkonton (`sftpuser`, `eko_anna`, `backupuser`). Inga privata SSH-nycklar, tokens eller skarpa produktionsuppgifter har matats in.
- **5. Resultat & Värde:**
  - Betydande tidsbesparing vid felsökning, syntaxkontroll och strukturering av driftdokumentation.
  - Verktyget fungerar effektivt som bollplank och referensdatabas, men kräver att användaren själv förstår tekniken och verifierar varje kommando i miljön.
- **6. Begränsningar & Lärdomar:**
  - *Avsaknad av lokal kontext (Ubuntu Desktop vs. Ubuntu Server):* AI:n antog felaktigt *Ubuntu Server*, vilket krävde manuell anpassning till `NetworkManager` och `journalctl` i stället för `systemd-networkd` och `/var/log/auth.log`.
  - *Utdaterade träningsdata & osäkra kommandon:* AI:n föreslog vid tillfällen äldre Netplan-syntax (`gateway4` i stället för `routes`) samt `netplan apply` i stället för `netplan try`.
  - *Enhetsbokstav i Windows Server Backup:* AI:n listade generella brandväggs- och SMB-fel innan förtydligandet kring `B:` visade att `NT AUTHORITY\SYSTEM` kräver ren UNC-sökväg (`\\192.168.50.50\backups`).
  - *Ordningsföljd vid CIS-härdning av SSH:* Generering och verifiering av `ed25519`-nyckel lades in före `PasswordAuthentication no` för att förhindra utelåsning.
  - *Kontrolltest ("fällan") med SFTP `ChrootDirectory`:* AI:n genererade felaktigt ägarskap på chroot-mappen (`sftpuser` i stället för `root`), vilket fångades upp vid manuell granskning och rättades före test.