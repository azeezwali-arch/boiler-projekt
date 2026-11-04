# 06 – Felsökning

Logg över problem som uppstod vid driftsättningen av SRV-DC01 och hur de löstes.

## 1. VM:en startade inte från installations-ISO:n
| | |
|---|---|
| **Symptom** | `BdsDxe: No bootable option or device was found` och VirtualBox-dialogen "The virtual machine failed to boot". |
| **Orsak** | Windows-installationen visar *"Press any key to boot from CD or DVD"* i några sekunder. Ingen tangent trycktes i tid, så VM:en försökte starta från den tomma hårddisken. |
| **Lösning** | Stängde av VM:en helt, startade om, klickade direkt i VM-fönstret och tryckte på mellanslag upprepade gånger tills installationen startade. |
| **Lärdom** | Ett UEFI-bootfel betyder inte att ISO:n eller hårdvaran är fel. Kontrollera först vad skärmen faktiskt ber om. |

## 2. Ctrl+Alt+Delete fungerade inte på Mac
| | |
|---|---|
| **Symptom** | Kunde inte låsa upp inloggningsskärmen på servern. |
| **Lösning** | VirtualBox-menyn *Input → Keyboard → Insert Ctrl-Alt-Del*. |

## 3. Fel tidszon på servern
| | |
|---|---|
| **Symptom** | Klockan visade fel tid jämfört med lokal tid. |
| **Lösning** | Ändrade tidszon till Stockholm under *Settings → Time & language*. |
| **Lärdom** | Kerberos-autentisering i AD misslyckas om tiden skiljer mer än 5 minuter mellan klient och DC. |

## 4. PowerShell körde inte kommandot (fortsättningsrad)
| | |
|---|---|
| **Symptom** | Enter gav bara en ny rad i stället för att köra kommandot, och `>` i prompten var röd. |
| **Orsak 1** | Stavfel: `New/ADGroup` i stället för `New-ADGroup`. |
| **Orsak 2** | Ett saknat citattecken: `"Logistik)` i stället för `"Logistik")`. PowerShell tolkade resten av raden som text och väntade på att strängen skulle stängas. |
| **Lösning** | Avbröt med `Ctrl + C`, hämtade raden med pil upp och lade till det saknade `"`. |
| **Lärdom** | Röd `>` och fortsättningsrad i PowerShell betyder osluten sträng, klammer eller parentes. Räkna citattecken och klamrar parvis. |

## 5. Svåra tecken på svenskt tangentbord i VM:en
| | |
|---|---|
| **Symptom** | Tecken som `\`, `{` och `}` gick inte att skriva direkt. |
| **Lösning** | Använde Windows skärmtangentbord (On-Screen Keyboard). |
