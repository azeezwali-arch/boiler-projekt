# B. Identitetshantering, Fildelning & Behörighetsstruktur

## Linux och Samba

* Fyra grupper, en per avdelning: `ledning`, `ekonomi`, `it`, `logistik`.
* Fyra testanvändare: `lena` (ledning), `erik` (ekonomi), `ida` (it) och `lars` (logistik). De har `nologin`, så de kan inte logga in på servern. Samba-lösenord sattes med `smbpasswd -a`.
* Mappar i `/srv/samba/` per avdelning, ägare root och gruppägare avdelningen. Rättigheterna är `3770` (SetGID och sticky bit, ingen åtkomst för andra).
* Varje delning i `smb.conf` har `valid users = @grupp`, `create mask 0660`, `directory mask 0770` och `force group`.
* Windows ansluter med `net use Z: \\192.168.50.50\ekonomi /user:erik`.
* Verifiering från Windows 11 med `net use`:

| Test | Förväntat | Resultat |
|---|---|---|
| erik → `ekonomi` | Åtkomst | ✅ "The command completed successfully" |
| erik → `ledning` | Nekas | ✅ Nekad |

* Windows visar nekandet som "The password is invalid", trots att samma lösenord fungerade mot `ekonomi`. Erik är alltså **autentiserad** (rätt lösenord), men inte **auktoriserad** för `ledning`, eftersom `valid users = @ledning` stoppar honom.
* Två lås ger Least Privilege: Sambas regler och Linux-rättigheterna på disk.

## Active Directory (chaslab.local)

* Samma fyra avdelningar som i Samba används i AD, så strukturen hänger ihop i hela miljön.
* OU-struktur:

```
chaslab.local
├── Domain Controllers
└── SkamtSido
    ├── Ledning
    ├── Ekonomi
    ├── IT
    ├── Logistik
    └── Resursgrupper

```

* En global säkerhetsgrupp per avdelning, i respektive OU: `G_Ledning`, `G_Ekonomi`, `G_IT`, `G_Logistik`. Prefixet `G_` visar att det är en grupp.
* OU:er och grupper skapades med PowerShell:

```powershell
$base = "DC=chaslab,DC=local"
New-ADOrganizationalUnit -Name "SkamtSido" -Path $base
foreach ($ou in "Ledning","Ekonomi","IT","Logistik") {
    New-ADOrganizationalUnit -Name $ou -Path "OU=SkamtSido,$base"
    New-ADGroup -Name "G_$ou" -GroupScope Global -GroupCategory Security -Path "OU=$ou,OU=SkamtSido,$base"
}
```

* Fyra användare skapades i Active Directory Users and Computers och lades i sina grupper:

| Användare | Inloggning | OU | Grupp |
|---|---|---|---|
| Lena | `lena@chaslab.local` | Ledning | G_Ledning |
| Erik | `erik@chaslab.local` | Ekonomi | G_Ekonomi |
| Ida | `ida@chaslab.local` | IT | G_IT |
| Lars | `lars@chaslab.local` | Logistik | G_Logistik |

* OU:er används för att organisera objekt och koppla GPO:er. Grupper används för behörigheter. En GPO kan kopplas till en OU men inte till en grupp.
* Behörigheter ges alltid till grupper, aldrig till enskilda användare. Byter någon avdelning flyttas personen bara mellan grupper.

### Behörighetsmodell: AGDLP

Behörigheter följer AGDLP (Account → Global → Domain Local → Permission):

```
erik → G_Ekonomi → DL_Ekonomi_Modify → C:\shares\Ekonomi (Modify)
 A         G              DL                    P
```

* **Globala grupper** (`G_`) beskriver *vem* användaren är (avdelning).
* **Domain Local-grupper** (`DL_..._Modify`) beskriver *vad* man får göra på en resurs. De ligger i OU:n `Resursgrupper`.
* Varje global grupp är medlem i motsvarande DL-grupp, och bara DL-gruppen får rättigheter på mappen.

| DL-grupp | Medlem | Rättighet |
|---|---|---|
| DL_Ledning_Modify | G_Ledning | Modify på `C:\shares\Ledning` |
| DL_Ekonomi_Modify | G_Ekonomi | Modify på `C:\shares\Ekonomi` |
| DL_IT_Modify | G_IT | Modify på `C:\shares\IT` |
| DL_Logistik_Modify | G_Logistik | Modify på `C:\shares\Logistik` |

### Fildelning på SRV-DC01

* En delning, `\\SRV-DC01\shares` (`C:\shares`), med en undermapp per avdelning.
* Två lås gäller, och det strängaste vinner:

| Lås | Inställning |
|---|---|
| Share-behörighet | Domain Admins: Full Control. Domain Users: Change + Read |
| NTFS på `C:\shares` | Arv brutet. `Users` och `CREATOR OWNER` borttagna. SYSTEM och Administrators: Full Control. Domain Users: Read & execute, *This folder only* |
| NTFS på avdelningsmappar | Ärver SYSTEM och Administrators. Respektive `DL_..._Modify`: Modify |

* Ingen vanlig användare har Full Control.
* I produktion bör fildelning ligga på en separat filserver, inte på domänkontrollanten.

### Windows 11-klient

* Windows 11 Pro, ansluten till `chaslab.local` (Home-utgåvan kan inte gå med i en domän och uppgraderades).
* DNS pekar på `192.168.50.100`, och klienten synkar tiden mot DC:n.

### Verifiering

| Test | Förväntat | Resultat |
|---|---|---|
| Erik skapar fil i `\\SRV-DC01\shares\Ekonomi` | Åtkomst | ✅ |
| Erik öppnar `\\SRV-DC01\shares\Ledning` | Nekas | ✅ |
| `gpresult /r` som Erik | `OU=Ekonomi`, `G_Ekonomi`, `SRV-DC01` | ✅ |
| `icacls C:\shares\*` | En DL-grupp per mapp | ✅ |

## Felsökning

* Under arbetet uppstod ett antal fel, bland annat kring DNS, behörigheter, Windows-utgåva och GPO-länkordning.
* Jag använde Claude AI som stöd för att analysera felmeddelanden och skärmbilder och ta fram lösningar. Alla lösningar verifierades i labbmiljön.

* Lärdom: röd `>` och fortsättningsrad i PowerShell betyder att en sträng, klammer eller parentes inte är stängd. Räkna citattecken och klamrar parvis.
