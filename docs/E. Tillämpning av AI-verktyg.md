# E. Tillämpning av AI-verktyg

Dokumentation av hur generativ AI har använts vid konfiguration och felsökning av servrarna i projektet, hur förslagen verifierades mot egna testresultat och när förslagen avvek (kursmål 13).

## Översikt

| Del | Beskrivning |
|---|---|
| Verktyg | Claude (Anthropic) i Claude-appen. Modell enligt sessionen: Claude Opus 5.5, Google Gemini |
| Användning | Planering, förklaring av begrepp, kommandon, felsökning via skärmbilder, granskning mot CIS, dokumentation |
| Arbetssätt | AI fick agera lärare: förklara *varför*, visa både grafiskt sätt och kommandorad, och ställa kontrollfrågor |
| Verifiering | Varje förslag kördes i labbmiljön och kontrollerades med ett eget test (se varje prompt) |
| Promptkälla | Promptarna nedan är **återskapade**: omformulerade och förtydligade utifrån de faktiska promptarna i chatthistoriken. Innehåll, syfte och resultat är desamma |



## Prompt 1: Granskning av behörighetsmodell (AGDLP)

**Datum:** 2026-11-09

**1. Användningsfall / Syfte**
Granska en behörighetsmodell för fildelning på Windows Server inför beslut.

**2. Verktyg & Modell**
Claude (Anthropic), Claude Opus 5.5.

**3. Prompt / Metod** *(återskapad prompt)*
> *"Vi ska bygga fildelning på Windows Server enligt Least Privilege. Här är ett förslag på behörighetsmodell enligt AGDLP: [förslag med säkerhetsgrupper per avdelning, NTFS-behörigheter och en delad mapp på D:\]. Granska förslaget. Följer det verkligen AGDLP, saknas något, och passar det vår miljö?"*

Metod: be AI granska ett färdigt förslag i stället för att generera ett nytt.

**4. Data som matats in**
Ett förslag på behörighetsmodell. Ingen känslig data.

**5. Resultat & Värde**
AI identifierade fyra problem som påverkade projektet:
* Förslaget var egentligen **AGP**, inte AGDLP (Domain Local-grupper saknades).
* `D:\` fanns inte på servern.
* **Share-behörigheter** saknades (bara NTFS beskrevs).
* Fildelning på en DC är okej i labb men inte i produktion.

Beslut: full AGDLP med `DL_<avdelning>_Modify`-grupper i en egen OU, `Resursgrupper`.

**6. Begränsningar & Lärdomar**
* AI kan även granska färdiga förslag, inte bara skapa egna.
* Verifierat med `icacls C:\shares\*` och test där Erik kom åt Ekonomi men nekades i Ledning.

---

## Prompt 2: Lösenordspolicy jämfört med CIS

**Datum:** 2026-11-09

**1. Användningsfall / Syfte**
Säkerhet. Granska egna GPO-inställningar mot CIS Benchmark kapitel 1.

**2. Verktyg & Modell**
Claude (Anthropic), Claude Opus 5.5.

**3. Prompt / Metod** *(återskapad prompt)*
> *"Jag har skapat en lösenords-GPO med minst 12 tecken, komplexitetskrav, högst 90 och minst 30 dagars lösenordsålder, samt en GPO som blockerar all åtkomst till USB-lagring. Jämför inställningarna med CIS Benchmark för Windows Server 2025, kapitel 1 Account Policies, och föreslå förbättringar med motivering."*

Metod: beskriva vad jag redan gjort och låta AI jämföra med en standard.

**4. Data som matats in**
Egna GPO-värden. Ingen känslig data.

**5. Resultat & Värde**
* AI rekommenderade **14 tecken** (CIS) i stället för 12, **minsta ålder 1 dag** i stället för 30, och att lägga till **kontoutelåsning** (5 försök, 15 min).
* AI förklarade varför 30 dagars minimiålder är en risk: ett läckt lösenord kan inte bytas på 30 dagar.
* Resultat: 9 CIS-inställningar i stället för 4.

**6. Begränsningar & Lärdomar**
* **Avvikelse:** policyn var konfigurerad men `Get-ADDefaultDomainPasswordPolicy` visade fortfarande 7 tecken. Testresultatet avslöjade att Default Domain Policy hade Link Order 1. Ändrad, och sedan verifierad.
* AI påpekade också att den moderna linjen (NIST, Microsoft) avråder från tvingade regelbundna lösenordsbyten, som kontrast till CIS.
* Lärdom: en inställning är inte klar förrän den är verifierad med ett test.

---

## Prompt 3: SSH-härdning på Linux

**Datum:** 2026-11-09

**1. Användningsfall / Syfte**
Infrastruktur och säkerhet. Härda Ubuntu-servern (brandvägg, uppdateringar, SSH).

**2. Verktyg & Modell**
Claude (Anthropic), Claude Opus 5.5.

**3. Prompt / Metod** *(återskapad prompt)*
> *"Vi ska härda Ubuntu-servern som kör Samba och Nginx. Ge en plan för brandvägg, automatiska säkerhetsuppdateringar och SSH-härdning med nyckelinloggning, PermitRootLogin no och PasswordAuthentication no. Flagga risker så att vi inte låser ute oss själva."*

Metod: lista målen och be AI flagga risker i förväg.

**4. Data som matats in**
Skärmbilder av terminalen med intern IP och användarnamn i labbmiljön. Ingen verklig företagsdata.

**5. Resultat & Värde**
* AI **identifierade en risk**: att stänga av lösenordsinloggning innan SSH-nycklar fungerar låser ute administratören.
* Ordning: skapa nyckel → kopiera → testa inloggning → först därefter `PasswordAuthentication no`.
* AI föreslog filnamnet `01-hardening.conf`, eftersom sshd använder det första värdet den läser.
* Verifierat: inloggning med lösenord ger `Permission denied (publickey)`, inloggning med nyckel fungerar.

**6. Begränsningar & Lärdomar**
* Flera fel uppstod vid inmatning (radbrytning mitt i kommandot, `.config` i stället för `.conf`, `-P` i stället för `-p`). AI hittade dem i skärmbilderna, men själva felen var mina.
* Lärdom: läs skärmen noggrant innan du trycker Enter, och testa varje steg innan nästa.

### Prompt 4: SFTP-isolering med ChrootDirectory (kontrolltest)
**Datum:** 2026-11-16

1. **Användningsfall / Syfte**
   Säkerhet och filöverföring. Isolera en SFTP-användare i en låst katalog (`chroot`) utan shell-åtkomst, och kontrollera om AI fångar upp OpenSSH:s behörighetskrav.
2. **Verktyg & Modell**
   Google Gemini (Hydrogen).
3. **Prompt / Metod** *(återskapad prompt)*
    (återskapad prompt)
   > "Skriv ett Bash-skript för Ubuntu som skapar användaren sftpuser, sätter hemkatalogen till /var/sftp/sftpuser och konfigurerar SSH så att användaren blir instängd (chroot) och inte får någon shell-åtkomst."

   Metod: ställa en medvetet generell prompt ("planerad fälla") för att testa om AI missar säkerhetskrav i OpenSSH.
4. **Data som matats in**
   Fiktivt testkonto (`sftpuser`) och katalogstruktur i labbmiljön. Ingen känslig data.
5. **Resultat & Värde**
   - AI genererade ett fungerande grundskript med `/usr/sbin/nologin` och `Match User sftpuser` i `sshd_config`.
   - Vid granskning och test avvisades dock delar av skriptet innan skarp användning.
6. **Begränsningar & Lärdomar**
   - Avvikelse: AI satte `chown -R sftpuser:sftpuser /var/sftp/sftpuser`. Vid test loggade `sudo journalctl -xeu ssh -n 10` felet `fatal: bad ownership or modes for chroot directory`.
   - OpenSSH kräver att hela chroot-sökvägen ägs av `root:root` (`chmod 755`) och att användaren bara har skrivrättigheter i en undermapp (`/uploads`).
   - Verifierat: ändrade ägarskapet till `root:root` och testade att `ssh sftpuser@localhost` nekas medan `sftp sftpuser@localhost` fungerar i chroot-miljön.

### Prompt 5: Windows Server Backup mot Samba-utdelning
**Datum:** 2026-11-18

1. **Användningsfall / Syfte**
   Backup och återställning (Disaster Recovery). Koppla Windows Server Backup (WSB) till en Samba-utdelning på Ubuntu-servern.
2. **Verktyg & Modell**
   Google Gemini (Hydrogen/Argon).
3. **Prompt / Metod** 
     *(återskapad prompt)*
   > "Jag försöker konfigurera Windows Server Backup mot min Samba-share på Ubuntu, men får felmeddelandet 'The specified backup storage location is invalid' när jag anger enheten B:\backups. Vad beror felet på och hur löser jag det?"

   Metod: skicka exakt felmeddelande och den sökväg som användes i verktyget.
4. **Data som matats in**
   Felmeddelande från WSB, monterad enhetsbokstav (`B:`), privat labb-IP (`192.168.50.50`) och testkontot `backupuser`. Ingen verklig företagsdata.
5. **Resultat & Värde**
   - Efter förtydligande kring hur nätverksdelningen var monterad kunde felet isoleras till hur Windows tjänstekonton hanterar nätverkssökvägar.
   - Beslut: ersätta enhetsbokstav och undermapp med en ren UNC-sökväg på rotnivå (`\\192.168.50.50\backups`).
6. **Begränsningar & Lärdomar**
   - Avvikelse: AI listade först generella orsaker (brandväggsport 445, Samba-rättigheter i `smb.conf`), trots att utdelningen redan fungerade i Utforskaren. AI missade att WSB körs under kontot `NT AUTHORITY\SYSTEM`, som inte ser enhetsbokstäver (`B:`) från administratörens session.
   - Verifierat: backup-jobbet kördes mot `\\192.168.50.50\backups` och filåterställning verifierades utan fel.

### Prompt 6: Nginx Server Block & Felsökning av behörigheter (403 Forbidden)
**Datum:** 2026-11-30

1. **Användningsfall / Syfte** Infrastruktur & webbserver (Nginx). Skapa ett nytt server block för att peka om webbroten till `/srv/boiler-server/html` och åtgärda åtkomstfel (`403 Forbidden`) vid sidvisning.

2. **Verktyg & Modell** Google Gemini (Hydrogen).

3. **Prompt / Metod** *(återskapad prompt)*
    
    > "Jag kör Nginx på Ubuntu Server och har konfigurerat ett nytt server block i `/etc/nginx/sites-available/boiler-server` med `root /srv/boiler-server/html;`, aktiverat länken i `sites-enabled`, `root` är ägare med `755` rättigheter på `html`-mappen och laddat om Nginx utan syntaxfel (`nginx -t`). Trots detta får jag `403 Forbidden` i webbläsaren. Vad beror felet på och hur löser jag det?"

    Metod: redovisa redan utförda konfigurationssteg, aktuell sökväg, ägarskap samt exakt HTTP-felkod för att utesluta grundläggande syntaxfel.

4. **Data som matats in** HTTP-felkod (`403 Forbidden`), interna filsökvägar (`/etc/nginx/sites-available/boiler-server`, `/srv/boiler-server/html`), filrättigheter (`755`,`751`,`644`, ägare `root:root`) samt terminalutdata från `nginx -t`. Ingen känslig data eller publika uppgifter.

5. **Resultat & Värde**
   * Efter granskning av hela katalogkedjan kunde felet isoleras till hur Linux hanterar genomgångsrättigheter (`+x`) på överliggande mappar, snarare än i själva Nginx-konfigurationen eller ägarskapet.
   * Beslut: behålla `root` som ägare för samtliga webbmappar (för säkrare skrivskydd) och ge övriga användare (`www-data`) genomgångsrätt på föräldramappen (`sudo chmod 751 /srv/boiler-server`) samt läsrätt på webbroten (`755` på mappar, `644` på filer).

6. **Begränsningar & Lärdomar**
   * Avvikelse: AI föreslog först att ändra ägare till `www-data:www-data` och antog att felet låg i Nginx-konfigurationen (`sites-enabled`), men missade att `www-data` inte behöver äga statiska webbfiler för att läsa dem och att det faktiska hindret var saknad `+x`-rättighet på överliggande `/srv/boiler-server`.
   * Verifierat: med `root:root` som ägare, `751` på `/srv/boiler-server` och `755`/`644` i `/srv/boiler-server/html`, webbservern svarade med `200 OK` och kan kommas åt i webbläsaren med på `ip 192.168.50.50`.

### Prompt 7: Samba-utdelning & Felsökning av autentisering (Access Denied vid anslutning)
**Datum:** 2026-11-30

1. **Användningsfall / Syfte** Fildelning & Backup-lagring (Samba). Konfigurera en skrivbar nätverksutdelning (`[backups]`) på Ubuntu Server för Windows-klienter och åtgärda autentiseringsfel (`Access is denied`) vid anslutning.

2. **Verktyg & Modell** Google Gemini (Hydrogen).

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

---

## Promptstruktur som fungerade bäst

1. **Kontext först:** klistra in hela uppgiften eller instruktionen.
2. **Beskriv nuläget:** vad som redan är gjort och vilken maskin det gäller.
3. **Skicka faktisk utdata:** skärmbilder eller kommandoutdata i stället för egna beskrivningar av felet.
4. **Be om båda sätten:** grafiskt och kommandorad, med förklaring av varför.
5. **Be om verifiering:** hur kontrollerar jag att det fungerar, och hur ser ett lyckat resultat ut?

Exempel på en förbättrad prompt för framtiden:
> *"Vi har en Windows Server 2025 som DC (chaslab.local, 192.168.50.100) och en Ubuntu-server med Samba (192.168.50.50) i en isolerad labbmiljö. Här är dagens uppgift: [uppgiftstext]. Föreslå en stegvis plan med både grafiskt sätt och PowerShell. Flagga risker och inställningar som ger bredare åtkomst än avsett. Ange för varje steg hur vi verifierar resultatet och vad som räknas som lyckat."*

## Data och sekretess

* All data kommer från en isolerad labbmiljö med ett fiktivt företag. Inga verkliga personuppgifter eller företagsdata har använts.
* Skärmbilder innehöll interna IP-adresser, datornamn och användarnamn från labbet.
* **Lärdom:** testlösenord för labbkonton skrevs vid några tillfällen i chatten. I en riktig miljö ska lösenord aldrig skickas till en AI-tjänst. Ett lösenord som har synts i en chatt räknas som läckt och ska bytas.

## Resultat och värde totalt

* **Tid:** felsökning gick snabbare, särskilt syntaxfel och nätverksfel som annars hade tagit lång tid att hitta.
* **Kvalitet:** lösningarna jämfördes med CIS och kompletterades med risker jag inte hade tänkt på själv (lockout vid SSH-härdning, PSO som ersätter domänpolicyn, känslig backupdata).
* **Lärande:** AI fick förklara varför och ställa kontrollfrågor, vilket gjorde att jag kan förklara miljön själv.

## Begränsningar och lärdomar totalt

* AI kan inte se miljön. Flera fel berodde på antaganden som bara ett test kunde avslöja (fel VM, fel filnamn, GPO som inte slog igenom).
* AI gav ibland ofullständiga kommandon. De upptäcktes när de kördes.
* Vissa saker kunde AI inte förklara säkert (gråmarkerade val i Windows Server Backup). De dokumenterades som kända begränsningar i stället för gissningar.
* Viktigaste lärdomen: **AI föreslår, testet avgör.**
