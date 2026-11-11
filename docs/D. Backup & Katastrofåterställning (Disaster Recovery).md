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
Windows