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