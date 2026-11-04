# C. Serverhärdning & Säkerhetsåtgärder

* Vi hann inte med någon egentlig härdning, så det här är bara små delar som följde med arbetet.

## Linux

* Användarna har `nologin` och ingen lösenordsinloggning på servern.
* Rättigheterna är strikta: grupper får åtkomst, andra får ingen.
* Ej gjort: brandvägg (`ufw`), uppdateringar, SSH-härdning och CIS-kontroller.

## Windows Server

* Domänkontrollanten har statisk IP och pekar på sig själv som DNS.
* AD-användarnas lösenord följer domänens standardkrav på komplexitet.
* DSRM-lösenordet och andra lösenord dokumenteras inte i repot.
* Ej gjort: Windows Update, brandväggsregler, lösenordspolicy via GPO och CIS-kontroller.
