# Tillämpning och felsökning med AI-verktyg

## Prompt 6: Nginx Server Block & Felsökning av behörigheter (403 Forbidden)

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