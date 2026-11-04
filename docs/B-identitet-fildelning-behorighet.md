# B. Identitetshantering, Fildelning & Behörighetsstruktur

## Linux och Samba

* Fyra grupper, en per avdelning: `ledning`, `ekonomi`, `it`, `logistik`.
* Fyra testanvändare: `lena` (ledning), `erik` (ekonomi), `ida` (it) och `lars` (logistik). De har `nologin`, så de kan inte logga in på servern. Samba-lösenord sattes med `smbpasswd -a`.
* Mappar i `/srv/samba/` per avdelning, ägare root och gruppägare avdelningen. Rättigheterna är `3770` (SetGID och sticky bit, ingen åtkomst för andra).
* Varje delning i `smb.conf` har `valid users = @grupp`, `create mask 0660`, `directory mask 0770` och `force group`.
* Windows ansluter med `net use Z: \\192.168.50.50\ekonomi /user:erik`.
* Erik kom åt `ekonomi`. Testen att han nekas i andra mappar är inte gjorda än.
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
    └── Logistik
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
* Windows 11 är inte ansluten till domänen än.

## Felsökning

| Problem | Orsak | Lösning |
|---|---|---|
| PowerShell körde inte kommandot, Enter gav bara en ny rad och `>` i prompten var röd | Stavfel `New/ADGroup` i stället för `New-ADGroup`, och ett saknat citattecken: `"Logistik)` i stället för `"Logistik")` | Avbröt med `Ctrl + C`, hämtade raden med pil upp och rättade den |

* Lärdom: röd `>` och fortsättningsrad i PowerShell betyder att en sträng, klammer eller parentes inte är stängd. Räkna citattecken och klamrar parvis.
