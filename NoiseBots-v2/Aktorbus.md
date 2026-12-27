# Aktorbus – Verkabelung A5 und Protokoll A0

Entwurf für die [Steuereinheit](Steuereinheit.md) und den [KickUp A5](hardware/KickUp-A5/README.md). Datenrate, Kontakte, Protokoll und Zeitgrenzen sind Vorschläge für den Versuch.

## Ein Kabel pro Verbindung

```text
S3 Nr. 2 ─ CAN-Transceiver ─┬── IN  PortaPitch  OUT ── IN   KickUp   OUT ─┬─ Ende
                            120 Ω                                        120 Ω
```

Der Abschluss liegt jeweils **zwischen CAN_H und CAN_L**. Die beiden Versorgungsadern führen parallel zu den Datenadern durch die Kette. Die Zentrale begrenzt den Gesamtstrom. Die lokale Sicherung schützt den Abzweig eines Aktors. Der Strom aller nachfolgenden Geräte fließt direkt über dessen Steckverbinder und Leiterbahnen.

| Logischer Pin an J1 und J2 | Netz | Funktion |
| --- | --- | --- |
| 1 | VBUS20 | 20 V nominal, geschützter Ausgang der Zentrale |
| 2 | GND | Gemeinsamer Rückleiter und Bezug der CAN-Transceiver |
| 3 | CAN_H | Verdrilltes Datenpaar mit Pin 4 |
| 4 | CAN_L | Verdrilltes Datenpaar mit Pin 3 |

### KickUp A5 – steckbare Buskabel

J1 (IN) und J2 (OUT) sind identische, gewinkelte [Nano-Fit-Stiftleisten 105314-1204](https://www.molex.com/en-us/products/part-detail/1053141204) auf der Platine. Beide haben die Pinbelegung der Tabelle. Für die Verbindung zweier A5 sind an beiden Kabelenden [Buchsengehäuse 105308-1204](https://www.molex.com/en-us/products/part-detail/1053081204) mit passenden Kontakten der Serie 105300 vorgesehen. Nach Kammernummer 1 auf 1 bis 4 auf 4 verdrahten. Die Ansicht von der Kabelseite ist gegenüber dem Steckgesicht gespiegelt.

Für die Passprobe 0,5 m Kabel vorsehen. CAN_H und CAN_L als verdrilltes 120-Ω-Paar führen. Am letzten OUT einen Abschlussstecker mit 120 Ω zwischen 3 und 4 einsetzen. 1 und 2 am Abschluss frei lassen. Nur im spannungslosen, entladenen Zustand stecken. Vor dem Einschalten Durchgang, Polarität und Abschluss prüfen. Die Stromangabe der unten beschriebenen Kabelkupplung lässt sich nicht auf die Platinenstecker übertragen.

### Vergleichsvariante bis A4 mit Kabelenden

Die Stecker sitzen an kurzen, fest angelöteten Kabeln neben dem KickUp. Für den ersten Versuch 0,5 m Gesamtlänge zwischen den Platinen einschließlich der Kabelenden ansetzen. Das verdrillte Datenpaar mit 120 Ω Wellenwiderstand bis nahe an die Kontakte führen. Kurze Abzweige am Transceiver vorsehen. Der Endstecker am letzten OUT verbindet nur die Signalpins über 120 Ω. Am spannungslosen, entladenen Bus sind bei gestecktem Endstecker etwa 60 Ω zwischen den Datenadern zu erwarten. [TI zur CAN-Topologie](https://www.ti.com/lit/an/slla270/slla270.pdf)

**Steckervorschlag für das Kabel**  
Molex Nano-Fit Wire-to-Wire, vierpolig, zweireihig, Raster 2,5 mm. Für die UL1061-Variante kommen die Serien 201444 mit Kontakt 201447 an IN und 105308 mit Buchsenkontakt 105300 am speisenden OUT infrage. Die [Molex-Spezifikation 2014471000-PS, Abschnitte 2.1 und 4.2–4.3](https://www.molex.com/content/dam/molex/molex-dot-com/products/automated/en-us/productspecificationpdf/201/201447/2014471000-PS-000.pdf) nennt bei AWG 20 für diese Bauform 6,5 A als Richtwert bei maximal 30 K Erwärmung und vollständig belasteten Kontakten. Für AWG 20 UL1061 darf die Isolierung außen maximal 1,57 mm messen.

Diese Angabe ist keine Freigabe für Impulsströme. Vor der Bestellung Kodierung, Kontaktoberfläche, Crimpbereich beider Adergrößen und Steckgesichter prüfen. Die Tabelle oben bezeichnet die elektrischen Funktionen. Vor Anschluss Durchgang und Polarität kontrollieren, beide Kabel am Halter zugentlasten. Nur abgeschaltet und nach Entladung umstecken. Automatische Erkennung und Stecken unter Spannung getrennt prüfen.

**Spannungsabfall im Leistungsaderpaar**  
Mit 0,0175 Ω·mm²/m für Kupfer bei Raumtemperatur ergeben sich folgende Vergleichswerte ohne Kontakte und Leiterbahnen.

| Querschnitt je Ader | Schleife je Meter Kabel | 5 A am Ende von 8 m | 5 A verteilt auf 16 gleiche Lasten im Abstand von 0,5 m |
| --- | ---: | ---: | ---: |
| 0,52 mm² (ca. AWG 20) | 0,0673 Ω | 2,69 V | 1,43 V |
| 0,75 mm² (früherer Vergleichswert) | 0,0467 Ω | 1,87 V | 0,99 V |

Die zweite Zeile dient als Vergleich. Für die Nano-Fit-Kontakte planen wir AWG 20 ein. Je Abschnitt den Strom aller folgenden Lasten mit dem Schleifenwiderstand multiplizieren und die Spannungsabfälle addieren. Masseversatz zwischen den Transceivern, Temperatur von Steckern und Leitungen sowie Spannungsabfall beim gleichzeitigen Nachladen mitmessen.

Ein [optionaler Puffer](hardware/KickUp-A1/README.md#optionaler-puffer-im-kabel) entlastet den Hauptstrang nur bei begrenztem Eingangsstrom. Für die erste Saite zunächst PortaPitch, dann bei Bedarf den Puffer und zuletzt den KickUp anschließen. CAN bleibt durchgehend. Das Puffermodul erhält keinen Abschluss.

## CAN und Geräteerkennung

Klassisches CAN mit 11-Bit-Kennungen, 1 Mbit/s als Prüfziel. An beiden Enden der Elektronik je ein 3,3-V-Transceiver, beispielsweise [SN65HVD230](https://www.ti.com/lit/ds/symlink/sn65hvd230.pdf). Die Zentrale verwendet TWAI im ESP32-S3. Der [KickUp A2](hardware/KickUp-A2/WCH/README.md) verwendet CAN1 des CH32V203F6P6 an PA11 und PA12.

1. Die Zentrale führt eine neue Sitzung mit einer neuen, von null verschiedenen 32-Bit-Nummer ein. Ein unzugeordnetes Modul hält seine Ausgänge aus. Das A0-Protokoll verwendet sechs ID-Bytes. Beim WCH-KickUp ist dafür eine bei der Erstprogrammierung vergebene dauerhafte Nummer vorgesehen. Die Zuordnung zur vollständigen 96-Bit-Chipkennung muss erhalten bleiben. Die genaue Vergabe ist noch offen.
2. Die Zentrale fragt die noch nicht zugeordneten Geräte nach dem nächsten Bit ihrer ID. Für das erste Bit ist das Präfix leer. Alle Geräte mit passendem Präfix antworten je nach nächstem Bit mit 0x700 oder 0x701. Für dieselbe Antwort sind alle Datenbytes identisch. Bei zwei verschiedenen Antworten entscheidet CAN über die Sendereihenfolge. Die Zentrale sammelt beide Zweige und prüft sie bis zur vollständigen ID. Doppelte Antworten zusammenfassen. Verspätete Antworten anderer Abfragen verwerfen.
3. Pro vollständiger ID vergibt die Zentrale eine freie Kurzadresse. Die Bestätigung muss ID und Typ enthalten. Erst nach gültiger Konfiguration und Freigabe durch den lokalen Aktor sind Schläge erlaubt. Das Profil bleibt unter der dauerhaften ID gespeichert. Die Saitennummer folgt der Zuordnung im Editor.
4. Eine gelegentliche Abfrage des leeren Präfixes erkennt neu gestartete Geräte. Nur unangemeldete Geräte nehmen an der Suche teil. Nach drei ausgebliebenen Statusmeldungen markiert die Zentrale einen Aktor als getrennt. Adressen in derselben Sitzung nicht für eine andere ID wiederverwenden. Bei widersprüchlichen Antworten keine Freigabe.

### Nachrichten für A0

Nur Standard-Datenframes. Mehrbytewerte mit höchstwertigem Byte zuerst. Adressen und Gruppen jeweils 1–127. Gruppe 0 deaktiviert die Gruppenzuordnung. Die IDs sind projektspezifisch.

| CAN-ID (hex) | Richtung | Nutzdaten in Reihenfolge, Länge in Byte |
| --- | --- | --- |
| 000 | Zentrale → alle | STOP ohne Daten. Ausgang sofort ausschalten und Freigabe löschen. |
| 080 | Zentrale → alle | Sitzungsnummer (4), alle 100 ms. Bei Wechsel oder 250 ms ohne gültige Meldung sperren. |
| 100 + Adresse | Zentrale → einzeln | Sitzung (4), Folge (2), Einschaltzeit in µs (2) |
| 180 + Gruppe | Zentrale → Gruppe | Wie Einzelanschlag. Ein Frame für alle Mitglieder mit derselben Impulsdauer. |
| 280 + Adresse | Aktor → Zentrale | Status alle 250 ms, gestaffelt. Sitzung (4), Statusbits (1), Fehler (1), Lokale Versorgung in mV (2, bei A0 Pufferspannung) |
| 300 + Adresse | Aktor → Zentrale | Bestätigung mit ID (6), Typ (1, KickUp = 1), Protokollversion (1) |
| 680 | Zentrale → unzugeordnet | Abfragenummer (1), Präfixlänge 0–47 (1), Präfix linksbündig (6) |
| 681 | Zentrale → unzugeordnet | ID (6), Kurzadresse (1), Gruppe (1) |
| 700 / 701 | unzugeordnet → Zentrale | Abfragenummer (1), Präfixlänge (1). Kennung meldet Bit 0 bzw. 1. |

Die Zentrale zählt für jede Zielkennung separat modulo 65.536. Differenzen von 1 bis 32.767 gelten als neu. Bereits verworfene Schläge werden beim Laden oder nach Ende der Pause nicht nachgeholt. Abgelaufene Sendewünsche aus der Warteschlange entfernen. Bei STOP, Bus-off oder Neustart Warteschlangen verwerfen und neue Sitzung vorsehen. Der STOP-Befehl ersetzt keine physische Abschaltung.

**Beispiel.** Für Sitzung 1, Gruppe 1, Ereignis 7 und 6 ms lautet der Frame `181  00 00 00 01 00 07 17 70`. Die Gruppenfunktion betrifft zunächst gleiche Impulse. Individuelle Stärken mit gemeinsamem Auslöser bleiben eine Erweiterung.

## Wartungsbetrieb für Firmware-Updates

Der [Update-Ablauf](Firmware-Updates.md) nutzt denselben Bus und dieselbe dauerhafte Geräte-ID wie der Spielbetrieb. Auch der Bootloader unterstützt die Präfixsuche und Adressvergabe. Die Basis-MAC gilt für ESP32-Aktoren. Bei anderen Controllern muss die verwendete Bus-ID unabhängig vom Anwendungsabbild erhalten bleiben. Nach dem Wechsel in den Bootloader die Kurzadresse erneut zuordnen und die Geräte-ID abgleichen.

Für die erste Protokollerweiterung sind folgende Bereiche vorgeschlagen. Sie liegen außerhalb der belegten A0-Kennungen. Die bestehenden Spielnachrichten bleiben unverändert.

| CAN-ID (hex) | Richtung | Zweck |
| --- | --- | --- |
| 400 + Adresse | Zentrale → Aktor | Version und Modus abfragen, Wartung anfordern, Übertragung beginnen, abschließen oder abbrechen |
| 480 + Adresse | Zentrale → Bootloader | Fragmente der Paketbeschreibung und nummerierte Datenblöcke |
| 500 + Adresse | Aktor → Zentrale | Modus, Versionsdaten, gesperrte Ausgänge, Blockbestätigung oder Fehler |

Nur Einzeladressen von 1 bis 127 für Schreibvorgänge verwenden. Übertragungen an die Wartungssitzung und einen Auftrag binden. Größere Inhalte auf klassische CAN-Frames mit höchstens acht Datenbytes aufteilen. STOP behält Vorrang. Während der Wartung die Sitzungsmeldungen weiterführen. Unterbrechungen und alte oder vertauschte Fragmente dürfen keine Freigabe auslösen. Vor der Implementierung Bytebelegung, Wiederholungen und Fristen einschließlich der Flash-Löschdauer festlegen. Diese Erweiterung ist im A0-Rechnertest noch nicht enthalten.

## Was bereits geprüft ist

Der [C++-Kern](firmware/aktorbus/aktorbus.hpp) enthält die Antwort auf eine Präfixabfrage sowie die Prüfung von Einzel- und Gruppenbefehlen, Wiederholungen, Zeitgrenzen und Sitzungen. Der [Rechnertest](firmware/aktorbus/test.cpp) bildet die Suche nach 32 IDs und einen Gruppenbefehl an 16 Teilnehmer nach. Aufruf im Ordner `NoiseBots-v2/firmware/aktorbus` mit aktivierten Assertions.

```sh
g++ -std=c++11 -Wall -Wextra -Werror test.cpp -o /tmp/noisebots-bus
/tmp/noisebots-bus
```

Bei 21 unterschiedlichen Schlagbefehlen im Abstand von 5 ms akzeptiert die Testlogik mit simuliertem Bereitsignal nur die Befehle bei 0 und 80 ms. Die frühere Verlängerung auf 112 ms bleibt damit aus. Die ausgegebene Zeit ist ein Auftrag an einen lokalen Hardwaretimer. Dessen tatsächliche Abschaltung muss am Oszilloskop geprüft werden.

**Noch offen.** Der Test setzt Zuweisung und Bereitschaft direkt. Auf dem Bus fehlen noch TWAI-Anbindung, Zeitfenster und Wiederholungen der Suche, Profilübernahme, Statusversand, echte Zeitgeber und thermische Freigabe. Insbesondere das Antwortverhalten mehrerer gleichzeitig startender Geräte mit nahezu identischen IDs testen. Der Protokolltest sagt nichts über die lieferbare Leistung für 16 Spulen aus.
