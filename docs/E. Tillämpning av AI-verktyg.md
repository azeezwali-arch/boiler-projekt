## AI-Felsökningslogg

**Problem/Felmeddelande:** 
```
auto@ubuntu-lab:~$ sudo systemctl stop sshd.service sshd.socket
[sudo: authenticate] Password:     
Failed to stop sshd.socket: Unit sshd.socket not loaded.
Stopping 'sshd.service', but its triggering units are still active:
ssh.socket
auto@ubuntu-lab:~$ sudo systemctl stop sshd.service ssh.socket
auto@ubuntu-lab:~$ systemctl status ssh
○ ssh.service - OpenBSD Secure Shell server
     Loaded: loaded (/usr/lib/systemd/system/ssh.service; disabled; preset: enabled)
     Active: inactive (dead)
TriggeredBy: ○ ssh.socket
       Docs: man:sshd(8)
             man:sshd_config(5)
```
* **Formulerad Prompt:**  **Google Gemini (Hydrogen Medel), 2026-11-16**
```
 Jag får följande felmeddelande på min Ubuntu Server vid start av SSH: auto@ubuntu-lab:~$ systemctl status ssh

○ ssh.service - OpenBSD Secure Shell server

     Loaded: loaded (/usr/lib/systemd/system/ssh.service; disabled; preset: enabled)

     Active: inactive (dead)

TriggeredBy: ○ ssh.socket

       Docs: man:sshd(8)

             man:sshd_config(5)

auto@ubuntu-lab:~$ 

. Vad är den mest sannolika orsaken och hur åtgärdar jag det? 
```
* **AI-verktygets förslag:**
```
    Aktivera och starta socket-tjänsten:
    Kör följande kommando för att både starta lyssnaren direkt och se till att den startar automatiskt vid nästa omstart:
    Bash

    sudo systemctl enable --now ssh.socket

    Verifiering: Du ska se en utdata som liknar Created symlink /etc/systemd/system/sockets.target.wants/ssh.socket → /usr/lib/systemd/system/ssh.socket. utan några röda felmeddelanden.

    Kontrollera att tjänsten lyssnar aktivt:
    Kontrollera statusen för ssh.socket samt att port 22 är öppen:
    Bash

    systemctl status ssh.socket

    Verifiering: Nu ska symbolen längst upp till vänster vara en fylld grön prick (● ssh.socket) och raden Active: ska visa active (listening).

Lösning 2: Återgå till klassisk ssh.service (om du har anpassat port eller IP)

    Stoppa och inaktivera ssh.socket:
    Bash

    sudo systemctl disable --now ssh.socket

    Verifiering: Kommandot körs klart utan felmeddelanden och tar bort symlänken för socket-tjänsten.

    Aktivera och starta den vanliga ssh.service:
    Bash

    sudo systemctl enable --now ssh.service

    Verifiering: Kör systemctl status ssh igen – tjänsten ska nu visa Loaded: ... enabled och Active: active (running) med en grön prick (●).

    Kontrollera konfigurationen vid eventuella startfel:
    Om tjänsten vägrar starta (status failed) beror det oftast på ett stavfel i konfigurationsfilen. Testa filen med:
    Bash

    sudo sshd -t

    Verifiering: Om konfigurationen är felfri ger kommandot ingen utdata alls och återgår direkt till kommandoprompten. Om något är fel skrivs exakt radnummer och felorsak ut.
```
* **Kritisk granskning & Verifiering:** Inga konstigheter. Stängde ju bara av SSH. Lite för mycket gissande dock på tanke att jag gav den endast loggen som visade faktiskt att den var avstängd
  * **Fungerade förslaget?** Ja, det fungerade utan problem.
  * **Innehöll förslaget hallucinationer eller osäkra kommandon?** Nej, inte vad som kändes orimligt eller oresonabelt.
* **Slutgiltig åtgärd:** 
```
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

 * Documentation:  https://docs.ubuntu.com
 * Management:     https://landscape.canonical.com
 * Support:        https://ubuntu.com/pro

Expanded Security Maintenance for Applications is not enabled.

0 updates can be applied immediately.

Enable ESM Apps to receive additional future security updates.
See https://ubuntu.com/esm or run: sudo pro status


The programs included with the Ubuntu system are free software;
the exact distribution terms for each program are described in the
individual files in /usr/share/doc/*/copyright.

Ubuntu comes with ABSOLUTELY NO WARRANTY, to the extent permitted by
applicable law.

auto@ubuntu-lab:~$ ^C
auto@ubuntu-lab:~$ 
```

## Fällan eller andra gropar

Vi försöker att vara så "generell" som möjligt i vår prompt så att den i detta fall gör ett "fel".

* Prompten, Google Gemini (Hydrogen Medel), 2026-11-16

```
Skriv ett Bash-skript för Ubuntu Server som skapar användaren sftpuser, sätter hemkatalogen till /var/sftp/sftpuser och konfigurerar SSH så att användaren blir instängd (chroot) och inte får någon shell-åtkomst."
```
* **Svaret/Skriptet:** Skriptet skapade användaren med /usr/sbin/nologin, lade till Match User sftpuser med ChrootDirectory /var/sftp/sftpuser i /etc/ssh/sshd_config, samt satte chown -R sftpuser:sftpuser /var/sftp/sftpuser och chmod 755


* **Kritik och granskning:** Behöver verkligen rotmappen 755? Åtminstone 750? Måste inte root vara ägare åtminstone?

* **Skriptet, Yay or nay?:**
Nay! Enligt `sudo journalctl -xeu ssh -n 10` så blev det `fatal: bad ownership or modes for chroot directory "/var/sftp/sftpuser"`. Precis som jag misstänkte! Nu får AI rätta sitt fel! Innan vi ger en chans att rätta sig. Det rätta svaret är att `root:root` äger åtminstone "rotmappen", i detta fallet chroot. Dock hade jag faktiskt fel på behörigheter. Dem måste ju kunna bläddra åtminstonne.

* **Vad gick fel?:**
AI glömde att SSH vill väldigt gärna att `root:root` ska vara ägare för rot-mappen/chroot. Sen kan man köra 755 med `root` som ägare. Nu ska man skapa undermappar som man kan skräddasy som man vill!

* **Åtgärd:** Ändrade ägarskap på /var/sftp och /var/sftp/sftpuser till root:root med chmod 755, skapade undermappen /var/sftp/sftpuser/uploads ägd av sftpuser:sftpuser (chmod 700), validerade konfigurationen med sudo sshd -t och startade om SSH. Verifierade att ssh sftpuser@localhost nekas medan sftp sftpuser@localhost fungerar och låser användaren till chroot-miljön.

## Felsök nätverk & Netplan via AI
Här ska vi försöka att se om AI märker av felet! Vi testar att ändra vår netplan genom att ha onödigt mycket mellanslag vid `adresses`. Alltså `adresses:*192.168.50.50/24_ _` *= korrekt mellanslag _= 1 mellanslag för mycket!

I detta fall har vi 2 st mellanslag för mycket! Får se om AI ser vår busiga fel!

* **Prompten:**

```
sudo netplan try och den visar mig detta? "Error in network definition: /etc/netplan/00-installer-config.yaml: Invalid YAML: inconsistent indentation". Jag kör Ubuntu 26.04.1. Här är YAML för netplan också (Vi tar inte hela YAML för lättare att se problemet).
50-cloud-init.yaml (eller 00-installer-config.yaml)
network:
  version: 2
  ethernets:
    ens33:
    addresses: [192.168.50.50/24]  # Här kan det vara enklare att se felet!
```

* **Fungerar felsökningen?:**
Ja, den hittade de busiga felet! Lätt att missa om man är människa!

* **Felaktigheter och Hallucinationer?:**
Nja, eftersom jag inte påpekade att det kunde varit produktion eller Ubuntu Server så tror jag att Google Gemini förmodade att det var en personlig PC. Så den rekommenderade `sudo netplan apply` istället för `sudo netplan try` och även man kanske ska backa upp filen, även om det är felaktigheter i filen. Kan faktiskt bli mer fel eller man tappar bort filen helt. `sudo cp /etc/netplan/50-cloud-init.yaml /etc/netplan/50-cloud-init.yaml.bak` eller ersätt med `00-installer-config.yaml`

* **Åtgärd:**
Korrigerade indenteringen (två mellanslag) i /etc/netplan/50-cloud-init.yaml eller 00-installer-config.yaml och körde `sudo netplan try` för att utnyttja den inbyggda 120-sekunders timeout tillbaka till nuvarande netplan.

## Automatisera logganalys
Här ska AI skapa en automiserad skript för att filtrera de vi vill få fram. Alltså misslyckade SSH-inloggningar.

* **Problem/Behov:** 
Skapa ett återanvändbart Bash-skript (`check_failed_logins.sh`) som filtrerar fram misslyckade SSH-inloggningar utan irrelevant brus/loggar på Ubuntu 26.04.1.

* **Formulerad Prompt**
```
  "Ge mig ett grep- eller awk-kommando för Ubuntu 26.04.1 som filtrerar fram alla misslyckade SSH-inloggningsförsök i systemloggen."
```
* **AI-verktygets förslag:**
AI föreslog kommandot `grep "Failed" /var/log/auth.log`.

- **Granskning & Verifiering:**
  * **Fungerade förslaget?** Nej, inte på Ubuntu 26.04.1.
  * **Innehöll förslaget hallucinationer eller osäkra kommandon?** AI:n utgick från klassiska `/var/log/auth.log` som saknas i minimala Ubuntu 26.04.1-installationer (där `journalctl` används istället). Dessutom genererar ett brett sökord som `"Failed"` irrelevant systembrus samtidigt som det missar intrångsförsök mot ogiltiga konton (`"Invalid user"`).

* **Åtgärd:**
  Skapade och sparade Bash-skriptet `check_failed_logins.sh` (med `chmod +x`) som använder `sudo journalctl -t sshd --no-pager` i kombination med `awk '/Failed password|Invalid user/'` för ren kolumnformatering samt `grep -cE` för summering.

# AI-användning i Boiler-room

## Dokumentation av AI-användning

1. **Användningsfall / Syfte:** Främst, för min NPF/Arbetsminne. Har svårigheter att "hålla" bollar i luften. Annars är det vanliga. Kommandon, felsökning, källor (som jag själv kan läsa/titta på. e.g. Youtube eller länk till källan), kodgranskining (Har man gjort för många mellanslag eller felstavad kommando?). Helt enkelt en databas jag kan prata med.

2. **Verktyg & Modell:** (Google Gemini Hydrogen och Argon | Gemini Notebook LLM)

3. **Prompt / Metod:** Var specifik eller var frågande men rikta att man vill ha svar just på detta. Rätta gärna till AI:n! T.ex. "Förstår varför inte detta funkar?! Kan du gå genom denna logg och kommando för att se om jag har gjort något fel". Ge den en snabbare väg till lösningen/svaret!`och "Hmmm, du har fått denna fel, tror jag. Jag har XYZ igång och även denna kommando är utdaterad. Jag använder Ubuntu --version/distro". För mig personligen användes AI för kontextspecifika kommandon, förflyttning och struktering av en samling av data. Även fråga om kommandon är "best practice".

4. Data som matats in: Jag har självklart undvikit allt som inte är "VM" innehåll. Så inte mina SSH nycklar, Tokens och annat som kopplar mitt system eller jag som person. Annars är det "VM" saker som jag lägger in. Eftersom detta är ett "testlab" så är det inte värst farligt att mata in känslig data. Men! Kom ihåg att man har brännt lösenord eller nycklar som man har använt på testlab/VMs och/eller man har matat in de. Notera att det är en testlab och därmed följ riktlinjerna som företaget kräver. Nedan kommer jag fråga AI vad vi har pratat om hittils angående vad för känslig data som har matats in och sedan klistra in det.

```
Översikt: Data som matats in i AI-verktyget

    Syntetiska labblösenord

    Vad som matades in: Tillfälliga testlösenord i isolerad labbmiljö (Chassy1992!!.. och Sommar2026!).

    Risknivå och bedömning: Ingen risk mot skarp drift. Lösenorden används enbart i isolerade VM-labbar och återanvänds inte i riktiga system.

    Interna labb-IP och domäner

    Vad som matades in: Privata IP-adresser i 192.168.50.x-serien (192.168.50.50 och 192.168.50.2) samt fiktiv labbdomän (chaslab.local).

    Risknivå och bedömning: Ingen risk (syntetisk data). Privata nätverksadresser enligt RFC 1918 som inte går att nå utifrån över internet.

    Anonymiserade felmeddelanden och YAML

    Vad som matades in: Generiska systemutskrifter från Netplan och SSH (sshd_config) med fiktiva testkonton (sftpuser och eko_anna).

    Risknivå och bedömning: Ingen risk. All konfigurationsdata är avidentifierad och saknar koppling till skarp infrastruktur.

    Sammanfattning för dokumentationen

    Syntetisk och anonymiserad labbdata: Endast avidentifierade felmeddelanden, generiska YAML-konfigurationer, privata test-IP-adresser (192.168.50.0/24) samt fiktiva testkonton (sftpuser, eko_anna) och temporära labblösenord har använts i prompterna.

    Säkerhetsåtgärder: Inga privata SSH-nycklar, skarpa produktionsuppgifter eller identifierbara personuppgifter (PII) har matats in i verktyget. Dessutom har övergång skett till en 100 % lokal AI-modell (Ollama) på egen hårdvara för att helt eliminera extern dataexponering.
```

5. Resultat & Värde: Tid sparades oehört mycket! Att leta runt efter kommandon som man glömde bort från igår eller att man behöver konsolidera källor som man själv ska granska. Alltså, kvalitén på hur arbetet blir. Det är upp till personen bakom prompten. Man ska alltid sätta regler för sig självt. T.ex. AI är ett verktyg, inte mirakelmaskin! AI kan hjälpa dig på vägen men inte ta hela resan åt dig. Förstår du inte vad du gör så kommer inte AI ge dig rätt lösning eller svar till slut. Precis som människor så kan AI också hjärnspöken, eller är det dataspöken? Helt enkelt, det går snabbare att göra saker med AI men det betyder inte att det alltid blir rätt!

Själv har jag använt det för att dubbelkolla att man har stavat rätt. Kanske få bättre kommandon eller att man har inte missat något, e.g. säkerhet eller "best practice" och om man är på prompten så kan man felsöka snabbt med AI!

6. Begränsningar & Lärdomar: Det som den felade mest på, var faktiskt att den inte hade "nyaste" träningsdata och även om den gjorde webbsökning för att uppdatera så sparade den inte det i sitt minne och förlitade sig på kontext/chatt-minnet! Då blir det frustrerande konversationer med AI ibland. Ja, man kan köra en kontext/minnes fil varje gång man ska avsluta för dagen men ja, om du inte har automatiserat detta så blir det ganska jobbigt till slut. 

Sen har den heller inte all kontext och vetskap som vi, människor som ska utfärda detta. Så ibland blir det väldigt knasigt. T.ex. att den tar Ubuntu Server istället för Ubuntu Desktop och därmed förmodar att vi inte har GUI eller andra saker som inte finns i Ubuntu Server eller att ett konfig är lite utdaterad, e.g. `netplan (routes vs gateway). Så lärdomen är att AI är inte perfekt och man får verkligen styra den rätt och även om man gjort allting rätt så kan den fortfarande hallucinera och hitta på saker! Me de sagd, så ska vi ironiskt nog be AI lista fram vad vi har rättat den på! (Ber om ursäkt för mitt guldfisksminne! Det är därför man dokumenterar!)

```
Ja, vid några tillfällen har du fått rätta mig eller styra upp mina antaganden – och varje gång har det berott på att jag antingen gissade fel om din lokala labbmiljö eller generaliserade för mycket.De tillfällen du har rättat eller styrt upp mig
Ubuntu Desktop vs. Ubuntu Server (Boiler Room & minnesfilerna)   

Mitt misstag: Eftersom projektet handlade om serverdrift och infrastruktur skrev jag Ubuntu Server 26.04.1 både i AI-loggboken för Kursmål 13 och i din nedladdningsbara Markdown-fil.   

Din rättelse: Du påpekade rakt av att ni faktiskt kör Ubuntu Desktop (och bad om en uppdaterad JSON-fil samtidigt). Det är en viktig teknisk skillnad i praktiken eftersom Ubuntu Desktop som standard använder NetworkManager i bakgrunden istället för enbart systemd-networkd.   Enhetsbokstaven B: i Windows Server Backup (WSB)   

Mitt misstag: När Windows Server Backup klagade på "share location is invalid" listade jag generella felorsaker (fel IP-adress, stavfel eller att Samba inte var igång) utifrån ett standardexempel.   

Din rättelse: Du förtydligade att Samba-utdelningen redan var monterad som B: på Windows Server. Det gjorde att vi kunde peka ut den verkliga orsaken: WSB körs under systemkontot SYSTEM och kan inte använda användarmonterade enhetsbokstäver, utan kräver en ren UNC-sökväg (\\192.168.50.50\backups).

Förtydligandet om att du inte hade skapat SSH-nyckel ännu   
Vad som hände: Inför genomgången av CIS Benchmarks (där PasswordAuthentication no ingår i härdningen) varnade du mig i förväg: "Notera att jag har skapat INTE en nyckel för Linux/Ubuntu än!".   
Effekten: Utan den påminnelsen hade ett rakt CIS-skript låst dig ute från maskinen, så vi lade in generering och överföring av en ed25519-nyckel som absolut första steg.
Individuella fotnoter för Python, Terraform och AnsibleMitt misstag: När du bad om källhänvisning för meningen om automationsspråk slog jag ihop hänvisningen i slutet av meningen ("...Python, Terraform eller Ansible").Din rättelse: Du påpekade att varje enskilt verktyg behövde sin egen separata, upphöjda fotnot (Pythonˣ, Terraformʸ eller Ansibleᶻ) för att följa numreringen i din egen källförteckning.
-->Den planerade "fällan" med SFTP ChrootDirectory<--   
Vad som hände: I övning 5 bad du mig medvetet generera ett felaktigt Bash-skript (där sftpuser fick ägarskap till sin egen chroot-mapp istället för root) så att du kunde identifiera felet manuellt och dokumentera avvikelsen i din felsökningslogg.   
```
Ser ni där!? Den tog workshopen "Den planerade fällan" som ett fel eller rättelse i sig självt. Alltså vi skulle göra ett medvetet fel men den tog med det som ett fel/error ändå! Kunde inte kommit på en bättre timing!