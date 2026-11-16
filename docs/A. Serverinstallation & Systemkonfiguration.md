# Serverinstallation & Systemkonfiguration
## Summering

### Installation och Konfiguration

* **Virtuell hårdvara:** Körs i VMware Workstation/Virtualbox med virtuella nätverkskort för NAT (internetåtkomst och paket)
* **Partitionering:** Automatisk standardlayout baserad på LVM via Subiquity (storage: `layout: name: lvm`), vilket skapar standardpartitioner för boot och en LVM-volymgrupp för roten.   
* **Systemidentitet:** Hostname `ubuntu-lab`, primär administratörsanvändare auto, språk `en_US.UTF-8`, svensk tangentbordslayout (se) och tidszon `Europe/Stockholm`.   
* **Autoinstall via VHD:** Konfigurationsfilen `autoinstall.yaml` lades in på en virtuell hårddisk (VHD, autoisntall.vhd) genererad i Windows för att tillhandahållas till den virtuella maskinen under installationsfasen.   
* **Felsökning vid installation:** Installationsguiden startade automatiskt innan VHD-filen hann monteras i filsystemet. Åtgärden var att ställa in språk och tangentbord i guiden, stänga guiden tillfälligt, montera VHD:n manuellt via skrivbordet/terminalen så att installationsprogrammet kom åt YAML-filen, och därefter starta om installationsprocessen med autoinstall aktivt.
* **Brandvägg:** UFW och därmed är SSH också inlagd i brandväggen

---
### NGINX
Vi har satt upp en webbserver via NGINX web server. Vi ställde in så att man kan flertals sidor och att den inte når eller krockar med default hemsidan.

* **Paket & Tjänst:** Nginx installerades via APT och aktiverades för automatisk start vid systemboot.
  
BASH
```
sudo apt update && sudo apt install nginx
systemctl enable --now nginx
sudo ufw allow 'Nginx Full'
```

* **Huvudkonfiguration (/etc/nginx/nginx.conf):**
Konfigurationen granskades för att bekräfta att den hänvisar sig till; `include /etc/nginx/sites-enabled/*`; Då vet den att den existerar.

* **Filen för konfiguration av hemsidan/webbsidan (/etc/nginx/sites-enabled/my-site)**:
```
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
Just nu lyssnar den på port 80 från serverns IP `192.168.50.50:80` och dess rotmapp är `/projekt` och just nu har vi bara `index-html` som standardsida. och vi tog bort länken till `/etc/nginx/sites-enabled/default` och `/etc/nginx/sites-available/default`. *OBS!* Notera att vi kör sudo rm `/etc/nginx/sites------` på filer som är länkar. Om man gör det på riktiga filer så raderas dem! Kör annars `sudo unlink /etc/nginx/sites------` om man blir osäker.

 Detta gör så att den inte krockar eller tar över vad vi försöker visa på vår webbserver!

 * **Felsökning:** Som ovanstående text. Stäng av default och gör egen conf/fil som hänvisar till rätt ställen, annars så visar/kapar `nginx default page` vad som visas!
 
 ---
### Samba/SMB

* **Struktur och mappar:** `/srv/samba/{ledning,ekonomi,it,logistik}` skapades för respektive grupp och användare. Var vänlig att hänvisa till dokumentationen [Identitetshantering, Fildelning & Behörighetsstruktur](/docs/B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md) för mer info.
* **Resurser och Definitioner:** Skapar mapparna, användare, behörigheter och Skrivs in längst i på .conf filen `/etc/samba/smb.conf`

#### <ins>Ubuntu terminalen</ins>
**Bash**
```
sudo apt update && sudo apt install samba
sudo groupadd ledning
sudo groupadd ekonomi
sudo groupadd it
sudo groupadd logistik

sudo mkdir -p /srv/samba/{ledning,ekonomi,it,logistik}
# Eller 3 före alla nummer för att få sticky bits!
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
sudo ufw allow 'samba'
```

---
#### <ins>/etc/samba/smb.conf</ins>
```
[Ekonomi]
   comment = Skämt & Sido - Ekonomi
   path = /srv/samba/ekonomi
   valid users = @ekonomi
   read only = no
   browsable = yes

[IT]
   comment = Skämt & Sido - IT-avdelningen
   path = /srv/samba/it
   valid users = @it
   read only = no
   browsable = yes

[Ledning]
   comment = Skämt & Sido - Ledning
   path = /srv/samba/ledning
   valid users = @ledning
   read only = no
   browsable = yes

[Logistik]
   comment = Skämt & Sido - Logistik & Lager
   path = /srv/samba/logistik
   valid users = @logistik
   read only = no
```

---
* **Felsökning:** Windows 11 har lite stränga regler gällande konton och nätverk. Så fick flitigt använda vissa kommandon. Vill man ha gemensam mapp så får man tills vidare stänga av signatur-checkar eller att man gör en "stängd" gemensam-mapp. Men i detta syfte så har vi tills vidare bara avdelningarna.

  Om man nu vill köra med "gästkonton" eller "anon":
```
**Powershell (admin)**  
Get-SmbClientConfiguration | Select RequireSecuritySignature, EnableInsecureGuestLogons
Set-SmbClientConfiguration -RequireSecuritySignature $false -Force
Set-SmbClientConfiguration -EnableInsecureGuestLogons $true -Force
#Att återställa det
Set-SmbClientConfiguration -RequireSecuritySignature $true -Force
Set-SmbClientConfiguration -EnableInsecureGuestLogons $false -Force

```
Först och främst kan vi börja med att det kan vara bra att rensa nätverksplatser om man har labbat lite för mycket. Kör `net use * /delete /y` på Powershell(admin). **OBS!** Detta raderar all kopplingar till nätverksmappar och lagring! Sen kan man köra `klist purge`. **Återigen**, detta raderar inloggningsuppgifter! Sedan kan du skriva in på `Utforskaren` i Windows. Detta kan ta lång tid! Sedan skriver du in användarnamn och lösenord när väl rutan dyker upp!
## Nätverkskonfiguration

* **Virtuella nätverket:** NAT:`VTnet8/VMnet8`, CIDR: `192.168.50.0/24`, Subnet: `255.255.255.0`, gateway:`192.168.50.2` 
* **Gränssnitt & Statisk IP:** Nätverkskortet heter `ens33` med statisk `IP 192.168.50.50/24`, default gateway `192.168.50.2` och DNS `8.8.8.8`.   
* **Hantering via Netplan**:Konfigurationsfilen finns under `/etc/netplan/00-installer-config.yaml`. Filinnehåll granskas med: `sudo cat /etc/netplan/00-installer-config.yaml`
```
sudo cat /etc/netplan/00-installer-config.yaml
# This is the network config written by 'subiquity'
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
Aktiv nätverksstatus kontrolleras med: sudo netplan status
Ändringar testas och verkställs med: `sudo netplan try` och `sudo netplan apply`
* **Felsökning** (Konflikt med GNOME NetworkManager): Eftersom ett skrivbords-OS användes försökte `GNOME NetworkManager` tilldela/konfigurera nätverket så var åtgärden att koppla bort gränssnittet ens33 från NetworkManager så att Netplan via systemd-networkd fick ensam kontroll över gränssnittet.Verifiering: Granskning med `ip a show ens33` bekräftade statisk IP, `ip route` bekräftade gateway och `resolvectl` status bekräftade fungerande DNS-uppslag.
```
sudo netplan status
     Online state: online
    DNS Addresses: 127.0.0.53 (stub)
       DNS Search: .

●  2: ens33 ethernet UP (NetworkManager: ens33)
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
### Windows Server 2025

Vi har även lagt till Windows Server 2025 i detta projekt. Där kommer vi fixa DC, DNS, DHCP, AD och m.m.

#### Nätverk och konfiguration

**Nätverk**
* **IP-adress:** `192.168.50.100`
* **Subnät-mask:** `255.255.255.0`
* **Gateway:** `192.168.50.2`
* **DNS:** `127.0.0.1`, `1.1.1.1`
* **FQDN:** `chaslab.local`

**Konfiguration**
* DC-namn: SRV-DC01
* Domän/FQDN: chaslab.local

---
Här kommer en lista på vad som är installerat på SRV-DC01. Men kortfattat, det viktigaste är ju AD DS, DNS och dem förinstallerade så som Antivirus(Defender) eller Grupphantering.
```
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


PS C:\WINDOWS\system32>
```

<ins>**Bild på strukturen, användare och grupper i SRV-DC01/chaslab.local**</ins>

Här har vi strukturen för vår hela domän! Mappar och sökvägar kommer vara ganska likt hur denna bild ser ut. Ska vi gå vidare och se?

![AD-struktur](/img/AD-struktur.png)
---
Men först och främst så kan man skapa en lagringsplats. Här kan man göra på olika sätt. Men i detta fall så har vi skapat en extra virtuell HDD som sätts som bokstav `D:` som vi MÅSTE nämna/sätta etikett. Annars kan Windows bli lite sur.

Med detta sagt. Vi testar att göra en enkel eller att det finns en sökväg att använda för Linux om den inte vill samarbeta med AD/SMB. Här kör vi `Domain local` grupp som kopplas till respektive grupper/avdelningar (Grupper länkat till grupper). Detta möjliggör att vi kan styra vilka som får tillgång till sina respektive lagring och få tillgång till den gemensamma lagringen. Första bilden visar att autensierade kan åtminstonne navigera men inte skapa eller radera rotmappen och sen när dem väl kommer in så ser dem sina mappar som deras avdelningar är tilldelade till och dock kan dem inte radera mapparna, inte heller den gemensamma mappen då dem inte har `Full control` behörighet. Första bilden visar rättigheterna på rotmappen `Shares` och andra är en bild på en av avdelningar, i detta fallet `ekonomi`

![DL-example](/img/DL_Shares-example.png)

![DL-ekonomi](/img/DL_shares-ekonomi.png)
---
Sen kan man navigera ditt via att gå till IP-numret (`\\192.168.50.100\shares`) eller domänvägen (`\\SRV-DC01.chaslab.local\shares`). Bilden nedan visar att vi är inloggad i kontot `Anna Testsson` och tillhör gruppen `ekonomi`. Skriver in domännamnet/vägen och ser att jag endast ser mappen `ekonomi` och `gemensam`.

![Anna](/img/Anna_Testsson.png)
---
Okej, men vad kan vi göra för att lättare automisera nätverkslagring/platser för Windows-användare? Ja! Vi kan använda GPO för att mappa mappar/enheter. Ja, på engelska blir "Map drives/folders". Visst, man kan köra våra Domain local delning men krävs lite mer skripting.

I alla fall, skapa GPO för skälet att länka dem till respektive grupper senare. Alltså vi använder GPO för att länka lagringplatser till varsin/respektive grupp. Men först kan vi kolla översikten! (<ins>**Notera att vi har redan gjort grovjobbet på "Domain Local" delning och därmed har vi gjort alla behörigheter och sånt på mapparna**</ins>)

![GPO Share Drive](/img/GPO-shares-drive.png)
---
Återigen, notera att vi har `authenticated users` i denna delning, vilket Windows server smart nog fattar att detta betyder användare som kan logga in helt enkelt. Man ser även att vi har angett att den ska monteras på `S:`. Men ska vi kolla nogrannare? Men först! Se på bilden att jag har lagt en GPO precis "under" orten `jonkoping` och kallar den `GPO_Shares_Drive`. Vi ska ändra den självklart och som vanlig så måste navigera Windows fina "tree navigation"!

![GPE Drive](/img/GPO_GPME_Drives%20maps.png)
---
Som ni kanske ser så har jag redan lagt in detta. Men ja, högerklicka och klicka "new" och sedan "mapped drive". Sen kan vi se hur det kan se ut när vi konfiguerar mappen/enheten!

![S:](/img/GPO_Drive_Auth-Users_S.png)
---
Windows gillar sina etiketter! Glöm inte att köra `Action: Update`. Nu bör Anna Testsson bara se mappen `ekonomi` och `gemensam`!

![Drive Anna](/img/Anna_Testsson_S_drive.png)
---