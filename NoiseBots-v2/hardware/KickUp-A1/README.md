# KickUp A1 – Elektronik auf dem DrumBot-Halter

[1:1-Schablone (PDF)](Passprobe.pdf) · [Druckteil (STL)](Passprobe.stl) · [OpenSCAD](KickUp-A1.scad) · [KiCad 10](KickUp-A1.kicad_pcb) · [Aktorbus](../../Aktorbus.md)

![Passprobe am bestehenden Halter mit den Spulenleitungen vorne und zwei kurzen Kabeln hinten](Einbau.png)

**Stand der Passprobe**  
Die vorgeschlagene Platine misst 26 × 24 × 1,6 mm. Auf der geschätzt 28 × 30 mm großen Fläche bleibt Reserve für Nachbarmodule. Die Darstellung zeigt die Kontur, die Spulenanschlüsse und die Abgangsrichtung der Kabel. KiCad enthält die Kontur und zehn Lötaugen ohne Netzzuordnung. Bauteile, Leiterbahnen, Zugentlastung und endgültige Befestigung fehlen. Das ist keine Fertigungsvorlage.

## Wo die Spulenleitungen austreten

Bezugspunkt ist die Mitte der großen Bohrung. Die kleinen Schrauben liegen bei X = ±11,5 mm auf derselben Linie. Positives Y zeigt von dieser Linie nach hinten zum Winkel des Halters. In der KiCad-Datei entspricht die Achse (100, 100) mm, +Y weist dort zu kleineren Y-Werten.

Maßgeblich ist der Ausschnitt in `mnt()` in [act_kickup.scad](../../../hardware/mechanics/actuators/act_kickup.scad) mit [slotXY = 20](../../../hardware/mechanics/parameter.scad). Die vier Eckpunkte stimmen mit der [Halter-STL](../../../hardware/mechanics/actuators/act_kickup_mnt.stl) überein. Das Gehäuse der Kontakte allein ist kleiner als die Öffnung.

| Merkmal | Maße in mm |
| --- | --- |
| Durchlass | Breite 6,3 + 1,5 = 7,8 und Tiefe 2,54 + 1,5 = 4,04 |
| Mitte | X = 0 und Y = 20/2 − 2,54/2 = 8,73 |
| Grenzen des Durchlasses | X von −3,90 bis +3,90 und Y von 6,71 bis 10,75 |
| Platine | X von −13 bis +13 und Y von 6 bis 30 |
| Offener Ausschnitt | X von −4,5 bis +4,5 und Y von 6 bis 13, innen R1 |
| Freiraum | Seitlich je 0,60 und hinten 2,25. Die Rundung beginnt erst bei Y = 12. |

**Passprobe am stromlosen Muster**

1. PDF bei 100 % auf A4 drucken und die 20-mm-Strecke prüfen. Alternativ die STL flach ohne Skalierung drucken. Die kleinen Bohrungen markieren Lötstellen.
2. Die Schablone von hinten mit der offenen Seite zur Achse über den Kabeldurchlass schieben. Schrauben und Hubweg frei halten. Prüfen, ob die Leitungen auch mit Isolierung und bei Bewegung seitlich frei bleiben.
3. Im Modell liegen unter der Platine zwei beispielhafte 3-mm-Auflagen. Mit Platine liegt die Oberseite 4,6 mm über dem Halter. Die skizzierten Kabelbögen reichen bis etwa 12,4 mm. Bauhöhe, Lötenden, Biegeradien, Zugang und Platz am benachbarten KickUp prüfen. Noch keine neuen Bohrungen am Halter setzen.

Die STL lässt sich mit `openscad -D 'mode="gauge"' -o Passprobe.stl KickUp-A1.scad` erneuern. Die Ansicht verwendet die alte STL als Referenz. Änderungen am parametrischen Modell separat in KiCad und PDF nachführen.

## Anschlüsse und Treiber

- J1 links und J2 rechts erhalten je vier angelötete Adern. Vorschlag für die ersten Kabelenden je 60 mm bis zum Stecker, Zugentlastung am Halter. Leistungspaar und verdrilltes CAN-Paar gemeinsam nach hinten führen. [Kabel und Kontaktwahl](../../Aktorbus.md) am Muster prüfen.
- In der Draufsicht liegen die Lötaugen auf beiden Seiten **von außen zur Mitte** in der Reihenfolge +20 V, GND, CAN_H, CAN_L. Lochdurchmesser 1,4 mm für Leistung und 1,1 mm für CAN sind vorläufig. J3 links ist Spulenplus, rechts der geschaltete Anschluss SW. Die Spulenenden dort mit kurzen flexiblen Leitungen anschließen. Die Kabelfarben in der Abbildung dienen nur der Orientierung.
- VBUS20 und GND zwischen J1 und J2 für den gesamten Kettenstrom auslegen. Den lokalen Abgriff absichern. Lokale Stützkondensatoren, Freilaufdiode direkt am Spulenanschluss, MOSFET, Gate-Pulldown, unabhängige Impulsbegrenzung und Sperre bei Unterspannung bleiben auf dem KickUp. Der Mikrocontroller misst die lokale Versorgung und meldet die Bereitschaft.
- Der [A0-Laborplan](../KickUp/README.md) bleibt eine separate Messschaltung. A1 speist die Spule aus dem geschützten lokalen Abgriff. Der gesamte A0-Ladezweig aus R12, D1, C9 und R13 entfällt auf der Platine. Bei bloßem Weglassen von C9 bliebe der 100-Ω-Widerstand im Strompfad. A1 braucht außerdem kompakte SMD-Bauteile für Controller, CAN, Wandler und Leistungsteil. Die Fläche für die vollständige Schaltung ist noch zu prüfen.

## Optionaler Puffer im Kabel

**Erste Bass-Saite**  
PortaPitch bleibt vor dem Puffer. Am Ende der Kette kann das Modul unmittelbar vor dem KickUp sitzen. Ohne Puffer verbindet man die beiden vorhandenen Kabelenden direkt. CAN_H, CAN_L und GND gehen durch. Nur die positive Versorgung des KickUp wird über die Ladestufe und den geschützten Ausgang geführt.

```text
Zentrale ── PortaPitch ── [Puffer bei Bedarf] ── KickUp ── 120 Ω an CAN
```

**Mehrere Saiten**  
Für einen einzelnen gepufferten KickUp in der Mitte schlagen wir ein Zwischenmodul mit zwei zusätzlichen Anschlüssen vor. Die kurzen Kabel des KickUp gehen beide zum Modul. So schließt der Pufferstrom seinen Kreis über das kurze Kabel zum KickUp. Der Motor und die nächsten Aktoren bleiben am Hauptstrang.

```text
Hauptversorgung   IN ───┬─────────────────────────────────── OUT
                        └─ Ladebegrenzung + Rückstromsperre
                             ↓
                          Speicher → Ausgangsschutz → KickUp IN

CAN-Paar          IN ───────→ KickUp IN → KickUp OUT ───────→ OUT
```

Am Rückanschluss vom KickUp OUT nur das CAN-Paar verwenden. Den dort anliegenden gepufferten Pluspol isoliert lassen und keinen zweiten Massepfad schaffen. GND des KickUp über sein IN mit dem Modul verbinden. So bleiben die Datenadern eine Linie ohne zusätzlichen Abschluss. Beim Überbrücken des ganzen Moduls den KickUp wieder direkt in die Kette stecken. Verwechslung der Rückleitung mit dem normalen OUT vor dem Bau durch mechanische Kodierung oder festen Adapter ausschließen.

Das Modul braucht eine hardwareseitige Begrenzung beim Laden aus leerem Zustand, Schutz gegen Rückstrom, einen gegen Kurzschluss geschützten Ausgang sowie einen Entladepfad. Bei Ausfall der Eingangsspannung den Ausgang sperren, auch bei geladenem Speicher. Vor dem Umstecken abschalten und die Entladung prüfen. Eine Freigabe erfordert ausreichende Spannung und eine gültige Sitzung. Das Gesamtbudget umfasst gleichzeitig ladende Module, Logik und Motoren. Die Versorgung der Zentrale darf bei keinem Anlauf überlastet werden.

## Wie viel bringt ein Puffer?

[ngspice-Modell](vergleich.cir) mit `ngspice -b vergleich.cir` ausführen. Vergleich für einen 12-ms-Impuls mit angenommenen 3,5 Ω und 1 mH pro Spule. Speicher anfangs voll bei 20 V, ideal begrenzte Zuleitung mit 3 A verfügbarem Strom und 50 mΩ, weitere 50 mΩ zum KickUp, 40 mΩ Speicher-ESR und lokal 47 µF je Aktor. Die 3 A sind ein Rechenfall für diese Last, keine Zuteilung pro Gerät.

| Aktive KickUps am selben Ausgang | Externer Speicher | Tiefste Spannung am KickUp | Spitzenstrom im gemeinsamen Ausgangskabel |
| ---: | ---: | ---: | ---: |
| 1 | ohne | 8,13 V | 3,00 A |
| 1 | 10 000 µF | 17,13 V | 5,45 A |
| 1 | 22 000 µF | 18,39 V | 5,50 A |
| 2 | 22 000 µF | 15,70 V | 10,59 A |

Wie stark die Wicklung das Ergebnis beeinflusst, zeigt die Variation von `rcoil` bei sonst gleichen Parametern. Mit 22 000 µF und einer einzelnen 3-Ω-Spule sinkt die Spannung auf 17,91 V bei 6,35 A Spitzenstrom. Mit 4 Ω sind es 18,75 V bei 4,84 A. Die Stromreserve des [Steckervorschlags](../../Aktorbus.md#kabel-und-stecker-für-die-passprobe) muss am Muster geprüft werden.

Das Beispiel zeigt, warum bereits eine Saite einen Puffer brauchen kann. Ein gemeinsamer Speicher vor vielen Aktoren entlastet den nachfolgenden Stecker kaum. Das Modell erzwingt den Impuls auch bei Unterspannung. Ein echter Schutz kann früher abschalten. Induktivität, Mechanik, Versorgungsschutz, Erwärmung und Wiederholrate sind noch ungemessen. Die Werte dienen dem Vergleich und legen keine Kapazität fest.

**Nächster Versuch**  
Mit der realen Spule bei 1, 6 und 12 ms zuerst Strom und Spannung unter kontrollierter Versorgung messen. Danach unter gleicher Last am Ende der Kette mit und ohne Zwischenmodul vergleichen. Bei gleichzeitig fahrendem PortaPitch auf Versorgungseinbrüche, Neustarts und CAN-Fehler achten. Für die Dimensionierung zählen der hörbare Anschlag und die minimale Spannung, bei der er reproduzierbar bleibt.
