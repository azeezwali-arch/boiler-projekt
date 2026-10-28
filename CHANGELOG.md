# Changelog

Alla betydande ändringar i detta projekt dokumenteras i denna fil.

## 2026-10-07

En Ubuntu VM var uppsatt och funktiontestad. Vi har även fixat Github med olika branches. Detta är för att undvika merge conflicts och testa miljön innan man laddar in på produktion (main).

## 2026-10-14

Vi har satt upp en NGINX webbserver för att påbörja ett arbete på webbserver/hemsidor. Vi satte detta VM på detta nätverket:

### Nätverk

| IP-adress     | Subnet-mask   | Gateway      |
| ------------- | ------------- | ------------ |
| 192.168.50.50 | 255.255.255.0 | 192.168.50.2 |

### Nginx Webbserver

Vi har fått Nginx att fungera och vi har verkställt att den kan återproduceras i andra system och även att man kan ha flera webbsidor i samma mapp.

| Tjänst | Port        |       Status       |
| ------ | ----------- | :----------------: |
| Nginx  | `80`, `443` | :white_check_mark: |

## 2026-10-15

Dokumenterade avstängning av Ubuntus telemetri i [hardening-guide.md](docs/hardening-guide.md). Städade upp lite i dokumenteringen på `CHANGELOG.md` och `hardening-guide.md`. OBS! Inget är uppladdat i `main` än.

## 2026-10-21

Bestämmelser om att struktuera om Github. Allt har mer eller mindre mappar för sin respektive funktion. Testning av Linux/Ubuntu och samspelet mellan SMB/Samba och NFS. Var vänligen att navigera till [Docs](/docs/) för djupgående info.

## 2026-10-28

Testning och uppsättning av Windows Server, Active Directory och Domain controller. Servern har domän-namnet `chaslab.local` och har DNS, AD/DS. Vi har även lagt till användare och grupper. Domänen/AD är struktuerad i relevanta OU eller ja, "grenar" och "träd" i folkmun. Var vänligen att hänvisa till [Dokumentationen om Windows server 2025](/docs/A.%20Serverinstallation%20&%20Systemkonfiguration.md#Windows-Server-2025)

Renovering och struktuering av Github är vi nog nöjda med. Även tillagt lite härdningar och säkerhetsåtgärder i [Serverhärdning (Hardening) & Säkerhetsåtgärder](/docs/C.%20Serverhärdning%20(Hardening)%20&%20Säkerhetsåtgärder.md). Där går jag/vi genom hashat lösenord och Linux brandväggen "UFW".