# KickUp A0 – Versuchsaufbau

[Schaltplan als PDF](KickUp.pdf) · [KiCad-10-Projekt](KickUp.kicad_pro) · [Schaltplan](KickUp.kicad_sch) · [vorläufige Bauteilliste](Bauteile.csv) · [Aktorbus](../../Aktorbus.md)

**Zweck.** Den ersten Aktor mit der bisherigen DrumBot-Spule bei etwa 20 V untersuchen. A0 dient zur Messung von Einzelimpulsen. Es gibt noch kein Layout oder eine Freigabe zur Fertigung. Insbesondere die gespeicherte Energie, der Platzbedarf und das Verhalten bei Fehlern sind am Muster zu prüfen.

## Schaltung

| Bereich im Plan | Aufgabe |
| --- | --- |
| 01–02 | J1 und J2 führen Versorgung und CAN durch. F1 sichert den lokalen Abzweig. [RECOM R-78E5.0-0.5](https://recom-power.com/pdf/Innoline/R-78E-0.5.pdf) erzeugt 5 V für A1 und U5. Der Regler auf A1 liefert die 3,3 V für Logik und CAN. |
| 03–04 | Für den Tischversuch schlagen wir ein [ESP32-C3-DevKitM-1](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32c3/esp32-c3-devkitm-1/user_guide.html) vor. GPIO4 und GPIO5 bedienen TX und RX des [SN65HVD230](https://www.ti.com/lit/ds/symlink/sn65hvd230.pdf). GPIO3 steuert HIT. R1 hält HIT bei hochohmigem Ausgang unten. |
| 05 | R3/R4 teilen die Pufferspannung durch elf. C4 filtert den Messwert. GPIO0 liest ADC1. Die Schwelle für die nächste Freigabe ist anhand reproduzierbarer Schläge zu kalibrieren. [Espressif zur ADC-Kalibrierung](https://docs.espressif.com/projects/esp-idf/en/stable/esp32c3/api-reference/peripherals/adc/index.html) |
| 06–08 | Zwei [LTC6993-1](https://www.analog.com/media/en/technical-documentation/data-sheets/ltc6993-6993-1-6993-2-6993-3-6993-4.pdf) erzeugen eine Sperrzeit und ein kürzeres Freigabefenster. Der [UCC27524](https://www.ti.com/lit/ds/symlink/ucc27524.pdf) treibt das Gate, solange HIT und WINDOW gleichzeitig aktiv sind. |
| 09 | R12 und D1 laden C9 aus der Kette. D1 blockiert die Rückspeisung. Der [IRLZ44N](https://www.infineon.com/part/IRLZ44N) schaltet die Spule gegen Masse. D2 liegt mit der Kathode am Spulenplus und übernimmt den Freilauf. [STPS10L60D](https://www.st.com/resource/en/datasheet/stps10l60.pdf) |

### Zeitbegrenzung

Die Firmware startet den Impuls nur bei Freigabe und programmiert den lokalen Timer auf 1–12 ms. Der Timer muss HIT auch ohne neue Nachrichten zurücknehmen. Die zusätzliche Hardware begrenzt einen hängenden Ausgang. Nach der Zeitgleichung des LTC6993-1 ergibt sich nominal Folgendes.

| Baustein | Auslösung | Teiler und RSET | Funktion |
| --- | --- | --- | --- |
| U3 | Steigende HIT-Flanke | 32.768 × 97,6 kΩ / 50 kΩ × 1 µs | LOCK für 63,96 ms. Weitere Flanken verlängern die Zeit nicht. |
| U4 | Steigende LOCK-Flanke | 4.096 × 165 kΩ / 50 kΩ × 1 µs | WINDOW für 13,52 ms. Danach sperrt U5 auch bei dauerhaftem HIT. |

Innerhalb eines offenen Fensters könnten fehlerhafte HIT-Flanken mehrere Teilimpulse erzeugen. Ihre Dauer bleibt auf dieses Fenster begrenzt. Die Firmware sieht zunächst 80 ms zwischen zwei Starts vor. Das ist ein Testwert, keine thermische Freigabe. Die Zeitglieder begrenzen weder die Temperatur noch einen durchlegierten MOSFET. Grenzwerte über längere Zeiträume, Mindestpause, Temperaturüberwachung und Schutz bei Kurzschluss müssen vor dem Dauerbetrieb ausgelegt werden.

### Lokale Energie

Für den Prüfstand ist R12 mit 100 Ω absichtlich hochohmig. Beim Anlegen von 21 V fließen rechnerisch höchstens 210 mA durch diesen Zweig. Für 16 ungeladene Module zusammen sind das bis zu 3,36 A zuzüglich Logik und weiterer Verbraucher. Bei 32 Modulen überschreitet schon dieser Ansatz 5 A. Die erste Schaltung kann den Ladestrom noch nicht auf Befehl der Zentrale verteilen. R12 kann bei 21 V und kurzgeschlossenem Speicher bis zu 4,41 W umsetzen. Belastbarkeit, Montageabstand und Temperatur am Muster prüfen.

C9 mit 10.000 µF speichert bei 20 V insgesamt 2 J. Über R13 allein beträgt die Entladezeitkonstante 22 s. Die Spannung nach dem Abschalten am Messpunkt TP2 prüfen. Bei entfernter Versorgung kann der geladene Puffer über den Messzweig Strom in den unversorgten ADC einspeisen. Diesen Fall vor dem Layout prüfen und den Messpfad bei Bedarf abschaltbar machen. USB und die Versorgung über den 5-V-Pin des DevKits sind laut Hersteller alternative Versorgungen. Für USB-Programmierung A1 vom Aufbau trennen.

## Simulation

[Modell für ngspice](puffer.cir) und [Parametervergleich](vergleich.py). Beide Befehle im Ordner dieser Datei ausführen.

```sh
ngspice -b puffer.cir
python3 vergleich.py
```

Der Vergleich variiert C9, Impulsdauer, Widerstand, Induktivität und Eingangsspannung über 17 Fälle. Die Tabelle zeigt einen Ausschnitt bei 20 V, 3,5 Ω und **angenommenen 1 mH**. Der Puffer startet im eingeschwungenen Zustand bei 18,93 V. Alle Tabellenzeilen sind unabhängige Einzelschläge.

| C9 | Impuls | Spitzenstrom | Niedrigste Pufferspannung | Spannung nach 125 ms | Energie aus C9 bis 14 ms nach Start |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 4.700 µF | 12 ms | 5,02 A | 9,32 V | 11,53 V | 0,63 J |
| 10.000 µF | 1 ms | 5,08 A | 18,34 V | 18,59 V | 0,07 J |
| 10.000 µF | 6 ms | 5,13 A | 15,94 V | 16,45 V | 0,49 J |
| 10.000 µF | 12 ms | 5,13 A | 13,48 V | 14,22 V | 0,86 J |
| 33.000 µF | 12 ms | 5,23 A | 16,95 V | 17,20 V | 1,07 J |

Das Modell verwendet eine ruhende RL-Last, 40 mΩ Kondensator-ESR, einen idealisierten Schalter mit 35 mΩ und vereinfachte Dioden. Es simuliert weder den Magnetweg noch Gate-Treiber, Zeitglieder, Kabel, Erwärmung oder Schaltspitzen. Die Energiewerte sind elektrische Entnahme aus dem Kondensator. Ob ein Schlag bei sinkender Spannung auf der Bass-Saite gleich klingt, ist offen.

**Folge für die nächste Revision.** Um denselben Entladevorgang mit 0,86 J achtmal pro Sekunde zu wiederholen, wären im Mittel 6,88 W je KickUp allein zum Nachfüllen nötig. Bei 16 Geräten sind das rund 110 W vor Verlusten. Mit dem bisherigen [72-W-Rechenbudget](../../Auslegung.md) wären rein energetisch etwa fünf solcher gemeinsamen Schläge pro Sekunde denkbar. R12 ermöglicht diese Folge nicht. Eine aktive, abschaltbare Ladestufe mit zugeteiltem Eingangsstrom erst nach Messung am Muster dimensionieren. Für den Bass Motorleistung und KickUp-Nachladung gleichzeitig messen.

## Prüfplan vor dem Layout

1. **Logik.** F2 entfernen, Spule abgesteckt lassen. An einer strombegrenzten Laborversorgung zuerst Spannungen prüfen. HIT, LOCK, WINDOW und GATE beim Einschalten, Reset, STOP, dauerhaftem HIGH und schnellen Wiederholungen messen. Insbesondere Toleranz des Freigabefensters gegenüber 12 ms und Verhalten bei absinkender Versorgung prüfen.
2. **Ersatzlast.** Nach Prüfung der Strompfade mit einer für die Pulsenergie ausgelegten Ersatzlast beginnen. Die F1/F2-Angaben sind Platzhalter für die Auswahl nach Zeit-Strom-Kurve, Gleichspannungsabschaltvermögen und Impulsbelastung. Der geladene C9 kann auch nach Abschalten der Quelle Strom liefern. F1 erfasst diesen Entladestrom nicht. Keine Lastimpulse über Steckbrettkontakte führen.
3. **DrumBot-Muster.** Nach erfolgreichem Ersatzlasttest Einzelimpulse von kurz nach lang untersuchen. Stromverlauf, TP2, Spannung an Q1, mechanische Rückkehr und Erwärmung protokollieren. Mit dem bisherigen KickUp am gleichen Saitenabstand vergleichen. Verbindliche Bauteilwerte erst aus dem Vergleich ableiten.
4. **Offene Punkte.** Stecker, Kabel, Verpol- und Transientenschutz, Abschaltpfad für gespeicherte Energie, Wärmeabfuhr und Bauraum festlegen. Erst danach die Leistungswege und Freilaufschleife kurz auslegen und mit dem OpenSCAD-Gehäuse abgleichen.

KiCad 10 hat beim ERC keine Fehler oder Warnungen gemeldet. Die Verbindungen von CAN-Paar, Wandler, Zeitgliedern, Gate, MOSFET und Dioden wurden zusätzlich in der exportierten Netzliste kontrolliert. Für die offenen mechanischen und passiven Teile fehlen noch Footprints.
