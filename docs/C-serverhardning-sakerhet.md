# C. Serverhärdning & Säkerhetsåtgärder

* Vi hann inte med någon egentlig härdning, så det här är bara små delar som följde med arbetet.

## Linux

* Användarna har `nologin` och ingen lösenordsinloggning på servern.
* Rättigheterna är strikta: grupper får åtkomst, andra får ingen.
### Automatiska säkerhetsuppdateringar

* Systemet uppdaterades med `sudo apt update && sudo apt upgrade -y`.
* `unattended-upgrades` är aktiverat, så säkerhetsuppdateringar installeras automatiskt.

### Brandvägg (ufw)

* Standard: all inkommande trafik blockeras, utgående tillåts.
* Endast de tjänster som behövs är öppna, och bara från det interna nätet:

| Port | Tjänst | Tillåts från |
|---|---|---|
| 445/tcp | Samba | 192.168.50.0/24 |
| 80/tcp | Nginx | 192.168.50.0/24 |
| 22/tcp | SSH | 192.168.50.0/24 |

* Verifierat med `sudo ufw status verbose` och `Test-NetConnection 192.168.50.50 -Port 445` från Windows 11.

### SSH-härdning

* OpenSSH-server installerad. Inloggning sker med SSH-nyckel (ed25519) från Windows 11.
* Den publika nyckeln ligger i `~/.ssh/authorized_keys` (rättigheter 600, mappen 700).
* Härdning i `/etc/ssh/sshd_config.d/01-hardening.conf`:

```
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
```

* Filen heter `01-` eftersom sshd använder det första värdet den läser, så den måste läsas före eventuella standardfiler.
* Verifierat med `sudo sshd -T`, att inloggning med lösenord nekas (`Permission denied (publickey)`), och att inloggning med nyckel fungerar.

### Ej gjort

* Övriga CIS-kontroller för Linux.

## Windows Server

* Domänkontrollanten har statisk IP och pekar på sig själv som DNS.

### Lösenords- och utelåsningspolicy (CIS kapitel 1)

* GPO: `password Policy`, länkad till `chaslab.local` med **Link Order 1** så att den vinner över Default Domain Policy.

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

### Övrigt