# Innehåll: Hårdvara, nätverk, servers, klienter

**Projekt:** Skämt & Sido Transport AB  
**Senast uppdaterad:** 2026-10-28  
**Ansvarig tekniker:** Team byxorna

---

## 1. Servermiljö

|Värdmiljö | Hostname | Roll / Tjänst | OS / Mjukvara | IP-adress / Subnät | Hårdvaruspecifikation / Resurser | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Oracle VirtualBox | `Ubuntu-Server` | Samba, Nginx | Ubuntu Desktop 26.04.1 LTS | `192.168.50.50/24` | 2 kärnor, 4 GB RAM, Standardpartitionering (40GB VDI) | Aktiv |
| Oracle VirtualBox | `srv_dc01` | Active Directory (AD DS), DNS | Windows Server 2025 Standard Evaluation | `192.168.50.100/24` | 2 kärnor, 8 GB RAM, Standardpartitionering (50GB VDI) + Fildelningsdisk 10GB VDI | Aktiv |
| Oracle VirtualBox | `winklient` | Klientmaskin | Windows 11 Pro 26H2 | `192.168.50.10/24` | 2 kärnor, 8 GB RAM, Standardpartitionering (80GB VDI) | Aktiv |

### 1.1 Diskpartitionering

#### Partitionsstruktur Ubuntu* (`/dev/sda` – Totalt 42.95 GB)
| Enhet | Filsystem | Monteringspunkt (Mount) | Storlek | Syfte / Motivering |
| :--- | :--- | :--- | :--- | :--- |
| `/dev/sda1` | VFAT | `/boot/efi` | 1.13 GB | EFI-systempartition för UEFI-boot |
| `/dev/sda2` | Ext4 | `/boot` | 1.00 GB | Boot-filer och Linux-kärnan |
| `/dev/sda3` | Ext4 | `/var` | 10.00 GB | Loggar, tillfälliga filer och databaser (förhindrar att `/` blir full) |
| `/dev/sda4` | Ext4 | `/tmp` | 2.00 GB | Temporära systemfiler (isolerat för säkerhet och stabilitet) |
| `/dev/sda5` | Ext4 | `/` | 28.82 GB | Rot-partition för operativsystemet och övriga filer |

*Windows Server & Windows 11 Pro maskinerna har partitionerats enligt default

---

### 1.2 Nginx

Nginx används som webbserver på Linux-servern (`ubuntu-server`)

---

#### Installation & Tjänstehantering
Nginx installerades via Ubuntus pakethanterare:

```
# Installation av Nginx
sudo apt update
sudo apt install -y nginx

# Starta och aktivera tjänsten vid systemstart
sudo systemctl enable --now nginx
```
#### Konfiguration & Webbrotsmapp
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

### 1.3 Samba
Samba används för att tillhandahålla en säker och centraliserad nätverksfildelning mellan Linux-servern och övriga klienter/servrar i företagsnätverket.

#### Installation & Tjänstehantering
Samba installerades och aktiverades i systemd:

```
# Installation av Samba
sudo apt update
sudo apt install -y samba

# Starta och aktivera tjänsten
sudo systemctl enable --now smbd
```
#### Konfiguration & Mappstruktur
**Huvudkonfiguration:** `/etc/samba/smb.conf`
```
[global]
server string = Samba file server
workgroup = WORKGROUP
security = user
map to guest = Bad User
name resolve order = bcast host

# =========
# Gemensam
# =========

[share]
comment = Delad mapp för alla
path = /srv/samba/share
create mask = 0664
directory mask = 3775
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
create mask = 0664
directory mask = 3775
writable = yes
browsable = yes
guest ok = no

[ekonomi]
comment = Ekonomiavdelningens filer
path = /srv/samba/ekonomi
valid users = @ekonomi
force group = ekonomi
create mask = 0664
directory mask = 3775
writable = yes
browsable = yes
guest ok = no

[it]
comment = IT-avdelningens filer
path = /srv/samba/it
valid users = @it
force group = it
create mask = 0664
directory mask = 3775
writable = yes
browsable = yes
guest ok = no

[logistik]
comment = Logistikavdelningens mapp
path = /srv/samba/logistik
valid users = @logistik
force group = logistik
create mask = 0664
directory mask = 3775
writable = yes
browsable = yes
guest ok = no
```
**Mappstruktur:** Samtliga delade mappar ligger under `/srv/samba/`

| Mappnamn | Sökväg | Behörig grupp (valid users) | Beskrivning |
| :--- | :--- | :--- | :--- |
| share | /srv/samba/share | Alla autentiserade användare | Gemensam mapp för hela företaget |
| ledning | /srv/samba/ledning | @ledning | Ledningens filer |
| ekonomi | /srv/samba/ekonomi | @ekonomi | Ekonomiavdelningens filer |
| it | /srv/samba/it | @it | IT-avdelningens filer |
| logistik | /srv/samba/logistik | @logistik | Logistikavdelningens filer |

**Grupper & Rättigheter:** För att Samba-konfigurationen och force group/valid users ska fungera på filsystemnivå skapades följande grupper och mappbehörigheter i terminalen:
```
# Skapa katalognätet
sudo mkdir -p /srv/samba/{share,ledning,ekonomi,it,logistik}

# Skapa grupper för avdelningarna
sudo groupadd ledning
sudo groupadd ekonomi
sudo groupadd it
sudo groupadd logistik

# Sätt ägandeskap och rättigheter på avdelningsmapparna
sudo chown -R root:ledning /srv/samba/ledning
sudo chown -R root:ekonomi /srv/samba/ekonomi
sudo chown -R root:it /srv/samba/it
sudo chown -R root:logistik /srv/samba/logistik

# Sätt GroupID & Sticky bit (3775) så att nya filer ärver gruppägarskapet
sudo chmod -R 3775 /srv/samba/*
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
---

## 2. Nätverk

* **VLAN / Subnät:** `192.168.50.0/24` NAT-Nätverk
* **Default Gateway:** `192.168.50.1`
* **DNS-servrar:** `192.168.50.100` (Primary - AD DC), `1.1.1.1` (Secondary)