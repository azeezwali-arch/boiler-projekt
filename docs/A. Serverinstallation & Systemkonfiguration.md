# Serverinstallation & Systemkonfiguration
## **Summering**

## Installation och Konfiguration

* **Virtuell hårdvara:** Körs i VMware Workstation/Virtualbox med virtuella nätverkskort för NAT (internetåtkomst och paket)
* **Partitionering:** Automatisk standardlayout baserad på LVM via Subiquity (storage: `layout: name: lvm`), vilket skapar standardpartitioner för boot och en LVM-volymgrupp för roten.   
* **Systemidentitet:** Hostname `ubuntu-lab`, primär administratörsanvändare auto, språk `en_US.UTF-8`, svensk tangentbordslayout (se) och tidszon `Europe/Stockholm`.   
* **Autoinstall via VHD:** Konfigurationsfilen `autoinstall.yaml` lades in på en virtuell hårddisk (VHD, autoisntall.vhd) genererad i Windows för att tillhandahållas till den virtuella maskinen under installationsfasen.   
* **Felsökning vid installation:** Installationsguiden startade automatiskt innan VHD-filen hann monteras i filsystemet. Åtgärden var att ställa in språk och tangentbord i guiden, stänga guiden tillfälligt, montera VHD:n manuellt via skrivbordet/terminalen så att installationsprogrammet kom åt YAML-filen, och därefter starta om installationsprocessen med autoinstall aktivt.
* **Brandvägg:** UFW och därmed är SSH också inlagd i brandväggen

### NGINX
Vi har satt upp en webbserver via NGINX web server. Vi ställde in så att man kan flertals sidor och att den inte når eller krockar med default hemsidan.

* **Paket & Tjänst:** Nginx installerades via APT och aktiverades för automatisk start vid systemboot.
  - BASH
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
