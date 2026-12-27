# KickUp A3 – Versorgung und Spulenschalter

Für das erste Muster bleibt die A3-Schaltung bestehen. Ein direkter 3,3-V-Antrieb mit einem anderen MOSFET spart bei den verglichenen Bauteilen rund 1,32 € je Aktor. Die niedrigere Spannungsreserve und der Wegfall der Unterspannungssperre am Gate sprechen dafür, zunächst am A3-Muster zu messen.

## Kosten bei zehn Stück je Typ

Die verlinkten Preise von DigiKey Deutschland sind Momentaufnahmen in Euro pro Bauteil. Die Summe umfasst nur die vier gezeigten Positionen. Passive Teile, Bestückung, Versand und mögliche Mengenrabatte bei anderen Stückzahlen sind ausgeklammert.

| Funktion | A3 | Versuch mit einer Versorgung |
|---|---:|---:|
| Schaltregler U1 | [AP63205, 5 V](https://www.digikey.de/de/products/detail/diodes-incorporated/AP63205WU-7/9858428) 0,544 € | [AP63203, 3,3 V](https://www.digikey.de/en/products/detail/diodes-incorporated/AP63203WU-7/9858426) 0,545 € |
| Linearregler U2 | [AP2112K-3.3](https://www.digikey.de/de/products/detail/diodes-incorporated/AP2112K-3-3TRG1/4505257) 0,164 € | entfällt |
| Treiber U7 | [UCC27517A](https://www.digikey.de/de/products/detail/texas-instruments/UCC27517ADBVR/4342295) 0,670 € | entfällt |
| MOSFET Q1 | [PSMN013-60YL](https://www.digikey.de/en/products/detail/nexperia-usa-inc/PSMN013-60YLX/5981417) 0,762 € | [AO3400A von AOS](https://www.digikey.de/en/products/detail/alpha-omega-semiconductor-inc/AO3400A/1855942) 0,276 € |
| **Teilsumme** | **2,140 €** | **0,821 €** |

Der Unterschied beträgt 1,319 € pro KickUp oder rechnerisch 21,10 € für 16 bei gleichen Stückpreisen. Die Spule liegt bei beiden Varianten an LOCAL20. Ihr Strom fließt nicht durch U1 oder U2.

## Was müsste sich elektrisch ändern?

- Der [UCC27517A](https://www.ti.com/lit/ds/symlink/ucc27517a.pdf) benötigt mindestens 4,5 V Betriebsspannung. Bei Unterspannung hält er seinen Ausgang auf Low. Der [PSMN013-60YL](https://assets.nexperia.com/documents/data-sheet/PSMN013-60YL.pdf#page=5) hat bei 5 V Gatespannung einen spezifizierten Einschaltwiderstand. Für 3,3 V fehlt ein garantierter Maximalwert. Die Schwellenspannung beschreibt nur den Beginn der Leitfähigkeit.
- In der Sparvariante versorgt U1 die Logik und den CAN-Transceiver direkt. Laut [Diodes, Tabellen 2 und 3](https://www.diodes.com/datasheet/download/AP63200-AP63201-AP63203-AP63205.pdf#page=13) wechselt L1 von 4,7 auf 3,9 µH. C6/C7 und C20/C21 gehören zu den entfallenden ICs. Die lokale Entkopplung von Controller und CAN bleibt erforderlich.
- Der [AO3400A](https://www.aosmd.com/res/datasheets/AO3400A.pdf) hat einen spezifizierten Widerstand bei 2,5 V. Er braucht ein anderes Layout (SOT-23). Vor einem Versuch die garantierte Ausgangsspannung und Stromgrenzen von PA6 prüfen, den Gate-Pulldown beibehalten und R13 für die direkte Ansteuerung neu auslegen. Die 22 Ω der Treiberstufe nicht ungeprüft übernehmen. Die Freilaufdiode D1 bleibt erforderlich.

## Belastung beim Anschlag

Bei 20 V und 3–4 Ω beträgt der rechnerische Gleichstrom 5–6,67 A. Der tatsächliche Spitzenstrom hängt unter anderem von Induktivität, Mechanik und Spannungseinbruch ab. Für einen Vergleich mit konstant 6,67 A und 12 ms alle 80 ms ergeben sich bei 25 °C folgende Rechenwerte aus den jeweiligen Datenblattwerten. Es gilt P = I² × R und der Tastgrad ist 15 %.

| Kenngröße | PSMN013-60YL | AO3400A |
|---|---:|---:|
| Maximale Drain-Source-Spannung | 60 V | 30 V |
| Abstand zur Nennversorgung von 20 V | 40 V | 10 V |
| Maximaler Einschaltwiderstand am Datenblatt-Prüfpunkt | 15 mΩ bei 5 V | 48 mΩ bei 2,5 V |
| Leitverlust während des Pulses | 0,67 W | 2,13 W |
| Mittlerer Leitverlust im Rechenbeispiel | 0,10 W | 0,32 W |

Die Werte enthalten weder Schaltverluste noch den Widerstandsanstieg bei Erwärmung. Sie ersetzen keine Prüfung des zulässigen Pulsbetriebs. Die 10 V Abstand beim AO3400A müssen auch die Versorgungstoleranz, die Flussspannung von D1 und Überschwinger aufnehmen. Unabhängig von Q1 bleibt die 32-V-Eingangsgrenze von U1 zu beachten.

## Messungen vor der nächsten Kostenentscheidung

1. A3 zunächst ohne Spule testen. 5 V, 3,3 V und Gate beim Anlaufen, Abschalten, Reset und CAN-Update beobachten.
2. Mit angeschlossener Spule bei kurzen Einzelpulsen beginnen. LOCAL20 direkt an U1 sowie Drain gegen Source mit kurzer Masseverbindung messen. Spulenstrom und Pulsdauer aufzeichnen.
3. Bei maximal vorgesehener Versorgung, langen Kabeln und mehreren gleichzeitigen Anschlägen wiederholen. Spitzenwerte samt Messunsicherheit und Reserve beurteilen. Bei knapper Reserve an 30 V scheidet der AO3400A aus.
4. Eine direkte GPIO-Ansteuerung braucht zusätzlich eigene Messungen von Gate-Flanken, Schaltverlusten, Erwärmung und Verhalten bei Unterspannung. Die Messung an A3 allein gibt diese Variante nicht frei.
