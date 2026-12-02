# Innehåll: Hårdvara, nätverk, servers, klienter  

## 1. Servermiljö, hårdvara & klienter

|Värdmiljö | Hostname | Roll / Tjänst | OS / Mjukvara | IP-adress / Subnät | Hårdvaruspecifikation / Resurser | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Oracle VirtualBox | `Ubuntu-Server` | Samba, Nginx | Ubuntu Desktop 26.04.1 LTS | `192.168.50.50/24` | 2 kärnor, 4 GB RAM, Defaultpartitionering (40GB VDI) | Aktiv |
| Oracle VirtualBox | `srv_dc01` | Active Directory (AD DS) AD DC, DNS | Windows Server 2025 Standard Evaluation | `192.168.50.100/24` | 2 kärnor, 8 GB RAM, Defaultpartitionering (50GB VDI) + Fildelningsdisk 10GB VDI | Aktiv |
| Oracle VirtualBox | `winklient` | Klientmaskin | Windows 11 Pro 26H2 | `192.168.50.10/24` | 2 kärnor, 8 GB RAM, Defaultpartitionering (80GB VDI) | Aktiv |

`Ubuntu-Server` har utöver huvuddisken `Ubuntu-Server.vdi` även `ubuntu-backup.vdi`(10GB) & `winbackup.vdi`(25GB) anslutna till VM:ens lagringsstyrenhet som agerar backupdiskar.
```
              [ VirtualBox-nät 192.168.50.0/24 ]
                    Gateway 192.168.50.1
                             |
     +-----------------------+-----------------------+
     |                       |                       |
 SRV-DC01              Ubuntu-server          Windows 11-klient
 192.168.50.100        192.168.50.50          192.168.50.51
 AD DS, DNS, GC        Nginx, Samba           Klient
```
## 3. Nätverk

* **VLAN / Subnät:** `192.168.50.0/24` NAT-Nätverk
* **Default Gateway:** `192.168.50.1`
* **DNS-servrar:** `192.168.50.100` (Primary - AD DC), `1.1.1.1` (Secondary)


