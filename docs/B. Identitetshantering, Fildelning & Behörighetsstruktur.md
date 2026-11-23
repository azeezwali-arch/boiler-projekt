# Identitet och behörighet

### Linux
| Användare | Avdelning | Primärgrupp | Sekundärgrupp | Inloggningsskal | Åtkomst / Behörighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `eko_anna` | Ekonomi | `eko_anna` | `ekonomi` | `/usr/sbin/nologin` | `\\192.168.50.50\Ekonomi` – Läs/Skriv/Exekvering & Traversing (SetGID `2770` / `rwxrws---`) |
| `it_david` | IT | `it_david` | `it` | `/usr/sbin/nologin` | `\\192.168.50.50\IT` – Läs/Skriv/Exekvering & Traversing (SetGID `2770` / `rwxrws---`) |
| `ledning_adam` | Ledning | `ledning_adam` | `ledning` | `/usr/sbin/nologin` | `\\192.168.50.50\Ledning` – Läs/Skriv/Exekvering & Traversing (SetGID `2770` / `rwxrws---`) |
| `log_harry` | Logistik | `log_harry` | `logistik` | `/usr/sbin/nologin` | `\\192.168.50.50\Logistik` – Läs/Skriv/Exekvering & Traversing (SetGID `2770` / `rwxrws---`) |
| `backupuser` | Backup/Admin | `backupuser` | - | `/usr/sbin/nologin` | `\\192.168.50.50\backups` – Läs/Skriv/Exekvering & Traversing (SetGID `2770` / `rwxrws---`) |

- Behörigheten `2770` (SetGID) används så att respektive avdelningsgrupp kan samarbeta och redigera gemensamma filer i mappen. För delade mappar där användare inte ska kunna radera varandras filer kan `3770` (SetGID + Sticky Bit) användas, medans privata hemkataloger normalt sätts till `700` om så önskas.

---

### Windows / AD-konton
| Namn | Användare (`@chaslab.local`) | Avdelning | Grupp | Behörighet / Mappar |
| :--- | :--- | :--- | :--- | :--- |
| Anna Testsson | `anna.testsson` | Ekonomi | `ekonomi` & `DL_shares-ekonomi` | `ekonomi` & `Gemensam` |
| David Göransson | `david.goransson` | IT | `it` & `DL_shares-it` | `it` & `Gemensam` |
| Adam Svensson | `adam.svensson` | Ledning | `ledning` & `DL_shares-ledning` | `ledning` & `Gemensam` |
| Harry Jobbig | `harry.jobbig` | Logistik | `logistik` & `DL_shares-logistik` | `logistik` & `Gemensam` |
| Administrator | `Administrator` *(Lokalt konto)* | Administrator | `Administrators` | Fullständig åtkomst (`*`) |
| backupuser | `backupuser` *(Lokalt konto)* | Backup/Admin | `Administrators` & `Backup Operators` | Fullständig åtkomst (`*`) |

---

# Fildelning och sökvägar

### Linux / SMB
| Namn | UNC (Windows) | URI (Linux/macOS) | Lokal sökväg |
| :--- | :--- | :--- | :--- |
| Ekonomi | `\\192.168.50.50\Ekonomi` | `smb://192.168.50.50/ekonomi` | `/srv/samba/ekonomi` |
| IT | `\\192.168.50.50\IT` | `smb://192.168.50.50/it` | `/srv/samba/it` |
| Ledning | `\\192.168.50.50\Ledning` | `smb://192.168.50.50/ledning` | `/srv/samba/ledning` |
| Logistik | `\\192.168.50.50\Logistik` | `smb://192.168.50.50/logistik` | `/srv/samba/logistik` |
| Backups | `\\192.168.50.50\backups` | `smb://192.168.50.50/backups` | `/srv/samba/backups` |

---

### Windows Server
Via Windows Server DNS kan utdelningarna nås antingen via `\\SRV-DC01.chaslab.local\Shares` eller direkt via IP-adressen `\\192.168.50.100\Shares`. Mappen `Gemensam` (`\\192.168.50.100\Shares\Gemensam`) är tilldelad till samtliga AD-konton (`Authenticated Users`).

| UNC-sökväg | Lokal sökväg | Grupp | Tillgång till mappar | Enhetsbokstav (GPO) |
| :--- | :--- | :--- | :--- | :--- |
| `\\192.168.50.100\Shares\ekonomi` | `D:\Shares\ekonomi` | `G_ekonomi` | `ekonomi` & `Gemensam` | `S:` |
| `\\192.168.50.100\Shares\it` | `D:\Shares\it` | `G_it` | `it` & `Gemensam` | `S:` |
| `\\192.168.50.100\Shares\ledning` | `D:\Shares\ledning` | `G_ledning` | `ledning` & `Gemensam` | `S:` |
| `\\192.168.50.100\Shares\logistik` | `D:\Shares\logistik` | `G_logistik` | `logistik` & `Gemensam` | `S:` |