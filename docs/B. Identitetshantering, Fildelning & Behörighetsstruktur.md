# Innehåll: Identitetshantering, Fildelning & Behörighet
**Projekt:** Skämt & Sido Transport AB  
**Målmiljö:** Windows Server AD DS (`SRV-01-DC`) & Linux Samba (`Ubuntu-Server`)  
**Senast uppdaterad:** 2026-11-08  

## Active Directory-struktur (Windows Server / Central Identitet)

### Domain controller
Windows Server VM är utsedd till domain controller.

### Organizational Units (OU)
För att spegla företagets organisation har följande OU-struktur skapats i Active Directory (`chaslab.local`):

```
chaslab.local
├── Skamtsido
└── Jonkoping
    ├── Ledning
    ├── Ekonomi
    ├── IT
    └── Logistik
```
### Säkerhetsgrupper (Security Groups)
**Global security groups**
* `G_Ekonomi`
* `G_IT`
* `G_Ledning`
* `G_Logistik`  

**Domain local security groups**
* `DL_Mapp_Ekonomi_RW`
* `DL_Mapp_IT_RW`
* `DL_Mapp_Ledning_RW`
* `DL_Mapp_Logistik_RW`  

Varje Global security group är medlem i sin respektive Domain local security group

### Användare
| Namn | Användare(@chaslab.local) | Avdelning | Grupp |
| :--- | :--- | :--- | :--- |
| Anna Testsson | `anna.testsson` | Ekonomi | `ekonomi` |
| David Göransson | `david.goransson` | IT | `it` |
| Adam Svensson | `adam.svensson` | Ledning | `ledning` |
| Harry Jobbig | `harry.jobbig` | Logistik | `logistik` |
| backupuser | `backupuser` (*Lokalt konto*) | Backup/Admin | `Administrators` & `Backup Operators` |

### Group Policy Objects (GPO)
* `GPO_Share_Drive` - applicerad på OU:n `Jonkoping` för fildelning via drive mapping.
Under "Drive Maps" är alla sökvägar för respektive avdelning tillagd:
```
\\srv-dc01\Ekonomi  
\\srv-dc01\IT  
\\srv-dc01\Ledning  
\\srv-dc01\Logistik  
```
* Varje grupp har en egen mapp på en separat disk under E:\Shares\ som autentiserade användare kan se i utforskaren, Inheritence är disabled & endast korrekt avdelning är tillagd samt "SYSTEM" & "Administrators" under "security" för avdelningens mapp.

### Password Policy
**GPO:n *Password Policy*, länkad till chaslab.local med Link Order 1 så att den vinner över Default Domain Policy där följande är konfigurerat:**
| Inställning | Värde |
|---|---|
| Minimum password length | 14 |
| Maximum password age | 42 dagar |
| Minimum password age | 30 dag |
| Account lockout threshold | 5 försök |
| Complexity requirements | Enabled |
| Account lockout duration | 10 minuter |
| Allow Administrator account lockout | Enabled |
| Reset account lockout counter after | 10 minuter |


## Linux

### Nginx

Nginx används som webbserver på Linux-servern (`Ubuntu-Server`)

### Installation & Tjänstehantering
Nginx installerades via Ubuntus pakethanterare:

```
# Installation av Nginx
sudo apt update
sudo apt install -y nginx

# Starta och aktivera tjänsten vid systemstart
sudo systemctl enable --now nginx
```
### Konfiguration & Webbrotsmapp
* **Huvudkonfiguration:** `etc/nginx/nginx.conf`
* **Server Blocks:** `etc/nginx/sites-available` (Aktiveras via länk i `etc/nginx/sites-enabled`)
* **Webbrotsmapp:** `/srv/boiler-server/html/`
```
server {
    listen 80 default_server
    listen [::]:80 default_server;
    root /srv/boiler-server/html;
    index index.html index.htm index.nginx-debian.html;
    server_name_;
    location / {
        try_files $uri $uri/ =404;
    }
}
```
---

## Samba
Samba installeras på Linux-servern (`Ubuntu-Server`) & används för att tillhandahålla en säker och centraliserad nätverksfildelning mellan Linux-servern och övriga klienter/servrar i företagsnätverket.

### Installation & Tjänstehantering
Samba installerades och aktiverades i systemd:

```
# Installation av Samba
sudo apt update
sudo apt install -y samba

# Starta och aktivera tjänsten
sudo systemctl enable --now smbd
```

**Mappstruktur:** Samtliga delade mappar ligger under `/srv/samba/`

| Mappnamn | Sökväg | Ägare (User:Group) | Beskrivning | Rättigheter | Octal | Motivering (Least Privilege) |
| :--- | :--- | :--- | :--- | :--- | :--- |:--- |
| share | /srv/samba/share | Alla autentiserade användare | Gemensam mapp för hela företaget | `rwxrwsrwt` | `3777` | Alla har tillgång. | 
| ledning | /srv/samba/ledning | root:ledning | Ledningens filer | `rwxrws--T` | `3770`| Endast ledningen har tillgång |
| ekonomi | /srv/samba/ekonomi | root:ekonomi | Ekonomiavdelningens filer | `rwxrws--T` | `3770`|Endast ekonomi har tillgång |
| it | /srv/samba/it | root:it | IT-avdelningens filer | `rwxrws--T` | `3770`| Endast it har tillgång |
| logistik | /srv/samba/logistik | root:logistik | Logistikavdelningens filer | `rwxrws--T` | `3770`| Endast logistik har tillgång |

**Grupper & Rättigheter:**
```
# Skapa katalognätet
sudo mkdir -p /srv/samba/{share,ledning,ekonomi,it,logistik}

# Skapa grupper för avdelningarna
sudo groupadd ledning
sudo groupadd ekonomi
sudo groupadd it
sudo groupadd logistik

# Sätt ägandeskap och rättigheter på mapparna
sudo chown -R root:root /srv/samba/share
sudo chown -R root:ledning /srv/samba/ledning
sudo chown -R root:ekonomi /srv/samba/ekonomi
sudo chown -R root:it /srv/samba/it
sudo chown -R root:logistik /srv/samba/logistik

# Sätt GroupID & Sticky bit (3770) så att nya filer ärver gruppägarskapet & endast root:grupp har tillgång
sudo chmod -R 3770 /srv/samba/ledning
sudo chmod -R 3770 /srv/samba/ekonomi
sudo chmod -R 3770 /srv/samba/it
sudo chmod -R 3770 /srv/samba/logistik
# Mappen share ska alla ha tillgång (3777)
sudo chmod -R 3777 /srv/samba/share
```
**Användare**
| Användare | Avdelning | Grupp | Inloggningsskal |
| :--- | :--- | :--- | :--- |
| `anna` | Ekonomi | `ekonomi` | `/usr/sbin/nologin` |
| `david` | IT | `it` | `/usr/sbin/nologin` |
| `adam` | Ledning | `ledning` | `/usr/sbin/nologin` |
| `harry` | Logistik | `logistik` | `/usr/sbin/nologin` |
| `backupuser` | Backup/Admin | `backupuser` | `/usr/sbin/nologin` |

**Huvudkonfiguration:** `/etc/samba/smb.conf`
```
[global]
server string = Samba file server
workgroup = WORKGROUP
security = user
map to guest = Bad User
name resolve order = bcast host
access based share enum = yes

# =========
# Gemensam
# =========

[share]
comment = Delad mapp för alla
path = /srv/samba/share
create mask = 0664
directory mask = 3777
writable = yes
browsable = yes
guest ok = no

# ===========
# Avdelningar
# ===========

[ledning]
comment = Ledningens filer
path = /srv/samba/ledning
valid users = @ledning
force group = ledning
create mask = 0660
directory mask = 3770
writable = yes
browsable = yes
guest ok = no

[ekonomi]
comment = Ekonomiavdelningens filer
path = /srv/samba/ekonomi
valid users = @ekonomi
force group = ekonomi
create mask = 0660
directory mask = 3770
writable = yes
browsable = yes
guest ok = no

[it]
comment = IT-avdelningens filer
path = /srv/samba/it
valid users = @it
force group = it
create mask = 0660
directory mask = 3770
writable = yes
browsable = yes
guest ok = no

[logistik]
comment = Logistikavdelningens mapp
path = /srv/samba/logistik
valid users = @logistik
force group = logistik
create mask = 0660
directory mask = 3770
writable = yes
browsable = yes
guest ok = no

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
writable = yes
guest ok = no
# För att backup ska kunna ske via VHDX som är default
strict allocate = yes
oplocks = no
level2 oplocks = no
kernel oplocks = no
posix locking = no
```