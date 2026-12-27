# Auslegung der Bass-Saite und Grenzen für 16 KickUps

Entwurfsrechnung zum [Projektplan](README.md) · 26. Dezember 2026

## Stromversorgung und USB

### Anschlusskombinationen

| USB-C 1 | USB-C 2 | DC-Buchse | Geplanter Betrieb |
| --- | --- | --- | --- |
| Rechner | PD-Netzteil | frei | Editor und USB-MIDI am Rechner, Versorgung über USB-C 2 |
| PD-Netzteil | MIDI-Keyboard | frei | Spielen ohne Rechner, Editor über WLAN |
| Rechner | MIDI-Keyboard | 20-V-Netzteil | Rechner und Keyboard gleichzeitig, Versorgung über DC |
| Rechner | frei | frei | Editor und USB-MIDI im verfügbaren Leistungsrahmen des Rechners. Aktoren erst bei geeigneter Versorgung freigeben. |

USB-C 1 arbeitet als USB-Gerät und kann Strom aufnehmen. USB-C 2 muss zwischen Stromaufnahme vom Netzteil und 5-V-Ausgabe an ein USB-MIDI-Gerät wechseln können. Das erfordert eine Steuerung beider Stromrollen (Dual Role Power). Für Rechner und Keyboard gleichzeitig braucht die Zentrale außerdem zwei zeitgleich nutzbare USB-Datenschnittstellen. [Texas Instruments zu USB-C-Stromrollen](https://www.ti.com/lit/eb/slyy228/slyy228.pdf)

### Strompfade der Steuereinheit

```text
USB-C 1 → PD-Eingang ──────────┐
USB-C 2 → PD-Eingang ──────────┼→ Quellenwahl ┬→ Logik und Funk
DC      → Eingangsschutz ──────┘              ├→ geschützter Ausgang zur Aktorkette
                                             └→ 5-V-Wandler → USB-C 2 im Hostbetrieb
```

Entwurf für den ersten Prototyp

- Eine geeignete Quelle versorgt die Last. Rückstromsperren verhindern, dass Strom in einen anderen Eingang fließt. USB-C 2 darf seinen 5-V-Ausgang nur in der Stromgeberrolle aktivieren. Den Bedarf des Keyboards einschließlich Wandlungsverlusten vom verfügbaren Budget abziehen.
- Die Aktorkette bleibt während der PD-Aushandlung abgeschaltet. Nach einem Quellenwechsel Versorgung und Leistungsbudget erneut prüfen. Kein selbsttätiger Anschlag oder Motoranlauf bei Spannungswiederkehr.
- Bei DC gibt es keine Leistungsvereinbarung wie bei USB PD. Den zulässigen Eingangsstrom des verwendeten Netzteils im Geräteprofil berücksichtigen und durch die Hardwaregrenzen von Buchse, Stecker, Kabel und Schutzschaltung begrenzen.

### DC-Eingang

Vereinbart ist eine zweipolige Hohlbuchse 5,5 × 2,1 mm für 20 V mit etwas Toleranz nach oben. Folgende Zahlen sind Entwurfsziele für KiCad und den Prüfstand.

| Größe | Vorschlag |
| --- | --- |
| Nennspannung und Polarität | 20 V Gleichspannung, Plus innen |
| Dauerbetrieb am Eingang | 19–21 V einschließlich Netzteiltoleranz (±5 %) |
| Prüfziel bei falschem Netzteil | Bei 24 V den DC-Pfad sperren und den Eingang schadlos halten. 24 V sind kein Betriebsfall. |
| Strom | Ziel 5 A für bis zu 100 W bei 20 V. Bei 19 V und 5 A stehen höchstens 95 W am Eingang zur Verfügung. |

Der DC-Pfad erhält Verpolschutz, Strombegrenzung und eine Überspannungsabschaltung. Für die Abschaltschwelle muss die gesamte Toleranzkette berücksichtigt werden. Der Eingang soll 21 V zuverlässig akzeptieren und vor 24 V sperren. Beim Anstecken eines falschen Netzteils darf auch kurzzeitig keine unzulässige Spannung die Kette erreichen. Als Schaltungsreferenz für diese Schutzfunktionen dient die [TI-Dokumentation zur TPS2663-Familie](https://www.ti.com/lit/ds/symlink/tps2663.pdf). Die Bauteilauswahl ist offen.

Eine Abschaltung allein stabilisiert die Spannung im Betriebsbereich nicht. Bei direkter Durchleitung können fast 21 V am ersten Aktor anliegen. Im ohmschen Vergleich steigt die Energie eines gleich langen KickUp-Impulses von 20 auf 21 V um rund 10,25 % (`21² / 20² − 1`). Deshalb am ersten und letzten KickUp die Ladespannung und die Anschlagstärke prüfen. Als erste Variante die Ladespannung lokal begrenzen. Falls sich der gewünschte Klang über den gesamten Bereich so nicht halten lässt, die Spannungsregelung neu bewerten.

**Prüfplan.** Vor dem Anschluss von Aktoren mit einer Ersatzlast die Grenzfälle 19, 20 und 21 V prüfen. Anschließend Abschaltung, Verpolschutz und Rückstromsperren bei mehreren angeschlossenen Quellen verifizieren. Den 24-V-Fehlerfall erst am geprüften Eingangsschutz ohne angeschlossene Aktoren testen. Temperatur von Buchse und Stecker unter Dauerlast und Spannungsspitzen beim Einschalten und Bremsen dokumentieren.

## Ausgangspunkt am DrumBot

Laut Entwickler läuft der KickUp mit ca. **20 V**. Die von Hand gewickelte Spule aus **0,2 mm Kupferlackdraht** hat ca. **3–4 Ω**. Die musikalisch bewährten **1–12 ms** dienen als Referenz für den Klangvergleich.

Bei konstanten 20 V ergäbe sich rein ohmsch ein Strom von 5,0–6,67 A. Der Strom baut sich in der realen Spule während des Impulses auf. Auch die Bewegung beeinflusst den Verlauf. Die folgende Rechnung mit `E = U² × t / R` setzt den vollen ohmschen Strom ab der ersten Mikrosekunde an. Sie dient als grobe Vergleichsgröße. [OpenStax zum Stromanstieg](https://openstax.org/books/university-physics-volume-2/pages/14-4-rl-circuits) und [TI zum Einfluss der Bewegung](https://www.ti.com/lit/wp/ssiy001/ssiy001.pdf)

| Impuls | Energie bei 4 Ω | Energie bei 3 Ω |
| ---: | ---: | ---: |
| 1 ms | 0,10 J | 0,13 J |
| 6 ms | 0,60 J | 0,80 J |
| 12 ms | 1,20 J | 1,60 J |

**Eine Bass-Saite.** Bei acht 12-ms-Impulsen pro Sekunde ergibt das rechnerisch 9,6–12,8 W für die Spule. Bei angenommenen 80 % Wirkungsgrad vom Eingang bis zur Spule wären es 12–16 W am Eingang für die Anschläge. Der Motor kommt hinzu. Wir messen dafür die Leistungsaufnahme am Eingang des PortaPitch-Treibers beim Halten, Anfahren, Fahren und Bremsen. Relevant ist auch, wie viel Strom gleichzeitig für die Fahrt und die Nachladung fließt.

Für mehrere Saiten addieren wir zur Grundlast der Zentrale die Elektronik, die Motorleistung und die mittlere Ladeleistung jeder Saite. Beim ersten Versuch vergleichen wir eine strombegrenzte Unterstützung aus der Kette während des Schlags mit einem vollständig lokal versorgten Impuls. Ziel ist ein kompakter Speicher bei gleichbleibendem Anschlag.

## PortaPitch

### Referenz für Motor und Treiber

Für den neuen Aufbau schlagen wir einen **Watterott SilentStepStick TMC2209 v2.x** vor. Der Treiber im bisherigen Bass ist unbekannt. Die Vergleichswerte unten sind die in Klipper eingestellten Fahrströme pro Phase in A RMS gemäß [Klipper-Konfigurationsreferenz](https://www.klipper3d.org/Config_Reference.html#tmc2209).

| Öffentliche Konfiguration mit TMC2209 | X | Y |
| --- | ---: | ---: |
| [Voron 2.4 mit Octopus](https://github.com/VoronDesign/Voron-2/blob/Voron2.4/firmware/klipper_configurations/Octopus/Voron2_Octopus_Config.cfg) | 0,80 A | 0,80 A |
| [Sovol SV06 Plus](https://github.com/Sovol3d/klipper/blob/master/config/printer-sovol-sv06-plus-2023.cfg) | 0,86 A | 0,90 A |
| [Sovol SV08](https://github.com/Sovol3d/SV08/blob/main/home/sovol/printer_data/config/printer.cfg) | 1,50 A | 1,50 A |

Als ersten Vergleichsbereich für PortaPitch setzen wir **0,8–1,0 A RMS pro Phase** an. Die konkrete Einstellung richtet sich nach Motor, Übersetzung, erforderlicher Beschleunigung und Wärmeabfuhr am Instrument. Für die Stromgrenze im Editor gelten die am jeweiligen Modul geprüften Werte. Laut [Watterott](https://learn.watterott.com/de/silentstepstick/comparison/) verträgt der TMC2209 SilentStepStick 5,5–28 V Motorspannung. Den Maximalwert von 1,7 A RMS gibt Watterott nur mit Kühlkörper und aktiver Kühlung an.

Für den ersten Entwurf rechnen wir mit **20 V nominal auf der Kette**. Damit können wir eine gemeinsame Versorgung für KickUp und PortaPitch prüfen. Vor einer direkten Versorgung des Treibers sind Spannungsspitzen beim Einschalten und Bremsen, Entkopplung, Überspannungsschutz und Einschaltreihenfolge zu prüfen. Höhere PD-Spannungen ab 28 V würden wir vor der Einspeisung in diese Kette herunterwandeln. [Watterott zu Versorgung und Schutz](https://learn.watterott.com/de/silentstepstick/pinconfig/)

### Leistungsbudget für eine und zwei Saiten

Der Phasenstrom allein liefert keine Angabe für die Stromaufnahme am USB-Eingang. Der Treiber regelt den Wicklungsstrom per Schaltbetrieb. [Pololu erläutert den Unterschied](https://www.pololu.com/product/2877/faqs). Bei einem beispielhaften [NEMA 17 mit 1,6 Ω je Phase](https://www.omc-stepperonline.com/nema-17-bipolar-59ncm-84oz-in-2a-42x48mm-4-wires-w-1m-cable-connector-17hs19-2004s1) ergeben sich mit zwei sinusförmig bestromten Wicklungen bei 0,8–1,0 A RMS rechnerisch rund 2,05–3,20 W Kupferverluste (`2 × R × I_RMS²`). Mechanische Leistung, weitere Motorverluste und Treiberverluste kommen hinzu.

Wir rechnen vom Netzteil aus. Beispiel mit 100 W, pauschal 10 W für Zentrale, Logik und Reserve sowie 12–16 W je KickUp für acht kräftige Schläge pro Sekunde wie oben. Alle Leistungen beziehen sich auf den Eingang. Der verbleibende Betrag muss auch die Verluste im Versorgungspfad der Antriebe abdecken.

| Gleichzeitig aktive Saiten | KickUps zusammen | Verbleibend für alle Antriebe | Je Antrieb bei gleicher Aufteilung |
| ---: | ---: | ---: | ---: |
| 1 | 12–16 W | 74–78 W | 74–78 W |
| 2 | 24–32 W | 58–66 W | 29–33 W |
| 4 | 48–64 W | 26–42 W | 6,5–10,5 W |

Diese Mittelwerte sind Budgets. Ob mehrere Saiten gleichzeitig anfahren können, prüfen wir separat mit der Spitzenlast beim Beschleunigen und Nachladen. Beim Test mit zwei Saiten zuerst beide Motoren halten lassen, dann abwechselnd und schließlich gleichzeitig fahren. Für jeden Fall Leistung am Eingang, Spannung am letzten Modul und Schrittverluste erfassen.

### UART am Aktor

Der Mikrocontroller erzeugt STEP/DIR und konfiguriert denselben Treiber über dessen lokale Halbduplex-Leitung PDN_UART. Pro Modul die [UART-Lötbrücke und Pinbelegung der v2.x-Platine](https://learn.watterott.com/de/silentstepstick/pinconfig/tmc2209/) berücksichtigen. Vor Motorfreigabe das Profil schreiben und erfolgreiche Schreibzugriffe über den Zähler `IFCNT` prüfen. Der Zähler bestätigt die Kommunikation. Den realen Motorstrom prüfen wir am Aufbau. Fehler und Temperaturwarnungen aus dem Treiber an den Editor melden. [TMC2209-Datenblatt von Analog Devices](https://www.analog.com/media/en/technical-documentation/data-sheets/TMC2209_datasheet_rev1.09.pdf)

### Wie viel Vorlauf braucht ein Tonwechsel?

Die [alte Positionstabelle](../software/Bass/BassCtl-frmwr/BassCtl-frmwr.ino) enthält 21 Ziele. Bei Velocity 127 sendet die [Steuerung](../software/Bass/BassCtl-frmwr/expressions.ino) den Geschwindigkeitswert 185. Die [Aktor-Firmware](../software/Bass/BassActs-frmw/BassActs-frmw.ino) verarbeitet den Befehl 209 für Motor 2. Die Ganzzahlrechnung in `step_setSpd` ergibt ein Sollintervall von 328 µs pro Schritt.

```text
240 + floor(500000 / (185 + 100)) − floor(500000 / 300) = 328
```

| MIDI-Noten | Abstand in Schritten | Reine Fahrt bei konstantem Solltempo |
| --- | ---: | ---: |
| 28 → 29 | 600 | 196,8 ms |
| 47 → 48 | 160 | 52,5 ms |
| 28 → 40 | 5 280 | 1 731,8 ms |

Die Zahlen gelten für diese Dateistände und lassen Beschleunigung, Bremsung und Einschwingen aus. Messwerte am vorhandenen Bass stehen aus. Schon für zwei Halbtonschritte in unterschiedlichen Lagen fällt der nötige Vorlauf verschieden aus. Eine Sechzehntel bei 120 BPM dauert 125 ms.

### Antrieb und Elektronik

- Den [vorhandenen Aufbau](../hardware/mechanics/actuators/act_PortaPitch.scad) mit Zahnstange zuerst vermessen. Vor einem Umbau die aktuelle Übersetzung in Millimetern pro Motorumdrehung, die Mikroschritte und die erreichbare Schrittfrequenz festhalten. Ein Wechsel zum Zahnriemen allein gibt noch keine bestimmte Fahrzeit vor.
- Als Alternative einen Zahnriemen mit einstellbarer Spannung auf derselben Führung prüfen. Für einen direkten Vergleich bei gleicher bewegter Last möglichst denselben Vorschub pro Umdrehung wählen. Eine geänderte Übersetzung separat bewerten.
- Der lokale Mikrocontroller übernimmt Referenzfahrt, Beschleunigung und Schrittimpulse über STEP/DIR. Die Zentrale sendet Zielposition und Geschwindigkeit über den Bus. PortaPitch meldet Status und Fehler zurück. Die KickUp-Ansteuerung bleibt davon unabhängig. Ohne Positionssensor beschreibt die Rückmeldung nur die gezählten Schritte.

### Vergleich am Instrument

1. Kleine und große Sprünge in beiden Richtungen wiederholen. Vom Empfang der Zielnote bis zur stabilen Tonhöhe messen. Dabei Fahrzeit, Streuung der erreichten Tonhöhe in Cent nach Richtungswechseln sowie Geräusch am Tonabnehmer festhalten.
2. Den KickUp bei gleicher Velocity im Stillstand und während der Fahrt auslösen. Vom Empfang der Schlag-Note bis zum elektrischen Impuls und zum hörbaren Anschlag messen. Keine Fahrt darf den Schlag bis zur Ankunft verzögern oder selbst einen weiteren Schlag auslösen.
3. Die gleiche Sequenz mit beiden Antrieben spielen. Spitzenleistung, Halteleistung, Montageaufwand und Platzbedarf mitbewerten. Die bessere Variante anhand der Messungen wählen.

## Gemeinsame Anschläge

**16 KickUps.** Ein einzelner gemeinsamer Schlag braucht ausreichend geladene Speicher und einen synchronen Auslöser. Bei einer Schlagfolge kommt es darauf an, wie viel Energie zwischen den Schlägen nachgeladen werden kann.

## 1. Verfügbare Energie pro Schlag

Als ersten Vergleichspunkt schlage ich einen USB-C-PD-Eingang mit **100 W bei 20 V und 5 A** vor. Für mehr Leistung vergleichen wir später den Aufwand für Extended Power Range (EPR). Mit passender Quelle, passendem Kabel und Empfänger sind bei EPR bis zu 240 W möglich. Maßgeblich ist die tatsächlich ausgehandelte Leistung eines Eingangs. Die beiden USB-C-Leistungen werden in dieser Rechnung nicht addiert. [USB-IF zu USB Power Delivery](https://usb.org/usb-charger-pd)

**Rechenannahmen** für 16 angeschlossene und gleichzeitig aktive KickUps

- 10 W zusammen für Steuereinheit, Ruhestrom der Aktoren und Reserve.
- 80 % der verbleibenden Leistung erreichen nach Leitungs- und Wandlungsverlusten die lokalen Speicher.
- Alle 16 spielen gleich häufig und gleich stark. Die Tabelle gibt die durchschnittlich nachladbare elektrische Energie je KickUp und Schlag an. Die mechanische Schlagenergie ist geringer.

| Ausgehandelte Leistung | Für alle Speicher | Viertel bei 120 BPM (2/s) | Achtel (4/s) | Sechzehntel (8/s) |
| ---: | ---: | ---: | ---: | ---: |
| 65 W | 44 W | 1,375 J | 0,688 J | 0,344 J |
| 100 W | 72 W | 2,250 J | 1,125 J | 0,563 J |
| 140 W | 104 W | 3,250 J | 1,625 J | 0,813 J |
| 240 W | 184 W | 5,750 J | 2,875 J | 1,438 J |

Beispiel für 100 W und Sechzehntel bei 120 BPM, also 125 ms zwischen den Schlägen

```text
P_laden = (100 W − 10 W) × 0,80 = 72 W
E_pro_Schlag = 72 W / (16 × 8/s) = 0,5625 J
```

Diese Rechnung setzt voraus, dass die Ladeelektronik die verfügbare Leistung im zeitlichen Mittel nutzen kann. Bei mehr angeschlossenen Geräten ist der zusätzliche Ruhestrom abzuziehen. Bei gemischten Aktoren zählt auch die laufende Last etwa von Motoren. Für jedes Kabelstück prüfen wir den Strom aller dahinterliegenden Module und den Spannungsabfall über beide Leiter und die Steckkontakte. Die zulässige Last des schwächsten Glieds begrenzt die nutzbare Leistung.

## 2. Optionaler Energiespeicher am KickUp

Der [Laborentwurf A0](hardware/KickUp/README.md) verwendet zunächst einen Widerstand und eine Rückstromsperre. Die ngspice-Ergebnisse zeigen die Grenzen dieser einfachen Ladung. Die unten beschriebene aktive Zuteilung des Ladestroms bleibt das Ziel für den Ausbau.

Bei [A1](hardware/KickUp-A1/README.md) bleibt die große Kapazität außerhalb der Platine. Ein separat einschleifbares Modul versorgt bei Bedarf den letzten KickUp der ersten Saite. Der Motor bezieht seine Leistung davor aus der Kette.

```text
Kettenversorgung ──┬── PortaPitch
                   └── optionales Puffermodul ── KickUp mit Logik und Spulentreiber
```

Beim Einschalten und nach einem gemeinsamen Schlag laden viele Speicher gleichzeitig. Daher soll jedes Puffermodul seinen Eingangsstrom begrenzen und Rückspeisung in die Kette verhindern. Die Zentrale muss die Summe der Ladebudgets berücksichtigen. Der KickUp meldet, wann er spielbereit ist. Die Strombegrenzung muss auch vor der Anmeldung wirken. [Analog Devices zum Einschaltstrom beim Laden von Kondensatoren](https://www.analog.com/en/resources/analog-dialogue/articles/preventing-start-up-issues-due-to-output-inrush-in-switching-converters.html)

**Beispiel für den Bauraum.** Wir nehmen 20 V am geladenen Speicher an und lassen die Spannung während eines Schlags versuchsweise bis 18 V absinken. Bei pausierter Nachladung ergibt sich idealisiert

```text
C = 2 × E / (U_start² − U_ende²)
```

| Angenommene Energieentnahme | Ideale Kapazität bei 20 → 18 V |
| ---: | ---: |
| 0,25 J | 6 580 µF |
| 1,20 J | 31 580 µF |
| 1,60 J | 42 110 µF |

Der zuvor beispielhaft angesetzte Wert von 0,25 J ist für einen kräftigen Schlag unbestätigt. Eine vollständige Pufferung könnte erheblichen Platz erfordern. Bei 20 V am USB-Eingang liegen nach Kabel und Ladestufe womöglich weniger als 20 V am Speicher an. Im Versuch prüfen wir die tatsächliche Startspannung und wie stark sie für einen brauchbaren Schlag absinken darf. Vor der Bauteilauswahl prüfen wir zudem Innenwiderstand, Toleranz, Pulsstrom, Erwärmung und Montageplatz.

## 3. Gemeinsamer Schlag über zwei Datenadern

Der [Aktorbus A0](Aktorbus.md) konkretisiert den Gruppenbefehl für eine gemeinsame Impulsdauer. Die Variante mit 16 individuellen Werten ist eine spätere Erweiterung.

Erster Kandidat ist klassisches CAN mit einem verdrillten Aderpaar zusätzlich zu Versorgung und Rückleiter. Wir prüfen 1 Mbit/s mit je 120 Ω an den beiden Busenden. Die erreichbare Teilnehmerzahl hängt unter anderem von Transceivern, Leitungslänge, Stichleitungen und Signalqualität ab. [Texas Instruments zur CAN-Verkabelung](https://www.ti.com/lit/an/slla270/slla270.pdf)

Bei 1 Mbit/s rechnen wir für einen Standardrahmen mit 11-Bit-Kennung und acht Datenbytes einschließlich Rahmenabstand konservativ mit bis zu 135 µs reiner Buszeit. Wartezeiten durch andere Teilnehmer, Fehler und Wiederholungen kommen hinzu. [Berechnung der CAN-Rahmendauer](https://www.es.mdh.se/pdf_publications/324.pdf)

| Fall | Übertragungsvorschlag | Reine Buszeit im Rechenbeispiel |
| --- | --- | ---: |
| Eine Note spielt eine im Editor definierte Gruppe | Ein gemeinsamer Befehl mit Gruppenkennung und Velocity | ≤ 0,135 ms |
| 16 verschiedene Anschlagstärken, vorab bekannt | Je einen Wert pro Aktor mit Ereignisnummer vorbereiten, dann gemeinsam auslösen | ≤ 2,295 ms für 17 Rahmen |

Beim zweiten Verfahren spielen nur Geräte mit passender, noch gültiger Ereignisnummer. Beim Test messen wir getrennt die Zeit von MIDI bis zum elektrischen Impuls und den Versatz der hörbaren Anschläge.

**MIDI-Eingang.** Über TRS-MIDI dauert ein Byte 320 µs. 16 vollständige Note-On-Meldungen zu je drei Bytes benötigen bereits 15,36 ms auf der Leitung. Daher sollte eine einzige Note im Editor mehrere KickUps auslösen können. Einzelne live eintreffende Noten bleiben unabhängig spielbar. [MIDI Association zur seriellen Übertragung](https://midi.org/wp-content/uploads/wpforo/default_attachments/1709416667-ca33-MIDI-10-Electrical-Specification-Update.pdf)

## 4. Nächster Versuch am DrumBot

1. Am bisherigen KickUp leise, mittlere und kräftige Schläge vergleichen. Mit 1, 6 und 12 ms als Referenz beginnen und die tatsächliche Impulsdauer erfassen.
2. Für jede Einstellung Spannung und Strom am Eingang der Treiberstufe über den Schlag erfassen. Die Energie aus dem Integral von Spannung mal Strom über die Zeit bestimmen. Mit dem gepufferten Prototyp zusätzlich die Energie aus der Spannungsänderung des Speichers bei pausierter Nachladung bestimmen.
3. Nachladezeit, Wiederholbarkeit, mechanische Rückkehr und Erwärmung bei der gewünschten Schlagfolge prüfen. Erst dann die Dauerleistung und den Bauraum für 16 oder mehr KickUps festlegen.
4. Bei wachsender Kette Anlauf mit leeren Speichern, Gruppenanschläge, Spannung am letzten Gerät und CAN-Fehler unter Last prüfen. Die Grenze je Netzteil, Kabel und Aktormischung dokumentieren.
