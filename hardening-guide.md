# Härdningsstandard för Linux-servrar  
  
## SSH-Konfiguration  
* Inaktivera root-inloggning: `PermitRootLogin no`  
* Inaktivera lösenordsautentisering: `PasswordAuthentication no`  
* Använd endast SSH-nycklar (Ed25519).  
* Begränsa åtkomst till administrativt VLAN (10.0.10.0/24).
