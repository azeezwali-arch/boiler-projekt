# C. Serverhärdning & Säkerhetsåtgärder

* Vi hann inte med någon egentlig härdning, så det här är bara små delar som följde med arbetet.

## Linux

* Användarna har `nologin` och ingen lösenordsinloggning på servern.
* Rättigheterna är strikta: grupper får åtkomst, andra får ingen.
* Ej gjort: brandvägg (`ufw`), uppdateringar, SSH-härdning och CIS-kontroller.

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