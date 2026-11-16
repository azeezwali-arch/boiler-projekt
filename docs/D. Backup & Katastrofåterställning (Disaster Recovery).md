# Backup & Katastrofåterställning

## Linux

### Test med TAR

Vi fick testa att paketera en backup med TAR

```
sudo tar -cvzf /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz ~/viktig_data
# Någon hade för kul och körde:
rm -rf ~/viktig_data/ # eller för mig blir det /home/Autolab/viktig_data
# Om man vill så kan man kolla vilken backup som finns med:
ls -l /mnt/backup/viktig_data_*.tar.gz
#Ta din tid som du återskapa till och nästa steg så återställer vi!
sudo tar -xvzf /mnt/backup/viktig_data_*.tar.gz -C ~/viktig_data #OBS! Lägg in exakta filnamn eller ja, tid på "*"!
#Kolla att filerna och mapparna är tillbaka!
~/viktig_data$ ls
bilder  musik  video
Ajjemen! Sen ska vi köra Checksums!
```
### Checksums med TAR

Okej, Nu med Checksum! Vi kör lite snabbt här då vi testade att backup på föregående test!
```
# Skriv in text i /tmp/kritisk.txt och gör en sha256 checksum på kritisk txt och filen/checksum heter kritisk.txt.sha256
auto@ubuntu-lab:~$ echo "Kritisk data" > /tmp/kritisk.txt
sha256sum /tmp/kritisk.txt > /tmp/kritisk.txt.sha256
# Tryck in den i .tar.gz och målet är ju kritisk.txt och sen tar vi bort den!
auto@ubuntu-lab:~$ tar -czf /tmp/backup.tar.gz -C /tmp kritisk.txt
rm /tmp/kritisk.txt
# Vi återställer filen kritisk.txt! eller ja, packar upp den.
auto@ubuntu-lab:~$ tar -xzf /tmp/backup.tar.gz -C /tmp
# checksum/verifiera med sha256sum och checksum är /tmp/kritisk.txt.sha256
auto@ubuntu-lab:~$ sha256sum -c /tmp/kritisk.txt.sha256
# Den hittade rätt fil och att den existerar!
/tmp/kritisk.txt: OK
# Vi gillar OK!
auto@ubuntu-lab:~$ 

```
---
## Windows
**NOTIS!** Vi börjar direkt med felsökning. Windows är väldigt petig att policyn följs i alla inloggningar. Spelar ingen roll vart det ligger och vilken server eller konto. Den vägrar! Rättigheter måste passa smb-kontot som loggar in också! Alltså skapade en användare `backupuser` med villkoren från `Default Domain Policy` och det är `Chassy1992!!..` (14 långt, med stor bokstav, nummer och 4 st tecken). Slängde även `backupuser` i gruppen `Administrator` lokalt. `cmdkey /add:192.168.50.50 /user:backupuser /pass:"Chassy1992!!.."` för att lägga in en användare för smb servern. Glöm inte dubbelverkställa rättigheter och tvinga den att hålla kvar!
```
sudo chown -R backupuser:backupuser /srv/samba/backups
sudo chmod -R 2770 /srv/samba/backups

sudo nano /etc/samba/smb.conf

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
Felsökning över!

---
### Testar med lättare filer

Vi har installerat WSB (Windows Server Backup) och ska testa att skapa 3 filer i `C:\Users\Administrator\Documents\BackupTest`. På bilden, ignorera checksums filerna tills vidare

![BackupTest](/img/Backuptest.png)
-
Om man organiserar filerna rätt så står det "Dessa filer Visar att backupen funkar" :)

Nu testkör vi WSB!.....Nej! vänta, skapa användare och slänga den i rätt grupp!
```
Powershell
# Så att den får köra behröighet att köra "djupare" saker
Add-ADGroupMember -Identity "Administrators" -Members "backupuser"
# skadar inte att ha en egen grupp till den
Add-ADGroupMember -Identity "Backup Operators" -Members "backupuser"
```

Om Windows Server somnar, så kan man köra detta

```
powercfg /change monitor-timeout-ac 0
powercfg /change standby-timeout-ac 0
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "InactivityTimeoutSecs" -Value 0
```
Poff! Så försvann filerna (förutom checksums, dem räddade vi!)
![poff!](/img/poff.png)
---
WSB till räddningen! Men vänta nu! Hur såg backupen ut? Vi kommer köra "Backup Once" men man kör lite som man är instruerad till. Nu kommer bilder!

Ignorera testerna! Man lär sig av misstag och tester! Klicka på "Back once" och hädanefter är mycket självförklarat. Så jag tänker inte dumförklara er!
![WSB_dash](/img/WSB_Dash.png)
---
![backup_once](/img/backup_once.png)
---
![Custom WSB](/img/Custom_WSB.png)
---
![Select WSB](/img/Select_WSB.png)
---
![Selected WSB](/img/Selected_WSB.png)
---
![dest wb](/img/dest_wsb.png)
---
OBS! Här kan en inloggningsruta dyka upp! Släng in `backupuser` och lösenordet!
![Remote_WSB](/img/Remote_WSB.png)
---
![Done WSB](/img/Done_WSB.png)
---
Detta kan ta en stund!
![](/img/WSB_Progress.png)

Sådär! Vänta tills det är klart och då bör vi ha en recovery händelse. I mitt fall är det en längst ner! Vi ska klicka på `recovery`. Notera att tiden för backupen är `2026-11-11 16:20`

![WSB_dash](/img/Recover_WSBDASH.png)
---
![Recover loc](/img/Recovery_location.png)
---
![Recover share](/img/Recovery_share.png)
---
![](/img/recovery_pathway.png)
---
![](/img/Recovery_date.png)
---
![](/img/Select_recovery.png)
---
Sökvägen är då `C:\Users\Administrator\Documents\BackupTest`
![](/img/Recovery_options.png)
---
![](/img/Recovery_confirm.png)
---
Kan ta lite tid!
![](/img/recovery_progress.png)
---

Vi flyttar oss till powershell eller mer specifik till mappen!
![](/img/Recovery_success.png)
---
Ajjemen! Men vi ska kolla om det har blivit manipulerat eller ändrad i backupen! Konstigt att det står `Öppna i Terminal` på svenska.

![](/img/Terminalen_powershell.png)
---
Då ska vi se. Det ska dyka upp en powershell-ruta. Notera att vi har skapat sha256 och en .txt checksum-filer. Sha256 är för ubuntu om man vill göra det där och Windows kan läsa .txt . Men ska se om den hittar filerna med checksum.txt? Kör/Klistra in detta: `Get-FileHash *.txt | Format-Table -AutoSize`

![](/img/Checksum_windows.png)
Ajjemen! Där satt den! Inga konstigheter här inte!