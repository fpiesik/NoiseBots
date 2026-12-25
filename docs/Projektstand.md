# NoiseBots auf dem Weg zum modularen Bausatz

Stand 25. Dezember 2026 · Repository `89354e5` · [Technische Prüfung und Testbefunde](Technische-Pruefung.md)

**Pythagotron, Gharp und DrumBot funktionieren nach Auskunft des Entwicklers.** Das ist die stärkste Grundlage für NoiseBots. An drei realen Instrumenten lässt sich entscheiden, welche Mechanik sich bewährt hat, welche Einstellungen musikalisch brauchbar sind und wo sich die Konstruktionen vereinheitlichen lassen.

**Die größte Lücke ist der Weg vom funktionierenden Einzelstück zur frei wählbaren Kombination.** Wer heute einen Schlägel und einen Motor kaufen möchte, kann aus dem Repository noch nicht zuverlässig ermitteln, welche Platine, Kabel, Halter, Stromversorgung und Firmware zusammenpassen. Auch die passende Druckdatei ist nicht immer eindeutig. Für eine erste Kleinserie würde ich zuerst genau diesen Weg erproben.

## Was sich wiederverwenden lässt

| Aufbau | Spuren im Repository | Wert für das Grundsystem |
|---|---|---|
| Pythagotron | [Fritzing-Platine mit Nano](../hardware/electronics/pythagotron/), [Mechanik](../hardware/mechanics/stl-pythagotron/), [Bass-Firmware](../software/Bass/). Der [USB-Name](../software/Bass/BassCtl-frmwr/name.c) verbindet den Ordner mit Pythagotron. | Referenz für Zupfen, Dämpfen, Positionierung und Stimmung. Festhalten, welche Kombination aus Controller, Aktorsteuerung und Mechanik aktuell spielt. |
| Gharp | [Hit- und Servo-Platinen](../hardware/electronics/gharp/) mit Nano, [Harp-Firmware](../software/Harp/) mit drei Saiten, USB-MIDI, Audio und serieller Ansteuerung. | Referenz für mehrere gleichartige Aktoren. Saitennummern, Kabel, Befehle und kalibrierte Positionen je Saite dokumentieren. |
| DrumBot | [Gehäuse und Halter](../hardware/mechanics/drumBot/), [MicroPython-Steuerung](../software/DrumBot/main.py) mit zwei Schaltausgängen für Schläge, Servo und Motor. | Guter erster Test für gemischte Aktoren. Die vier Funktionen lassen sich einzeln per MIDI ansprechen und anschließend gemeinsam prüfen. |

Die [Mechanik](../hardware/mechanics/) enthält 34 OpenSCAD-Dateien, 77 STL- und sechs 3MF-Dateien. Wiederkehrende 20-mm-Profile und [parametrisierte Aktoren](../hardware/mechanics/actuators/) sind ein guter Ausgangspunkt für gemeinsame Halterungen. Für Saiteninstrumente gibt es außerdem [Steg, Sattel und Stimmer](../hardware/mechanics/string/) und eine [Piezo-Vorverstärkerplatine](../hardware/electronics/hexpre/). Die Varianten StringBot und triplePytho sollten eine eindeutige Zuordnung zu den realen Instrumenten oder einen Vermerk als frühere Entwürfe bekommen.

Die [StringBot-Stückliste](StringBot_BOM.ods) erfasst bereits Elektronik, Lager, Schrauben und Spulenmaterial. Sie stammt aus 2021, nennt Nano und Teensy 3.2 und lässt unter anderem Mengen beim Kickup offen. Sie liefert eine Vorlage für die Beschaffung. Eine belastbare Kalkulation für das heutige Grundsystem fehlt.

## Wie die freie Auswahl funktionieren könnte

**Vorschlag für das Angebot** – Ein Grundpaket enthält die geprüfte Steuerung mit Firmware, Gehäuse, MIDI-Anschluss und einer zur Auswahl passenden Stromversorgung. Jedes Aktorpaket enthält den Mechanismus, seinen Halter, Befestigungsteile, das passende Anschlusskabel und ein vorkonfiguriertes MIDI-Profil. Rahmen, Klangkörper und Audioelektronik lassen sich als getrennte Optionen ausweisen. Die drei Instrumente könnten später als nachbaubare Beispiele für Kombinationen aus diesem Sortiment dienen.

Die [Pico-Treiberplatine](../hardware/electronics/drvPcb/) ist ein Kandidat für die gemeinsame Steuerung. Im Layout sind vier Lastanschlüsse, acht Servosignale, zwei Schrittmotorplätze, zwei Endschalter- und zwei Analogeingänge vorgesehen. **Die Anzahl der Buchsen sagt noch nichts darüber aus, welche Lasten gleichzeitig betrieben werden können.** Zudem tragen die zweipoligen Anschlüsse J_mf1/2 und J_mf3/4 unterschiedliche Spannungen bei gleicher Steckerbauform. Das sollte die nächste Revision durch mechanisch unverwechselbare Anschlüsse lösen.

| Einzeln wählbares Modul | Benötigte Funktion | Vor dem Angebot festlegen und prüfen |
|---|---|---|
| Kickup | Zeitlich begrenzter Schaltimpuls | Spulentyp oder Wickelanleitung, Widerstand, Hub, Abstand zum Klangkörper, Impulsgrenze und Erholzeit |
| Motor mit Rotor | Drehzahlsteuerung per PWM | Motortyp, Anlauf und Blockade, Rotorsicherung, erreichbarer Regelbereich und Abschaltung |
| Pick, moFret oder Snarewire | Servo mit individuellem Stellweg | Mechanische Nullstellung, Grenzen je Anbau, Verhalten beim Einschalten und gleichzeitiger Strombedarf |
| PortaPitch | Schrittmotor mit Endschalter | Treiber, Strombegrenzung, Referenzfahrt, Verfahrweg, Mensur und Kalibrierung pro Saite |

Für jedes Modul braucht es ein kurzes Datenblatt mit Bestellkennung, Revision, Foto, Lieferumfang, Anschluss, Lastdaten, Montagefläche, Bewegungsraum, MIDI-Belegung und einem Funktionstest. Dieselben Daten sollten in einer maschinenlesbaren Tabelle stehen. Damit können auch Dritte passende Erweiterungen entwickeln.

**Beispiel für die Auswahl** – Zwei Kickups und ein Motor belegen im DrumBot-Entwurf beide 24-V-Schaltplätze und einen der beiden 5-V-Schaltplätze. Ein dritter gleichartiger Kickup passt trotz freier Buchse nicht dazu. Die Auswahl muss außerdem die gemessenen Stromgrenzen je Versorgung, gleichzeitige Anschläge, verfügbare Montagefläche und MIDI-Konflikte berücksichtigen. Solange Messwerte fehlen, bleibt die Kombination ungeprüft.

**Wie wächst das System?** Die [Gharp-Servoplatine](../hardware/electronics/gharp/servo-board/servo-board.kicad_pcb) hat zwölf dreipolige Anschlussleisten. Für zwölf unabhängig steuerbare Servos reichen die acht Signale einer einzelnen Pico-Platine nicht aus. Deshalb schon beim Entwurf festlegen, wie eine zweite Steuerung MIDI empfängt, wie man sie getrennt adressiert und wie sie versorgt wird. Als ersten Test zwei Steuerungen über getrennte MIDI-Ausgänge ansprechen. Die bisherige DrumBot-Firmware bietet kein MIDI Thru.

## Arbeitsplan bis zur ersten Kleinserie

### 1. Die funktionierenden Aufbauten sichern

- [ ] Pro Instrument Fotos, Verdrahtungsplan, Platinenrevision, Änderungen von Hand, Druckteile, Firmwarestand, Einstellungen und eine kurze MIDI-Sequenz mit Klangbeispiel zusammen ablegen. So lässt sich später hören, ob ein Nachbau das gewünschte Ergebnis liefert.
- [ ] Die [Befunde zu Wandler, MOSFETs, MIDI-Eingang und Servoversorgung](Technische-Pruefung.md#vor-einer-weiteren-fertigung-klären) mit der realen Bestückung abgleichen, bevor weitere Platinen bestellt werden. Die [CAD-Exportfehler](Technische-Pruefung.md#mechanik-und-druckdaten) beheben und pro Teil einen geprüften Export benennen.

**Ergebnis** – Für jedes Instrument ist nachvollziehbar, welche Dateien und welche praktischen Änderungen seinen funktionierenden Stand ergeben.

### 2. Den ersten frei kombinierbaren Satz erproben

- [ ] Mit zwei unterschiedlichen Aktortypen beginnen, etwa Kickup und Motor. Beide einzeln, doppelt und gemischt prüfen. Profilmaß, Nut, Befestigung, Toleranzen, Kabel und Stecker verbindlich beschreiben.
- [ ] Pro Anschluss und für die gesamte Versorgung Lastspitzen, Temperatur und Dauerbetrieb messen. Schutz bei Verpolung, Kurzschluss und Blockade sowie die Risiken bewegter Teile, gespannter Saiten und loser Magnete bewerten. Eine leicht erreichbare Abschaltung vorsehen.
- [ ] MIDI-Kanal, Noten, CCs und Kalibrierung pro Modul ohne Quelltextänderung einstellbar machen. Modulgrenzen unabhängig von MIDI-Werten erzwingen. [Schnelle Wiederholungen und Stop](Technische-Pruefung.md#midi-und-abschaltverhalten), Signalverlust und Neustart als Tests übernehmen.

**Ergebnis** – Eine veröffentlichbare Tabelle zeigt je Kombination die benötigten Anschlüsse, Netzteilvariante, Firmware und getesteten Grenzen. Ein zweiter Aktor lässt sich nach Anleitung ergänzen.

### 3. Den Nachbau durch andere testen

- [ ] Stücklisten für Basis und Module trennen. Mengen, Bezugsquellen, Alternativen, Druckmaterial, Drucklage, Nacharbeit, Werkzeug und selbst zu beschaffende Teile aufnehmen. Je Version ein Paket mit passenden Fertigungsdaten, Firmware, Installations- und Wiederherstellungsanleitung erzeugen.
- [ ] Eine bebilderte Anleitung vom Auspacken bis zum ersten Ton schreiben. Nach jedem Abschnitt einen kurzen Test mit Sollverhalten und Fehlerhilfe einbauen. Eine MIDI-Datei demonstriert die Aktoren zunächst einzeln und dann im Zusammenspiel.
- [ ] Zwei Personen unabhängig aus verpackten Teilen aufbauen lassen. Zeit, Rückfragen, Fehlsteckversuche, fehlende Teile und Abweichungen im Klang protokollieren. Danach jeweils ein Modul tauschen oder nachrüsten lassen.

**Ergebnis** – Beide Personen können das Instrument ohne mündliche Hilfe aufbauen, spielen, erweitern und wieder in den Ausgangszustand versetzen.

### 4. Verkauf vorbereiten

- [ ] **Rechte früh klären.** Neben der [GPLv3 im Projekt](../LICENSE) stehen eigene Hinweise in Fremddateien. [Getriebe.scad](../hardware/mechanics/libs/Getriebe.scad#L25) nennt ausdrücklich „Non Commercial“. [act_palm](../hardware/mechanics/actuators/act_palm.scad) und [act_drumroll](../hardware/mechanics/actuators/act_drumroll.scad) verwenden daraus Zahnrad und Zahnstange. Herkunft der zugehörigen Exporte prüfen und vor kommerzieller Verwendung die Rechte klären oder die betroffenen Geometrien ersetzen. Auch [T-Slot](../hardware/mechanics/libs/T-Slot.scad), [gearRack](../hardware/mechanics/libs/gearRack.scad) und [AudioTuner](../software/Bass/BassCtl-frmwr/libs/AudioTuner/license.md) in ein Quellen- und Lizenzverzeichnis aufnehmen. [Creative Commons erläutert die NC-Bedingung](https://wiki.creativecommons.org/NonCommercial_interpretation).
- [ ] Zielgruppe, Vertriebsgebiet und genaue Lieferform früh festlegen. Für den konkreten Bausatz Produktsicherheit, EMV, Stoffbeschränkungen, Kennzeichnung, Entsorgung und erforderliche Nachweise fachlich prüfen lassen. Für einen EU-Vertrieb bietet [Your Europe](https://europa.eu/youreurope/business/product-rules-compliance/general-product-compliance/index_en.htm) einen Einstieg. Eine Konformitätsbewertung steht aus.
- [ ] Kosten für Material, Druckzeit, Bestückung, Prüfung, Ausschuss, Verpackung, Ersatzteile und Support je Paket kalkulieren. Wareneingang, Endtest, Chargenkennzeichnung und Ersatzteilversorgung für die Pilotserie organisieren.

**Ergebnis** – Für jede angebotene Kombination liegen ein kalkulierter Preis, eine Packliste, ein Prüfprotokoll und die geklärten Voraussetzungen für den Verkauf vor.
