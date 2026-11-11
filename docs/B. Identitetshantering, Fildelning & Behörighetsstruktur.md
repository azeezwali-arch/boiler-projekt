# Identitet och behörighet
### Linux
| Användare | Avdelning | Primärgrupp | Sekundärgrupp | Inloggningsskal | Åtkomst/Behörighet |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `eko_anna` | Ekonomi | `eko_anna` | `ekonomi` | `/usr/sbin/nologin` | `\\192.168.50.50\Ekonomi` Läs/Skriv/Exekvering & Traversing (Sticky bit)(3770 <--> rwxrwx---T) |
| `it_david` | IT | `it_david` | `it` | `/usr/sbin/nologin` | `\\192.168.50.50\it` Läs/Skriv/Exekvering & Traversing (Sticky bit) (3770 <--> rwxrwx---T) |
| `ledning_adam` | Ledning | `ledning_adam` | `ledning` | `/usr/sbin/nologin` | `\\192.168.50.50\Ledning` Läs/Skriv/Exekvering & Traversing (Sticky bit) (3770 <--> rwxrwx---T) |
| `log_harry` | Logistik | `log_harry` | `logistik` | `/usr/sbin/nologin` | `\\192.168.50.50\Logistik` Läs/Skriv/Exekvering & Traversing (Sticky bit) (3770 <--> rwxrwx---T) |
### Windows/AD-konton
| Namn | Användare(@chaslab.local) | Avdelning | Grupp | Behörighet |
| :--- | :--- | :--- | :--- | :--- |
| Anna Testsson | `anna.testsson` | Ekonomi | `ekonomi` |
| David Göransson | `david.goransson` | IT | `it` |
| Adam Svensson | `adam.svensson` | Ledning | `ledning` |
| Harry Jobbig | `harry.jobbig` | Logistik | `logistik` |
# Fildelning och sökvägar
### Linux/SMB
Namn| UNC (Windows) | URI (Linux/MacOS) | Local/Mount |
|:--- | :--- | :--- | :--- |
| Ekonomi | `\\192.168.50.50\Ekonomi` | `smb://192.168.50.50/ekonomi` | `/srv/samba/ekonomi` |
| it | `\\192.168.50.50\it` | `smb://192.168.50.50/it` | `/srv/samba/it` |
| Ledning | `\\192.168.50.50\ledning` | `smb://192.168.50.50/ledning` | `/srv/samba/ledning` |
| Logistik | `\\192.168.50.50\logistik`| `smb://192.168.50.50/logistik` |  `/srv/samba/logistik` |
### Windows

Notis! Lägg strukturen här!