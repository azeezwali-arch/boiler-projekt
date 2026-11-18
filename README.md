# Driftdokumentation – Skämt & Sido Transport AB

**Teknisk driftdokumentation och systemöversikt**
## Nätverks- och Serveröversikt

| Server / Hostname | Operativsystem | IP-adress | Roll & Tjänster |
| :--- | :--- | :--- | :--- |
| **`ubuntu-lab`** | Ubuntu Desktop 26.04.1 | `192.168.50.50/24` | Webbserver (NGINX) & Fildelning (Samba) |
| **`SRV-DC01`** | Windows Server 2025 (GUI) | `192.168.50.100/24` | Active Directory (`chaslab.local`), DNS, GPO & Backup |
| *Default Gateway* | VMware NAT (`VMnet8`) | `192.168.50.2` | Router / Internetåtkomst för `192.168.50.0/24` |

---

## Innehållsförteckning (Dokumentation)

- **[A. Serverinstallation & Systemkonfiguration](./docs/A.%20Serverinstallation%20&%20Systemkonfiguration.md)**  
  Installation av Ubuntu (Autoinstall/VHD), NGINX, Samba, Netplan samt uppsättning av Windows Server 2025, AD DS och GPO-mappning av nätverksenhet (`S:`).
- **[B. Identitetshantering, Fildelning & Behörighetsstruktur](./docs/B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md)**  
  Användarkonton, grupper (AGDLP), SetGID-rättigheter (`2770`) och sökvägar enligt *Least Privilege*.
- **[C. Serverhärdning (Hardening) & Säkerhetsåtgärder](./docs/C.%20Serverhärdning%20(Hardening)%20&%20Säkerhetsåtgärder.md)**  
  Brandvägg (UFW), SSH-härdning, Lynis/Fail2Ban/AIDE, inaktivering av SMBv1/NTLMv1 samt lösenords- och kontopolicyer (GPO/FGPP).
- **[D. Backup & Katastrofåterställning](./docs/D.%20Backup%20&%20Katastrofåterställning%20(Disaster%20Recovery).md)**  
  Backup- och återställningsrutiner med `tar`, SHA-256-kontrollsummor samt Windows Server Backup (WSB) mot Samba.
- **[E. Tillämpning av AI-verktyg](./docs/E.%20Tillämpning%20av%20AI-verktyg.md)**  
  Felsökningslogg, verifieringsmetodik, datasekretess och identifierade avvikelser vid användning av generativ AI.
- **[F. Felsökning & Avvikelser](./docs/F.%20Felsökning%20&%20Avvikelser.md)**
  Detaljerade felsökningar och verifieringar. Tagen och konsoliderat från Dokumentation A - E.

---

## Övriga filer i mappen
- **`CHANGELOG.md`** – Ändringslogg för projektets uppdateringar och korrigeringar.
- **`img/`** – Skärmdumpar som verifierar konfigurationer i Windows Server 2025.
- **`joakim/`** – Konfigurationsfiler för automatiserad Ubuntu-installation (`autoinstall.yaml`, `cidata/`) och webbsida (`projekt/index.html`).