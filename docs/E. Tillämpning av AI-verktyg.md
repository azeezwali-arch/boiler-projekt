# Simulera fel för AI

Stoppade SSH;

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

**OBS! Körde Google Gemini's tillfällig chatt-funktion och webbläsaren stängdes ner. Gjorde samma prompt men gör samma sak på olika skede bara.**

**Chatt-prompt**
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
**Google Gemini's svar**
-
```
Detta är egentligen inte ett felmeddelande, utan en statusrapport som visar att både SSH-tjänsten (ssh.service) och dess utlösare (ssh.socket) är avstängda och inaktiverade.

Från och med nyare versioner av Ubuntu (inklusive Ubuntu 24.04 LTS) använder systemet socket-baserad aktivering som standard. Det innebär att ssh.service ligger vilande (disabled / inactive) för att spara minne tills en klient faktiskt försöker ansluta, varpå ssh.socket väcker tjänsten. I din utdata ser du dock en tom ring (○) framför TriggeredBy: ○ ssh.socket, vilket betyder att även själva socket-lyssnaren är stoppad och inte kommer att starta automatiskt vid omstart.
Lösning 1: Aktivera och starta ssh.socket (Ubuntus standardmetod)

Det enklaste och mest resurssnåla sättet att åtgärda detta är att aktivera ssh.socket så att systemet börjar lyssna på port 22 igen.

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

Om du har ändrat Port eller ListenAddress i /etc/ssh/sshd_config kan Ubuntus ssh.socket ibland ignorera inställningarna eftersom socket-enheten styr porten separat. Då är det bättre att stänga av socket-läget och köra ssh.service traditionellt dygnet runt.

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
**Ubuntu terminalen**
-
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

## Slutsats
Jag stängde ner SSH och dess socket. Den hittade direkt felet och kommandon kördes utan problem och allt funkar igen. Men den tror att jag har gjort massa grejer. Men ja, täcker väl alla "vanliga" fel så säga? Inget direkt input eller felaktigheter men mycket spekulationer om vad felet kan vara som sagt.