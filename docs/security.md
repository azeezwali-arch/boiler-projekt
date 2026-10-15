# Säkerhetsförändringar

## 2026-10-14

Efter man har installerat NGINX webbserver kan det vara bra att täppa igen alla portar förutom 80 och 443. Vi kan göra "sudo ufw allow 'Nginx Full'" på terminalen för att öppna 80(HTTP) och 443 (HTTPS). Koll gärna med Sudo allow status.

```
auto@ubuntu-lab:~$ sudo ufw allow 'Nginx Full'
Rules updated
Rules updated (v6)
auto@ubuntu-lab:~$ sudo ufw status
Status: inactive
auto@ubuntu-lab:~$ sudo ufw enable
Firewall is active and enabled on system startup
auto@ubuntu-lab:~$ sudo ufw status
Status: active

To                         Action      From
--                         ------      ----
Nginx Full                 ALLOW       Anywhere                  
Nginx Full (v6)            ALLOW       Anywhere (v6)             

auto@ubuntu-lab:~$ 

```
**Tillägg**: Får se om det blir någon hardening eller annan säkerhetåtgärd så som SSO. Vi får se vad kursen erbjuder!