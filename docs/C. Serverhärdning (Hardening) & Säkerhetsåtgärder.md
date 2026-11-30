# Serverhärdning

- **Hashade lösenord:** I `autoinstall.yaml` är lösenordet hashat så att det inte går att avläsa i klartext (plain-text).
- **Specificerade behörigheter:** Se [B. Identitetshantering, Fildelning & Behörighetsstruktur](./B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md). Genom att avskilja användare och grupper till respektive mappar förhindras obehörig åtkomst.

---

## Säkerhetsåtgärder

### Linux

#### Brandvägg (UFW)
UFW (*Uncomplicated Firewall*) aktiverades med `deny` som standard för inkommande trafik och `allow` för utgående trafik. Portar öppnades enbart för NGINX, OpenSSH, Samba och WSDD (som gör att Windows automatiskt hittar Samba-utdelningarna i Utforskaren utan att sökvägen behöver skrivas in manuellt).

```bash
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

#### Inaktivering av Ubuntu-telemetri
Ubuntus telemetritjänst kan försöka skicka data i bakgrunden även om telemetri nekats vid installation. Tjänsten och tillhörande timer stoppades och maskerades på både användar- och systemnivå:

```bash
# Stäng av och maskera på användarnivå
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

# Stäng av och maskera även på systemnivå
sudo systemctl stop ubuntu-insights-collect.service 2>/dev/null || true
sudo systemctl mask ubuntu-insights-collect.service 2>/dev/null || true
sudo systemctl stop ubuntu-insights-collect.timer 2>/dev/null || true
sudo systemctl mask ubuntu-insights-collect.timer 2>/dev/null || true
```

#### SSH-härdning
`sshd` (SSH Daemon) konfigurerades i `/etc/ssh/sshd_config` för att blockera direkt root-inloggning (`PermitRootLogin no`) och begränsa antalet felaktiga inloggningsförsök per anslutning (`MaxAuthTries 3`) som skydd mot brute-force-attacker:

```text
# /etc/ssh/sshd_config
#LoginGraceTime 2m
PermitRootLogin no
PasswordAuthentication yes # Tillfälligt aktiverat under labbuppsättning – ändras till 'no' efter att SSH-nycklar verifierats
#StrictModes yes
MaxAuthTries 3
#MaxSessions 10
```

Rättigheter för SSH-katalogen, nycklar och lösenordsfilen `/etc/shadow` säkrades:

```bash
# Sätt strikta rättigheter på SSH-katalogen och auktoriserade nycklar
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys

# Säkra eventuella lokala privata/publika nycklar
chmod 600 ~/.ssh/id_* 2>/dev/null || true
chmod 644 ~/.ssh/*.pub 2>/dev/null || true

# Säkra lösenordsfilen /etc/shadow
sudo chown root:shadow /etc/shadow
sudo chmod 600 /etc/shadow
```

#### Lynis-granskning och kompletterande säkerhetsverktyg
Efter en initial skanning med **Lynis** (69 poäng enligt CIS-standarden) installerades och konfigurerades kompletterande säkerhetsverktyg:

- **Fail2Ban:** Övervakar loggar och blockerar IP-adresser temporärt vid upprepade misslyckade SSH-inloggningar (skydd mot brute-force).
- **UFW (*Uncomplicated Firewall*):** Redan konfigurerad enligt ovan.
- **AIDE (*Advanced Intrusion Detection Environment*):** Skapar en kryptografisk databas (fingeravtryck) över systemfiler med `sudo aide --init` för att upptäcka obehöriga filändringar.

Efter uppdatering av CIS-data och ny skanning visade Lynis följande sammanställning:

```bash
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

#### Automatiska säkerhetsuppdateringar
Aktiverades via `unattended-upgrades` för att hålla systemet uppdaterat mot kända sårbarheter:

```bash
# Installera paketen
sudo apt update
sudo apt install -y unattended-upgrades update-notifier-common

# Aktivera automatisk hämtning och installation av säkerhetsuppdateringar
sudo dpkg-reconfigure --priority=low unattended-upgrades
```

---

### Windows Server 2025

#### Inaktivering av föråldrade SMB- och autentiseringsprotokoll
SMBv1 stängdes av och avinstallerades via **PowerShell (Admin)** för att eliminera kända sårbarheter i äldre fildelningsprotokoll:

```powershell
# Stäng av serverprotokollet för SMBv1
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force

# Avinstallera funktionen helt från operativsystemet
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart
```

För att blockera osäkra NTLMv1- och LM-autentiseringar och enbart tillåta **NTLMv2** konfigurerades följande via Group Policy:
1. Tryck `Win + R`, skriv `secpol.msc` (eller `gpmc.msc` för hela domänen) och tryck **Enter**.
2. Navigera till: **Security Settings** $\rightarrow$ **Local Policies** $\rightarrow$ **Security Options**.
3. Öppna policyn **Network security: LAN Manager authentication level** och välj **Send NTLMv2 response only. Refuse LM & NTLM**.
4. Klicka **Apply** och **OK**.

#### Lösenords- och kontoutlåsningspolicyer (GPO & FGPP)
I **Group Policy Management** (`gpmc.msc`) skärptes *Default Domain Policy* så att samtliga domänanvändare omfattas av krav på lösenordskomplexitet och automatisk kontoutlåsning (*Account Lockout Policy*) vid upprepade felaktiga inloggningsförsök:

![Default policy](../img/Default%20domain%20policy%20password%20policy.png)

![Account lock-out](../img/Default%20domain%20policy%20account%20lockout.png)

För känsligare konton (t.ex. IT och administratörer) skapades en skärpt **Fine-Grained Password Policy (FGPP)** utifrån CIS-rekommendationer via **Server Manager** $\rightarrow$ **Tools** $\rightarrow$ **Active Directory Administrative Center** (`Password Settings Container` $\rightarrow$ *New* $\rightarrow$ *Password Settings*):

![ADAC path](../img/ADAC%20pathway.png)

![FGPP](../img/FGPP.png)