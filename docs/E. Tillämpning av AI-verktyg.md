# Tillämpning och felsökning med AI-verktyg

## Nginx Server Block & Felsökning av behörigheter (403 Forbidden)

**Datum:** 2026-11-30

1. **Användningsfall / Syfte** Infrastruktur & webbserver (Nginx). Skapa ett nytt server block för att peka om webbroten till `/srv/boiler-server/html` och åtgärda åtkomstfel (`403 Forbidden`) vid sidvisning.

2. **Verktyg & Modell** Google Gemini (Hydrogen).

3. **Prompt / Metod** (återskapad prompt)
    "Jag kör Nginx på Ubuntu Server och har konfigurerat ett nytt server block i `/etc/nginx/sites-available/boiler-server` med `root /srv/boiler-server/html;`, aktiverat länken i `sites-enabled`, `root` är ägare med `755` rättigheter på `html`-mappen och laddat om Nginx utan syntaxfel (`nginx -t`). Trots detta får jag `403 Forbidden` i webbläsaren. Vad beror felet på och hur löser jag det?"

    Metod: redovisa redan utförda konfigurationssteg, aktuell sökväg, ägarskap samt exakt HTTP-felkod för att utesluta grundläggande syntaxfel.

4. **Data som matats in** HTTP-felkod (`403 Forbidden`), interna filsökvägar (`/etc/nginx/sites-available/boiler-server`, `/srv/boiler-server/html`), filrättigheter (`755`,`751`,`644`, ägare `root:root`) samt terminalutdata från `nginx -t`. Ingen känslig data eller publika uppgifter.

5. **Resultat & Värde**
   * Efter granskning av hela katalogkedjan kunde felet isoleras till hur Linux hanterar genomgångsrättigheter (`+x`) på överliggande mappar, snarare än i själva Nginx-konfigurationen eller ägarskapet.
   * Beslut: behålla `root` som ägare för samtliga webbmappar (för säkrare skrivskydd) och ge övriga användare (`www-data`) genomgångsrätt på föräldramappen (`sudo chmod 751 /srv/boiler-server`) samt läsrätt på webbroten (`755` på mappar, `644` på filer).

6. **Begränsningar & Lärdomar**
   * Avvikelse: AI föreslog först att ändra ägare till `www-data:www-data` och antog att felet låg i Nginx-konfigurationen (`sites-enabled`), men missade att `www-data` inte behöver äga statiska webbfiler för att läsa dem och att det faktiska hindret var saknad `+x`-rättighet på överliggande `/srv/boiler-server`.
   * Verifierat: med `root:root` som ägare, `751` på `/srv/boiler-server` och `755`/`644` i `/srv/boiler-server/html`, webbservern svarade med `200 OK` och kan kommas åt i webbläsaren med på `ip 192.168.50.50`.

   ### Prompt X: Samba-utdelning & Felsökning av autentisering (Access Denied vid skrivning)

**Datum:** 2026-11-30

1. **Användningsfall / Syfte** Fildelning & Backup-lagring (Samba). Konfigurera en skrivbar nätverksutdelning (`[backups]`) på Ubuntu Server för Windows-klienter och åtgärda autentiseringsfel (`Access is denied`) vid anslutning.

2. **Verktyg & Modell** Google Gemini (Hydrogen/Argon).

3. **Prompt / Metod** *(återskapad prompt)*

   > "Jag har skapat en Samba-utdelning `[backups]` i `/etc/samba/smb.conf` som pekar på `/srv/samba/backups`. Mappen ägs av `backupuser:backupuser` med rättigheterna `2770`, och `valid users = backupuser` samt `writable = yes` är satt i konfigurationen. `testparm` ger inga fel och `smbd` är omstartad, men när jag ansluter från Windows får jag `Access is denied` direkt vid inloggning. Vad beror felet på och hur löser jag det?"

   Metod: ange utdelningsnamn, relevanta rader ur `smb.conf`, mappägare, filrättigheter (`2770`) samt resultat från `testparm` för att avgränsa felsökningen till behörighets- och autentiseringslagret.

4. **Data som matats in** Utdrag ur `/etc/samba/smb.conf` (`[backups]`, `valid users`, `writable`), lokal sökväg (`/srv/samba/backups`), filrättigheter (`2770`, ägare `backupuser:backupuser`), kontot (`backupuser`) samt utdata från `testparm`. Ingen känslig data eller verkliga lösenord.

5. **Resultat & Värde**
   * Efter kontroll av Sambas användardatabas kunde felet isoleras till att Samba använder en egen lösenordsdatabas (`tdbsam`) separat från Linux ordinarie `/etc/shadow`, trots att systemanvändaren `backupuser` redan fanns skapad med `useradd`.
   * Beslut: registrera och aktivera användaren i Sambas egna databas (`sudo smbpasswd -a backupuser` följt av `sudo smbpasswd -e backupuser`) så att NTLM-autentiseringen mot Windows fungerar.

6. **Begränsningar & Lärdomar**
   * Avvikelse: AI antog initialt att problemet berodde på Windows-brandväggen, felaktig UNC-sökväg eller att `read only = no` saknades i `smb.conf`, men missade att `testparm` redan passerat och att ett Linux-konto utan motsvarande `smbpasswd`-post nekas inloggning med `NT_STATUS_NO_SUCH_USER` / `Access is denied`.
   * Verifierat: efter att användaren lagts till med `smbpasswd -a` kunde Windows ansluta till utdelningen och skapa filer utan behörighetsfel.