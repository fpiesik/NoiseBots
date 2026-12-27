# Firmware-Updates der Aktoren über CAN

**Architekturentscheidung für NoiseBots v2**  
Jeder programmierbare Aktor, beginnend mit KickUp und PortaPitch, erhält ab der ersten Firmware einen über CAN erreichbaren Bootloader. Der Web-Editor der [Steuereinheit](Steuereinheit.md) steuert spätere Updates über das vorhandene vieradrige Kettenkabel. Der Aktor bleibt dabei eingebaut. Die Programmierkontakte bleiben für Erstprogrammierung und Reparatur erhalten.

Die Anforderung ist verbindlich. Der folgende Ablauf ist ein Entwurf für den ersten Prototyp. Bootloader, Übertragungsprotokoll und Editorfunktion sind noch zu implementieren. Die Firmware der beiden Controller in der Zentrale wird separat gepflegt.

## Bedienung und Zuständigkeiten

```text
Web-Editor über USB-C, Ethernet oder WLAN
            ↕
ESP32-S3 Nr. 1    Firmwaredatei, Geräteauswahl, Fortschritt
            ↕
ESP32-S3 Nr. 2    Wartungsbetrieb, CAN-Übertragung, Bestätigungen
            ↕
Aktor             Bootloader → geprüfte Anwendung → Versionsmeldung
```

Der Editor zeigt Geräte-ID, Aktortyp, Hardwarevariante, installierte und angebotene Version sowie den Zustand an. Eine lokale Firmwaredatei genügt. Eine Internetverbindung ist für den Ablauf nicht erforderlich. Der Nutzer kann einen Aktor oder alle kompatiblen Geräte auswählen. Bei einer Sammelaktion arbeitet die Zentrale die Liste einzeln ab und hält bei einem Fehler an.

## Ablauf des ersten Prototyps

1. **Vorbereiten.** S3 Nr. 1 übernimmt das vollständige Paket vor dem ersten Löschvorgang. Das Paket benennt Aktortyp, Platinenrevision, Mikrocontroller, erforderliche Bootloader-Version, Anwendungsversion und Länge. Eine signierte Beschreibung bindet diese Angaben an den Prüfsummenwert der Firmware. Editor und Bootloader prüfen, ob das Paket zum Ziel passt. Eine KickUp-A2-Platine mit ESP32-C3 und die WCH-Variante benötigen verschiedene Pakete.
2. **Spielbetrieb beenden.** S3 Nr. 2 sperrt alle Spielquellen einschließlich lokalem TRS-MIDI und USB-Host, leert die Warteschlangen, sendet STOP und eröffnet eine neue Wartungssitzung. Alle angemeldeten Aktoren müssen abgeschaltete Ausgänge bestätigen. Bei fehlender Bestätigung beginnt kein Schreibvorgang. Die Versorgung der Logik und des Busses bleibt aktiv. Auch neu startende Geräte bleiben gesperrt.
3. **Ziel verbinden.** Die Zentrale fordert genau den ausgewählten Aktor zum Bootloader-Start auf. Nach dem Neustart ermittelt sie über die [Geräteerkennung](Aktorbus.md#can-und-geräteerkennung) seine aktuelle Kurzadresse und bestätigt die dauerhafte ID erneut. Der Bootloader meldet sich auch ohne lauffähige Anwendung. Nur die bestätigte Geräte-ID darf das Update erhalten.
4. **Schreiben und prüfen.** Der Bootloader prüft Paketbeschreibung, Signatur, Ziel und Größe, bevor er die bisherige Anwendung als ungültig markiert und ihren Bereich löscht. Er nimmt nummerierte Blöcke an und bestätigt den Schreibfortschritt. Wiederholte Blöcke dürfen den Schreibzeiger nicht verschieben. Erst nach vollständigem Rücklesen und erfolgreicher Integritäts- und Echtheitsprüfung markiert er die Anwendung als startfähig.
5. **Erfolg bestätigen.** Nach Neustart und Selbsttest meldet sich die Anwendung mit derselben ID und der erwarteten Version. Erst dann zeigt der Editor Erfolg an. Die Zentrale prüft die gespeicherte Zuordnung und Konfiguration. Nach dem letzten Gerät verlangt der Wechsel zurück zum Spielbetrieb eine neue Sitzung und ausdrückliche Freigabe. Frühere Spielbefehle verfallen.

## Verhalten bei Unterbrechungen

| Situation | Erwartetes Verhalten |
| --- | --- |
| Falscher Gerätetyp, zu großes Paket, ungültige Signatur oder unklare Ziel-ID | Vor dem Löschen abbrechen und Grund im Editor anzeigen. |
| Browser wird nach Übernahme der Datei geschlossen | Die Zentrale verwaltet den laufenden Auftrag selbst. Beim erneuten Öffnen zeigt der Editor den aktuellen Stand. |
| Stromausfall oder Verbindungsabbruch beim Schreiben | Ein unvollständiges Abbild bleibt gesperrt. Der Bootloader antwortet nach Wiederanlauf auf die Gerätesuche. Die Zentrale kann das Paket erneut ab dem ersten Block senden. |
| Gültiges Abbild startet, die Anwendung antwortet aber nicht | Kein Erfolg im Editor. Ein kurzes Wartungsfenster vor jedem Anwendungsstart ermöglicht nach Aus- und Einschalten den Einstieg in den Bootloader ohne Mitwirkung der Anwendung. |
| Bootloader selbst beschädigt oder CAN physisch ausgefallen | Lokalen Programmieranschluss für Diagnose und Wiederherstellung verwenden. |

## Vorgaben für die erste Hardware und Firmware

- Schon beim Reset müssen KickUp-Gate und Motortreiber gesperrt sein. Die Sperre gilt auch bei geladenem Zusatzpuffer, im Bootloader und bei ungültiger Firmware. Ein Update darf weder einen Anschlag noch eine Referenzfahrt auslösen.
- Bootloader, Startinformationen, Geräte-ID und Konfigurationsdaten von der Anwendung trennen. Der normale CAN-Schreibpfad darf nur den zugewiesenen Anwendungsbereich und die zugehörigen Startinformationen ändern. Die Startentscheidung muss auch bei unterbrochenem Schreiben der Gültigkeitsmarkierung eindeutig sein.
- Für den ersten Versuch einen Anwendungsbereich und erneutes Übertragen bei Abbruch vorsehen. Eine automatische Rückkehr zur vorherigen Version ist damit nicht zugesichert. Die Zentrale hält das Paket bis zur Abschlussmeldung vor.
- Vor der Platinenfreigabe Flash- und RAM-Bedarf für Bootloader, CAN-Treiber, Signaturprüfung, Anwendung, Konfiguration und Reserven anhand der tatsächlich gebauten Programme prüfen. Löschgrenzen, Schreibschutz, Speicheraufteilung und das Verhalten bei Spannungsausfall am Zielchip verifizieren. Für den [CH32V203F6P6 im KickUp](hardware/KickUp-A2/WCH/README.md) steht dieser Nachweis aus.
- Vor der Umsetzung Übertragungsformat, Zeitgrenzen, Signaturverfahren mit etablierter Bibliothek, Ablage des Prüfschlüssels und Berechtigung für Updates im Editor festlegen.

## Abnahme am ersten KickUp

Zuerst mit abgetrennter Spule den Gate-Ausgang beobachten. Einen KickUp aktualisieren und die richtige Version, dieselbe Geräte-ID und die erhaltene MIDI-Zuordnung prüfen. Ein unpassendes Paket anbieten und den unveränderten Stand kontrollieren. Danach bei Löschen, Schreiben und abschließender Startfreigabe jeweils die Stromversorgung unterbrechen. Zusätzlich CAN-Verlust und Neustart der Zentrale prüfen. Nach jedem Versuch muss ein gültiger Start oder die Wiederherstellung über CAN ohne Öffnen des Geräts möglich sein. Während der Wartung MIDI- und OSC-Befehle senden und prüfen, dass kein Impuls entsteht oder nachgeholt wird. Mit einem zweiten Gerät die Zielauswahl und den Abbruch einer Sammelaktion prüfen.
