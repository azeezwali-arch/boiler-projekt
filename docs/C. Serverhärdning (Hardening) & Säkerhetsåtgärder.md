# Windows

**Härdning konfigurerad för regelefterlevnad enligt CIS Benchmark kapitel 1, 2.3.11 & 18.4**

## Avaktiverade föråldrade SMB & autentiseringsprotokoll
**SMBv1, LM & NTLMv1.**

```bash
# Avaktivera & avinstallera SMBv1 via Powershell
Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol -NoRestart

# Blockera och tillåt endast NTLMv2 i Group Policy "Sec-Block-NTLMv1-LM" applicerad på chaslab.local
Computer Configuration > Policies > Windows Settings > Security Settings > Local Policies > Security Options > Network security: LAN Manager authentication level och sätt Send NTLMv2 response only. Refuse LM & NTLM.
```

## Password Policy
**GPO:n *Password Policy*, länkad till chaslab.local med Link Order 1 så att den har prioritet över Default Domain Policy där följande är konfigurerat:**
| Inställning | Värde |
|---|---|
| Minimum password length | 14 |
| Maximum password age | 42 dagar |
| Minimum password age | 30 dagar |
| Account lockout threshold | 5 försök |
| Complexity requirements | Enabled |
| Account lockout duration | 15 minuter |
| Allow Administrator account lockout | Enabled |
| Reset account lockout counter after | 15 minuter |  

## FGPP
**Applicerad på Domain Admins & G_IT**  
![FGPP](/images/FGPP%20winserver.png)  

# Linux

**Härdning konfigurerad för regelefterlevnad enligt CIS Benchmark kapitel 4 & 5**

## Brandväggsregler
**Standardpolicy, blockera inkommande, tillåt utgående trafik**
```
sudo ufw default deny incoming
sudo ufw default allow outgoing
```
**Tillåter endast nödvändiga portar (SSH, SMB/Samba & HTTP/HTTPS)**
```
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 445/tcp
```
**Aktivera brandväggen och verifiera aktiva regler**
```
sudo ufw enable
sudo ufw status numbered
```

## Lösenordspolicy
I filen `/etc/login.defs`:
```
PASS_MAX_DAYS 90
PASS_MIN_DAYS 7
PASS_WARN_AGE 14
```

## SSH & Shadow härdning
I filen `/etc/ssh/sshd.config`:
```
PermitRootLogin no
PasswordAuthentication yes (SSH-nycklar används ej)
MaxAuthTries 3
```
```
chmod 700 ~/.ssh
chmod 600 ~/.ssh/authorized_keys
```

Lösenordsfilen /etc/shadow. 
```
sudo chown root:shadow /etc/shadow
sudo chmod 600 /etc/shadow
```

## Filsystemmoduler
Modulspärr i filen `/etc/modprobe.d/disable-filesystems.conf`
```
blacklist cramfs
install cramfs /bin/false 
blacklist freevxfs
install freevxfs /bin/false
blacklist hfs
install hfs /bin/false
blacklist hfsplus
install hfsplus /bin/false
```
Verifieras med `sudo modprobe -n -v cramfs` Ska då visa output `install /bin/false` om det är korrekt.