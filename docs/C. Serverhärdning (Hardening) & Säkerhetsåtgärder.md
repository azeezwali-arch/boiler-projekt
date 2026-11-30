# C. Serverhärdning & Säkerhetsåtgärder

## Linux

* Användarna har `nologin` och ingen lösenordsinloggning på servern.
* Rättigheterna är strikta: grupper får åtkomst, andra får ingen.
### Automatiska säkerhetsuppdateringar

* Systemet uppdaterades med `sudo apt update && sudo apt upgrade -y`.
* `unattended-upgrades` är aktiverat, så säkerhetsuppdateringar installeras automatiskt.

### Brandvägg (ufw)

![ufw-brandvägg](../img/C03_ufw-brandvagg.png)

* Standard: all inkommande trafik blockeras, utgående tillåts.
* Endast de tjänster som behövs är öppna, och bara från det interna nätet:

| Port | Tjänst | Tillåts från |
|---|---|---|
| 445/tcp | Samba | 192.168.50.0/24 |
| 80/tcp | Nginx | 192.168.50.0/24 |
| 22/tcp | SSH | 192.168.50.0/24 |

* Verifierat med `sudo ufw status verbose` och `Test-NetConnection 192.168.50.50 -Port 445` från Windows 11.

### SSH-härdning

![SSH-härdning verifierad](../img/C06_ssh-hardning-verifierad.png)

* OpenSSH-server installerad. Inloggning sker med SSH-nyckel (ed25519) från Windows 11.
* Den publika nyckeln ligger i `~/.ssh/authorized_keys` (rättigheter 600, mappen 700).
* Härdning i `/etc/ssh/sshd_config.d/01-hardening.conf`:

```
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
MaxAuthTries 3
AllowTcpForwarding no
ClientAliveCountMax 2
LogLevel VERBOSE
MaxSessions 2
```

* Filen heter `01-` eftersom sshd använder det första värdet den läser, så den måste läsas före eventuella standardfiler.
* Verifierat med `sudo sshd -T`, att inloggning med lösenord nekas (`Permission denied (publickey)`), och att inloggning med nyckel fungerar.

### Spärrade filsystemmoduler (CIS 1.1.1)

* `/etc/modprobe.d/disable-filesystems.conf` spärrar `cramfs`, `freevxfs`, `hfs`, `hfsplus` och `jffs2` med `blacklist` och `install … /bin/false`.
* `squashfs` spärrades inte, eftersom Ubuntu använder det för snap-paket. CIS följs inte blint utan anpassas efter systemet.
* Verifierat med `sudo modprobe -n -v cramfs` → `install /bin/false`.

### Spärrade nätverksprotokoll

* `/etc/modprobe.d/disable-protocols.conf` spärrar `dccp`, `sctp`, `rds` och `tipc`, som inte används (Lynis NETW-3200).

### Lösenordspolicy (login.defs)

| Inställning | Värde |
|---|---|
| PASS_MAX_DAYS | 90 |
| PASS_MIN_DAYS | 7 |
| PASS_WARN_AGE | 14 |

* `login.defs` gäller bara nya konton, så policyn applicerades även på befintligt konto med `chage --maxdays 90 --mindays 7 --warndays 14 admin`. Verifierat med `chage -l admin`.

### Sudo-behörigheter

* `getent group sudo` → `sudo:x:27:admin`. Bara administratören har sudo, inga testanvändare eller tjänstekonton.

### Onödiga tjänster och portar

![Portar efter härdning](../img/C11_portar-efter.png)

* Inventering med `sudo ss -tulpn`. Tjänster som lyssnade på nätet utan att behövas stängdes av med `systemctl disable --now`:

| Tjänst | Port | Varför avstängd |
|---|---|---|
| avahi-daemon | 5353/udp | mDNS behövs inte på en server |
| nmbd | 137–138/udp | NetBIOS behövs inte, klienter ansluter med IP |
| cups | 631/tcp | Ingen utskrift på servern |
| smbd port 139 | 139/tcp | Gammal SMB, stängd med `smb ports = 445` |

* NetBIOS och mDNS kan utnyttjas för att lura till sig lösenords-hashar (t.ex. med verktyget Responder).
* Efter åtgärd lyssnar servern bara på **22, 80 och 445**, samma portar som är öppna i ufw. Övriga tjänster stängdes även om brandväggen redan blockerade dem (defense in depth).

### Skydd mot lösenordsgissning

![Lynis före: 63](../img/C12_lynis-63-fore.png)

![Lynis efter: 72](../img/C15_lynis-72-efter.png)

* `fail2ban` installerat och aktivt. Spärrar IP-adresser efter upprepade misslyckade inloggningar.

### Säkerhetsgranskning med Lynis

| | Hardening index |
|---|---|
| Före åtgärder | 63 |
| Efter åtgärder | **72** |

**De tre högst prioriterade riskerna:**

1. **Sårbara paket (PKGS-7392, warning).** Kända säkerhetshål med publika beskrivningar är den vanligaste vägen in. Åtgärdat med `apt full-upgrade`.
2. **Okrypterad trafik (HTTP-6710).** Nginx kör bara HTTP och Samba-trafiken är inte krypterad. Den som avlyssnar nätet kan läsa intranätet och backupdata. Rekommendation: HTTPS för Nginx och `smb encrypt = required`.
3. **Lösenordsgissning (DEB-0880).** SSH använder nycklar, men Samba använder lösenord. Åtgärdat med fail2ban.

* GRUB-lösenord (BOOT-5122) prioriterades lägre, eftersom det kräver fysisk åtkomst till servern.
* Ingen malware-scanner är installerad. Det är en rekommendation för framtiden.

## Windows Server

* Domänkontrollanten har statisk IP och pekar på sig själv som DNS.
  * IP-adress: `192.168.50.100`
  * Preferred DNS: `127.0.0.1`
  * Alternate DNS: `1.1.1.1`

### Lösenords- och utelåsningspolicy (CIS kapitel 1)

![Lösenordspolicy enligt CIS](../img/C01_windows-losenordspolicy-CIS.png)

* GPO: `Password Policy`, länkad till `chaslab.local` med **Link Order 1** så att den vinner över Default Domain Policy.

| Inställning | Värde |
|---|---|
| Minimum password length | 14 |
| Complexity requirements | Enabled |
| Reversible encryption | Disabled |
| Password history | 24 |
| Maximum password age | 90 dagar |
| Minimum password age | 1 dag |
| Account lockout threshold | 5 försök |
| Lockout duration / reset counter | 15 min |

* Verifierat med `Get-ADDefaultDomainPasswordPolicy`.

### Fine-Grained Password Policy för Domain Admins

* PSO `PS0-Admins` kopplat till **Domain Admins**, Precedence 1, i Active Directory Administrative Center.

| Inställning | Vanliga (GPO) | Domain Admins (PSO) |
|---|---|---|
| Minsta längd | 14 | 20 |
| Max ålder | 90 dagar | 60 dagar |
| Utelåsning | 5 försök / 15 min | 3 försök / 30 min |

* Verifierat med `Get-ADUserResultantPasswordPolicy -Identity Administrator`.

### Blockering av USB-lagring

* GPO `Disable USB Devices`: *All Removable Storage classes: Deny all access*.
