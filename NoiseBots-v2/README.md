# NoiseBots v2 – vom KickUp zum Bass-Roboter

Planentwurf · 27. Dezember 2026

## Aktueller Stand – Aktorbus und KickUp

- [KickUp A5](hardware/KickUp-A5/README.md) ist der aktuelle Entwurf mit zwei gewinkelten Nano-Fit-Steckern auf 30 × 36 mm. [Einbauansicht](hardware/KickUp-A5/Einbau.png) · [KiCad-Projekt](hardware/KickUp-A5/KickUp-A5.kicad_pro)
- [KickUp A4](hardware/KickUp-A4/README.md) ist die Vergleichsvariante mit angelöteten Buskabeln, 3,3 V und direkter Ansteuerung des AO3400A. [Schaltplan als PDF](hardware/KickUp-A4/KickUp-A4.pdf) · [Platine](hardware/KickUp-A4/KickUp-A4.kicad_pcb)
- [KickUp A3](hardware/KickUp-A3/README.md) bleibt als Vergleich mit 5-V-Treiber erhalten. [Schaltplan als PDF](hardware/KickUp-A3/KickUp-A3.pdf) und ungeroutete Platine ohne externe Zeitgeber.

- [KickUp A2 mit CH32V203F6P6](hardware/KickUp-A2/WCH/README.md) mit [KiCad-Projekt](hardware/KickUp-A2/WCH/KickUp-A2-WCH.kicad_pro), [Schaltplan als PDF](hardware/KickUp-A2/WCH/KickUp-A2-WCH.pdf), Stiftleiste auf der Unterseite, abnehmbarem [Halterahmen](hardware/KickUp-A2/frame.stl) und lokalem 100-µF-Kondensator.
- [KickUp A1](hardware/KickUp-A1/README.md) mit 26 × 24 mm großer [Passprobe](hardware/KickUp-A1/Passprobe.pdf), [OpenSCAD-Modell](hardware/KickUp-A1/KickUp-A1.scad), [KiCad-Kontur](hardware/KickUp-A1/KickUp-A1.kicad_pcb) und Simulation eines optionalen Puffers.
- [Aktorbus](Aktorbus.md) mit Kabelbelegung, Geräteerkennung, Gruppenanschlag und [C++-Test](firmware/aktorbus/test.cpp).
- [KickUp A0](hardware/KickUp/README.md) mit [KiCad-Schaltplan](hardware/KickUp/KickUp.kicad_sch), [PDF](hardware/KickUp/KickUp.pdf), Stückliste und ngspice-Vergleich.
- Der Laborentwurf dient Einzelimpulsen. Nächster Schritt ist der Vergleich mit der gewickelten Spule. Der Gruppenbefehl für 16 Teilnehmer ist im Rechnertest geprüft. Die Stromversorgung für wiederholte Gruppenanschläge bleibt offen.

Alle neuen Entwürfe, Programme und Tests entstehen in diesem Ordner. Das bisherige Repository dient als Referenz. Wir beginnen mit einer Steuereinheit und einem KickUp.

## Festlegungen aus dem Gespräch

- **Variante B ist gewählt.** Die Steuereinheit erhält zwei ESP32-S3 und einen W5500 für Ethernet. Der nächste Schritt ist der [USB-Versuch mit zwei Entwicklungsboards](Steuereinheit.md#usb-versuch-mit-zwei-entwicklungsboards).
- Die Steuereinheit erhält eine **RJ45-Buchse für Ethernet**. Web-Editor, Netzwerk-MIDI und **Open Sound Control (OSC)** sollen über Ethernet und WLAN nutzbar sein.
- **[Firmware-Updates über CAN](Firmware-Updates.md) gehören zur Architektur aller programmierbaren Aktoren.** Über den Web-Editor lassen sich eingebaute Aktoren aktualisieren und nach einem abgebrochenen Update wiederherstellen. Der Bootloader wird bei der Erstprogrammierung eingerichtet.
- **Der KickUp verwendet den CH32V203F6P6 im TSSOP-20.** Die Zentrale bleibt bei zwei ESP32-S3. Für PortaPitch ist die Controllerwahl noch offen.
- Als erstes Muster dient der **KickUp des DrumBot**. Er läuft bisher bei ca. 20 V. Die selbst gewickelte Spule aus 0,2 mm Kupferlackdraht hat etwa 3–4 Ω. Die bisherigen 1–12 ms Einschaltzeit sind musikalisch zufriedenstellend.
- Das erste Instrument ist ein **Bass-Roboter**. Wir bauen zunächst eine Saiteneinheit aus KickUp und PortaPitch. Weitere Saiten sollen sich an derselben Zentrale ergänzen lassen.
- PortaPitch verwendet weiterhin einen **NEMA-17-Schrittmotor mit SilentStepStick**. Die Konfiguration über UART gehört zum Entwurf. Die vorhandene Mechanik ist die Grundlage. Als Alternative zur Zahnstange prüfen wir einen Zahnriemen.
- Entwicklungsziel sind **16 oder mehr gleichzeitig anschlagende KickUps**. Bei A5 werden die Buskabel direkt am KickUp gesteckt. Große Energiespeicher sollen sich bei Bedarf als separate Module einschleifen lassen.
- Die mögliche Gerätezahl leiten wir aus der verfügbaren USB-C-PD-Leistung, dem Strompfad durch die Kette und der bidirektionalen Datenübertragung über zwei Adern ab. Der Aufwand pro Aktor soll gering bleiben.

## Erste Bass-Saite

Vorschlag für die Zuordnung im Editor

| Saite | KickUp | PortaPitch | Einstellungen pro Saite |
| --- | --- | --- | --- |
| 1 | Geräte-ID A | Geräte-ID B | MIDI-Belegung, Grundton, Positionen, Fahrgeschwindigkeit, Anschlagstärke |
| 2, später | Geräte-ID C | Geräte-ID D | Eigene Belegung und Kalibrierung |

Die Buchstaben stehen für die dauerhaften Geräte-IDs. Die Zentrale speichert, welche beiden Aktoren zu einer Saite gehören. Umstecken ändert die Zuordnung nicht. Die Saiteneinheit ist eine Funktion des Editors. Beide Aktoren lassen sich auch einzeln verwenden.

### Spielweise für den ersten Prototyp

Wir schlagen zwei unabhängige MIDI-Spuren vor. Die Zuordnung orientiert sich an der [bisherigen Bass-Steuerung](../software/Bass/BassCtl-frmwr/midiExpressions.ino) und bleibt im Editor änderbar.

| Spur | Bisherige Belegung | Wirkung |
| --- | --- | --- |
| PortaPitch | Kanal 1, Noten 28–48 | Note wählt die Position. Velocity bestimmt die Fahrgeschwindigkeit innerhalb der eingestellten Grenzen. |
| KickUp | Kanal 2, Note 24 | Note löst den Schlag aus. Velocity bestimmt die Impulsdauer innerhalb der lokalen Grenzen. |

Die Zentrale sendet den Schlagbefehl sofort, auch wenn der Schlitten noch fährt. Das Ende einer Fahrt löst keinen Schlag aus. Ein lokal gesperrter KickUp verwirft den Schlag und meldet den Grund. Er holt ihn später nicht nach.

- Für einen genau intonierten Einsatz die Fahrt früh genug starten und den KickUp auf dem gewünschten Schlag auslösen. Klingt die Saite noch, kann die vorbereitende Bewegung hörbar sein.
- Für einen Slide die Fahrt während des klingenden Tons starten. Ein weiterer Anschlag bleibt jederzeit im Rahmen der lokalen Betriebsgrenzen möglich.
- Für wiederholte Töne auf gleicher Höhe nur die KickUp-Spur spielen.

Der [Fahrzeitvergleich und Versuchsplan](Auslegung.md#portapitch) beschreibt, wie wir den nötigen Vorlauf für die erste Saite bestimmen. Grundton, Mensur und Positionen kalibrieren wir pro Saite.

### Treiberkonfiguration im Editor

Für den neuen Entwurf schlagen wir den Watterott SilentStepStick TMC2209 vor. Die Variante des vorhandenen Prototyps ist unbekannt. Die [Auslegung für PortaPitch](Auslegung.md#portapitch) verwendet zum Vergleich veröffentlichte 3D-Drucker-Konfigurationen.

```text
Web-Editor ↔ Steuereinheit ↔ CAN ↔ PortaPitch-Mikrocontroller
                                     │ STEP/DIR ↓   ↕ UART
                                     └─ SilentStepStick → Motor
```

Jeder PortaPitch steuert seinen eigenen Treiber lokal. Für UART braucht das Kettenkabel keine zusätzlichen Adern. Der Editor bietet pro Saite Fahrstrom, Haltestrom und Treibermodus an. Geschwindigkeit und Beschleunigung steuert die lokale Firmware. Die Mikroschrittauflösung gehört zur Kalibrierung, da sie die Zuordnung zwischen Schritten und Tonhöhe beeinflusst.

**Prüfpunkt.** Eine Einstellung im Stand ändern, die Übernahme prüfen, neu starten und das gespeicherte Profil erneut anwenden. Bei fehlender UART-Verbindung bleibt der Antrieb beim Start gesperrt. Der Editor zeigt die betroffene Saite und die Fehlerursache an.

## Wie groß kann die Kette werden?

Die [erste Abschätzung für USB-C PD, lokale Speicher und CAN](Auslegung.md) trennt den Leistungsbedarf einer Bass-Saite vom Belastungstest mit 16 gleichzeitigen Anschlägen. Für diesen späteren Test vergleichen wir 16 und 32 angeschlossene Geräte mit jeweils 16 aktiven KickUps. Danach erhöhen wir die Zahl der gleichzeitig aktiven Geräte, soweit die Messwerte es zulassen.

| Größe | Was wir prüfen |
| --- | --- |
| Angeschlossene Aktoren | Ruhestrom aller Module, elektrische Buslast, Erkennungszeit und Datenverkehr beim Spielen |
| Gleichzeitige Anschläge und Wiederholrate | Energie je Schlag, Nachladezeit, Strom am Kettenanfang und zeitlicher Versatz der Schläge |
| Gesamte Kabellänge | Spannungsabfall über Hin- und Rückleiter sowie Steckkontakte, Signalqualität am letzten Gerät |

Für den Belastungstest schlagen die am weitesten von der Steuereinheit entfernten KickUps gemeinsam an. Wir vergleichen die Spannung am letzten Gerät und die Anschlagstärke mit dem Einzelbetrieb. Zunächst planen wir mit einer einzigen Einspeisung in der Steuereinheit.

## Erster Funktionstest mit Steuereinheit und KickUp

1. Einen KickUp anschließen. Im Editor erscheint er mit seiner Geräte-ID und seinem Verbindungsstatus.
2. MIDI-Kanal, Note und Einschaltzeit (On-Time) einstellen und speichern.
3. Den Editor schließen. Den KickUp erst per MIDI und dann per OSC auslösen. Pro Befehl schlägt er einmal an und beendet den Impuls selbstständig.
4. Ausschalten, den KickUp erneut verbinden und starten. Die Zuordnung bleibt erhalten. Ein anderer KickUp ist als neues Gerät erkennbar.

## Zielbild

```text
TRS-MIDI In/Out, USB-C, Ethernet, WLAN, Bluetooth-MIDI
                    ↕
             Steuereinheit ─────── KickUp ─────── weiterer Aktor …
                    ↑        Strom →        Strom →
             USB-C oder DC   Daten ↔        Daten ↔
```

Die Steuereinheit versorgt die Kette, erkennt die angeschlossenen Geräte, ordnet MIDI-Ereignisse zu und stellt den Web-Editor über Netzwerk und USB-C bereit. Ergänzend zu TRS-MIDI In und Out, WLAN und Bluetooth-MIDI ist folgende Belegung vereinbart.

| Anschluss | Funktion |
| --- | --- |
| USB-C 1 | USB-MIDI-Device und Editor am Rechner, außerdem USB-PD-Eingang |
| USB-C 2 | USB-MIDI-Host mit 5-V-Versorgung für ein Keyboard oder alternativer USB-PD-Eingang |
| RJ45 | Ethernet für Web-Editor, Netzwerk-MIDI und OSC |
| DC, zweipolig, 5,5 × 2,1 mm | Alternativer Stromeingang für nominell 20 V mit Toleranz nach oben |

Für den DC-Eingang schlagen wir **20 V ±5 % (19–21 V) im Dauerbetrieb** vor. Der [Plan für Stromversorgung und USB](Auslegung.md#stromversorgung-und-usb) beschreibt die Anschlusskombinationen und den Schutz der Aktoren.

Jeder Aktor enthält seinen eigenen Mikrocontroller, die benötigte Spannungswandlung und seine Treiber. Der Editor soll je nach Aktortyp passende Parameter anbieten, beim KickUp die Einschaltzeit, später etwa minimale und maximale Geschwindigkeit beim Pitch-Slider. MIDI-Kanäle, Noten und CCs sollen frei zuweisbar sein.

### Ethernet und WLAN für Editor, MIDI und OSC

Die Steuereinheit stellt den Web-Editor bereit und verarbeitet Netzwerk-MIDI und OSC selbst. Ein zusätzlicher Rechner am Instrument entfällt. Die Versorgung bleibt bei USB-C PD oder DC.

```text
Tablet mit Browser ── WLAN ──┐
                             Router/Switch ── Ethernet ── Steuereinheit ── Aktorkette
DAW, Sequenzer oder OSC-App ─┘
```

Der Browser öffnet den Editor über einen Gerätenamen wie `noisebots-bass.local` oder die lokale IP-Adresse. MIDI und OSC funktionieren auch bei geschlossenem Editor.

Für den ersten Test schlagen wir RTP-MIDI mit [AppleMIDI-Sitzungen](https://developer.apple.com/library/archive/documentation/Audio/Conceptual/MIDINetworkDriverProtocol/MIDI/MIDI.html) vor. Unter Linux kann [rtpmidid](https://github.com/davidmoreno/rtpmidid) die Verbindung zu ALSA herstellen. Ein eigenständiger Sequenzer mit passendem Netzwerkprotokoll kann direkt spielen. Wenn die Gegenstelle nur auf eingehende Sitzungen wartet, muss die Zentrale die Verbindung aufbauen. Vor der Protokollwahl prüfen wir die konkrete Gegenstelle auch auf [Network MIDI 2.0](https://midi.org/network-midi-2-0-udp-overview).

**Hardwareaufwand.** Bei der Auswahl des Mikrocontrollers zwei Varianten vergleichen. Mit integriertem Ethernet-MAC brauchen wir einen passenden PHY. Alternativ kann ein SPI-Baustein wie der [W5500](https://docs.wiznet.io/Product/Chip/Ethernet/W5500) beide Funktionen übernehmen. Für beide Varianten Platz für RJ45 mit Übertragern einplanen. Den Anschluss zur Aktorkette mechanisch eindeutig von Ethernet unterscheiden.

**Netzwerktest.** Dieselbe Schlagfolge über Netzwerk-MIDI und OSC jeweils über Ethernet und WLAN spielen. Die Messung einmal mit geschlossenem Editor und einmal mit laufender Geräteansicht durchführen. Verzögerung bis zum KickUp-Impuls, zeitliche Streuung und fehlende oder doppelte Schläge vergleichen. Nach einer Unterbrechung dürfen alte Schlagbefehle nicht nachträglich ausgeführt werden.

### OSC für die erste Bass-Saite

Vorschlag für den ersten Test mit [OSC 1.0](https://opensoundcontrol.stanford.edu/spec-1_0.html) über UDP. Die Steuereinheit empfängt auf einem im Editor einstellbaren Port. Die folgenden Adressen und Werte sind ein Entwurf für NoiseBots.

| OSC-Adresse | Typen | Beispielwerte | Wirkung |
| --- | --- | --- | --- |
| `/noisebots/string/1/pitch` | `,if` | `36 0.75` | PortaPitch fährt zur kalibrierten Position der MIDI-Note 36. Der zweite Wert bestimmt die Geschwindigkeit. |
| `/noisebots/string/1/hit` | `,f` | `0.80` | KickUp schlägt einmal mit der angegebenen Stärke an, unabhängig von der Position des Schlittens. |

Die Saitennummer verweist auf die im Editor hinterlegten Geräte-IDs. Für Saite 2 ändert sich nur die Nummer im Pfad. Die Steuereinheit verarbeitet OSC direkt und nutzt dieselbe Kalibrierung und dieselben lokalen Grenzen wie bei MIDI.

- Die Tonhöhe ist eine ganzzahlige MIDI-Notennummer im kalibrierten Bereich der Saite. Die Geschwindigkeit reicht von 0,0 (Minimum) bis 1,0 (Maximum).
- Die Stärke reicht von 0,0 bis 1,0. Null löst keinen Schlag aus. Positive Werte werden auf die konfigurierte Impulsdauer abgebildet.
- Eine Tonhöhenänderung allein löst keinen Schlag aus. Ein einzelner KickUp kann schon vor dem Einbau von PortaPitch über die zugewiesene Saite gespielt werden.
- Ungültige Typen, Werte außerhalb der Grenzen und Befehle für fehlende Aktoren verwerfen. Ein Wechsel der Quelle zwischen MIDI und OSC darf keine laufenden Impulse verlängern.

## Architektur der Steuereinheit

- **Aufgabenteilung.** Der erste ESP32-S3 übernimmt Editor, Netzwerk, Funk und die USB-Verbindung zum Rechner. Der zweite verarbeitet die Zuordnungen, USB-Keyboard, TRS-MIDI und den Aktorbus. Der [Architekturvergleich](Steuereinheit.md) dokumentiert die Entscheidung. Vor dem Platinenentwurf prüfen wir beide USB-Rollen gleichzeitig und messen die Latenz unter Last.
- **Verkabelung.** Von Gerät zu Gerät führt jeweils ein Kabel. Die Versorgung wird durchgeschleift und jeder Aktor greift sie parallel ab. Für A0 prüfen wir klassisches CAN mit 1 Mbit/s, Abschluss an der Zentrale und einem Endstecker am letzten Aktor. Der KickUp muss keine Nachrichten für nachfolgende Geräte weiterleiten.
- **Identität.** Die Steuereinheit speichert Zuordnungen unter der dauerhaften Geräte-ID. Die Reihenfolge am Kabel darf sich ändern. Der Aktor meldet Typ, unterstützte Parameter und Status. Im Editor bleiben getrennte Geräte mit ihren Einstellungen sichtbar.
- **Anschlag.** Die Steuereinheit übersetzt MIDI und OSC in denselben Schlagbefehl. Der KickUp begrenzt lokal Impulsdauer, Mindestpause und Einschaltdauer über mehrere Schläge. Als erste Regel schlagen wir vor, neue Anschläge während Impuls und Mindestpause zu verwerfen. Ein Neustart darf keinen Schlag auslösen.

## Schritte und Prüfpunkte

| Schritt | Arbeit | Woran wir das Ergebnis prüfen |
| --- | --- | --- |
| 1. Muster und Einsatz | KickUp-Variante, Spulendaten, gewünschte Schlagfolge, Kettenlänge und Gleichzeitigkeit festhalten. | Wir kennen die angestrebte Spielweise und haben eine Liste der fehlenden Messwerte. |
| 2. Schnittstellen | Strombedarf und Spannungsabfall abschätzen. Quellenumschaltung, Bus, Kabel und Steckverbinder auswählen. Mikrocontroller auf gleichzeitigen USB-Host- und Device-Betrieb, Ethernet, Funk und Aktorbus prüfen. | Ein Blockschaltbild zeigt alle Strom- und Datenwege. Für jede Einspeisung ist geklärt, welche Lasten sie versorgen soll. |
| 2a. Bootloader | Speicher für Bootloader, Geräte-ID, Konfiguration und Anwendung vor der Platinenfreigabe nachweisen. Start mit gesperrten Ausgängen vorsehen. | Speicherbedarf ist am Zielchip geprüft. Der Bootloader meldet sich auch ohne Anwendung am CAN-Bus. |
| 3. Kommunikation | Mit Entwicklungsboards Geräteerkennung, Schlagbefehl und Rückmeldung testen. Zunächst einen Testausgang beobachten. | Eine MIDI-Note erzeugt einen einzelnen begrenzten Impuls. Wiederholungen, Verbindungsabbruch und Neustart sind getestet. |
| 4. KickUp und Zentrale | In KiCad zunächst die Versorgung und den KickUp-Treiber ausarbeiten. Spulenstrom, Erwärmung und Wiederholrate am Muster messen. Schaltpläne und Layouts beider Geräte mit den OpenSCAD-Modellen abstimmen. | Für den KickUp sind Betriebsgrenzen dokumentiert. Elektrische Regeln, Leiterplatten, Montage, Steckerzugang und Bewegungsraum sind geprüft. |
| 5. Editor, MIDI und OSC | Geräteansicht, Zuordnungen, Parameter und Speicherung umsetzen. Editor über USB, Ethernet und WLAN prüfen. MIDI über TRS, Bluetooth, USB und Netzwerk sowie OSC über Ethernet und WLAN testen. | Der erste spielbare Aufbau funktioniert. Die lokalen Betriebsgrenzen gelten für alle Eingänge. |
| 5a. [Aktor-Updates](Firmware-Updates.md) | KickUp im Editor auswählen, aktualisieren und nach Stromausfall über CAN wiederherstellen. | Version, Geräte-ID und Zuordnung stimmen. Während der Wartung und beim Neustart entsteht kein Schlag. |
| 6. Bass-Saite | PortaPitch mit lokaler Referenzfahrt und Bewegungssteuerung ergänzen. Beide Geräte im Editor einer Saite zuordnen. | Die Anschlaglatenz bleibt bei stehendem und fahrendem Schlitten vergleichbar. Gleichzeitig fahren und nachladen verursacht keine Aussetzer. |
| 7. Erweiterung | Eine zweite Saite ergänzen und die Kabelreihenfolge tauschen. Separat Gruppen bis 16 KickUps und darüber hinaus prüfen. | Zuordnungen bleiben stabil. Wir dokumentieren je Versorgung und Kabellänge, welche Gruppenstärke und Schlagfolge mit reproduzierbarer Anschlagstärke möglich sind. |

## Nächste Entscheidungen

1. Wie viel Energie braucht ein kräftiger Anschlag auf der ersten Bass-Saite? Wie hoch dürfen Platine und Kabel über dem Halter aufbauen und wo lässt sich bei Bedarf der Puffer befestigen?
2. Wie viel Strom soll die DC-Buchse liefern können und wie wählen wir zwischen mehreren angeschlossenen Netzteilen?
3. Welche Schlagfolge muss eine Saite schaffen? Wie oft sollen später alle 16 KickUps gemeinsam anschlagen und wie lang ist die Kette ungefähr?
4. Sobald der Prototyp verfügbar ist, Motor, Treiberrevision, Mikroschritte und Stromeinstellung für den Vergleich mit dem neuen Entwurf erfassen.

## Hinweise aus dem bisherigen Projekt

- Die [technische Prüfung](../docs/Technische-Pruefung.md) beschreibt zwei Kick-Ausgänge am nominellen 24-V-Netz des alten Layouts. Für die Auslegung gilt der berichtete Betrieb mit ca. 20 V. Die [DrumBot-Firmware](../software/DrumBot/main.py) verwendet 1–12 ms. In der dokumentierten Simulation hielten 21 schnelle Anschläge den Ausgang 112 ms durchgehend aktiv. Diese Folge übernehmen wir als Testfall. Zulässige Dauerlast und Mindestpause für v2 sind offen.
- Die [DrumBot-Baugruppe](../hardware/mechanics/drumBot/drumBot.scad) verwendet in `put_together()` die Variante `kickup(0)` aus dem [OpenSCAD-Modell](../hardware/mechanics/actuators/act_kickup.scad). Am Muster prüfen wir zusätzlich den Platz für lokale Elektronik und zwei Kabelanschlüsse.
