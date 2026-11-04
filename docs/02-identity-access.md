# 02 – Identitet och åtkomst (Active Directory)

## Syfte
Skämt & Sido Transport AB behöver central identitets- och behörighetshantering. Vi använder **Active Directory Domain Services (AD DS)** på domänkontrollanten SRV-DC01 så att användare, grupper och datorer hanteras från ett ställe.

Strukturen följer principen **Least Privilege**: varje användare får bara åtkomst till det som hör till den egna avdelningen. Avdelningarna är desamma som i Samba-fildelningen på Linux-servern, så identiteter och behörigheter hänger ihop i hela miljön.

## Installation av AD DS (sammanfattning)
1. Statisk IP (`192.168.50.100`) och datornamn `SRV-DC01` sattes **innan** befordran, eftersom namn och IP registreras i AD och DNS.
2. Rollen **Active Directory Domain Services** installerades via *Server Manager → Add Roles and Features* (inklusive DNS Server och Management Tools).
3. Servern befordrades till domänkontrollant: *Add a new forest*, root domain `chaslab.local`, functional level Windows Server 2025, med **DNS server** och **Global Catalog** aktiverade.
4. DSRM-lösenord sattes och förvaras separat (inte i repot).

## Verifiering
| Kontroll | Resultat |
|---|---|
| `dcdiag /v` | Godkänt, bl.a. `passed test LocatorCheck` och `passed test Intersite` |
| DC-lokalisering | SRV-DC01 hittas som PDC, KDC och Time Server för `chaslab.local` |
| AD-verktyg | Active Directory Users and Computers och DNS Manager öppnas |
| DNS | Zonen `chaslab.local` finns under Forward Lookup Zones med `_msdcs`-poster |

## OU-struktur
```
chaslab.local
├── Domain Controllers        (standard)
└── SkamtSido
    ├── Ledning
    ├── Ekonomi
    ├── IT
    └── Logistik
```
**Varför OU:er?** OU:er används för att organisera objekt och för att koppla **GPO:er** och delegera administration per avdelning. En GPO kan kopplas till en OU, men inte till en grupp.

## Grupper
| Grupp | OU | Scope | Typ | Syfte |
|---|---|---|---|---|
| G_Ledning | Ledning | Global | Security | Behörigheter för ledningen |
| G_Ekonomi | Ekonomi | Global | Security | Behörigheter för ekonomi |
| G_IT | IT | Global | Security | Behörigheter för IT |
| G_Logistik | Logistik | Global | Security | Behörigheter för logistik |

**Namnstandard:** prefixet `G_` visar direkt att objektet är en grupp.
**Varför grupper?** Behörigheter ges alltid till grupper, aldrig till enskilda användare. När någon byter avdelning flyttas personen bara mellan grupper.

## Användare
| Användare | Inloggning | OU | Gruppmedlemskap |
|---|---|---|---|
| Lena | `lena@chaslab.local` | Ledning | G_Ledning |
| Erik | `erik@chaslab.local` | Ekonomi | G_Ekonomi |
| Ida | `ida@chaslab.local` | IT | G_IT |
| Lars | `lars@chaslab.local` | Logistik | G_Logistik |

Lösenord följer domänens standardpolicy för komplexitet och dokumenteras inte i repot.

## Hur objekten skapades
- OU:er och grupper skapades med PowerShell, se `scripts/create-ad-structure.ps1`.
- Användare skapades i **Active Directory Users and Computers** och lades till i sina grupper via *Add to a group*.
