# Changelog

Alla större ändringar, konfigurationer och uppdateringar i driftdokumentationen för **Skämt & Sido Transport AB** dokumenteras kronologiskt i denna fil.

## [2026-11-18]
### Added
- Färdigställt dokumentationen kring AI-användning, datasekretess och reflektioner i `E. Tillämpning av AI-verktyg.md`.
- Skapat och fyllt i `README.md` med serveröversikt, IP-plan (`192.168.50.0/24`) och länkar till dokument A–E.
- Integrerat verifierande skärmdumpar från Windows Server 2025 (AD-struktur, GPO-mappning av `S:`, lösenordspolicyer och WSB-återställning) i dokument A, C och D.
- Skapat och fixat skripts-mapp med skripts.
- Skapat F. Felsökning & Avvikelser.md om man vill kolla närmre på felsökningarna!

### Fixed
- Korrigerat YAML-indentering i Netplan (`/etc/netplan/00-installer-config.yaml`) samt UFW- och `tar`-kommandon i dokument A och D.
- Justerat relativa bildsökvägar (`../img/`) och rättighetsnotation (`rwxrws---` för SetGID `2770`) i dokument B.
- Rensat stavfel och överflödig text genomgående i dokument A–E.
- Städat lite extra
- README.md har fått en till dokumentation (F. Felsökning & Avvikelser.md)
---

## [2026-11-16]
### Added
- Dokumenterat AI-felsökningslogg i `E. Tillämpning av AI-verktyg.md`:
  - Felsökning av `ssh.socket` och `ssh.service` i Ubuntu 26.04.1.
  - Kontrolltest av SFTP `ChrootDirectory` (`root:root` och `chmod 755` på `/var/sftp/sftpuser`).
  - Felsökning av YAML-indentering i Netplan samt säker aktivering med `sudo netplan try`.
  - Skapat Bash-skriptet `check_failed_logins.sh` för filtrering av misslyckade SSH-inloggningar via `sudo journalctl -t sshd` och `awk`[cite: 1].

### Changed
- Omstrukturerat och formaterat `E. Tillämpning av AI-verktyg.md` enligt kursens dokumentationsmall.

### Removed
- Rensat bort temporära exempelfiler och testdata från repot.

---

## [2026-11-11]
### Added
- **Windows Server 2025 – Policyer & Behörigheter (Dokument A, B & C):**
  - Konfigurerat automatisk mappning av nätverksenheten `S:` (`\\192.168.50.100\Shares`) via `GPO_Shares_Drive` för `Authenticated Users`.
  - Skärpt *Default Domain Policy* (lösenordskomplexitet och *Account Lockout*) samt skapat *Fine-Grained Password Policy* (FGPP) via ADAC för administratörskonton.
  - Inaktiverat SMBv1 (`Set-SmbServerConfiguration`) och tvingat NTLMv2 via Group Policy.
- **Backup & Katastrofåterställning (Dokument D):**
  - Konfigurerat backup-kontot `backupuser` med behörigheter (`Administrators` & `Backup Operators`) och sparat inloggning via `cmdkey`.
  - Genomfört och verifierat säkerhetskopiering och återställning (*Recover*) med Windows Server Backup (WSB) mot Samba-utdelningen `\\192.168.50.50\backups` samt kontrollerat filintegritet med `Get-FileHash`.

### Changed
- Uppdaterat dokumentations- och mappstruktur för tydligare översikt.

---

## [2026-11-09]
### Added
- **Linux Backup & Integritet (Dokument D):**
  - Genomfört och dokumenterat test av arkivering och återställning med `tar -cvzf` / `tar -xvzf` samt verifiering av filintegritet med `sha256sum`.

---

## [2026-11-08]
### Added
- Laddat upp verifierande skärmdumpar för Active Directory, GPO, FGPP och Windows Server Backup till `img/`.

### Fixed
- Rättat mindre formaterings- och skrivfel i dokumentationen.

---

## [2026-10-28]
### Added
- **Windows Server 2025 & Active Directory (Dokument A & B):**
  - Dokumenterat uppsättning av domänkontrollanten `SRV-DC01` (`192.168.50.100`) för domänen `chaslab.local` med AD DS, DNS och File Services.
  - Skapat OU-struktur, användarkonton (`anna.testsson`, `david.goransson`, `adam.svensson`, `harry.jobbig`) och AGDLP-grupper (`DL_shares-*`) för delade mappar på `D:\Shares`.

---

## [2026-10-27]
### Added
- **Linux Serverhärdning (Dokument C):**
  - Konfigurerat brandväggen UFW med *Default Deny* för inkommande trafik och öppnat portar för `Nginx Full`, `OpenSSH`, `Samba` och `Wsdd`.
  - Härdat SSH (`/etc/ssh/sshd_config` med `PermitRootLogin no` och `MaxAuthTries 3`) samt filrättigheter på `~/.ssh` och `/etc/shadow`.
  - Kört säkerhetsgranskning med **Lynis** och kompletterat med **Fail2Ban**, **AIDE** samt automatiska säkerhetsuppdateringar (`unattended-upgrades`).

### Changed
- Separerat härdningsåtgärder till `C. Serverhärdning (Hardening) & Säkerhetsåtgärder.md`.

---

## [2026-10-21]
### Changed
- **Identitet & Fildelning i Linux (Dokument B):**
  - Dokumenterat Linux-tjänstekonton (`eko_anna`, `it_david`, `ledning_adam`, `log_harry`) med `/usr/sbin/nologin` och sekundära avdelningsgrupper.
  - Specificerat SetGID-rättigheter (`2770` / `rwxrws---`) och UNC/URI-sökvägar för Samba-utdelningarna.
  - Genomfört omfattande omstrukturering av dokumentationsfilerna.

---

## [2026-10-15]
### Added
- **Grundinstallation & Tjänster i Linux (Dokument A & C):**
  - Dokumenterat automatiserad installation av Ubuntu Desktop 26.04.1 (`ubuntu-lab`) via `autoinstall.yaml` och VHD i VMware.
  - Konfigurerat statisk IP (`192.168.50.50/24`) via Netplan och kopplat bort `NetworkManager` från gränssnitt `ens33`[cite: 1].
  - Installerat och konfigurerat webbservern NGINX (`/projekt`) samt skapat Samba-kataloger under `/srv/samba/{ledning,ekonomi,it,logistik}`.
  - Stoppat och maskerat Ubuntus telemetritjänst (`ubuntu-insights-collect`).
  - Upprättat initial mappstruktur och ändringslogg (`CHANGELOG.md`).