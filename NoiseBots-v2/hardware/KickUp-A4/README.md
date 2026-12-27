# KickUp A4 – 3,3 V und direkte Gate-Ansteuerung

[KiCad-Projekt](KickUp-A4.kicad_pro) · [Schaltplan](KickUp-A4.kicad_sch) · [PDF](KickUp-A4.pdf) · [Platine](KickUp-A4.kicad_pcb) · [Stückliste](Stueckliste.csv) · [Platzierung](Platzierung.csv) · [Oberseite](Oberseite.png) · [Unterseite](Unterseite.png)

[Kostenschätzung](Kosten.md) · [Interaktiver Kostenrechner](Kosten.html) · Im Zehnerlos etwa 8,16 € pro bestückter Platine vor Versand und Steuer.

A4 ist die gewählte Variante für die erste Bass-Saite. Gegenüber [A3](../KickUp-A3/README.md) entfallen U2, U7, C6, C7, C20, C21 und R11. Die vier verglichenen Halbleiterpositionen werden laut [Preisvergleich](../KickUp-A3/Kostenvergleich.md) zusammen um rund 1,32 € günstiger. Die Stückliste enthält auch die Prüfpads TP1–TP6 und Buslötstellen J1/J2. Diese brauchen keine Zukaufteile.

## Einseitige SMD-Bestückung

Alle 27 SMD-Positionen liegen auf der [Oberseite](Oberseite.png). C4, C5, U4, C17, R4 und D2 sind nach oben gewandert. Der CAN-Transceiver liegt links am Busanschluss, der Schaltregler unten links und die Spulenstufe unten rechts. Schaltplan und Stückliste bleiben gleich.

Die Platine bleibt 30 × 26 mm groß. Befestigung, Busanschlüsse, C1 und J3 haben ihre Positionen behalten. Auf der [Unterseite](Unterseite.png) bleiben die sechs unbestückten Prüfpads und die nach unten gerichtete Stiftleiste J3 zum KickUp. Der [A2-Halter](../KickUp-A2/KickUp-A2.scad) dient weiterhin als mechanische Referenz.

Nach dem SMD-Löten J3 von unten einstecken und von oben verlöten. Den radialen 100-µF-Elko C1 von oben einsetzen und unten verlöten. Vor der Montage die Lötstellen auf Freigängigkeit im Halter prüfen.

## Versorgung

U1 (AP63203WU-7) speist den CH32V203F6P6 und den CAN-Transceiver direkt. Die Spule liegt weiterhin an LOCAL20 hinter F1. Die 5-V-Schiene entfällt.

L1 ist die [Sunlord MWSA0503S-4R7MT](https://jlcpcb.com/partdetail/Sunlord-MWSA0503S4R7MT/C408410) mit 4,7 µH. [Diodes, Seite 13](https://www.diodes.com/datasheet/download/AP63200-AP63201-AP63203-AP63205.pdf#page=13) nennt 3,9 µH in Tabelle 2 und 2,2 bis 10 µH im Abschnitt zur Dimensionierung. Die größere Induktivität ist bei geringer Last sinnvoll. Bei 20 V Eingang, 3,3 V Ausgang und 1,1 MHz ergeben sich im kontinuierlichen Betrieb rechnerisch 0,53 A Spitze-Spitze. Bei kleiner Last ist der tatsächliche Pulsbetrieb am Muster zu messen. Spannungseinbruch und Erholung bei Lastwechsel prüfen.

## Anschlag

PA6 (TIM3_CH1) treibt über R13 das Gate von Q1. Der [AO3400A von Alpha & Omega](https://www.aosmd.com/res/datasheets/AO3400A.pdf) im SOT-23 hat Gate an Pin 1, Source an Pin 2 und Drain an Pin 3. R12 liegt direkt zwischen Gate und Source und übernimmt bei hochohmigem PA6 die Funktion des Pulldowns. D1 ist die STPS5L60U im SMB-Gehäuse und liegt antiparallel zur Spule.

- R13 mit 470 Ω ist ein Startwert. Bei 3,6 V und 1 % Widerstandstoleranz fließen beim idealisierten Umladen maximal 7,74 mA. Die [GPIO-Tabelle von WCH, Seite 49](https://www.hestore.eu/en/prod_getfile.php?id=17116#page=49) nennt 8 mA als Prüfstrom. Den gesamten Portstrom und die Flanken am Muster überprüfen.
- Mit R12 = 10 kΩ ergeben sich bei 3,3 V am Pin statisch etwa 3,15 V am Gate. Der MOSFET ist bei 2,5 V spezifiziert. Den tatsächlichen High-Pegel unter Last messen. Ein Spannungseinbruch kann die Durchsteuerung verschlechtern.
- A4 hat keine separate Unterspannungssperre am Gate. Der ADC misst über R14/R15 die Spulenversorgung. Diese Messung überwacht die 3,3-V-Schiene nicht. Resetverhalten bei langsamen Spannungsrampen und kurzen Einbrüchen prüfen.
- Der [TIM3-Entwurf](../../firmware/aktorbus/tim3.hpp) bleibt gültig. Ausgang bei Start, STOP, Reset und [CAN-Update](../../Firmware-Updates.md) sperren. A4 als eigenes Hardwareziel kennzeichnen. 1–12 ms und mindestens 80 ms Startabstand sind Versuchsparameter.

## Erstes Routing

Die beiden Kupferlagen haben Masseflächen. Die 20-V-Durchleitung zwischen J1 und J2 liegt mit 2,2 mm Breite auf der Unterseite. Der lokale Abgriff läuft über F1 auf der Oberseite. U4 bleibt der SN65HVD230D von TI. Die Endung R im Einkauf bezeichnet die Rollenverpackung.

## Programmierkontakte

Die sechs rückseitigen Kontaktflächen mit 1 mm Durchmesser bilden eine 2 × 3-Matrix im 2,54-mm-Raster. Der [Programmieradapter](Pogo/README.md) richtet sich an beiden Befestigungsbohrungen aus. Der [Lötplan](Pogo/Loetplan.pdf) zeigt beide Blickrichtungen. C9 und C15 wurden für die neue Leitungsführung versetzt.

Koordinaten in mm ab der linken oberen Ecke der Platine in Draufsicht, Bauteile oben und Bus am oberen Rand. Die [Unterseite](Unterseite.png) ist dazu horizontal gespiegelt.

| Pad | Signal | X | Y |
|---|---|---:|---:|
| TP1 | GND | 12,46 | 9,14 |
| TP3 | SWCLK | 15,00 | 9,14 |
| TP6 | 3,3 V | 17,54 | 9,14 |
| TP4 | NRST | 12,46 | 11,68 |
| TP2 | SWDIO | 15,00 | 11,68 |
| TP5 | BOOT0 | 17,54 | 11,68 |

## Prüfstand und offene Punkte

KiCad meldet 0 ERC- und DRC-Verstöße, 0 offene Verbindungen und 0 Abweichungen zwischen Schaltplan und Platine. Der Entwurf hat keine Fertigungsfreigabe. Insbesondere den Spannungsabfall und die Erwärmung der 20-V-Durchleitung und der schmalen Masserückwege am Rand unter Kettenlast prüfen. F1, Quarzlast C8/C9 und Transientenschutz sind vor Fertigung festzulegen.

1. Ohne Spule V3V3 und die Gate-Source-Spannung beim Anlauf, Reset, Busausfall und Firmware-Update prüfen. Bei Unterspannung darf kein Anschlag entstehen.
2. Mit strombegrenzter Versorgung kurze Einzelpulse ab 1 ms testen. Strom, Gate- und Drainspannung direkt am MOSFET erfassen. Auf Überschwinger und langsame Schaltflanken achten. Die Grenzwerte von 30 V an Q1 und 32 V an U1 brauchen Reserve, auch bei langen Kabeln und gleichzeitigen Anschlägen.
3. Bei 20 V und 3 Ω liegt der rechnerische Gleichstrom bei 6,67 A. Vor längeren Pulsen den gemessenen Stromverlauf, die zulässige Pulsbelastung und die Erwärmung von Q1, D1, J3 und Spule überprüfen. Die Grenzwerte für den Editor erst nach diesen Messungen festlegen.
