# Serverinstallation & Systemkonfiguration

## Summering

### Installation och Konfiguration

- **Virtuell hårdvara:** Körs i VMware Workstation/VirtualBox med virtuella nätverkskort för NAT (internetåtkomst och pakethantering).
- **Partitionering:** Automatisk standardlayout baserad på LVM via Subiquity (`storage: layout: name: lvm`), vilket skapar standardpartitioner för `/boot` och en LVM-volymgrupp för roten (`/`).
- **Systemidentitet:** Hostname `ubuntu-lab`, primär administratörsanvändare `auto`, språk `en_US.UTF-8`, svensk tangentbordslayout (`se`) och tidszon `Europe/Stockholm`.
- **Autoinstall via VHD:** Konfigurationsfilen `autoinstall.yaml` lades in på en virtuell hårddisk (`autoinstall.vhd`) skapad i Windows för att läsas in under installationsfasen.
- **Felsökning vid installation:** Installationsguiden startade automatiskt innan VHD-filen hann monteras i filsystemet. Åtgärden var att ställa in språk och tangentbord i guiden, stänga guiden tillfälligt, montera VHD:n manuellt via terminalen och därefter starta om installationsprocessen med autoinstall aktivt.
- **Brandvägg:** UFW aktiverades med SSH tillåtet i brandväggen.

---

### NGINX

Webbservern sattes upp med NGINX och konfigurerades för att kunna hantera flera webbplatser utan konflikt med standardsidan.

- **Paket & Tjänst:** NGINX installerades via APT och aktiverades för automatisk start vid boot:
```bash
sudo apt update && sudo apt install nginx
sudo systemctl enable --now nginx
sudo ufw allow 'Nginx Full'
```

- **Huvudkonfiguration (`/etc/nginx/nginx.conf`):**
Konfigurationen granskades för att bekräfta att raden `include /etc/nginx/sites-enabled/*;` är aktiv så att egna webbplatsfiler läses in.

- **Webbplatskonfiguration (`/etc/nginx/sites-enabled/my-site`):**
```text
nginx
server {
    listen 80;
    root /projekt;
    index index.html;
    server_name _;

    location / {
        try_files $uri $uri/ =404;
    }
}
```
Webbservern lyssnar på port 80 (`192.168.50.50:80`) med rotmappen `/projekt` och `index.html` som startsida. Länken `/etc/nginx/sites-enabled/default` togs bort för att undvika portkonflikt på port 80. 
> **OBS!** Använd `sudo unlink /etc/nginx/sites-enabled/default` (eller `sudo rm` enbart på den symboliska länken i `sites-enabled`) så att originalfilen i `sites-available` inte raderas av misstag.

- **Felsökning:** Om `default`-länken ligger kvar i `sites-enabled` tar NGINX standardsida över port 80 i stället för den egna konfigurationen.

---

### Samba/SMB

- **Struktur och mappar:** `/srv/samba/{ledning,ekonomi,it,logistik}` skapades för respektive grupp och användare. Se [Identitetshantering, Fildelning & Behörighetsstruktur](./B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md) för mer information om behörighetsmodellen.
- **Resurser och Definitioner:** Mappar, grupper och användare konfigurerades i terminalen och delades ut längst ned i `/etc/samba/smb.conf`.

#### Ubuntu-terminalen
```bash
sudo apt update && sudo apt install samba
sudo groupadd ledning
sudo groupadd ekonomi
sudo groupadd it
sudo groupadd logistik

sudo mkdir -p /srv/samba/{ledning,ekonomi,it,logistik}

# 2770 sätter SetGID så att nya filer ärver mappens grupp (använd 3770 för att även lägga till Sticky Bit)
sudo chown root:ledning /srv/samba/ledning
sudo chmod 2770 /srv/samba/ledning

sudo chown root:ekonomi /srv/samba/ekonomi
sudo chmod 2770 /srv/samba/ekonomi

sudo chown root:it /srv/samba/it
sudo chmod 2770 /srv/samba/it

sudo chown root:logistik /srv/samba/logistik
sudo chmod 2770 /srv/samba/logistik

sudo useradd -M -s /usr/sbin/nologin -G ekonomi eko_anna
sudo useradd -M -s /usr/sbin/nologin -G it it_david
sudo smbpasswd -a eko_anna
sudo smbpasswd -a it_david

sudo useradd -M -s /usr/sbin/nologin -G ledning ledning_adam
sudo useradd -M -s /usr/sbin/nologin -G logistik log_harry
sudo smbpasswd -a ledning_adam
sudo smbpasswd -a log_harry

sudo ufw allow 'Samba'
```

#### `/etc/samba/smb.conf`
```conf

[Ekonomi]
   comment = Skämt & Sido - Ekonomi
   path = /srv/samba/ekonomi
   valid users = @ekonomi
   read only = no
   browsable = yes
   create mask = 0660
   force create mode = 0660
   directory mask = 2770
   force directory mode = 2770

[IT]
   comment = Skämt & Sido - IT-avdelningen
   path = /srv/samba/it
   valid users = @it
   read only = no
   browsable = yes
   create mask = 0660
   force create mode = 0660
   directory mask = 2770
   force directory mode = 2770

[Ledning]
   comment = Skämt & Sido - Ledning
   path = /srv/samba/ledning
   valid users = @ledning
   read only = no
   browsable = yes
   create mask = 0660
   force create mode = 0660
   directory mask = 2770
   force directory mode = 2770

[Logistik]
comment = Skämt & Sido - Logistik & Lager
   path = /srv/samba/logistik
   valid users = @logistik
   read only = no
   browsable = yes
   create mask = 0660
   force create mode = 0660
   directory mask = 2770
   force directory mode = 2770


[backups]
   path = /srv/samba/backups
   valid users = backupuser
   read only = no
   browsable = yes
   force user = backupuser
   force group = backupuser
   create mask = 0660
   force create mode = 0660
   directory mask = 2770
   force directory mode = 2770
```

- **Felsökning (Windows-klienter):** Windows 11 har strikta säkerhetskrav för SMB-anslutningar (kräver signering och blockerar osäkra gästinloggningar). Om man i testsyfte behöver tillåta gäståtkomst körs följande i **PowerShell (Admin)**:
```
powershell
# Kontrollera nuvarande status
Get-SmbClientConfiguration | Select RequireSecuritySignature, EnableInsecureGuestLogons

# Tillåt anslutning utan signering (endast för felsökning/test)
Set-SmbClientConfiguration -RequireSecuritySignature $false -Force
Set-SmbClientConfiguration -EnableInsecureGuestLogons $true -Force

# Återställ till säkert standardläge
Set-SmbClientConfiguration -RequireSecuritySignature $true -Force
Set-SmbClientConfiguration -EnableInsecureGuestLogons $false -Force
```
Vid byte av inloggningsuppgifter mot Samba i Windows behöver gamla sessioner rensas i **PowerShell (Admin)** innan man ansluter på nytt via Utforskaren:
1. `net use * /delete /y` *(kopplar bort alla aktiva nätverksenheter)*
2. `klist purge` *(rensar cachade Kerberos-biljetter/inloggningar)*

---

## Nätverkskonfiguration

- **Virtuellt nätverk:** NAT (`VMnet8`), CIDR: `192.168.50.0/24`, Subnet: `255.255.255.0`, Gateway: `192.168.50.2`.
- **Gränssnitt & Statisk IP:** Nätverkskortet `ens33` har statisk IP `192.168.50.50/24`, default gateway `192.168.50.2` och DNS `8.8.8.8`.
- **Hantering via Netplan:** Konfigurationsfilen ligger i `/etc/netplan/00-installer-config.yaml`:
```yaml
network:
  version: 2
  renderer: networkd
  ethernets:
    ens33:
      addresses:
        - 192.168.50.50/24
      routes:
        - to: default
          via: 192.168.50.2
      nameservers:
        addresses:
          - 8.8.8.8
```
Ändringar testas med `sudo netplan try` och verkställs med `sudo netplan apply`. Status kontrolleras med `sudo netplan status`.

- **Felsökning (Konflikt med GNOME NetworkManager):** Eftersom Ubuntu Desktop användes försökte `NetworkManager` hantera nätverkskortet via DHCP. Åtgärden var att koppla bort `ens33` från NetworkManager så att Netplan via `systemd-networkd` fick ensam kontroll över gränssnittet.
- **Verifiering:** `ip a show ens33` bekräftade statisk IP, `ip route` bekräftade gateway och `resolvectl status` bekräftade DNS-uppslag:

```bash
sudo netplan status
     Online state: online
    DNS Addresses: 127.0.0.53 (stub)
       DNS Search: .

●  2: ens33 ethernet UP (systemd-networkd: ens33)
      MAC Address: 00:0c:29:88:d0:96 (Intel Corporation)
        Addresses: 192.168.50.50/24
                   fe80::20c:29ff:fe88:d096/64 (link)
    DNS Addresses: 8.8.8.8
           Routes: default via 192.168.50.2 metric 100 (static)
                   192.168.50.0/24 from 192.168.50.50 metric 100 (link)
                   fe80::/64 metric 256

resolvectl status
Global

Link 2 (ens33)
    Current Scopes: DNS
         Protocols: +DefaultRoute -LLMNR -mDNS -DNSOverTLS DNSSEC=no/unsupported
Current DNS Server: 8.8.8.8
       DNS Servers: 8.8.8.8
     Default Route: yes
```

---

### Windows Server 2025

Windows Server 2025 installerades med grafiskt gränssnitt (Desktop Experience) för att agera domänkontrollant (AD DS), DNS-server och filserver.

#### Nätverk och konfiguration
- **Hostname:** `SRV-DC01`
- **Domän / FQDN:** `chaslab.local`
- **IP-adress:** `192.168.50.100`
- **Subnätmask:** `255.255.255.0`
- **Gateway:** `192.168.50.2`
- **DNS:** `127.0.0.1`, `1.1.1.1`

#### Installerade roller och funktioner (`SRV-DC01`)
Verifierat med PowerShell (`Get-WindowsFeature | Where-Object Installed`):
```powershell
PS C:\WINDOWS\system32> Get-WindowsFeature | Where-Object Installed | Select-Object DisplayName, Name

DisplayName                                    Name
-----------                                    ----
Active Directory Domain Services               AD-Domain-Services
DNS Server                                     DNS
File and Storage Services                      FileAndStorage-Services
File and iSCSI Services                        File-Services
File Server                                    FS-FileServer
Storage Services                               Storage-Services
.NET Framework 4.8 Features                    NET-Framework-45-Features
.NET Framework 4.8                             NET-Framework-45-Core
WCF Services                                   NET-WCF-Services45
TCP Port Sharing                               NET-WCF-TCP-PortSharing45
Group Policy Management                        GPMC
Microsoft Defender Antivirus                   Windows-Defender
Remote Server Administration Tools             RSAT
Role Administration Tools                      RSAT-Role-Tools
AD DS and AD LDS Tools                         RSAT-AD-Tools
Active Directory module for Windows PowerShell RSAT-AD-PowerShell
AD DS Tools                                    RSAT-ADDS
Active Directory Administrative Center         RSAT-AD-AdminCenter
AD DS Snap-Ins and Command-Line Tools          RSAT-ADDS-Tools
DNS Server Tools                               RSAT-DNS-Server
System Data Archiver                           System-DataArchiver
Windows Admin Center Setup                     WindowsAdminCenterSetup
Windows PowerShell                             PowerShellRoot
Windows PowerShell 5.1                         PowerShell
Wireless LAN Service                           Wireless-Networking
WoW64 Support                                  WoW64-Support
XPS Viewer                                     XPS-Viewer
```

#### Struktur, användare och grupper i `chaslab.local`
Översikt över OU-strukturen, användarkonton och säkerhetsgrupper i Active Directory Users and Computers (ADUC):

![AD-struktur](../img/AD-struktur.png)

---

#### Fildelning och behörigheter (AGDLP)
En extra virtuell hårddisk monterades som enhet `D:` med volymetikett för företagets delade filer. För att styra åtkomsten användes `Domain Local`-grupper kopplade till respektive avdelningsgrupp:
- Rotmappen `Shares` ger autentiserade användare rätt att navigera men blockerar radering eller skapande av nya mappar i roten.
- Avdelningsmapparna (t.ex. `ekonomi`) och den gemensamma mappen ger läs- och skrivrättigheter till behöriga grupper utan att ge `Full Control` (vilket hindrar användare från att råka radera själva huvudmappen eller ändra behörigheter).

![DL-example](../img/DL_Shares-example.png)

![DL-ekonomi](../img/DL_shares-ekonomi.png)

Vid anslutning via `\\192.168.50.100\shares` eller `\\SRV-DC01.chaslab.local\shares` med testkontot `Anna Testsson` (medlem i gruppen `ekonomi`) visas endast mapparna `ekonomi` och `gemensam`:

![Anna](../img/Anna_Testsson.png)

---

#### Automatisering av nätverksenhet via GPO (Mapped Drive)
För att slippa montera nätverksmappar manuellt på klienterna skapades grupprincipen `GPO_Shares_Drive` under `jonkoping`-OU:n i Group Policy Management Editor (GPME).

![GPO Share Drive](../img/GPO-shares-drive.png)

I policyn konfigurerades en **Mapped Drive** som automatiskt monterar utdelningen som enhet `S:` för `Authenticated Users` med inställningen `Action: Update`:

![GPE Drive](../img/GPO_GPME_Drives%20maps.png)

![S:](../img/GPO_Drive_Auth-Users_S.png)

Verifiering hos `Anna Testsson` visar att enhet `S:` monteras automatiskt vid inloggning med enbart mapparna `ekonomi` och `gemensam` synliga:

![Drive Anna](../img/Anna_Testsson_S_drive.png)