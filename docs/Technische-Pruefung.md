# Technische Prüfung der NoiseBots

[Zur Bestandsaufnahme und zum Arbeitsplan](Projektstand.md) · 25. Dezember 2026 · Commit `89354e5`

Diese Stichproben prüfen, was sich aus den eingecheckten Dateien reproduzieren lässt. Die drei funktionierenden Instrumente standen für Messungen und einen Versionsvergleich nicht zur Verfügung. Die folgenden Netznamen sind **keine Anschlussanleitung**. Es gab keinen KiCad-Regelcheck, keinen Arduino-Build und keinen Lasttest.

## Treiberplatine und DrumBot

Verglichen wurden [Schaltplan](../hardware/electronics/drvPcb/drvPcb.kicad_sch), [Layout](../hardware/electronics/drvPcb/drvPcb.kicad_pcb), [Kupferdaten](../hardware/electronics/drvPcb/fabric/drvPcb-F_Cu.gbr) und [DrumBot-Firmware](../software/DrumBot/main.py). Die GPIOs passen zu den folgenden Signalpfaden im Layout. Die Zuordnung gilt für diesen Dateistand.

| MIDI auf Kanal 11 | Pico | Pfad laut Layout | Verhalten im Code |
|---|---|---|---|
| Eingang | GP17 | J21 über IC8, `/MIDI_IN` | UART0, 31 250 Baud |
| Note 36 | GP22 | Q1 → J_mf1, Pin 1 an `+24V` | Kick 1, Impuls nach Anschlagstärke |
| Note 37 | GP21 | Q2 → J_mf2, Pin 1 an `+24V` | Kick 2, gleiche Kennlinie |
| CC 1 | GP8 | J10, `/srv1` | Servo, 50 Hz, invertierte Kennlinie |
| CC 2 | GP20 | Q3 → J_mf3, Pin 1 an `+5V` | Motor, 20 kHz, maximal rund 10 % Tastgrad |

Der Code spricht von DIN-MIDI. Das Layout zeigt 3,5-mm-Klinken. Für den Bausatz braucht es eine geprüfte Zuordnung von Spitze, Ring und Schaft samt passendem Adapter. An J9 ist ein MIDI-Ausgang vorgesehen. Die Firmware leitet eingehende Nachrichten nicht weiter.

### Vor einer weiteren Fertigung klären

| Befund in den Dateien | Was am funktionierenden Aufbau zu vergleichen ist |
|---|---|
| DCDC1 führt `in−` an `+24V`, `in+` an GND, `out−` an `+5V` und `out+` an GND. Die Gerber-Attribute zeigen dieselbe Zuordnung. | Exakten Wandlertyp, Orientierung, Pin-Nummern und Polarität aufnehmen. Prüfen, ob die Beschriftung des Symbols oder die reale Verdrahtung abweicht. |
| Q1–Q5 heißen AO3400A, haben aber das Landemuster `SOT-223-3_TabPin2`. Der [Hersteller nennt SOT-23](https://aosmd.com/res/data_sheets/AO3400A.pdf#page=1). D2–D6 tragen nur den Wert `D`. | Tatsächlich bestückte Transistoren und Dioden identifizieren, Gehäuse und Anschlussfolge abgleichen und Typen samt Belastungsgrenzen in der Stückliste festhalten. |
| IC8 ist als H11L1 mit [Bestellnummer C78589](https://www.lcsc.com/product-detail/Logic-Output-Optoisolators_Everlight-Elec-H11L1S-TA_C78589.html) eingetragen. Pad 4 ist unverbunden, Pad 5 führt zu MIDI IN. [Everlight zeigt für H11L1](https://en.everlight.com/wp-content/uploads/2026/01/2026-2027_Catalogue_IR.pdf#page=120) den Ausgang an 4 und Masse an 5. | Typ und Pinbelegung am Muster prüfen. Auch die Versorgung verfolgen. IC8, C45, R20 und R21 liegen an `+3V3`, der Pico an `+3.3V`. Im Layout sind das zwei getrennte Netze ohne erkennbare Einspeisung für `+3V3`. |
| Die acht Servoanschlüsse nutzen den gemeinsamen Rückleiter `/-Servo` über Q5. Das Gate wird über R11 von GP18 angesteuert. | `main.py` setzt GP18 nicht. Versorgung und Einschaltverhalten der Servos am Muster nachvollziehen, einschließlich möglicher Brücken. |

Fotos beider Platinenseiten, Bestückung, Drahtbrücken und Firmware des Musters gemeinsam archivieren. Anschließend die Konstruktionsdaten angleichen und den korrigierten Stand unabhängig prüfen. Der [Gerber-Auftrag](../hardware/electronics/drvPcb/fabric/drvPcb-job.gbrjob) vom 17.10.2024 trägt die Revision `rev?`. Für die gewählte Fertigungsart neue, eindeutig versionierte Ausgaben erzeugen. Die [Symboltabelle](../hardware/electronics/drvPcb/sym-lib-table) enthält außerdem absolute lokale Pfade. Auf einem zweiten Rechner prüfen, welche Bibliotheken gebraucht werden.

## MIDI und Abschaltverhalten

Für eine Stichprobe lief die unveränderte `main.py` unter CPython mit simulierten Pins, PWM, UART und Millisekundenuhr. Pro Zeitschritt wurden erst die Bytes verarbeitet und dann die Impulse geprüft. Das testet die Steuerlogik. Latenz, reale Impulsdauer, Strom und Temperatur bleiben offen.

| Testfolge | Beobachtung |
|---|---|
| Note 36 auf Kanal 10, danach Note 37 mit Velocity 0 auf Kanal 11 | Beide Ausgänge blieben aus. |
| Hexadezimal `9A 24 F8 7F 25 1E BA 01 00 02 7F` | MIDI Clock mitten in einer Nachricht und ausgelassene Statusbytes funktionierten. Beide Kicks starteten, der zweite endete nach 3 ms, der erste nach 12 ms. Beide CCs kamen an. |
| MIDI Stop (`FC`) nach CC 2 mit Wert 127 | Motor-PWM blieb bei 6553 von 65535. Erst CC 2 mit Wert 0 setzte sie auf 0. |
| 21-mal Note 36, Velocity 127, im Abstand von 5 ms | Der Ausgang blieb **112 ms am Stück aktiv**. Jeder neue Anschlag verschiebt das Ende um weitere 12 ms ab dem letzten Ereignis. |

Einzelimpulse von 1–12 ms begrenzen also die zusammenhängende Einschaltzeit nicht. Die Wiederholungsfolge ist ein **Simulationstest**. Für jeden Aktor zulässige Dauer, Pausen und Last über die Zeit bestimmen. Im Treiber durchsetzen und prüfen, was bei MIDI Stop, ausbleibenden Daten, Softwarefehler und Neustart geschieht. Das Abschalten darf nicht davon abhängen, dass die UART-Warteschlange leer wird.

## Mechanik und Druckdaten

Stichprobe ab Projektwurzel mit OpenSCAD `2026.12.22.nightly` und temporären Ausgaben

```sh
ausgabe=$(mktemp -d)
openscad-nightly -o "$ausgabe/drumBot.stl" hardware/mechanics/drumBot/drumBot.scad
openscad-nightly -o "$ausgabe/stringBot.csg" hardware/mechanics/stringBot-x4.scad
```

- Beide Exporte scheiterten am doppelten Komma in [act_kickup.scad, Zeile 150](../hardware/mechanics/actuators/act_kickup.scad#L150). In einer temporären Kopie gelang nach Entfernen eines Kommas der STL- bzw. CSG-Export. [act_coil.scad](../hardware/mechanics/actuators/act_coil.scad#L109) hat denselben Syntaxfehler und findet beim direkten Aufruf `parameter.scad` nicht.
- [drumBot.scad](../hardware/mechanics/drumBot/drumBot.scad) erzeugt aktuell über `pcbMnt()` nur Teil B. [act_motor.scad](../hardware/mechanics/actuators/act_motor.scad) definiert Module, exportiert direkt aufgerufen aber kein Objekt. Pro Druckteil einen eindeutigen Einstiegspunkt und für die Montage eine eigene Gesamtansicht vorsehen.
- Zwei Dateien heißen `act_kickup.stl`. Die Außenmaße aus den Dreieckskoordinaten betragen [unter actuators](../hardware/mechanics/actuators/act_kickup.stl) 25 × 88 × 24,01 und [unter stl](../hardware/mechanics/stl/act_kickup.stl) 25 × 86 × 23,36 in Modelleinheiten. Die passende Variante am Muster bestimmen und der jeweiligen Stückliste zuordnen.

## Weitere Prüffälle aus den Saiteninstrumenten

- **Pythagotron/Bass** – [BassActs](../software/Bass/BassActs-frmw/BassActs-frmw.ino#L136) wählt Hardware V2, [BassBoth](../software/Bass/BassBoth-frmw/BassBoth-frmw.ino#L162) V1. Beide Referenzfahrten warten ohne sichtbares Zeit- oder Weglimit auf den Endschalter. Einen fehlenden Schalter als Fehlerfall testen. In [BassBoth](../software/Bass/BassBoth-frmw/midi.ino) lässt CC 1 auch den Index `nPitch` für das Array `pPos[nPitch]` zu. Die gültigen Indizes enden bei `nPitch - 1`.
- **Gharp** – [harpCtl](../software/Harp/harpCtl-frmw/harpCtl-frmw.ino#L68) enthält die Bund-IDs 211–222. [harpActs](../software/Harp/harpActs-frmw/zLoop.ino) verarbeitet 201–206 für Kick und Motor. Für den Nachbau fehlt die eindeutige Zuordnung der Bundbefehle zur empfangenden Firmware. In [midiExpressions.ino](../software/Harp/harpCtl-frmw/midiExpressions.ino) läuft die Schleife für `coilDelCC[nStr]` bis einschließlich `nStr`. Vor der Wiederverwendung die Arraygrenzen absichern.
