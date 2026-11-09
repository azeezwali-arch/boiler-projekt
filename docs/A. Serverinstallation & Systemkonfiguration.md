# Innehåll: Hårdvara, nätverk, servers, klienter

**Projekt:** Skämt & Sido Transport AB  
**Senast uppdaterad:** 2026-10-28  
**Ansvarig tekniker:** Team byxorna

---

## 1. Servermiljö, hårdvara & klienter

|Värdmiljö | Hostname | Roll / Tjänst | OS / Mjukvara | IP-adress / Subnät | Hårdvaruspecifikation / Resurser | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Oracle VirtualBox | `Ubuntu-Server` | Samba, Nginx | Ubuntu Desktop 26.04.1 LTS | `192.168.50.50/24` | 2 kärnor, 4 GB RAM, Standardpartitionering (40GB VDI) | Aktiv |
| Oracle VirtualBox | `srv_dc01` | Active Directory (AD DS) AD DC, DNS | Windows Server 2025 Standard Evaluation | `192.168.50.100/24` | 2 kärnor, 8 GB RAM, Standardpartitionering (50GB VDI) + Fildelningsdisk 10GB VDI | Aktiv |
| Oracle VirtualBox | `winklient` | Klientmaskin | Windows 11 Pro 26H2 | `192.168.50.10/24` | 2 kärnor, 8 GB RAM, Standardpartitionering (80GB VDI) | Aktiv |

### 2. Diskpartitionering

#### Partitionsstruktur Ubuntu* (`/dev/sda` – Totalt 42.95 GB)
| Enhet | Filsystem | Monteringspunkt (Mount) | Storlek | Syfte / Motivering |
| :--- | :--- | :--- | :--- | :--- |
| `/dev/sda1` | VFAT | `/boot/efi` | 1.13 GB | EFI-systempartition för UEFI-boot |
| `/dev/sda2` | Ext4 | `/boot` | 1.00 GB | Boot-filer och Linux-kärnan |
| `/dev/sda3` | Ext4 | `/var` | 10.00 GB | Loggar, tillfälliga filer och databaser (förhindrar att `/` blir full) |
| `/dev/sda4` | Ext4 | `/tmp` | 2.00 GB | Temporära systemfiler (isolerat för säkerhet och stabilitet) |
| `/dev/sda5` | Ext4 | `/` | 28.82 GB | Rot-partition för operativsystemet och övriga filer |

*Windows Server & Windows 11 Pro maskinerna har partitionerats enligt default

## 3. Nätverk

* **VLAN / Subnät:** `192.168.50.0/24` NAT-Nätverk
* **Default Gateway:** `192.168.50.1`
* **DNS-servrar:** `192.168.50.100` (Primary - AD DC), `1.1.1.1` (Secondary)


