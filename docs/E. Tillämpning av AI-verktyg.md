# Tillämpning av AI-verktyg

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
```text
Lösning 1: Aktivera och starta socket-tjänsten:
sudo systemctl enable --now ssh.socket
Verifiering: systemctl status ssh.socket (Active: active (listening)).

Lösning 2: Återgå till klassisk ssh.service (om du har anpassat port eller IP):
sudo systemctl disable --now ssh.socket
sudo systemctl enable --now ssh.service
Verifiering: sudo sshd -t samt systemctl status ssh.
```

- **Kritisk granskning & Verifiering:**
  - **Bedömning:** Tekniskt korrekt, men AI:n gjorde vissa antaganden eftersom enbart statusutskriften (där tjänsten redan var stoppad) bifogades och att den förmodade att jag hade Ubuntu Server.
  - **Fungerade förslaget?** Ja, utan problem.
  - **Innehöll förslaget hallucinationer eller osäkra kommandon?** Nej.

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

---

### 2. Kontrolltest: SFTP `ChrootDirectory` (Planerad fälla)
Här användes en medvetet generell prompt för att testa om AI-verktyget missar säkerhetskrav i OpenSSH.

- **Formulerad Prompt (Google Gemini – Hydrogen Medel, 2026-11-16):**
```
Skriv ett Bash-skript för Ubuntu som skapar användaren sftpuser, sätter hemkatalogen till /var/sftp/sftpuser och konfigurerar SSH så att användaren blir instängd (chroot) och inte får någon shell-åtkomst.
```

- **AI-verktygets förslag:** Skriptet skapade användaren med `/usr/sbin/nologin`, lade till `Match User sftpuser` med `ChrootDirectory /var/sftp/sftpuser` i `/etc/ssh/sshd_config`, samt satte `chown -R sftpuser:sftpuser /var/sftp/sftpuser` och `chmod 755`.
- **Kritik och granskning:** Förslaget underkändes vid granskning. Vid test i loggen (`sudo journalctl -xeu ssh -n 10`) uppstod felet:
  `fatal: bad ownership or modes for chroot directory "/var/sftp/sftpuser"`.
- **Vad som gick fel:** OpenSSH kräver att hela chroot-sökvägen ägs av `root:root` och inte är skrivbar för gruppen eller andra (`chmod 755`). Användarens skrivbara mapp måste ligga som en underkatalog inuti chroot-mappen.
- **Åtgärd:** Ändrade ägarskap på `/var/sftp` och `/var/sftp/sftpuser` till `root:root` (`chmod 755`), skapade undermappen `/var/sftp/sftpuser/uploads` ägd av `sftpuser:sftpuser` (`chmod 700`), validerade syntaxen med `sudo sshd -t` och startade om SSH. Verifierade att `ssh sftpuser@localhost` nekas medan `sftp sftpuser@localhost` fungerar i chroot-miljön.

---

### 3. Felsökning av nätverk & Netplan via AI
Ett avsiktligt indenteringsfel (två mellanslag för mycket framför `addresses`) infördes i Netplan-filen för att testa AI:ns felsökningsförmåga.

- **Formulerad Prompt:**
```text
sudo netplan try och den visar mig detta? "Error in network definition: /etc/netplan/00-installer-config.yaml: Invalid YAML: inconsistent indentation". Jag kör Ubuntu 26.04.1. Här är YAML för netplan:
network:
  version: 2
  ethernets:
    ens33:
      addresses: [192.168.50.50/24]
```

- **Kritik och granskning:**
  - **Fungerade felsökningen?** Ja, AI:n identifierade direkt indenteringsfelet i YAML-strukturen.
  - **Avvikelser / osäkra förslag:** Eftersom operativsystemsvariant inte specificerades utgick AI:n från en vanlig skrivbordsdator och föreslog `sudo netplan apply` i stället för `sudo netplan try`, samt missade att rekommendera en säkerhetskopia (`.bak`) av filen före redigering.
- **Åtgärd:** Skapade backup av filen, korrigerade indenteringen till två mellanslag och körde `sudo netplan try` (vilket ger 120 sekunders automatisk återställning vid fel).

---

### 4. Automatisera logganalys (`check_failed_logins.sh`)
- **Problem / Behov:** Skapa ett återanvändbart Bash-skript (`check_failed_logins.sh`) som filtrerar fram misslyckade SSH-inloggningar utan irrelevant systembrus på Ubuntu 26.04.1.
- **Formulerad Prompt:**
```text
Ge mig ett grep- eller awk-kommando för Ubuntu 26.04.1 som filtrerar fram alla misslyckade SSH-inloggningsförsök i systemloggen.
```
- **AI-verktygets förslag:** AI föreslog `grep "Failed" /var/log/auth.log`.
- **Granskning & Verifiering:**
  - **Fungerade förslaget?** Nej, inte på Ubuntu 26.04.1.
  - **Orsak:** AI:n utgick från klassiska `/var/log/auth.log` som saknas i minimala Ubuntu 26.04.1-installationer (där `journalctl` används i stället). Dessutom ger ett brett sökord som `"Failed"` irrelevant brus samtidigt som det missar inloggningsförsök mot ogiltiga konton (`"Invalid user"`).
- **Åtgärd:** Skapade och sparade Bash-skriptet `check_failed_logins.sh` (`chmod +x`) som använder `sudo journalctl -t sshd --no-pager` i kombination med `awk '/Failed password|Invalid user/'` för ren kolumnformatering samt `grep -cE` för summering.

---

# AI-användning i Boiler Room

## Dokumentation av AI-användning

1. **Användningsfall / Syfte:**
   Användes som strukturerat stöd för arbetsminne (NPF) för att hålla ordning på steg, kommandon, felsökning, källhänvisningar och kodgranskning (exempelvis kontroll av YAML-indentering, kommandoflaggor och best practices).

2. **Verktyg & Modell:**
   Google Gemini (Hydrogen och Argon) samt Google NotebookLM.

3. **Prompt / Metod:**
   Kontextspecifika prompter där operativsystem, version, felmeddelanden och nuvarande konfiguration angavs tydligt. AI-förslag granskades kritiskt och korrigerades manuellt när föråldrade kommandon eller felaktiga antaganden upptäcktes.

4. **Data som matats in:**
   Endast syntetisk och avidentifierad data från den isolerade VM-miljön användes. Inga personliga SSH-nycklar, tokens eller skarpa produktionsuppgifter matades in. Testlösenord och labbkonton som använts i testmiljön hanteras enbart inom den isolerade labben.

Detta är vad som AI tyckte som var nämndvärt jag har hittills matat in på `Chas Academy - IT-Infrastructure Secure Cloud (Anteckningsbok)`
```
Översikt: Data som matats in i AI-verktyget

1. Syntetiska labblösenord
- Vad som matades in: Tillfälliga testlösenord i isolerad labbmiljö (Chassy1992!!.. och Sommar2026!).
- Risknivå och bedömning: Ingen risk mot skarp drift. Lösenorden används enbart i isolerade VM-labbar och återanvänds inte i riktiga system.

2. Interna labb-IP och domäner
- Vad som matades in: Privata IP-adresser i 192.168.50.x-serien (192.168.50.50 och 192.168.50.2) samt fiktiv labbdomän (chaslab.local).
- Risknivå och bedömning: Ingen risk (syntetisk data). Privata nätverksadresser enligt RFC 1918 som inte går att nå utifrån över internet.

3. Anonymiserade felmeddelanden och YAML
- Vad som matades in: Generiska systemutskrifter från Netplan och SSH (sshd_config) med fiktiva testkonton (sftpuser och eko_anna).
- Risknivå och bedömning: Ingen risk. All konfigurationsdata är avidentifierad och saknar koppling till skarp infrastruktur.
```

5. **Resultat & Värde:**
   Betydande tidsbesparing vid felsökning, syntaxkontroll och strukturering av driftdokumentation. Verktyget fungerar effektivt som bollplank och referensdatabas, men kräver att användaren själv förstår tekniken och verifierar varje kommando i terminalen.

6. **Begränsningar & Lärdomar:**
   - **Avsaknad av lokal kontext:** AI:n har inte automatisk insyn i om miljön kör *Ubuntu Desktop* eller *Ubuntu Server*, vilket ledde till felaktiga antaganden om nätverkstjänster (`NetworkManager` vs. `systemd-networkd`) och logghantering (`/var/log/auth.log` vs. `journalctl`).
   - **Utdaterade träningsdata:** AI:n föreslog vid tillfällen äldre Netplan (`gateway4` istället för `routes`) samt osäkrare kommandon (`netplan apply` i stället för `netplan try`).
   - **Sammanställning av korrigeringar:** Nedan visas AI:ns egen sammanställning av de punkter där den korrigerades under projektets gång (notera att den även inkluderade den planerade SFTP-fällan som ett egna misstag):

```
De tillfällen du har rättat eller styrt upp mig:

1. Ubuntu Desktop vs. Ubuntu Server
- Misstag: Antog Ubuntu Server 26.04.1 i dokumentationen.
- Rättelse: Korrigerades till Ubuntu Desktop, vilket påverkar nätverkshanteringen (NetworkManager i bakgrunden).

2. Enhetsbokstaven B: i Windows Server Backup (WSB)
- Misstag: Listade generella felorsaker vid felmeddelandet "share location is invalid".
- Rättelse: Förtydligande kring monterad enhet B: visade att WSB körs som SYSTEM och kräver ren UNC-sökväg (\\192.168.50.50\backups).

3. Ordning vid SSH-nyckelgenerering och CIS-härdning
- Rättelse: Generering och överföring av ed25519-nyckel lades in före PasswordAuthentication no för att förhindra utelåsning.

4. Den planerade "fällan" med SFTP ChrootDirectory
- Händelse: Generering av felaktigt ägarskap på chroot-mappen (sftpuser i stället för root) för manuell felsökning och loggning.
```