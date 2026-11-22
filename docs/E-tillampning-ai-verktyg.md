# E. Tillämpning av AI-verktyg

Dokumentation av hur generativ AI har använts vid konfiguration och felsökning av servrarna i projektet, hur förslagen verifierades mot egna testresultat och när förslagen avvek (kursmål 13).

## Översikt

| Del | Beskrivning |
|---|---|
| Verktyg | Claude (Anthropic) i Claude-appen. Modell enligt sessionen: Claude Opus 5.5 |
| Användning | Planering, förklaring av begrepp, kommandon, felsökning via skärmbilder, granskning mot CIS, dokumentation |
| Arbetssätt | AI fick agera lärare: förklara *varför*, visa både grafiskt sätt och kommandorad, och ställa kontrollfrågor |
| Verifiering | Varje förslag kördes i labbmiljön och kontrollerades med ett eget test (se varje prompt) |
| Promptkälla | Promptarna nedan är **återskapade**: omformulerade och förtydligade utifrån de faktiska promptarna i chatthistoriken. Innehåll, syfte och resultat är desamma |

## Sammanfattning: när AI:s förslag avvek från testresultatet

| # | AI:s förslag eller antagande | Vad testet visade | Åtgärd |
|---|---|---|---|
| 1 | DC på `192.168.50.10` och Internal Network | Lärarens instruktion krävde `192.168.50.100` och NAT Network | Lärarens värden användes |
| 2 | Lösenords-GPO skulle gälla direkt | `Get-ADDefaultDomainPasswordPolicy` visade fortfarande 7 tecken | Link Order ändrades så att GPO:n vann över Default Domain Policy |
| 3 | PSO för Domain Admins var korrekt skapat | `Get-ADUserResultantPasswordPolicy` visade 7 tecken och 0 i utelåsning | Värdena rättades till 20 tecken och 3 försök |
| 4 | `Get-WBSchedule` kunde köras direkt | Kommandot frågade efter en parameter | Rätt kommando: `Get-WBPolicy \| Get-WBSchedule` |
| 5 | System State kunde backas upp tillsammans med filerna | Backupen hängde på "Scanning file system" | Isoleringstest: backup av bara `C:\shares` fungerade. System State dokumenterades som begränsning |
| 6 | Testfilen `test-erik.txt` fanns | `Get-FileHash` hittade ingen fil | `dir` visade att filen hette `test-erik.txt.txt` (dold filändelse) |
| 7 | Schemaguiden kunde använda Samba-kontot `svc_backup` | Fel: *"user name is not recognized by the local computer"* | Kontot skapades även i AD |

---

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

**3. Prompt / Metod** 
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

**3. Prompt / Metod** 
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

---

## Prompt 4: Backupplan och skydd av backupdata

**Datum:** 2026-11-17

**1. Användningsfall / Syfte**
Infrastruktur och DR. Planera backup av Windows Server till Ubuntu via Samba.

**2. Verktyg & Modell**
Claude (Anthropic), Claude Opus 5.5.

**3. Prompt / Metod** 
> *"Här är dagens uppgift om backup och katastrofåterställning: [uppgiftstext]. Backupen av Windows Server ska schemaläggas med Windows Server Backup och sparas på Ubuntu-servern via Samba. Ge en stegvis plan, och flagga säkerhetsrisker med backupdatan och begränsningar i lösningen."*

**4. Data som matats in**
Uppgiftstext och övningsinstruktioner. Ingen känslig data.

**5. Resultat & Värde**
AI gav rekommendationer som ändrade lösningen:
* **40 GB** backup-disk i stället för övningens 5 GB, eftersom en System State-backup ofta är 10–15 GB.
* **Risk:** en DC-backup kan innehålla AD-databasen med lösenords-hashar. Därför ett eget tjänstekonto `svc_backup`, mappen med `700` och `browseable = no`.
* **Begränsning:** Windows Server Backup sparar bara en version på en nätverksmapp. Dokumenterad, med rekommendation om 3-2-1-regeln.

**6. Begränsningar & Lärdomar**
* **Avvikelse:** backupen med System State hängde sig. Felsökt med VSS-kontroll och ett **isoleringstest** (bara `C:\shares`), vilket visade att nätverk, Samba och disk fungerade. System State dokumenterades som begränsning.
* **Avvikelse:** schemaguiden kunde inte använda Samba-kontot. AI förklarade att Windows behöver känna till kontot som kör uppgiften. Lösning: `svc_backup` i AD, medlem i Backup Operators och inte Domain Admins.

---

## Prompt 5: Prioritering av risker efter säkerhetsgranskning

**Datum:** 2026-11-22

**1. Användningsfall / Syfte**
Säkerhetsanalys. Tolka resultatet från Lynis och välja de viktigaste åtgärderna.

**2. Verktyg & Modell**
Claude (Anthropic), Claude Opus 5.5.

**3. Prompt / Metod** 
> *"Här är resultatet från en Lynis-granskning av vår Ubuntu-server: [skärmbilder av Hardening index 63 och listan med warnings och suggestions]. Förklara hur resultatet ska läsas, välj ut de tre högst prioriterade riskerna med motivering och föreslå åtgärder."*

Metod: skicka verktygets faktiska utdata i stället för att beskriva den.

**4. Data som matats in**
Lynis-utdata från labbservern. Ingen verklig företagsdata.

**5. Resultat & Värde**
Tre prioriterade risker med motivering:
1. Sårbara paket (enda warningen). Åtgärdat med `apt full-upgrade`.
2. Okrypterad trafik (HTTP och Samba). Dokumenterat som rekommendation.
3. Ingen spärr mot lösenordsgissning. Åtgärdat med fail2ban.

Efter åtgärderna: **Hardening index 63 → 72**.

**6. Begränsningar & Lärdomar**
* AI avrådde från att spärra `squashfs` trots att CIS nämner den, eftersom Ubuntu använder den för snap-paket. **CIS ska anpassas efter systemet, inte följas blint.**
* AI motiverade varför GRUB-lösenord prioriterades lägre (kräver fysisk åtkomst). Prioriteringen är en bedömning, inte ett facit.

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