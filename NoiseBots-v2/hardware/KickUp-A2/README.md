# KickUp A2 – aufsteckbare Platine mit Halterahmen

[OpenSCAD](KickUp-A2.scad) · [Rahmen drucken](frame.stl) · [Platinenattrappe drucken](gauge.stl) · [KiCad 10 · WCH](WCH/KickUp-A2-WCH.kicad_pro) · [Schaltplan](WCH/KickUp-A2-WCH.pdf) · [Simulation](vergleich.cir)

![Passprobe mit isolierendem Rahmen, zwei Schrauben an der Platine und zwei am Halter](Einbau.png)

Der Entwurf ersetzt den offenen Ausschnitt der [Variante A1](../KickUp-A1/README.md) durch J3 auf der Unterseite. Die Platine lässt sich senkrecht abnehmen. Der einteilige Rahmen bleibt dabei am KickUp. Der Quersteg hält die beiden Auflagen im richtigen Abstand. Die OpenSCAD-Darstellung zeigt die mechanisch relevanten Teile. Der [aktive Entwurf mit CH32V203F6P6](WCH/README.md) enthält Schaltplan und Netzzuordnung. Die Leiterbahnen sind noch offen. Die [SMD-Platzstudie mit ESP32-C3](SMD.md) bleibt zum Vergleich erhalten.

[Handbestückungsplan (PDF)](Handbestueckung.pdf) · [Bestückungsvarianten und Kosten](SMD.md#bestückung-bei-kleinen-stückzahlen)

[Pinbelegung und Prüfstand für den CH32V203F6P6](WCH/README.md)

## Firmware und Wartung

Beide Controller-Varianten müssen [Firmware-Updates über CAN](../../Firmware-Updates.md) unterstützen. CAN-Transceiver und Logik müssen bei gesperrter Spule betriebsbereit bleiben. Die Programmierkontakte für die erste Installation und die Reparatur des Bootloaders bleiben erhalten. Vor der Freigabe am Gate prüfen, dass auch bei Reset und abgebrochenem Update kein Impuls entsteht.

## Passprobe im stromlosen Zustand

1. Den Rahmen flach mit den Mutternaufnahmen nach oben drucken (STL im Slicer um 180° um X drehen). Zwei M2-Sechskantmuttern einsetzen. Die Taschen haben 4,3 mm Schlüsselweite und 1,8 mm Tiefe. Die Muttern müssen vollständig in den Taschen verschwinden.
2. Rahmen mit den Taschen nach unten auf die beiden vorhandenen M3-Positionen setzen. Der Abstand von 23 mm stammt aus [mnt()](../../../hardware/mechanics/actuators/act_kickup.scad). Schrauben mit flacher Kopfunterseite verwenden. Die vorhandenen Senkköpfe passen nicht auf die flachen Auflagen. Die nötige Länge aus ursprünglicher Einschraubtiefe und 2,8 mm zusätzlicher Auflage bestimmen. Wegen der Senkungen am roten Teil den Sitz der schmalen Auflageränder auf Verformung prüfen. Gewindeeingriff und Abstand zur Mechanik prüfen.
3. Die 30 × 26 × 1,6 mm große Attrappe zunächst ohne Stifte auflegen. J3 muss über den Buchsen liegen. Erst mit passender Stiftleiste erneut aufstecken. Die Platine muss ohne Schraubenzug eben aufliegen. Die Stifte dürfen am Buchsenboden nicht anstehen. Der Spulenanschluss soll keine Haltekraft aufnehmen.
4. Rechts und links je eine M2 × 4 mit flacher Kopfunterseite einsetzen. Bei 2,8 mm Rahmenhöhe und 1,6 mm Platine bleiben rechnerisch 0,4 mm zum roten Halter. Schraubenlänge bei jeder Höhenänderung neu prüfen. Kabel separat am Instrument zugentlasten. Nach dem ersten Belastungstest alle Schrauben und die Lage des Rahmens kontrollieren.

## Maße zum Abgleich

Die Platine nutzt die volle Halterbreite. Sie reicht von Y = 6 bis Y = 32 und endet damit mittig 1,3 mm vor der hinteren Halterkante. Die beiden parallelen Schienen sind je 6,6 mm breit und haben 23 mm Achsabstand. Bei direkt benachbarten KickUps die seitliche Passung prüfen, da die Platinen bei 30 mm Teilung nominell aneinanderstoßen.

Bezugspunkt ist die Achse, positive Y-Richtung zeigt zu den Busleitungen. Maße in mm.

| Element | X | Y | Bemerkung |
| --- | ---: | ---: | --- |
| M3 am Halter | ±11,5 | 0 | Rahmenbohrung Ø 3,4 |
| J3 | ±1,27 | 8,73 | Zwei Stifte nach unten, bestätigtes Raster 2,54 |
| M2 an der Platine | ±11,5 | 18 | Ø 2,4 ohne Metallisierung, Kopfbereich und Unterseite freihalten |
| C1 | 0 | 18 | Ø 8, Raster 3,5, Plus links |
| J1 und J2 | gespiegelt | 29 | [Aktorbus](../../Aktorbus.md) mit angelöteten Leitungen |

**J3 übernimmt den bewährten Anschluss des DrumBot.** Die zweipolige Buchse im Raster 2,54 mm schließt bündig mit dem KickUp ab. Sie liegt damit um die Halterdicke von 3 mm unter der Auflagefläche des Schlittens (mntTh im Altmodell). Die Stiftleiste sitzt auf der Platinenunterseite. Beim ersten Aufbau die Passung am Mittelpunkt der CAD-Öffnung prüfen und mit der gewohnten Schlagfolge auf Aussetzer und auffällige Erwärmung achten.

**Steckhöhe.** Bei angenommenen 6 mm freier Stiftlänge und 2,54 mm hohem Isolierkörper ergibt sich mit dem 2,8-mm-Schlitten eine Einstecktiefe von 6 + 2,54 − 2,8 − 3 = 2,74 mm. Der bisherige 4-mm-Schlitten hätte nur 1,54 mm zugelassen. Am Muster kontrollieren, ob die Stifte die Federkontakte sicher erreichen. Falls nötig eine Stiftleiste mit längeren Stiften wählen und die Buchsentiefe beachten.

Über den 1,8 mm tiefen Muttertaschen bleibt 1 mm Material. Der Isolierkörper endet 0,26 mm über der Halterung. Für Lötstellen und Bauteile unter der Platine stehen außerhalb der Auflagen nominal 2,8 mm zur Verfügung. Beim Aufstecken auf Freigängigkeit achten.

Die Unterseite über dem Rahmen für Bauteile und Lötenden sperren. Im Modell beträgt die Gesamthöhe bis zur Oberkante von C1 nominal 15,9 mm ab dem roten Halter. Bauteiltoleranzen, Freiraum am Ventil und mechanische Sicherung gegen Vibration berücksichtigen.

## Lokale Kapazität und optionaler Speicher

Als Platzhalter dient der [Panasonic EEU-FR1V101](https://industrial.panasonic.com/ww/products/pt/aluminum-cap-lead/models/EEUFR1V101) mit 100 µF, 35 V und 11,5 mm Gehäuselänge. C1 soll am geschützten Versorgungseingang der Treiberstufe kurze Stromspitzen abfangen. Keramische Abblockung, Freilauf, Schutz gegen Spannungsspitzen und zeitliche Begrenzung bleiben erforderlich. Pulsbelastung, Temperatur und Einschaltstrom bei vielen Aktoren prüfen.

Bei 20 auf 18 V liefert C1 ideal 3,8 mJ. Bei 3 A Stromdefizit reicht das für rund 67 µs. Für einen kräftigen Schlag über mehrere Millisekunden bleibt das [separate Puffermodul](../KickUp-A1/README.md#optionaler-puffer-im-kabel) eine Option.

Mit `ngspice -b vergleich.cir` ergibt sich beim A1-Vergleichsfall mit jetzt 100 µF je KickUp, 3 A verfügbar, 3,5 Ω, 1 mH und 12 ms ein Spannungsminimum von 9,51 V ohne externen Speicher und 18,39 V mit zusätzlichen 22 000 µF. Die Simulation nimmt C1 ideal an und erzwingt den Impuls auch bei Unterspannung. Das sind keine Messwerte.

## Modelle aktualisieren

```sh
openscad -D 'mode="frame"' -o frame.stl KickUp-A2.scad
openscad -D 'mode="gauge"' -o gauge.stl KickUp-A2.scad
```

Änderungen an Raster und Lage von J3 auch in KiCad übernehmen. Die Bestückungsseite von J3 ist B.Cu.
