# A. Serverinstallation & Systemkonfiguration

## Linux-infrastruktur (webbserver & fildelning)

* Ubuntu Server i VirtualBox är installerad och körs som server (`192.168.50.50`). Windows 11 (x64) ligger i en separat VM på samma nätverk (`192.168.50.51`) och fungerar som klient.
* Samba är installerat och kör (`smbd` är `active (running)`).
* Nginx på Ubuntu-VM:en med sajten "projekt" gjordes tidigare i projektet (webbrot `/var/www/projekt`, `server_name projekt.com`).
* Det är inte gjort än: NFS och Autoinstall. Windows 11 är bara klient, inte server.

## Windows Server (Active Directory & identitet)

* Windows Server 2025 Standard Evaluation (Desktop Experience) är installerad i en egen VM, `SRV-DC01`.
* VM-inställningar: 4 GB RAM, 2 vCPU, 60 GB disk, UEFI och TPM 2.0 aktiverat, ett nätverkskort på NAT Network (`192.168.50.0/24`).
* Statisk IP sattes innan servern blev domänkontrollant:

| Inställning | Värde |
|---|---|
| IP-adress | `192.168.50.100` |
| Subnätmask | `255.255.255.0` |
| Default gateway | `192.168.50.1` |
| Preferred DNS | `127.0.0.1` (servern är själv DNS-server) |
| Alternate DNS | `1.1.1.1` |

* Datornamnet byttes till `SRV-DC01` och tidszonen sattes till Stockholm.
* Rollen Active Directory Domain Services installerades med DNS Server och Management Tools.
* Servern befordrades till domänkontrollant med en ny forest:

| Inställning | Värde |
|---|---|
| Domän (FQDN) | `chaslab.local` |
| NetBIOS | `CHASLAB` |
| Functional level | Windows Server 2025 |
| Roller | AD DS, DNS, Global Catalog |

* Verifiering: `dcdiag /v` gick igenom (bl.a. `LocatorCheck` och `Intersite`). Active Directory Users and Computers och DNS Manager öppnas, och zonen `chaslab.local` med `_msdcs`-poster finns.

## Översikt av miljön

* Alla VM:ar körs i Oracle VirtualBox på en Intel MacBook Pro (x86_64).

| Hostname | OS | IP-adress | Roll |
|---|---|---|---|
| SRV-DC01 | Windows Server 2025 | `192.168.50.100` (statisk) | AD DS, DNS, Global Catalog |
| Ubuntu-server | Ubuntu Server | `192.168.50.50` (statisk) | Nginx, Samba |
| Windows-klient | Windows 11 Pro | `192.168.50.51` | Klient |

| Nätverk | Värde |
|---|---|
| Nät | `192.168.50.0/24` |
| Gateway | `192.168.50.1` (VirtualBox NAT Network) |
| DHCP | `192.168.50.2` (VirtualBox inbyggda DHCP) |

* Servrar har statiska IP-adresser eftersom klienter och DNS måste hitta dem på samma adress hela tiden.

```
              [ VirtualBox-nät 192.168.50.0/24 ]
                    Gateway 192.168.50.1
                             |
     +-----------------------+-----------------------+
     |                       |                       |
 SRV-DC01              Ubuntu-server          Windows 11-klient
 192.168.50.100        192.168.50.50          192.168.50.51
 AD DS, DNS, GC        Nginx, Samba           Klient
```

## Felsökning

| Problem | Orsak | Lösning |
|---|---|---|
| Windows kunde inte nå Samba-delningen | Behövde verifiera nätverk och tjänst | `ping 192.168.50.50`, `Test-NetConnection 192.168.50.50 -Port 445`, omstart av `smbd` |
| Kunde inte skriva `\`, `{` och `}` i VM:en | Svenskt tangentbord på Mac i VM | Windows skärmtangentbord |
| SRV-DC01 startade inte från ISO (`No bootable option or device was found`) | Ingen tangent trycktes vid *"Press any key to boot from CD or DVD"*, så VM:en försökte starta från tom disk | Startade om och tryckte på mellanslag direkt i VM-fönstret |
| Ctrl+Alt+Delete fungerade inte | Mac-tangentbord | VirtualBox *Input → Keyboard → Insert Ctrl-Alt-Del* |
| Fel tid på servern | Fel tidszon efter installation | Bytte till Stockholm. Viktigt för Kerberos, som kräver max 5 minuters tidsskillnad mellan klient och DC |
