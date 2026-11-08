# Serverhärdning
**Hashad lösenord:** På Autoinstall.yaml så har jag hashat lösenord så att det ej går att avläsa direkt/plain-text.
**Specifierade behörigheter:** Vid mer info, kolla dokumentationen [B. Identitetshantering, Fildelning & Behörighetsstruktur](/docs/B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md). Men att avskilja användare och grupper till respektive mappar och filer förhindrar olovlig åtkomst.

# Säkerhetsåtgärder

## Linux
**Linux brandväggen UFW:** Har installerat `UFW`. Har låst upp "Nginx Full", "SSH/OpenSSH", Samba och Wsdd. Även tillagt att default incoming är `deny` men default outgoing är default `allow`. Wsdd är så att Windows kan se Samba delning via sina funktioner på utforskaren. Annars kan man manuellt skriva sökvägen men Wsdd gör så att det kan se det automatiskt på Windows.

```
auto@ubuntu-lab:~$ sudo ufw status verbose
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
80,443/tcp (Nginx Full)    ALLOW IN    Anywhere                  
22/tcp (OpenSSH)           ALLOW IN    Anywhere                  
137,138/udp (Samba)        ALLOW IN    Anywhere                  
139,445/tcp (Samba)        ALLOW IN    Anywhere                  
3702/udp (Wsdd)            ALLOW IN    Anywhere                  
5357/tcp (Wsdd)            ALLOW IN    Anywhere                  
80,443/tcp (Nginx Full (v6)) ALLOW IN    Anywhere (v6)             
22/tcp (OpenSSH (v6))      ALLOW IN    Anywhere (v6)             
137,138/udp (Samba (v6))   ALLOW IN    Anywhere (v6)             
139,445/tcp (Samba (v6))   ALLOW IN    Anywhere (v6)             
3702/udp (Wsdd (v6))       ALLOW IN    Anywhere (v6)             
5357/tcp (Wsdd (v6))       ALLOW IN    Anywhere (v6)       
```

**SSH-härdning:** Har fixat sshd(SSH Daemon), att det inte har `PermitRootLogin no`. Alltså inte tillåta direkt logga in med root och kommer stänger av `PasswordAuthentication no` så att man inte kan använda "vanliga" lösenord och använder SSH-nycklar och deras lösenord. Bra att tillägga hur många misslyckade inloggningsförsök för att hindra brute-force attacker ` MaxAuthTries 3`
```
sudo nano /etc/ssh/sshd_config

#LoginGraceTime 2m
PermitRootLogin no
PasswordAuthentication yes #<----- Notera att jag har tillfälligt på password är igång tills vidare för att snabbt komma åt SSH. Använd alltid SSH-nycklar när eller innan man trycker ut det på produktions-läge!
#StrictModes yes
MaxAuthTries 3
#MaxSessions 10
```
**Övriga Linux-härdningar:**
```
#Shadow-härdning och SSH-nycklar rättigheter/härdning
# Sätt rättigheter på SSH-katalogen och auktoriserade nycklar
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys

# Om privata/publika nycklar finns lokalt på maskinen. Vi skickar onödig info eller echo till /dev/null
chmod 600 ~/.ssh/id_* 2>/dev/null || true
chmod 644 ~/.ssh/*.pub 2>/dev/null || true

# Säkra lösenordsfilen /etc/shadow. 
sudo chown root:shadow /etc/shadow
sudo chmod 600 /etc/shadow
```
<ins>Fixa automatiska säkerhetsuppdateringar</ins>
```
# Installera paketen
sudo apt update
sudo apt install -y unattended-upgrades update-notifier-common

# Aktivera automatisk hämtning och installation. Hämtar säkerhetsuppdateringar och frågar om det är nödvändigt att inteagera med säkerhetsuppdateringen
sudo dpkg-reconfigure --priority=low unattended-upgrades
```
## Windows Server 2025

**Avaktivera föråldrade protokoll för SMB/Samba:** 
```
# Stäng av serverprotokollet för SMBv1
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force

# Avinstallera funktionen helt från operativsystemet
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart

#OBS! Detta är omformaterad av AI då jag inte behärskar modern/mänsklig design eller något med design att göra med.
# Stänga av NTLMv1 och tvinga -||- v2

Tryck Win + R, skriv secpol.msc (eller öppna din domänpolicy via gpmc.msc om det gäller hela domänen) och tryck Enter.

Navigera till:Security Settings ➔ Local Policies ➔ Security Options

Leta upp policyn:Network security: LAN Manager authentication level

Dubbelklicka på den och välj i listan:Send NTLMv2 response only. Refuse LM & NTLM


Klicka Apply och sedan OK.
```
**Policies för lösenord, avdelningar, användare och ort/arbetsdepartement:** Har gjort policy för grupp, domän/default och delade in fildelning till respektive avdelning/grupp. Nu kommer det flertals bilder då jag gör det via **GUI**.

Vid mer info om fil och mappstruktur var vänligen att hänvisa till dokumentationen [Identitetshantering, Fildelning & Behörighetsstruktur](/docs/B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md).

