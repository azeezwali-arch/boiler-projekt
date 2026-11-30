# D. Backup & Katastrofåterställning

## Syfte

* Skämt & Sido Transport AB:s företagsfiler på domänkontrollanten ska säkerhetskopieras automatiskt, förvaras på en separat server och kunna återställas enligt en fast rutin.
* Backupen tas med Windows Server Backup (WBS) på `SRV-DC01` och skickas via Samba till en separat backup-disk på Ubuntu-servern.

## Översikt

```
SRV-DC01 (192.168.50.100)                    Ubuntu-server (192.168.50.50)
Windows Server Backup                         Samba-delning [backup]
C:\shares  ── SMB 445, konto svc_backup ──>   /mnt/backup/windows
dagligen 21:00                                (egen disk /dev/sdb1, 40 GB)
```

| Del | Värde |
|---|---|
| Vad säkerhetskopieras | `C:\shares` (Ekonomi, IT, Ledning, Logistik) |
| Verktyg | Windows Server Backup |
| Mål | `\\192.168.50.50\backup` |
| Schema | Dagligen kl 21:00 |
| Konto | `svc_backup` (finns både i AD och i Samba, samma lösenord) |
| Lagring | Separat virtuell disk på Ubuntu, monterad på `/mnt/backup` |

## Backup-disk på Ubuntu

* En ny virtuell disk (40 GB, VDI, dynamiskt allokerad) kopplades till Ubuntu-VM:en.
* Disken partitionerades med `fdisk`, formaterades med `mkfs.ext4 -L BACKUP /dev/sdb1` och monterades på `/mnt/backup`.
* Disken monteras automatiskt vid uppstart via `/etc/fstab`, med UUID i stället för `/dev/sdb1` eftersom enhetsnamn kan ändras:

```
UUID=83de3abb-5620-4399-8b97-82864082e0b0 /mnt/backup ext4 defaults,nofail 0 2
```

* `nofail` gör att servern startar även om backup-disken saknas.
* En kopia av fstab sparades innan ändringen (`/etc/fstab.bak`). Raden verifierades med `findmnt --verify` och `mount -a`.

## Samba-delning för backup

```ini
[backup]
   path = /mnt/backup/windows
   valid users = svc_backup
   read only = no
   browseable = no
   create mask = 0600
   directory mask = 0700
```

* Mappen `/mnt/backup/windows` ägs av `svc_backup` med rättigheter `700`. Bara backupkontot kommer åt den, inte ens vanliga administratörer utan `sudo`.
* `browseable = no` gör att delningen inte syns när någon listar serverns delningar.
* Linux-kontot `svc_backup` har ingen hemkatalog och skalet `/usr/sbin/nologin`.
* Anledningen till den hårda åtkomstkontrollen: en backup av en domänkontrollant kan innehålla AD-databasen med lösenords-hashar. Den som kommer åt backupen kan i värsta fall ta över domänen.

## Tjänstekonto i Active Directory

* Schemalagd backup kräver att Windows känner till kontot som kör uppgiften. Därför skapades `svc_backup` även i AD, med samma lösenord som Samba-kontot.
* Placering: `OU=Tjanstekonton,OU=SkamtSido,DC=chaslab,DC=local`.
* Inställningar: *Password never expires* och *User cannot change password*, så att backupen inte slutar fungera när ett lösenord går ut.
* Medlem i **Backup Operators**, inte Domain Admins (Least Privilege). Backup Operators är ändå en känslig grupp på en DC och kräver ett långt, unikt lösenord.
* I en produktionsmiljö rekommenderas ett gMSA (group Managed Service Account), där Windows byter lösenordet automatiskt.

## Backupschema

* Skapat i `wbadmin.msc` → *Backup Schedule* → Custom → `C:\shares` → *Once a day 21:00* → *Shared network folder*.
* Verifierat med `Get-WBPolicy`:

| Inställning | Värde |
|---|---|
| Schedule | 21:00 |
| BackupTargets | `\\192.168.50.50\backup` |
| FilesSpecsToBackup | `C:\shares\*` |
| SystemState | False |
| VssBackupOptions | VssCopyBackup |

* Varje körning syns under *Messages* i Windows Server Backup och med `wbadmin get versions -backupTarget:\\192.168.50.50\backup`.
* Backupen körs bara om båda servrarna är igång vid 21:00.

## Kända begränsningar

* **Bara en version sparas.** Windows Server Backup skriver över föregående backup när målet är en nätverksmapp. En fil som raderades för en vecka sedan kan därför inte återställas.
  Rekommendation: rotera eller kopiera backupen på Ubuntu (t.ex. med ett `cron`-skript) och följa 3-2-1-regeln: 3 kopior, 2 olika medier, 1 utanför huset.
* **System State ingår inte.** En backup med System State (AD, SYSVOL, registret) hängde sig vid filskanningen. VSS fungerade (alla skrivare `No error`), och en backup med bara `C:\shares` fungerade, så felet ligger i System State-delen. Rekommendation: separat System State-backup till en lokal disk på DC:n.
* **Trafiken är inte krypterad.** Samba signerar trafiken (AES-128-GMAC) men krypterar den inte. Rekommendation: `smb encrypt = required` på delningen.
* **Gråmarkerade val i WBS.** *Do not inherit* gick inte att välja i schemaguiden, och *Original location* gick inte att välja vid återställning. Åtkomsten styrs i stället av Samba och Linux-rättigheterna, och återställning görs till samma mapp via *Another location*.

## Verifierad återställning

Test genomfört 2026-11-22:

1. Testfil skapad: `C:\shares\Ekonomi\faktura-test.txt` (130 byte).
2. Ny backup körd så att filen kom med.
3. Före-bevis med `Get-FileHash` och `icacls`.
4. Filen raderades med `Remove-Item` för att simulera en olycka.
5. Återställd via `wbadmin.msc` → *Recover* → senaste backupen → *Files and folders* → *Another location* `C:\shares\Ekonomi`, med *Restore access control list* ikryssat.
6. Efter-bevis:

| Kontroll | Resultat |
|---|---|
| Filen finns | ✅ `faktura-test.txt`, 130 byte |
| Tidsstämpel | ✅ 2:12 PM, originalets tid och inte återställningens, alltså backupkopian |
| SHA256 efter återställning | `B6E1E05C15338C9BD8B8488461B73C16FB77322EED594C3A2E8927FA4771B206` |
| SHA256 före radering | `B6E1E05C15338C9BD8B8488461B73C16FB77322EED594C3A2E8927FA4771B206`|
| Behörigheter | ✅ `DL_Ekonomi_Modify:(M)`, Administrators och SYSTEM, samma som innan |

* Första testfilen (`test-erik.txt.txt`) var tom. En tom fil har alltid samma hash, så den kunde inte bevisa att rätt fil återställdes. Därför gjordes testet om med en fil med innehåll.

## Rutin för backup och återställning

### Ansvar

* **IT-avdelningen** ansvarar för att backupen körs, kontrolleras och att återställning testas.

### Löpande kontroll

| Hur ofta | Vad |
|---|---|
| Dagligen | Backupen körs automatiskt kl 21:00 |
| Varje vecka | Kontrollera att senaste körningen lyckades: *Messages* i `wbadmin.msc` eller `wbadmin get versions` |
| Varje månad | Återställningstest av en testfil, jämför hash och behörigheter |
| Vid ändring | Uppdatera denna dokumentation i GitHub |

### Återställa en fil

1. Logga in på `SRV-DC01` som administratör och öppna `wbadmin.msc`.
2. Välj *Recover* → *A backup stored on another location* → *Remote shared folder* → `\\192.168.50.50\backup`.
3. Välj senaste backupen → *Files and folders* → markera filen.
4. Välj *Another location* → originalmappen, och kryssa i *Restore access control list*.
5. Kontrollera filen med `Get-FileHash` och `icacls`.

### Dokumentation

* Rutinen och konfigurationen finns i projektets GitHub-repo, `docs/D-backup-katastrofaterstallning.md`.

## Strömavbrott (oplanerat DR-test)

* 2026-11-22 tog Macens batteri slut medan båda servrarna körde. VirtualBox kunde inte läsa in det sparade tillståndet (*Aborted (Saved)*).
* Åtgärd: sparat tillstånd kastades (*Discard*) och servrarna startades som efter ett strömavbrott.
* Kontroller efter start:

| Kontroll | Resultat |
|---|---|
| `dpkg --configure -a` | Inga avbrutna paketinstallationer |
| `df -h /mnt/backup` | Backup-disken monterades automatiskt, backupen fanns kvar |
| `systemctl is-active` | ssh, nginx, ufw och fail2ban aktiva |
| Härdningsfiler | Alla SSH-inställningar och modulspärrar fanns kvar |

* Lärdom: det som skrivits till disk överlevde, det som bara fanns i minnet förlorades. Att återställa från en äldre snapshot hade fungerat men gett förlorat arbete (RPO, Recovery Point Objective).

## Snapshots i VirtualBox

| VM | Snapshot |
|---|---|
| SRV-DC01 | `DC-fungerande-ADDS` |
| SRV-DC01 | `lagt till gpo och Least Privilege` |
| ubuntu1 | `hardening klar` |

* Snapshots är återställningspunkter för labbmiljön, inte en riktig backup. En DC ska inte återställas från snapshot i en miljö med flera DC:er, eftersom det kan ge osynkad AD-databas (USN rollback).

## Felsökning

* Under arbetet uppstod bland annat fel med Samba-sökväg, schemakonto, filnamn med dold filändelse och en backup som hängde sig.
* Jag använde Claude AI som stöd för att analysera felmeddelanden och skärmbilder och ta fram lösningar. Alla lösningar verifierades i labbmiljön.
