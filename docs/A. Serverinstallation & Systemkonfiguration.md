# Innehåll: Hårdvara, nätverk, servers, klienter

**Projekt:** Skämt & Sido Transport AB  
**Senast uppdaterad:** YYYY-MM-DD  
**Ansvarig tekniker:** [Namn / Student / Grupp]

---

## 1. Servermiljö

|Värdmiljö | Hostname | Roll / Tjänst | OS / Mjukvara | IP-adress / Subnät | Hårdvaruspecifikation / Resurser | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Oracle VirtualBox | `ubuntu-server` | Samba, Nginx | Ubuntu Desktop 26.04.1 LTS | `192.168.50.50/24` | 2 kärnor, 4 GB RAM, Standardpartitionering (40GB VDI) | Aktiv |
| Oracle VirtualBox | `Windows Server` | Active Directory (AD DS), DNS & DHCP | Windows Server 2022 Datacenter | `192.168.50.51/24` | 2 kärnor, 8 GB RAM, Standardpartitionering (40GB VDI) | Aktiv |

### 1.1 Diskpartitionering

#### Partitionsstruktur (`/dev/sda` – Totalt 42.95 GB)
| Enhet | Filsystem | Monteringspunkt (Mount) | Storlek | Syfte / Motivering |
| :--- | :--- | :--- | :--- | :--- |
| `/dev/sda1` | VFAT | `/boot/efi` | 1.13 GB | EFI-systempartition för UEFI-boot |
| `/dev/sda2` | Ext4 | `/boot` | 1.00 GB | Boot-filer och Linux-kärnan |
| `/dev/sda3` | Ext4 | `/var` | 10.00 GB | Loggar, tillfälliga filer och databaser (förhindrar att `/` blir full) |
| `/dev/sda4` | Ext4 | `/tmp` | 2.00 GB | Temporära systemfiler (isolerat för säkerhet och stabilitet) |
| `/dev/sda5` | Ext4 | `/` | 28.82 GB | Rot-partition för operativsystemet och övriga filer |

---

### 1.2 Nginx uppsättning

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

## 2. Nätverk & Topologi

* **VLAN / Subnät:** `192.168.50.0/24` NAT-Nätverk (Produktionsservrar)
* **Default Gateway:** `192.168.50.1`
* **DNS-servrar:** `192.168.50.51` (Primary - AD DC), `1.1.1.1` (Secondary)