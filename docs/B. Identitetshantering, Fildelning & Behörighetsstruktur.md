# Identitet och behörighet
### Linux
| Användare | Avdelning | Primärgrupp | Sekundärgrupp | Inloggningsskal | Åtkomst/Behörighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `eko_anna` | Ekonomi | `eko_anna` | `ekonomi` | `/usr/sbin/nologin` | `\\192.168.50.50\Ekonomi` Läs/Skriv/Exekvering & Traversing (Sticky bit)(3770 <--> rwxrwx---T) |
| `it_david` | IT | `it_david` | `it` | `/usr/sbin/nologin` | `\\192.168.50.50\it` Läs/Skriv/Exekvering & Traversing (Sticky bit) (3770 <--> rwxrwx---T) |
| `ledning_adam` | Ledning | `ledning_adam` | `ledning` | `/usr/sbin/nologin` | `\\192.168.50.50\Ledning` Läs/Skriv/Exekvering & Traversing (Sticky bit) (3770 <--> rwxrwx---T) |
| `log_harry` | Logistik | `log_harry` | `logistik` | `/usr/sbin/nologin` | `\\192.168.50.50\Logistik` Läs/Skriv/Exekvering & Traversing (Sticky bit) (3770 <--> rwxrwx---T) |
| `backupuser` | Backup/Admin | `backupuser` | - | - | `\\192.168.50.50\backups` Läs/Skriv/Exekvering & Traversing (SETGID) (2770) <--> (rwxrws---) |
---
### Windows/AD-konton
| Namn | Användare(@chaslab.local) | Avdelning | Grupp | Behörighet/Mappar |
| :--- | :--- | :--- | :--- | :--- |
| Anna Testsson | `anna.testsson` | Ekonomi | `ekonomi & DL_ekonomi` | `ekonomi` & `Gemensam` |
| David Göransson | `david.goransson` | IT | `it` | `it` & `Gemensam` |
| Adam Svensson | `adam.svensson` | Ledning | `ledning & DL_ledning` | `ledning` & `Genmensam` |
| Harry Jobbig | `harry.jobbig` | Logistik | `logistik & DL_logistik` | `logistik` & `Gemensam` |
| Administrator | `Administrator (Lokal konto)` | Administrator | `administrator` | `*` |
| backupuser | `backupuser (Lokal konto)` | Administrator | `administrator` & `Backup operator` | `*` |
---
# Fildelning och sökvägar
### Linux/SMB
Namn| UNC (Windows) | URI (Linux/MacOS) | Local/Mount |
|:--- | :--- | :--- | :--- |
| Ekonomi | `\\192.168.50.50\Ekonomi` | `smb://192.168.50.50/ekonomi` | `/srv/samba/ekonomi` |
| it | `\\192.168.50.50\it` | `smb://192.168.50.50/it` | `/srv/samba/it` |
| Ledning | `\\192.168.50.50\ledning` | `smb://192.168.50.50/ledning` | `/srv/samba/ledning` |
| Logistik | `\\192.168.50.50\logistik`| `smb://192.168.50.50/logistik` |  `/srv/samba/logistik` |
| Backups | `\\192.168.50.50\backups` | `smb://192.168.50.50/backups` | `/srv/samba/backups` |
---
### Windows Server
OBS! Om man kör via Windows server DNS så kan man antingen gå till `SRV-DC01.chaslab.local` eller bara `chaslab.local`. Men alla pekar mot `\\192.168.50.100` på ett eller annat sätt! `Gemensam` mappen är tilldelad till alla AD-konton!`\\192.168.50.100\Shares\Gemensam`.

| Sökväg | Lokal sökväg | Grupp/Användare | Tillgångar | Enhets-sökväg |
|:--- | :--- | :--- | :--- | :--- | 
| \\192.168.50.100\ekonomi | D:/Shares/ekonomi | `G_ekonomi` | `ekonomi` & `Gemensam` | `S:` |
| \\192.168.50.100\it | D:/Shares/it | `G_it` | `it & Gemensam` | `S:`|
| ------\ledning | ------/ledning | `G_ledning` | ------------ | `S:` |
| ------\logistik | ------/logistik | `G_logistik` | ------------ | `S:` |
---