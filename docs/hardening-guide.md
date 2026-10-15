<!--# Härdningsstandard för Linux-servrar  
  
## SSH-Konfiguration  
#* Inaktivera root-inloggning: `PermitRootLogin no`  
#* Inaktivera lösenordsautentisering: `PasswordAuthentication no`  
#* Använd endast SSH-nycklar (Ed25519).  
#* Begränsa åtkomst till administrativt VLAN (10.0.10.0/24).
-->
# Härdningsstandard för Boiler-projekt/Linux-servrar

## Ubuntu Telemetri - 2026-10-14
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