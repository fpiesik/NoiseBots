# KickUp A2 – Bauteilauswahl und Platzierung

[KiCad 10](KickUp-A2.kicad_pcb) · [Positionen und Bauteilwerte](Platzierung.csv) · [Mechanik](README.md) · [Prüfskript](platzpruefung.py)

| Oberseite | Unterseite, von unten gesehen |
| --- | --- |
| ![KiCad-Ansicht von oben](Oberseite.png) | ![KiCad-Ansicht von unten](Unterseite.png) |

**Ergebnis der Platzprobe**  
Auf 30 × 26 mm sind 34 neue SMD-Bauteile oben und 16 unten sowie sechs rückseitige Prüfpunkte platziert. Die beiden Vieraderanschlüsse liegen in den Bildern oben, die zweipolige Stiftleiste J3 unten. C1, J3, die Bohrungen für die Buskabel und die beiden M2-Schrauben bleiben an den vereinbarten Positionen. Die rückseitigen Prüfpunkte sind vor der Montage zugänglich. Die Abbildungen zeigen die Platine ohne Rahmen, Kabel und Schrauben.

**Stand**  
Die Datei ist eine mechanische Platzstudie ohne Netzliste und Leiterbahnen. Die Footprints sind vorläufige Platzhalter in KiCad und als reine Platinenelemente gekennzeichnet. Bei der Übernahme in den Schaltplan die Zuordnung zu den Symbolen herstellen und die Platzhalter ersetzen. Die Referenzen gelten für A2. Die Schaltung von A0 hat eine eigene Nummerierung.

## Bestückung bei kleinen Stückzahlen

[Bestückungsplan für die Unterseite (PDF)](Handbestueckung.pdf)

Für den Prototyp empfiehlt sich eine einseitige Maschinenbestückung oben. Die Unterseite hat zehn passive Bauteile in 0603 (1,6 × 0,8 mm), zwei in 0805 sowie U4, U5, U6 und D2 mit zugänglichen Anschlüssen. Diese 16 Bauteile haben zusammen 47 Lötstellen. Bei manueller Montage zuerst die kleinen SMD-Teile, dann die übrigen SMD-Teile und zuletzt Elko, Stiftleiste und Kabel einsetzen. Dieselben Footprints sind für die spätere beidseitige Maschinenbestückung vorgesehen.

Wer die ganze Platine selbst bestücken möchte, sollte oben mit Schablone, Paste und Reflow arbeiten. Besonders das mittlere Massepad von U3 ist mit einem Lötkolben nicht direkt erreichbar. Für reine Handlötung mit dem Kolben wäre ein vorbestücktes Controllermodul eine eigene mechanische Variante.

### Preisvergleich für die Planung

Die [JLCPCB-Preisliste](https://jlcpcb.com/help/article/pcb-assembly-price) nennt für Einrichtung und Schablone zusammen 8,18 + 1,53 USD einseitig im Economic-Tarif bzw. 51,12 + 16,42 USD beidseitig im Standard-Tarif. Der Vergleich setzt einen Auftrag mit einem Design voraus. Die [Fertigungsgrenzen](https://jlcpcb.com/capabilities/pcb-assembly-capabilities) erlauben die 30 × 26 mm große Einzelplatine im Economic-Tarif. Für Standard ist die Mindestgröße 70 × 70 mm zu berücksichtigen, also einen Nutzen oder Fertigungsrand mit dem Bestücker klären.

| Platinen | Einseitig pro Platine | Beidseitig pro Platine |
| ---: | ---: | ---: |
| 5 | 1,94 USD | 13,51 USD |
| 10 | 0,97 USD | 6,75 USD |
| 20 | 0,49 USD | 3,38 USD |

Nur die beiden Grundgebühren sind umgelegt. Leiterplatten, Teile, Bestückung, Röntgenprüfung, Bauteilzuführungen, mögliche Zusatzgebühren, Versand und Steuern kommen hinzu. Beispielsweise verlangt JLCPCB bei Economic 3,07 USD pro Extended-Typ. Die genauen Bauteilnummern und die Bestückungsdaten sind noch offen. Das ist kein Angebot.

Ein eigener Kostenpunkt sind die zwei Zeitglieder. [Farnell Österreich](https://at.farnell.com/en-AT/analog-devices/ltc6993cs6-1-trmpbf/multivibrtr-monostable-5-5v-tsot/dp/4023662) listet den LTC6993CS6-1 bei zehn Stück beispielhaft zu 3,65 EUR. Das entspricht 7,30 EUR je KickUp bei fünf Platinen. Vor der Serienauswahl Verfügbarkeit, lokale Preise und eine günstigere Lösung mit gleicher unabhängiger Abschaltfunktion prüfen.

## Auswahl für den ersten Entwurf

| Position | Kandidat | Aufgabe und offene Punkte |
| --- | --- | --- |
| F1 | 1206 als Platzreserve | Abzweig am Bus absichern. Nennstrom, Abschaltvermögen bei Gleichspannung und Schmelzintegral anhand des gemessenen Stromverlaufs wählen. Die A0-Sicherung im Ladekreis passt nicht zum direkt gespeisten Impuls. |
| U1, L1, C2–C5 | [AP63205WU-7](https://www.diodes.com/datasheet/download/AP63200-AP63201-AP63203-AP63205.pdf), [XAL5050-472](https://www.coilcraft.com/en-us/products/power/shielded-inductors/molded-inductor/xal/xal50xx/xal5050-472/) | 20 V auf 5 V, 4,7 µH, 10 µF Eingang, 100 nF Bootstrap und zweimal 22 µF Ausgang gemäß Tabelle 2. Die 32-V-Eingangsgrenze erfordert eine Prüfung der Transienten am Aktor. Effektive Kapazität unter Gleichspannung berücksichtigen. |
| U2 | [AP2112K-3.3](https://www.diodes.com/datasheet/download/AP2112.pdf) | 5 V auf 3,3 V für Logik und CAN. Die thermische Reserve bei realem Ruhestrom prüfen. |
| U3, Y1 | [ESP32-C3FH4X](https://documentation.espressif.com/esp32-c3_datasheet_en.pdf), 40-MHz-Quarz in 3225 | 4 MB integrierter Flash, TWAI und Geräte-ID wie bei A0. Funk bleibt aus. [Espressifs Checkliste](https://docs.espressif.com/projects/esp-hardware-design-guidelines/en/latest/esp32c3/schematic-checklist.html) für Versorgung, Reset, Boot-Pins und Quarz abarbeiten. Lastkondensatoren C8/C9 erst mit dem Quarz festlegen. |
| U4, D2 | [SN65HVD230D](https://www.ti.com/lit/ds/symlink/sn65hvd230.pdf), [PESD2CAN](https://assets.nexperia.com/documents/data-sheet/PESD2CAN.pdf) | CAN-Transceiver und ESD-Schutz unter den Busanschlüssen. D2 im Routing direkt an das Datenpaar führen. Kein lokaler Abschluss. |
| U5, U6 | Zweimal [LTC6993-1](https://www.analog.com/media/en/technical-documentation/data-sheets/LTC6993-6993-1-6993-2-6993-3-6993-4.pdf) | Zwei unabhängige Zeitglieder im TSOT-23-6 beidseits der Elko-Lötstellen. |
| U7 | [UCC27517ADBVR](https://www.ti.com/lit/ds/symlink/ucc27517a.pdf) | Ein Gate-Treiber im SOT-23-5, Versorgung 5 V. Das Freigabesignal muss aktiv niedrig sein. |
| Q1 | [PSMN013-60YL](https://assets.nexperia.com/documents/data-sheet/PSMN013-60YL.pdf) | 60-V-Logikpegel-MOSFET im LFPAK56. Gate-Widerstand und Pull-down am Gate platzieren. Kupferfläche für Drain und Wärmeabfuhr prüfen. |
| D1 | [STPS5L60S](https://www.st.com/en/diodes-and-rectifiers/stps5l60.html) | 60-V-Schottkydiode im SMB als Kandidat für den Freilauf. Kathode an Spulenplus. Der Strom nach Abschalten kann anfangs über dem 5-A-Mittelwert liegen. Abklingkurve, wiederholte Impulsbelastung und Temperatur prüfen. |

C1 bleibt der radiale 100-µF-Elko mit 35 V. Er bestimmt weiterhin die Aufbauhöhe. Das [externe Puffermodul](../KickUp-A1/README.md#optionaler-puffer-im-kabel) bleibt optional.

## Änderung gegenüber der A0-Zeitbegrenzung

Der kleinere U7 gibt das Gate frei, wenn IN+ hoch und IN− niedrig ist. HIT geht an IN+ und startet gleichzeitig U5. Die steigende Flanke von LOCK startet U6. Dessen Ausgang WINDOW_N geht für das Freigabefenster auf Low und liegt an IN−. Die A0-Polarität würde die Sperrfunktion umkehren.

| Zeitglied | DIVCODE | Von 3,3 V zu DIV / von DIV zu GND | RSET | Nominal |
| --- | ---: | --- | --- | --- |
| U5 LOCK | 5 | R5 1 MΩ / R6 523 kΩ | R7 97,6 kΩ | 63,96 ms High |
| U6 WINDOW_N | 11 | R8 392 kΩ / R9 1 MΩ | R10 165 kΩ | 13,52 ms Low |

R11 zieht HIT nach GND, R12 das Gate zur Source und R16 WINDOW_N auf 3,3 V. Vor dem Spulentest mit Ersatzlast prüfen, dass beim Hochlauf beider Spannungen, Reset, Unterspannung und dauerhaftem HIT keine ungewollte Freigabe auftritt. Der lokale Timer schaltet regulär nach 1–12 ms ab. Die Spannungsmessung über R14/R15 und C22 dient der Freigabelogik. Eine unabhängige Unterspannungsabschaltung der Last ist noch auszulegen.

## Mechanische Prüfung

Die gestrichelten Rechtecke auf B.Fab in KiCad bilden die beiden Schienen und den Quersteg konservativ ab. Die CSV enthält die neuen Footprints und ihre Platzgrenzen aus KiCad, jeweils in mm ab der linken oberen Platinenecke in Draufsicht. Auch die Koordinaten der Unterseite beziehen sich auf diese Ansicht. Die CSV ist eine Momentaufnahme. Nach dem Verschieben von Bauteilen die Koordinaten und Platzgrenzen neu aus KiCad auslesen.

- Der geringste seitliche Abstand zwischen den Platzgrenzen und den Schienen beträgt links 0,305 mm bei C5 und rechts 0,615 mm bei D2. Zum Quersteg bleiben mindestens 0,375 mm. Drucktoleranzen und seitliches Spiel des Rahmens am Muster prüfen.
- Das SOIC-8 von U4 ist laut TI höchstens 1,75 mm hoch. Bis zur Halteroberfläche bleiben nominell 1,05 mm vor Abzug von Lötspalt, Verzug und Toleranzen. Die beiden 0805-Kondensatoren in niedriger Bauform wählen. Überstände von Lötenden auf der Unterseite kontrollieren.
- KiCad prüft die Pad- und Gehäuseabstände. Das Skript ergänzt die mechanischen Hüllflächen. Die STEP-Modelle sind Stellvertreter. Für das QFN ist das 3D-Modell mit 3,7-mm-Mittelfläche hinterlegt, das vorläufige Kupferbild hat 3,6 mm. Gehäusezeichnung, freiliegendes Massepad, Pastenmaske und Vias mit dem konkreten C3 abgleichen.
- Die knappen Abstände und QFN/0402 sprechen für Schablone und Reflow. Vor dem Routing zuerst die durchgehende Versorgung, die Massefläche und den kurzen Stromkreis C1–J3–Q1 prüfen. Eine Vierlagenplatine ist dafür der erste Vorschlag. Die Lage der Abblockkondensatoren wird an den tatsächlichen Versorgungspins optimiert.

```sh
python3 platzpruefung.py
kicad-cli pcb drc --exit-code-violations -o /tmp/KickUp-A2-drc.txt KickUp-A2.kicad_pcb
```
