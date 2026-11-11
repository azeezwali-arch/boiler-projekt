# Windows

# Avaktiverade föråldrade serverprotokoll
SMBv1 & NTLMv.

# Linux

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
## FGPP
Applicerad på Domain Admins & G_it

## SSH & Shadow härdning
I filen `/etc/ssh/sshd.config`:
```
PermitRootLogin no
PasswordAuthentication yes (SSH-nycklar används ej, annars no)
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