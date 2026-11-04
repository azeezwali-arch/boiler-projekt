# 01 – Arkitektur

## Översikt
Skämt & Sido Transport AB:s labbmiljö körs i VirtualBox på ett gemensamt **NAT Network** (`192.168.50.0/24`). Miljön består av en Windows-domänkontrollant för central identitetshantering, en Linux-server för webb och fildelning samt en Windows-klient.

## Domän
| Egenskap | Värde |
|---|---|
| Domännamn (FQDN) | `chaslab.local` |
| NetBIOS-namn | `CHASLAB` |
| Forest/Domain functional level | Windows Server 2025 |

## Servrar och klienter
| Hostname | OS | IP-adress | Roller / tjänster |
|---|---|---|---|
| SRV-DC01 | Windows Server 2025 Standard Evaluation (Desktop Experience) | `192.168.50.100` (statisk) | AD DS, DNS, Global Catalog |
| Ubuntu-server | Ubuntu Server | `192.168.50.50` (statisk) | Nginx (webb), Samba (SMB-fildelning) |
| Windows-klient | Windows 11 Pro | `192.168.50.51` | Klient |

## IP-plan
| Inställning | Värde |
|---|---|
| Nätverk | `192.168.50.0/24` |
| Subnätmask | `255.255.255.0` |
| Default gateway | `192.168.50.1` (VirtualBox NAT Network) |
| DHCP i labbnätet | `192.168.50.2` (VirtualBox inbyggda DHCP) |
| DNS för SRV-DC01 | Preferred `127.0.0.1`, Alternate `1.1.1.1` |

> Servrar har statiska IP-adresser eftersom klienter och DNS måste kunna hitta dem på samma adress hela tiden.

## Virtuell hårdvara – SRV-DC01
| Resurs | Värde |
|---|---|
| Hypervisor | Oracle VirtualBox (Intel MacBook Pro, x86_64) |
| RAM | 4 GB |
| vCPU | 2 |
| Disk | 60 GB (GPT) |
| Firmware | UEFI aktiverat, TPM 2.0 |
| Nätverk | 1 nätverkskort, NAT Network |

## Topologi
```
                 [ VirtualBox NAT Network 192.168.50.0/24 ]
                         Gateway 192.168.50.1
                                  |
        +-------------------------+--------------------------+
        |                         |                          |
 SRV-DC01                  Ubuntu-server               Windows 11-klient
 192.168.50.100            192.168.50.50               192.168.50.51
 AD DS, DNS, GC            Nginx, Samba                Domänklient
```

## Snapshots
| Namn | När |
|---|---|
| `DC-fungerande-ADDS` | Efter befordran till DC och verifiering med `dcdiag` |
| `AD-struktur-klar` | Efter att OU:er, grupper och användare skapats |
