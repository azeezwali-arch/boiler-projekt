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
