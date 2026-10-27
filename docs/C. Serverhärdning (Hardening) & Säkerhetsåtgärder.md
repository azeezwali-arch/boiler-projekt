# Serverhärdning
**Hashad lösenord:** På Autoinstall.yaml så har jag hashat lösenord så att det ej går att avläsa direkt/plain-text.
**Specifierade behörigheter:** Vid mer info, kolla dokumentationen [B. Identitetshantering, Fildelning & Behörighetsstruktur](/docs/B.%20Identitetshantering,%20Fildelning%20&%20Behörighetsstruktur.md). Men att avskilja användare och grupper till respektive mappar och filer förhindrar olovlig åtkomst.

# Säkerhetsåtgärder
**Linux brandväggen UFW:** Har installerat `UFW`. Har låst upp "Nginx Full"( `80,443/TCP` ), "SSH/OpenSSH"(`22/TCP`)