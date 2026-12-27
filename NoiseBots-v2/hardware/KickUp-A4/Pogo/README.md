# Programmieradapter für KickUp A4

[OpenSCAD](Pogo.scad) · [Führung](guide.stl) · [Sockel](base.stl) · [Bohr- und Lötplan mit 1:1-Schablone](Loetplan.pdf)

![Führung mit sechs Kontaktstiften auf dem Sockel](Adapter.png)

Die Aufnahme ist für die A4-Platine mit gruppiertem Kontaktfeld ausgelegt. Der KickUp liegt mit den Bauteilen nach oben. Die Busanschlüsse zeigen zur Aufschrift BUS. Die beiden 2,4-mm-Bohrungen greifen über die Führungszapfen. Die Anschläge neben der Aussparung für J3 blockieren eine um 180° gedrehte Platine. Zum Programmieren die Platine vom mechanischen Halter abnehmen.

## Teile für einen Adapter

| Anzahl | Teil |
|---:|---|
| 1 + 1 | Gedruckte Führung und Sockel |
| 6 | [P75-LM3 mit Spitzkopf](https://www.adafruit.com/product/394), Schaft Ø 1 mm, Kopf Ø 1,5 mm |
| 1 | Lochraster mit isolierten Einzelaugen, 2,54 mm Raster, 11 × 8 Löcher, 1,6 mm dick |
| 4 | M2 × 6 mm mit flachem Kopf, Gewinde in den Kunststoff schneiden |
| 1 | Satz dünner flexibler Leitungen mit isolierten Enden zum WCH-LinkE |

## Montage

1. Beide STL-Dateien in mm mit flacher Unterseite auf dem Druckbett drucken. Als Ausgangswert 0,15 bis 0,2 mm Schichthöhe wählen. Zapfen Ø 2,1 mm und Bohrungen nachmessen. Zunächst ohne Kontaktstifte prüfen, dass die Platine leicht bis auf alle Auflagen gleitet.
2. Lochraster auf ca. 27,94 × 20,32 mm zuschneiden. Auf allen Seiten einen halben Rasterabstand zum Rand lassen. Die vier Befestigungslöcher gemäß PDF auf 2,4 mm aufbohren und entgraten. Die sechs mittleren Löcher müssen den Schaft ohne Kraft aufnehmen. Die Kupferaugen für die Lötstellen erhalten.
3. Die vier Sacklöcher an der Unterseite der Führung auf das zum M2-Gewindebohrer passende Kernlochmaß bringen und das Gewinde schneiden. Die Lochrasterplatine mit den Kupferaugen nach unten anschrauben. Die sechs Führungsbohrungen mit 1,15 mm Sollmaß auf freien Durchgang prüfen.
4. Die Stifte einzeln von oben mit dem festen Ende voran einsetzen. Mit der Schieblehre alle Enden auf 1,0 mm Überstand unter den Kupferaugen einstellen und fixieren. Nur am festen Ende kurz löten. Kein Zinn in den Federmechanismus laufen lassen. Die Stifte müssen einzeln zurückfedern.
5. Die Litzen gemäß der gespiegelten Lötansicht anschließen. Die Leitung durch den Schlitz im Sockel führen und zugentlasten. Die Führung mit BUS zum Kabelausgang in den Sockel setzen.

Die freie Länge der angegebenen Stifte beträgt 16,5 mm, vollständig gedrückt 14,5 mm. Bei 1,6 mm Lochraster und 1,0 mm Überstand liegt die freie Spitze 13,9 mm über der Unterseite der Führung. Die Auflage liegt bei 12,9 mm. **Die freien Spitzen sollen damit 1 mm über die Auflagen ragen.** Falls die Pinserie oder das Lochraster abweicht, vor dem Druck die Parameter in OpenSCAD anpassen.

## Anschluss und erster Versuch

Draufsicht auf die Spitzen mit BUS oben. Diese Belegung ist als gemeinsames Raster für weitere NoiseBots-v2-Aktoren vorgesehen. Die Aufnahme und die Bohrungsabstände sind KickUp-spezifisch.

| Links | Mitte | Rechts |
|---|---|---|
| GND · TP1 | SWCLK · TP3 | 3V3 · TP6 |
| NRST · TP4 | SWDIO · TP2 | BOOT0 · TP5 |

- GND, SWCLK und SWDIO mit den entsprechenden Signalen des [WCH-LinkE](https://www.olimex.com/Products/RISC-V/WCH/WCH-LinkE/) im RISC-V-Modus verbinden. NRST und BOOT0 separat herausführen und normalerweise offen lassen. Die Platine hat bereits einen BOOT0-Pulldown.
- TP6 führt direkt auf die 3,3-V-Schiene. Beim extern versorgten KickUp TP6 nur als Messpunkt verwenden. Die 3,3-V- und 5-V-Ausgänge des Programmiergeräts bleiben getrennt. Rückspeisung über den Schaltregler bei alleiniger Versorgung über TP6 ist noch ungeprüft.
- Vor dem Einschalten ohne Spule und ohne Versorgung die Ausrichtung, Kontaktierung und Isolation prüfen. Die Platine an den Rändern gleichmäßig bis zum Anschlag niederdrücken. Während des Programmierens halten. Vor dem Abheben die Versorgung abschalten und die Verbindung trennen. Für spätere Updates ist CAN vorgesehen.

## Prüfstand

In OpenSCAD wählt `part` die Baugruppe, die zwei Druckteile oder den Schnitt. Bei `part="check"` soll die Schnittmenge der geprüften Teile leer bleiben. Die nominale Prüfung umfasst die Platine mit J3, die Führung, die Stifte, den Sockel und die Lochrasterkontur. Die Auflageflächen werden um 0,02 mm getrennt, damit reine Flächenkontakte nicht als Kollision erscheinen. Lötstellen, Kabel und Drucktoleranzen sind am Muster zu prüfen. Ein realer Druck- und Programmiertest steht aus.
