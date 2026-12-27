# KickUp A2 – CH32V203F6P6

[KiCad 10](KickUp-A2-WCH.kicad_pro) · [Schaltplan](KickUp-A2-WCH.kicad_sch) · [PDF](KickUp-A2-WCH.pdf) · [Platine](KickUp-A2-WCH.kicad_pcb) · [Positionen](Platzierung.csv) · [Unterseite](../Unterseite.png) · [A2 mit ESP32-C3](../SMD.md)

![WCH-Variante mit TSSOP-20 rechts oben](Oberseite.png)

## Controllerwahl vom 27. Dezember 2026

Für den KickUp ist der CH32V203F6P6 gewählt. Mit seinem TSSOP-20-Gehäuse sind alle Anschlüsse des Controllers von außen zugänglich. Die Oberseite enthält weiterhin 0402-Bauteile und einen MOSFET mit großer Lötfläche. Für die Mischbestückung bleibt die [Unterseite](../Handbestueckung.pdf) mechanisch unverändert. Die Steuereinheit mit zwei ESP32-S3 bleibt bestehen.

| Controller | Gehäuse | Flash / RAM | Einzelpreis ab 10 Stück |
| --- | --- | --- | ---: |
| [CH32V203F6P6, C3040880](https://www.lcsc.com/product-detail/Microcontrollers-MCU-MPU-SOC_WCH-Jiangsu-Qin-Heng-CH32V203F6P6_C3040880.html) | TSSOP-20, 0,65 mm Raster | 32 / 10 KiB | 0,5212 USD |
| [CH32V203K8T6, C5372188](https://www.lcsc.com/es/product-detail/Microcontrollers-MCU-MPU-SOC_WCH-Jiangsu-Qin-Heng-CH32V203K8T6_C5372188.html) | LQFP-32 | 64 / 20 KiB | 0,7874 USD |
| [ESP32-C3FH4X, C39731285](https://www.lcsc.com/category/941.html?brand=877) | QFN-32 | 4 MiB Flash | 2,2214 USD |

LCSC-Preisvergleich zum Entwurfszeitpunkt, ohne Versand, Steuern, Bestückung und Programmieradapter. Bei 16 F6 statt 16 C3 ergibt sich allein für U3 eine Differenz von 27,20 USD. K8 wäre eine Option für mehr Speicher oder PortaPitch. Für K8 wäre die Platzierung neu zu prüfen.

**Bestellcode beachten.** Das [WCH-Datenblatt V2.7](https://www.hestore.eu/en/prod_getfile.php?id=17116) unterscheidet in Tabelle 2-1 zwischen F6 und F8. Der F6 unterstützt CAN, der F8 im TSSOP-20 nicht. Der externe CAN-Transceiver U4 bleibt erforderlich.

## Erster Schaltplan

Die Abschnitte 01–03 zeigen den durchgeschleiften Bus, die lokale Sicherung und die Versorgung mit 5 V und 3,3 V. Die Abschnitte 04–06 verbinden U3 mit Quarz, Programmierkontakten, CAN und dem [PESD2CAN](https://assets.nexperia.com/documents/data-sheet/PESD2CAN.pdf). Die Abschnitte 07–11 übernehmen die [Zeitbegrenzung und Leistungsstufe](../SMD.md#änderung-gegenüber-der-a0-zeitbegrenzung) der A2-Platzstudie. U7 schaltet bei HIT = High und WINDOW_N = Low. Die beiden Timer bleiben bis zur gesonderten Kostenprüfung erhalten.

Die lokalen KiCad-Bibliotheken neben dem Projekt enthalten U7, Q1 und die vier eigenen Anschluss- und Elko-Footprints. Beim Weitergeben das gesamte WCH-Verzeichnis übernehmen. Die Unterseite hat dieselbe Platzierung wie beim C3, die Prüfpunkte sind für WCH belegt.

**Offene Punkte vor dem Layout**

- F1 für die direkte Impulsbelastung auswählen. Eingangsschutz, Spannungsspitzen und Erkennung von Unterspannung prüfen. Eine unabhängige Abschaltung bei zu niedriger Busspannung ist bisher nicht realisiert.
- C8 und C9 nach dem konkreten Quarz bestimmen. C11 und C12 nahe an VDD und VDDA platzieren. Die Wirksamkeit der Stützkondensatoren unter Gleichspannung überprüfen.
- J3.1 ist Spulenplus und J3.2 der geschaltete Rückleiter. Orientierung am Muster prüfen. Vor dem Spulenanschluss die Gate-Spannung bei Einschalten, Reset, Busausfall und Update beobachten. Die elektrische Regelprüfung liefert keinen Nachweis für das zeitliche Verhalten.

## Pinbelegung

Der Schaltplan folgt der WCH-Pintabelle 3-1-3. Die Netze sind der Platine zugeordnet. Die Zahlen sind Gehäusepins.

| Pins | Signal | Verwendung |
| --- | --- | --- |
| 1 | BOOT0 | R1 nach GND, TP5 |
| 2, 3 | OSC_IN, OSC_OUT | Y1 als 8-MHz-Quarz, C8/C9 nach Lastkapazität wählen |
| 4 | NRST | TP4 und C15 |
| 5, 15, 16 | VDDA, VSS, VDD | 3,3 V analog, GND und 3,3 V digital. Abblockung vor Routing an die Pins rücken |
| 6 | PA0 / ADC_IN0 | Lokale Versorgung über den vorhandenen Teiler |
| 8, 9 | PA2, PA3 | Reserve für USART2 |
| 12 | PA6 / TIM3_CH1 | HIT mit lokaler Impulsdauer. R11 und externe Zeitbegrenzung beibehalten |
| 17, 18 | PA11 / CAN1_RX, PA12 / CAN1_TX | RX und TX am SN65HVD230D. USB belegt dieselben Leitungen und entfällt |
| 19, 20 | PA13, PA14 | WCH-Debugschnittstelle SDI an TP2 und TP3. TP1 GND, TP6 3,3 V |

Die Positionen der Prüfpunkte bleiben gleich. Ihre Funktion weicht vom ESP32-Entwurf ab. Einen [WCH-LinkE](https://www.wch.cn/products/wch-link) im RISC-V-Modus vorsehen. [Herstellerbeispiele für CH32V20x](https://github.com/openwch/ch32v20x) als Ausgangspunkt für die Firmware prüfen.

## CAN-Bootloader und Freigabe

Die [Update-Architektur](../../../Firmware-Updates.md) gilt auch für den F6. Die bisherige Speicherabschätzung für die Anwendung allein reicht für die Auswahl nicht aus. Vor der Platinenfreigabe Bootloader und Anwendung getrennt bauen, das Speicherlayout einschließlich der dauerhaft gespeicherten Bus-ID prüfen und den Wiederanlauf nach einem unterbrochenen CAN-Update testen. WCH-LinkE bleibt für Erstprogrammierung und Reparatur vorgesehen.

## Prüfergebnisse und verbleibende Arbeit

- Die Geometrie passt in 30 × 26 mm mit unverändertem Rahmen, J3 und C1. KiCad 10 meldet keine ERC-Fehler oder Warnungen und keine Abweichungen zwischen Schaltplan und Platine. Die 118 offenen Verbindungen sind noch zu routen. Die Platzgrenze von U3 hat rechnerisch 0,305 mm Abstand zum rechten M2-Kopf bei 4 mm Kopfdurchmesser. Beim Muster tatsächlichen Schraubenkopf und Werkzeugzugang prüfen. Die [Geometrieprüfung](../platzpruefung.py) aus diesem Ordner mit `python3 ../platzpruefung.py Platzierung.csv` ausführen.
- Der [Protokollkern](../../../firmware/aktorbus/aktorbus.hpp) nutzt sechs ID-Bytes. Der WCH besitzt eine 96-Bit-Kennung. Vorschlag für die erste Serie ist eine beim Programmieren eindeutig vergebene 48-Bit-Gerätenummer mit Zuordnung zur vollen WCH-Kennung. Die Nummer muss Updates überstehen. Für automatische Erkennung ohne Vergabe wäre die Suche auf 96 Bit und mehrere CAN-Frames zu erweitern. Ein schlichtes Abschneiden der Kennung garantiert keine Eindeutigkeit.
- Vor der Fertigung mit [WCH-Werkzeugen](https://github.com/openwch/ch32v20x) den Speicherbedarf nach dem Linken prüfen. Danach CAN mit 1 Mbit/s, Bootverhalten, Impulsabschaltung und ADC am Muster erproben. Die unabhängigen Zeitgeber bleiben für den Vergleich erhalten. ESP-IDF und TWAI auf dem Aktor werden durch WCH-Treiber ersetzt. Es gibt noch keine WCH-Firmware oder elektrische Freigabe.
