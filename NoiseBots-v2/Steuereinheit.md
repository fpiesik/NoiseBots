# NoiseBot-Steuereinheit – Variante B mit zwei ESP32-S3

Architekturentscheidung zum [Projektplan](README.md) · 26. Dezember 2026

**Gewählt sind zwei ESP32-S3 und ein W5500 für Ethernet.** Jeder ESP32-S3 bedient genau eine USB-Datenbuchse. Der zweite kann das angeschlossene Keyboard und TRS-MIDI direkt zur Aktorkette führen, auch wenn der erste den Web-Editor ausliefert. Für beide Controller können wir dieselbe Entwicklungsumgebung und denselben Modultyp verwenden.

Der zweite S3 benötigt für den [Aktorbus A0](Aktorbus.md) einen eigenen CAN-Transceiver und den ersten 120-Ω-Abschluss. Der [KickUp A2](hardware/KickUp-A2/WCH/README.md) enthält den Transceiver des Aktors. Der zweite Abschluss sitzt im Endstecker am letzten OUT.

## Firmware-Updates der Aktoren

Für [Updates über CAN](Firmware-Updates.md) nimmt S3 Nr. 1 das Paket im Web-Editor entgegen und zeigt Kompatibilität, Version und Fortschritt pro Gerät. Bei der Speicherplanung der Zentrale Platz für ein vollständiges Aktor-Paket berücksichtigen. Die interne Verbindung zwischen beiden S3 überträgt zusätzlich zu Spielereignissen auch Update-Aufträge, Datenblöcke, Antworten und Fehler.

S3 Nr. 2 führt den Wartungsbetrieb und sperrt dabei auch die direkten Eingänge für Keyboard und TRS-MIDI. Nach einem Neustart bleibt die Spielfreigabe bis zur erneuten Prüfung gesperrt. S3 Nr. 2 muss einen Aktor im Bootloader unabhängig von dessen Anwendung erkennen und erneut programmieren können.

## USB-Versuch mit zwei Entwicklungsboards

Die Entwicklungsboards sind noch nicht vorhanden. Der Versuch lässt sich in drei Etappen durchführen. Die folgenden Boards und Pins sind Vorschläge für den Tischaufbau.

| Etappe | Benötigt | Ergebnis |
| --- | --- | --- |
| 1 · Rechner | C++-Compiler | Zähllogik mit simulierten USB-MIDI-Paketen prüfen |
| 2 · Ein Board | 1 × ESP32-S3-DevKitC-1, USB-Datenkabel | Über dasselbe USB-Kabel MIDI empfangen und im Browser den Zähler anzeigen |
| 3 · Zwei Boards | Zusätzlich 1 × ESP32-S3-USB-OTG, passende 5-V-USB-Versorgung, Keyboard mit USB-Kabel und drei kurze Leitungen für UART und GND | Gleichzeitig vom Keyboard und vom Rechner spielen |

**Beschaffung.** Zuerst genügt das [DevKitC-1-N16R8 bei BerryBase](https://www.berrybase.de/espressif-esp32-s3-devkitc-1-development-kit-esp32-s3-wroom-wifi-bluetooth-le-240mhz-5v-3-3v-01a0a08fef6771fab6d4b97a830c7c92) für 22,90 €. Das [Hostboard bei Informatica IT](https://www.informaticait.it/en/22037-esp32-s3-usb-otg-development-board-with-usb-host-device-13-inch-lcd-8-mb-flash-espressif-esp32-s3-usb-otg.html) kostet 53,00 € zuzüglich Versand aus Italien. Preisbeispiele vom 26. Dezember 2026. Den zweiten Kauf können wir bis zum erfolgreichen USB-Test mit dem ersten Board zurückstellen. W5500, CAN-Transceiver, 20-V-Netzteil und Aktoren brauchen wir erst später.

**Test am Rechner.** Der [Zähler](firmware/usb-test/note_counter.hpp) verarbeitet vier Byte lange Ereignispakete nach [USB-MIDI 1.0, Abschnitt 4](https://www.usb.org/sites/default/files/midi10.pdf#page=16). Der [Test](firmware/usb-test/test_note_counter.cpp) speist für jede der beiden Quellen 100 Anschläge ein. Er prüft auch mehrere Ereignisse pro Übertragung, Note-Off, Velocity null und fehlerhafte Eingaben. Im Ordner `NoiseBots-v2/firmware/usb-test` ausführen.

```sh
g++ -std=c++11 -Wall -Wextra -Werror test_note_counter.cpp -o /tmp/noisebots-notes
/tmp/noisebots-notes
```

### Aufbau für die Hardwaretests

| Rolle | Entwicklungsboard | Anschluss |
| --- | --- | --- |
| S3 Nr. 1 · Rechner | [ESP32-S3-DevKitC-1 v1.1](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s3/esp32-s3-devkitc-1/user_guide_v1.1.html) | Rechner an den nativen USB-Port. Den separaten USB-UART-Port für Programmierung und Protokoll verwenden. |
| S3 Nr. 2 · Keyboard | [ESP32-S3-USB-OTG](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s3/esp32-s3-usb-otg/user_guide.html) | Ein klassenkonformes USB-MIDI-Keyboard an die USB-A-Buchse `USB HOST`. Die spätere USB-C-Rollenumschaltung wird separat getestet. |

Beim vorgeschlagenen Hostboard für den Betrieb ohne Akku die 5-V-Versorgung über `USB_DEV` vorsehen. Der Debug-Port allein speist das Keyboard nicht. Laut [Espressifs Beschreibung der Strompfade](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32s3/esp32-s3-usb-otg/user_guide.html) den Batterieschalter ausgeschaltet lassen und in der Testfirmware `BOOST_EN` auf 0, `DEV_VBUS_EN` auf 1, `USB_SEL` auf 1 und `LIMIT_EN` auf 1 setzen. Für den Hostausgang gelten maximal 500 mA bei 5 V.

**Interne UART-Verbindung nach den Einzeltests.** Die GPIO-Nummern beziehen sich auf die oben verlinkten Boards. Beide Boards mit eigener USB-Versorgung betreiben und nur die beiden 3,3-V-Signalleitungen und die gemeinsame Masse verbinden.

| S3 Nr. 1 | Richtung | S3 Nr. 2 |
| --- | :---: | --- |
| GPIO17, TX | → | GPIO47, RX (FREE_5) |
| GPIO18, RX | ← | GPIO48, TX (FREE_3) |
| GND | ↔ | GND |

**Prüffolge ohne Spule**

1. Am Rechner muss S3 Nr. 1 gleichzeitig als MIDI-Gerät und als USB-Netzwerkadapter erscheinen. Über die USB-Verbindung eine lokale Testseite mit einem MIDI-Ereigniszähler laden. WLAN und Ethernet bleiben für diesen Nachweis aus.
2. S3 Nr. 2 zählt unabhängig die Note-On-Nachrichten des Keyboards. Note-On mit Velocity null zählt als Loslassen. Beim Anschließen und Abziehen darf kein Anschlag entstehen.
3. Beide Quellen gleichzeitig betreiben. S3 Nr. 2 zählt lokale und über UART empfangene Anschläge getrennt und meldet die Zähler an S3 Nr. 1 zurück. Je 100 gesendete Anschläge müssen je Quelle genau 100 Zählimpulse ergeben, auch beim Neuladen der Seite.
4. Nur S3 Nr. 1 per Reset neu starten. Der lokale Keyboard-Zähler auf S3 Nr. 2 muss weiterlaufen. Nach dem Wiederverbinden darf kein altes Ereignis erneut gezählt werden.

Der Zähltest lief auf dem Rechner erfolgreich und ließ sich für den ESP32-S3 als Objektdatei übersetzen. Die USB-Anbindung, die Testseite und die UART-Verbindung sind noch zu implementieren. Der Hardwaretest steht aus.

## Drei konkrete Varianten

| Kriterium | A · Ein Mikrocontroller | B · Zwei Mikrocontroller | C · Linux und Mikrocontroller |
| --- | --- | --- | --- |
| Hauptbauteile | ESP32-S3, W5500, MAX3421E | 2 × ESP32-S3, W5500 | Raspberry Pi Compute Module 4 mit Funk und eMMC, ESP32-S3 |
| USB-C 1 am Rechner | S3 als USB-MIDI-Gerät und USB-Netzwerkadapter | S3 Nr. 1 mit denselben Aufgaben | USB-Gerät unter Linux mit MIDI und Netzwerk |
| USB-C 2 am Keyboard | MAX3421E über SPI | S3 Nr. 2 als USB-Host | S3 als USB-Host |
| Editor, Ethernet, WLAN, BLE-MIDI, OSC und Netzwerk-MIDI | S3 mit W5500 | S3 Nr. 1 mit W5500 | Linux auf dem CM4 |
| TRS-MIDI, Zuordnungen, Geräteerkennung und CAN | Derselbe S3 | S3 Nr. 2 | S3 |
| Einfluss des Editors auf lokale Schläge | Alle Ereignisse teilen Rechner und Firmware | TRS und Keyboard umgehen den Netzwerkprozessor | TRS und Keyboard umgehen Linux |
| Start und Aktualisierung | Eine Firmware | Zwei Firmware-Images mit gemeinsamer Codebasis | Linux-System mit Diensten plus Firmware |
| Platz und Strombedarf | Kompakt, ein Funkmodul | Zweites Modul braucht Platz, dessen Funk bleibt aus | Größere Trägerplatine und voraussichtlich höherer Eigenbedarf |
| Hauptbauteile, ca. netto | 21 € | 14 € | 82 € |

Die Preis- und Aufwandsabschätzung gilt für diese konkreten Kombinationen. Latenz, Startzeit, Strombedarf und Bauraum sind noch am Aufbau zu prüfen.

### A · Ein ESP32-S3 mit zusätzlichem USB-Host

Der ESP32-S3 hat einen frei nutzbaren USB-OTG-Controller. Die zusätzliche USB-Serial/JTAG-Einheit kann das Keyboard nicht als MIDI-Host bedienen. Deshalb übernimmt der [MAX3421E](https://www.analog.com/en/products/max3421e.html) den zweiten Anschluss. [TinyUSB](https://docs.tinyusb.org/en/stable/) unterstützt diesen Hostcontroller und hat [MIDI-Klassentreiber](https://docs.tinyusb.org/en/stable/reference/class_drivers.html). Die konkrete Kombination mit gleichzeitig aktivem MIDI- und Netzwerkgerät am S3 bleibt zu testen. [Espressif zur USB-Hardware](https://docs.espressif.com/projects/esp-usb/en/latest/esp32s3/usb_host.html)

Der Vorteil ist ein einziger Softwarestand ohne internes Nachrichtenprotokoll. Dafür müssen USB-Host und [W5500](https://docs.wiznet.io/Product/Chip/Ethernet/W5500) über SPI versorgt und die Aufgaben auf dem S3 priorisiert werden. Die zeitkritische Abschaltung der Spule und die Motorimpulse laufen bereits in den Aktoren. Eine einzelne MCU kann daher genügen. Ausschlaggebend ist die Streuung der Zeit bis zum Start eines Schlags unter Last.

### B · Zwei ESP32-S3 mit getrennter Zuständigkeit

```text
RJ45 ↔ W5500 ── SPI ──┐
WLAN und BLE-MIDI ─────┤
USB-C 1 ↔ Rechner ─────┴─ S3 Nr. 1 · Editor, Netzwerk, USB-Device
                           ↕ interne Verbindung
USB-C 2 ↔ Keyboard ────┬─ S3 Nr. 2 · MIDI-Routing, Geräte, Zeitsteuerung
TRS-MIDI In/Out ───────┘   ↕ CAN-Transceiver
                        KickUp ↔ PortaPitch ↔ weitere Aktoren
```

**S3 Nr. 1** empfängt MIDI über USB, BLE und Netzwerk sowie OSC. Er reicht Spielereignisse unmittelbar weiter. Der Browser dient zur Konfiguration. Die USB-Verbindung zum Editor soll als virtuelle Netzwerkkarte über CDC-NCM funktionieren. Espressif dokumentiert [USB-MIDI und NCM einzeln](https://docs.espressif.com/projects/esp-usb/en/latest/esp32s3/api-reference/peripherals/usb_device.html). Das gemeinsame USB-Gerät ist der erste Integrationstest.

**S3 Nr. 2** verwaltet die aktive, gespeicherte Zuordnung von MIDI und OSC zu den Geräte-IDs. Er übernimmt das [USB-MIDI-Keyboard](https://github.com/espressif/arduino-esp32/blob/master/docs/en/libraries/usb_host.rst), TRS-MIDI und den [klassischen CAN-Bus über TWAI](https://docs.espressif.com/projects/esp-idf/en/stable/esp32s3/api-reference/peripherals/twai.html). Ein externer CAN-Transceiver ist erforderlich. Dieser Controller kann unabhängig vom Editor starten, sobald die Versorgung freigegeben ist. Ein Aktor meldet sich nach einem Neustart neu an.

**Interne Verbindung.** Für den Versuch genügt eine kurze UART-Verbindung mit getrennten Sende- und Empfangsleitungen. Bei 2 Mbit/s und 8N1 belegt eine angenommene Nachricht mit 16 Byte die Leitung für 80 µs. 16 Einzelnachrichten benötigen bereits 1,28 ms. Gruppenanschläge deshalb als ein Ereignis mit Gruppenkennung übertragen. Spielbefehle vor Statusmeldungen und Konfigurationsblöcken bedienen. Nach Neustarts alte Befehle verwerfen und die Konfigurationsversionen abgleichen.

Die Trennung hilft direkt bei Keyboard und TRS. Vom Rechner über USB-C 1, über Funk oder Ethernet kommende Noten durchlaufen weiter beide Controller. Für diese Eingänge messen wir die zusätzliche Verzögerung ausdrücklich mit. Beide S3 benötigen eine koordinierte Aktualisierung und eine Möglichkeit zur Wiederherstellung.

**Alternative für einen kompakteren zweiten Entwurf.** Der [ESP32-P4](https://docs.espressif.com/projects/esp-usb/en/latest/esp32p4/api-reference/peripherals/usb_host.html) hat zwei USB-OTG-Controller und einen Ethernet-MAC. Espressifs [Referenzplatine](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32p4/esp32-p4-function-ev-board/user_guide.html) ergänzt ihn um einen Ethernet-PHY und einen ESP32-C6 für Funk. Das ist interessant, wenn die Platinenfläche zweier S3-Module stört. Bei dieser Aufteilung liegen Ethernet, USB und die Spielsteuerung gemeinsam auf dem P4.

### C · Raspberry Pi Compute Module 4 und ESP32-S3

Das [CM4](https://pip-assets.raspberrypi.com/categories/634-raspberry-pi-compute-module-4/documents/RP-008169-DS-4-cm4-product-brief.pdf) enthält einen Gigabit-Ethernet-PHY und ist mit WLAN, Bluetooth und eMMC erhältlich. Seine USB-2.0-Schnittstelle wird auf der Trägerplatine als Gerät an USB-C 1 geführt. Linux kann über [USB Gadget und ConfigFS](https://docs.kernel.org/usb/gadget_configfs.html) mehrere Funktionen bereitstellen. Für USB-C 2, TRS und den CAN-Bus bleibt die zweite Hälfte von B erhalten.

Diese Lösung lohnt sich besonders, wenn die Zentrale später selbst umfangreiche Sequenzen, Audio oder Anwendungen unter Linux ausführen soll. Für den geplanten Editor und die MIDI-/OSC-Weiterleitung entstehen zusätzlicher Aufwand für Systemabbild, Start, Updates und Verhalten bei abruptem Stromausfall. Wie bei B kann die lokale MIDI-Steuerung vor dem Netzwerk starten, sofern sie ihre Zuordnungen und die Stromfreigabe selbst verwaltet.

## Kostenbasis und gemeinsame Hardware

Gerundete Einzelstückpreise ohne MwSt. als Größenordnung, jeweils für die genannten Teile bei DigiKey Deutschland. [ESP32-S3-WROOM-1-N8R8](https://www.digikey.de/de/products/detail/espressif-systems/ESP32-S3-WROOM-1-N8R8/15295891) ca. 5,41 €, [W5500](https://www.digikey.de/de/products/detail/wiznet/W5500/4425702) ca. 2,97 €, [MAX3421EETJ+](https://www.digikey.de/de/products/detail/analog-devices-inc-maxim-integrated/MAX3421EETJ/1464976) ca. 12–14 €, [CM4 SC0669](https://www.digikey.de/en/products/detail/raspberry-pi/SC0669/13530918) ca. 76,69 €. Die Preise schwanken. Entwicklungsboards und vollständige Platinen kosten mehr.

Alle drei Varianten brauchen die [Versorgung und USB-C-Rollensteuerung](Auslegung.md#stromversorgung-und-usb), einen geschalteten 5-V-Ausgang für das Keyboard, CAN-Transceiver, MIDI-Ein- und Ausgangsschaltung, RJ45 mit Übertragern, Spannungswandler und Schutzbeschaltung. Diese Teile, Steckverbinder, Platine, Bestückung und Gehäuse sind in der Preiszeile nicht enthalten. Beim CM4 gehören zusätzlich die Modulverbinder und die 5-V-Versorgung in die Kalkulation.

## Weitere Prüfungen vor dem KiCad-Layout

1. **Stromversorgung prüfen.** Nach dem USB-Versuch die [USB-PD-Rollen und Quellenumschaltung](Auslegung.md#stromversorgung-und-usb) am Versuchsaufbau mit Ersatzlast prüfen.
2. **Latenz messen.** Zunächst mit Testausgang statt Spule arbeiten. Pro Eingang dieselbe Folge aus 1.000 Anschlägen im Leerlauf und bei Editor-Aktualisierung, Ethernet-Verkehr und aktivem Funk ausführen. Zeit vom vollständig empfangenen Ereignis bis zum CAN-Sendestart und weiter zum Testimpuls erfassen. Median, 99. Perzentil, Maximum, Ausfälle und doppelte Impulse protokollieren. Transportzeit vor dem Empfang und mechanische Verzögerung getrennt messen.
3. **Vorteil der Trennung prüfen.** Bei unabhängiger Versorgung von S3 Nr. 2 den ersten S3 neu starten. Keyboard und TRS sollen mit dem gespeicherten Profil weiterspielen. Ein Ausfall der Versorgung muss die Lasten abschalten. Beim Wiederverbinden darf kein alter Schlag ausgelöst werden.
4. **Ausbau prüfen.** 16 virtuelle KickUps und Statusverkehr auf dem Bus simulieren. Gruppenanschlag und 16 unabhängige Noten vergleichen. Das prüft die Kommunikation. Der spätere Lasttest der Spulen bleibt erforderlich.

Wenn USB-MIDI und NCM am selben Rechner Probleme bereiten, prüfen wir zuerst USB-Deskriptoren und Betriebssystemunterstützung. Bei zu hoher Verzögerung zwischen den Controllern messen wir Wartezeiten und Übertragungsdauer getrennt, bevor wir auf SPI wechseln.
