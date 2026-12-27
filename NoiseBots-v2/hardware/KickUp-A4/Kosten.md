# KickUp A4 · Kosten der Elektronik

[Kostenrechner im Browser öffnen](Kosten.html) · [Stückliste](Stueckliste.csv) · [Platzierung](Platzierung.csv)

Planungsstand 27.12.2026. Preise in Euro ohne Versand, Steuern, Arbeitszeit und Werkzeuge. Die Schätzung umfasst die Platine mit 27 SMD-Bauteilen, Elko und Stiftleiste. Spule, Gehäuse, Buskabel und Steuereinheit sind separat.

## Vergleich für U4 und L1

**Gewählt für den ersten Aufbau** ist der TI-Transceiver aus der bisherigen Schaltung mit der Sunlord-Drossel. Damit kostet die Elektronik im Zehnerlos rechnerisch 4,22 € an Material. Die folgenden Beträge gelten je Platine. „Bestückt“ enthält Material, Rohplatinen und maschinelle Bestückung unter den bisherigen Annahmen.

| Einkauf und Bauteile | 10 Material | 10 bestückt | 50 Material | 50 bestückt |
|---|---:|---:|---:|---:|
| A4 bisher | 7,43 € | 11,36 € | 6,39 € | 7,45 € |
| TI bei LCSC, Coilcraft bleibt | 5,92 € | 9,85 € | 4,88 € | 5,94 € |
| **TI bei LCSC und Sunlord** | **4,22 €** | **8,16 €** | **3,37 €** | **4,44 €** |
| SIT bei LCSC und Sunlord | 4,09 € | 8,03 € | 3,19 € | 4,26 € |

Der gewählte Aufbau kostet im Modell 81,58 € für zehn oder 221,92 € für 50 bestückte Platinen. Im [Rechner](Kosten.html) sind die Vergleichspreise separat einstellbar. LCSC-Preise und JLCPCB-Preise sind Richtwerte verschiedener Einkaufswege. Ein gemeinsames Angebot für alle Teile liegt noch aus. Bestand, Zuführungen, Mehrbedarf und tatsächliche Preise beim Bestücker müssen vor der Bestellung geprüft werden.

### CAN-Transceiver U4

- [TI SN65HVD230DR, C12084](https://www.lcsc.com/product-detail/CAN-ICs_Texas-Instruments-Texas-Instruments-SN65HVD230DR_C12084.html) kostet bei LCSC ab zehn Stück 0,5303 USD. Der gleiche Preis ist vorsichtig für 50 angesetzt. Gegenüber dem bisherigen DigiKey-Ansatz von 1,988 € spart der Einkauf bei 0,90 €/USD rund 1,51 € je Platine. Die Schaltung bleibt gleich.
- [SIT65HVD230DR, C496619](https://www.lcsc.com/product-detail/C496619.html) kostet ab zehn Stück 0,3842 USD und ab 30 Stück 0,3304 USD. Laut [SIT-Datenblatt, Seiten 3 und 14](https://files.waveshare.com/wiki/common/SIT65HVD230DR_DataSheet_EN.pdf#page=3) passen Pinbelegung, 3,3 V, 1 Mbit/s und SOP-8 mit 1,27 mm Raster zum Entwurf. Pin 5 bleibt offen und R4 zieht Pin 8 auf Masse. Vor einem Wechsel Busbetrieb mit langen Leitungen, mehreren Aktoren und abgeschalteten Teilnehmern testen. Bei zehn Stück beträgt der zusätzliche Preisvorteil nur 1,31 € für die gesamte Serie.

### Schaltreglerdrossel L1

[Sunlord MWSA0503S-4R7MT, C408410](https://jlcpcb.com/partdetail/Sunlord-MWSA0503S4R7MT/C408410) ist bei zehn Stück mit dem angezeigten Einzelpreis von 0,1673 USD und bei 50 mit 0,1381 USD angesetzt. Die [Herstellerdaten](https://www.sunlordinc.com/uploads/files/20230303/MWSA-S%C2%A0series%C2%A0of%C2%A0SMD%C2%A0Power%C2%A0Inductor.pdf#page=4) nennen 4,7 µH ±20 % und maximal 60 mΩ. L1 versorgt ausschließlich die 3,3-V-Elektronik. Beim Muster 3,3-V-Restwelligkeit, Lastsprünge und Erwärmung prüfen.

**Umsetzung in A4.** Die Sunlord-Pads messen 1,90 × 2,50 mm statt 1,18 × 4,70 mm. L1 und C3 wurden versetzt, um die Randabstände einzuhalten.

| Referenz | Footprint | X / Y ab linker oberer Ecke | Winkel |
|---|---|---|---:|
| L1 | Inductor_SMD:L_Sunlord_MWSA0503S | 3,55 / 22,24 mm | 180° |
| C3 | unverändert | 7,34 / 22,90 mm | 90° |

## Früherer Stand mit Coilcraft und TI von DigiKey

| Stückzahl | Material gesamt | Rohplatinen | SMT inkl. Einrichtung | Auftrag | Pro Stück |
|---:|---:|---:|---:|---:|---:|
| 1 von Hand, 4 leere Platinen übrig | 10,94 | 1,80 | – | 12,74 | 12,74 |
| 2 maschinell, 3 leere Platinen übrig | 21,87 | 1,80 | 33,85 | 57,53 | 28,76 |
| 10 maschinell | 74,30 | 4,50 | 34,84 | 113,64 | 11,36 |
| 50 maschinell | 319,40 | 13,50 | 39,80 | 372,69 | 7,45 |

Summen sind erst am Ende gerundet. Bei identischen Materialpreisen spart Handbestückung bei zehn Stück 3,48 € je Platine, bei 50 Stück noch 0,80 €. Die beiden größten Einzelposten im Zehnerlos sind der [CAN-Transceiver](https://www.digikey.de/de/products/detail/texas-instruments/SN65HVD230DR/404367) mit 1,99 € und die [Drossel](https://jlcpcb.com/partdetail/Coilcraft-XAL5050472MEC/C42391813) mit rund 1,85 €.

## Berechnung

- [JLCPCB Economic](https://jlcpcb.com/help/article/pcb-assembly-price) für eine Seite. 8,18 USD Einrichtung, 1,53 USD Schablone und geschätzt 9 kostenpflichtige Bauteiltypen zu je 3,07 USD ergeben 37,34 USD je Auftrag. Pro Platine kommen 86 Lötstellen zu je 0,0016 USD hinzu. Bei angenommenen 0,90 €/USD verändert jeder weitere kostenpflichtige Typ den Gesamtpreis um 2,76 €.
- [Losgrößen](https://jlcpcb.com/capabilities/pcb-assembly-capabilities) ab zwei bestückten Platinen. Für 5, 10 und 50 Rohplatinen sind 2, 5 und 15 USD angesetzt. Nur der [Einstiegspreis](https://jlcpcb.com/resources/pcb-prototyping) ist beworben. Alle drei Werte vor Bestellung im Angebot prüfen.
- Der Rechner enthält Einzelpreise und Quellen je Position. Händlerpreise dienen als Näherung für die Bauteilkosten beim Bestücker. Bei L1 Verfügbarkeit, Montageverfahren und mögliche Vorrichtungskosten abfragen. Mindestabnahmen von Einzelteilen, Bestückungsverluste und zusätzliche Prüfkosten können das Budget erhöhen. C1 und J3 werden von Hand gelötet.

## Vor der Bestellung

Die [STPS5L60U](https://www.digikey.de/de/products/detail/stmicroelectronics/STPS5L60U/5848380) ist jetzt gemäß [ST, Seite 14](https://www.st.com/resource/en/datasheet/stps5l60.pdf#page=14) mit dem SMB-Footprint eingetragen. Pulsbelastung und Wärmeabfuhr am Muster prüfen. F1, C8/C9 und Transientenschutz sind noch offen.
