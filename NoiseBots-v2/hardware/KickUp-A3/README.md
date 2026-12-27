# KickUp A3 – Einzelimpuls mit TIM3

[KiCad-Projekt](KickUp-A3.kicad_pro) · [Schaltplan](KickUp-A3.kicad_sch) · [PDF](KickUp-A3.pdf) · [Platine](KickUp-A3.kicad_pcb) · [Platzierung](Platzierung.csv) · [Oberseite](Oberseite.png) · [Unterseite](Unterseite.png)

[Kostenvergleich für Versorgung und MOSFET](Kostenvergleich.md) · Für das erste Muster bleiben 5 V und Gate-Treiber erhalten.

Vorschlag für den ersten Versuch. Die Firmware wählt die Anschlagdauer. Der interne Timer beendet den Puls ohne weiteren Interrupt oder CAN-Befehl, solange er korrekt konfiguriert bleibt und sein Takt läuft. Bei einem dauerhaft auf High geschalteten PA6 oder einem im Puls angehaltenen Timer fehlt die unabhängige Abschaltung von [A2 WCH](../KickUp-A2/WCH/README.md). Für den Versuchsaufbau die Versorgung direkt abschaltbar halten.

## Änderungen gegenüber A2 WCH

- U5, U6, R5 bis R10, R16, C18 und C19 entfallen. Beim Vergleichspreis von 3,65 € pro [LTC6993-1 bei Farnell](https://at.farnell.com/en-AT/analog-devices/ltc6993cs6-1-trmpbf/multivibrtr-monostable-5-5v-tsot/dp/4023662) ab zehn Stück sparen allein die beiden ICs etwa 7,30 € pro Aktor.
- PA6 führt HIT direkt an IN+ von U7. IN− liegt an Masse gemäß [TI UCC27517A](https://www.ti.com/lit/ds/symlink/ucc27517a.pdf#page=13). R11 zieht einen hochohmigen Eingang auf Low, R12 entlädt das Gate. D1 bleibt als Freilaufdiode erhalten.
- Die 30 × 26 mm große Platine behält Befestigung, J3 auf der Unterseite, C1 mit 100 µF / 35 V und den [A2-Halter](../KickUp-A2/KickUp-A2.scad). Das A2-Modell dient nur als mechanische Referenz. Die A3-Bestückung zeigen die verlinkten KiCad-Ansichten.

## Firmware und Prüfung

Der [CAN-Empfänger](../../firmware/aktorbus/aktorbus.hpp) akzeptiert im Versuchsprofil 1 bis 12 ms bei mindestens 80 ms zwischen zwei Starts. Zu frühe Befehle verfallen. Diese Werte brauchen noch einen thermischen Versuch an der gewickelten Spule.

1. Beim Booten, während [CAN-Updates](../../Firmware-Updates.md) und bei Fehlern HIT auf Low halten. Eine eigene A3-Zielkennung verwenden. Watchdog vor Freigabe starten. Nach Reset mindestens 80 ms bis zur ersten Freigabe warten.
2. Nur bei freier Ausgangsstufe und stehendem Timer einen Start akzeptieren. Für [PA6 / TIM3_CH1](https://www.hestore.eu/en/prod_getfile.php?id=17116#page=28) den tatsächlichen Timer-Eingangstakt einschließlich APB-Teiler berücksichtigen. Bei ungültigem Ergebnis von [planTim3](../../firmware/aktorbus/tim3.hpp) den Ausgang gesperrt lassen.
3. [TIM3 im Einzelimpulsmodus](https://datasheet.lcsc.com/datasheet/pdf/7ef753c9c75610fc1b1cc66ea4599f78.pdf?productCode=C5713556#page=243) aufwärts zählen lassen. PWM2 aktiv High, 1 MHz, CCR1 = 1, ARR = gewünschte Mikrosekunden. Bei gesperrtem Ausgang Register per Update übernehmen und Zähler auf null setzen. Nach Freigabe und Start folgt zuerst 1 µs Low. Beim Überlauf soll der Zähler bei null stehen bleiben. Bei STOP sofort Low erzwingen. Bloßes Anhalten kann High stehen lassen.
4. Zuerst ohne Spule PA6 und Gate am Oszilloskop messen. 1, 6 und 12 ms, Telegramme alle 5 ms, blockierte Hauptschleife bei laufendem Timer, STOP während High, Reset, Unterspannung und Update prüfen. Erst danach mit strombegrenzter Versorgung kurze Einzelanschläge testen und Strom, Abschaltspannung und Erwärmung messen.

Der [Host-Test](../../firmware/aktorbus/test.cpp) prüft die Berechnung und die CAN-Logik. Aus dem Verzeichnis `NoiseBots-v2/firmware/aktorbus` ausführen.

```sh
g++ -std=c++11 -Wall -Wextra -Werror -pedantic test.cpp -o /tmp/noisebots-test && /tmp/noisebots-test
```

Der CH32-Treiber und die Messungen stehen aus. KiCad meldet 0 ERC-Fehler, 0 Warnungen und 0 Abweichungen zwischen Schaltplan und Platine. 94 Verbindungen sind offen. Vor Fertigung sind unter anderem Routing, F1, Eingangsschutz und Quarzlast zu klären.
