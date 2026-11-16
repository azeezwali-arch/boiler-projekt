# Serverhärdning
**Hashad lösenord:** På Autoinstall.yaml så har jag hashat lösenord så att det ej går att avläsa direkt/plain-text.
**Specifierade behörigheter:** Vid mer info, kolla dokumentationen [B. Identitetshantering, Fildelning & Behörighetsstruktur](/docs/B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md). Men att avskilja användare och grupper till respektive mappar och filer förhindrar olovlig åtkomst.



## Säkerhetsåtgärder

### Linux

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
**Ubuntu Telemetri:**
Ubuntus Telemetritjänst försöker köra och gå igenom brandväggen, även om man inte ville ha den igång eller nekade alla telemetri. Detta kan räknas som en väldigt lågrisk men härdning i alla fall.

```
#Stäng av och maskera sökvägen så att den inte hittar tjänsten
systemctl --user stop ubuntu-insights-collect.service
systemctl --user mask ubuntu-insights-collect.service 
systemctl --user stop ubuntu-insights-collect.timer
systemctl --user mask ubuntu-insights-collect.timer
systemctl --user status ubuntu-insights-collect.service
○ ubuntu-insights-collect.service
     Loaded: masked (Reason: Unit ubuntu-insights-collect.service is masked.)
     Active: inactive (dead)
systemctl --user status ubuntu-insights-collect.timer 
○ ubuntu-insights-collect.timer
     Loaded: masked (Reason: Unit ubuntu-insights-collect.timer is masked.)
     Active: inactive (dead) since Wed 2026-10-14 16:10:03 CEST; 7min ago
   Duration: 1min 43.943s
 Invocation: be3e6a4fa57d4f709f681e3400f6b4b7
    Trigger: n/a


#Gör detta även i "Systemnivå", Inte bara användare
sudo systemctl stop ubuntu-insights-collect.service 2>/dev/null || true
sudo systemctl mask ubuntu-insights-collect.service 2>/dev/null || true
sudo systemctl stop ubuntu-insights-collect.timer 2>/dev/null || true
sudo systemctl mask ubuntu-insights-collect.timer 2>/dev/null || true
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
**Lynis "low hanging fruit" Härdning:** Körde Lynis och fick 69 poäng på CIS-standarden. Jag installerade `fail2ban`, `ufw` och `AIDE`

* **Fail2Ban:** Används mest att skydda SSH-inloggningsförsök. Man sätter in hur många försök man får ha på sig att logga in och ev. lägga tid time-out tid så att man inte är utelåst i evigheter. Detta är för att skydda mot botar eller människor som försöker brute force attackera SSH.

* **UFW(Uncomplictated Fire-Wall):** Den har vi redan gjort. Vilken tur att man har förkunskap! 

* **AIDE (Advanced Intrusion Detection Environment):** Den gör ett fingertryck på alla känsliga filer och system. Den varnar om den har ändrats utan godkännande. Kan få mejl eller notis men kräver lite extra kunskaper och konfigurationer.

Man kör `sudo aide --init`. Notera att det kan ta lång tid! Så gör detta när servern kan stå och tugga själv!

Men ska vi kolla slutrappporten med dessa installerat?

```
Lynis security scan details:

  Scan mode:
  Normal [▆]  Forensics [ ]  Integration [ ]  Pentest [ ]

  Lynis modules:
  - Compliance status      [?]
  - Security audit         [V]
  - Vulnerability scan     [V]

  Details:
  Hardening index : 67 [#############       ]
  Tests performed : 276
  Plugins enabled : 1

  Software components:
  - Firewall               [V]
  - Intrusion software     [V]
  - Malware scanner        [V]

  Files:
  - Test and debug information      : /var/log/lynis.log
  - Report data                     : /var/log/lynis-report.dat
```
Vad i?.......Ja, det kan vara så att den har hittat/uppdaterat sin CIS-data. Hmm, intressant. Mycket kan hända på skrivande stund!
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
---
### Windows Server 2025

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

<ins>**Men här kommer ett bildgalleri!**</ins>



Vi kan börja med att vi har gjort grupper till vardera grupper och ort/organisation. Men i detta fallet räcker det att ändra på `Default domain policy` som täcker hela servern med en standard policy om det inte har angetts andra policies i grupper eller via password settings/FGPP.

Men börja att gå till `Group Policy Management` eller kör/run as `gpmc.msc`. Som det kanske låter så kan man länka, skapa, redigera GPOs. I detta fallet så har vi dykt rakt på sagda `Default domain policy` och börjar ändra! Följ "sökvägen" för att komma rätt.

![Default policy](/img/Default%20domain%20policy%20password%20policy.png)
---
Efter de kan man köra `account lock-out policy` så att man inte blir brute-force attackerad på konton men samtidigt inte bli utlåst för evighet för att någon ville låsa ut ett eller flera konton med dåliga intentioner.

![account lock-out](/img/Default%20domain%20policy%20account%20lockout.png)
---
Vi går vidare till FGPP för att finlira lite känsligare användarkonton så som IT och adminstratörer. Gå till `Server Dashboard` och klicka på `Tools` och sedan `Active Directory Adminstrative Center`. Där så följer man bara sökvägen som visas på bilden nedan. Annars är det `Password settings container` -> (Högerklicka) Klicka "new" och där kan man skapa `Password settings` (FGPP).

![ADAC path](/img/ADAC%20pathway.png)
---
Jag har redan skapat en `Password Settings` och har redan fyllt i den, med standarden/härdning från CIS och andra härdningsorganisationer.

![FGPP](/img/FGPP.png)
---
