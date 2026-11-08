# Innehåll: Identitetshantering, Fildelning & Behörighet
**Projekt:** Skämt & Sido Transport AB  
**Målmiljö:** Windows Server AD DS (`SRV-01-DC`) & Linux Samba (`Ubuntu-Server`)  
**Senast uppdaterad:** 2026-11-08  

## 1. Active Directory-struktur (Windows Server / Central Identitet)

### Organizational Units (OU)
För att spegla företagets organisation har följande OU-struktur skapats i Active Directory (`chaslab.local`):
* `FQDN chaslab.local`
  * `OU=Skamtsido`
    * `OU=Jonkoping`
      * `OU=Ekonomi`
      * `OU=IT`
      * `OU=Ledning`
      * `OU=Logistik`

### Säkerhetsgrupper (Security Groups)
**Global security groups**
* `G_Ekonomi`: Medlemmar i företagsledningen.
* `G_IT`: Medlemmar i företagsledningen.
* `G_Ledning`: Medlemmar i företagsledningen.
* `G_Logistik`: Medlemmar i företagsledningen.  

**Domain local security groups**
* `DL_Mapp_Ekonomi_RW`
* `DL_Mapp_IT_RW`
* `DL_Mapp_Ledning_RW`
* `DL_Mapp_Logistik_RW`

### Group Policy Objects (GPO)
* `GPO_Share_Drive` - applicerad på OU:n `Jonkoping` för fildelning

### Password Policy
* 

## 2. Nginx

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

## 3. Samba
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
# För mappen share ska alla ha tillgång (3777)
sudo chmod -R 3777 /srv/samba/share
```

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
```

**Brandväggsöppning:** För att Sambas trafik ska tillåtas behöver den öppnas i brandväggen:
```
sudo ufw allow Samba
sudo ufw reload
```

**Verifiering & Validering:**
```
# Kontrollera syntax i smb.conf
testparm

# Kontrollera aktiva uppkopplingar
sudo smbstatus
```