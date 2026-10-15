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