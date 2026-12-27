# KickUp A5 – Nano-Fit direkt auf der Platine

[KiCad-Projekt](KickUp-A5.kicad_pro) · [Schaltplan](KickUp-A5.pdf) · [Layout](KickUp-A5.kicad_pcb) · [Stückliste](Stueckliste.csv) · [Platzierung](Platzierung.csv)

[Oberseite](Oberseite.png) · [Unterseite](Unterseite.png) · [Einbauansicht](Einbau.png) · [OpenSCAD](KickUp-A5.scad) · [Bohrschablone als STL](Passprobe.stl)

Die 1,6 mm starke Platine misst 30 × 36 mm. Die zusätzlichen 10 mm liegen vollständig auf der Busseite. Beide gewinkelten Stiftleisten [Molex 105314-1204](https://www.molex.com/en-us/products/part-detail/1053141204) sitzen oben und werden unten verlötet. Das Gehäuse schließt mit der Kante ab, die Rastnase steht etwa 1,46 mm über. Die Steckerachsen liegen 8,85 mm auseinander. Die Kostenrechnung von [A4](../KickUp-A4/Kosten.md) enthält weder die beiden Stecker noch die größere Leiterplatte.

## Montage und Passprobe

1. Die STL flach im Maßstab 1:1 drucken. Sie bildet die Platine mit Bohrungen ab. Den [A2-Schlitten](../KickUp-A2/KickUp-A2.scad) unverändert verwenden. Die 37 übrigen Footprints behalten Lage und Drehung relativ zu J3. Die Koordinaten der CSV beginnen links oben auf der Bauteilseite. Y liegt damit 10 mm über dem Zahlenwert von A4.
2. J1 links und J2 rechts einsetzen. Beide Gegenstecker gleichzeitig aufstecken und einzeln entriegeln. Platz zum Nachbaraktor, Kabelbogen und Hebelwirkung beim Abziehen prüfen. Kabel am Instrument abfangen. Die 3D-Modelle zeigen vereinfachte Stecker. OpenSCAD zeigt nur die für die Passprobe ausgewählten Bauteile.
3. Die Stiftenden ragen nominell 1,6 mm unter die Platine. Die hinterste Schlittenkante liegt bei Y = 18,7 mm ab Buskante, die nächste Pinreihe bei 12,88 mm. Die Stifte liegen auch abseits der Stützen des [A4-Programmieradapters](../KickUp-A4/Pogo/README.md). Seine Busseite bleibt offen. Prüfpads bei X = 12,46 / 15 / 17,54 mm und Y = 19,14 / 21,68 mm. Adapter vor Montage am KickUp testen.
4. Alle 27 SMD-Positionen oben bestücken. J3 von unten einsetzen, C1 und J1/J2 von oben. Vor dem Anstecken die [Busbelegung](../../Aktorbus.md) einschließlich der tatsächlichen Kammernummern durchmessen.

## Stand der Prüfung

KiCad 10 meldet keine ERC- oder DRC-Verstöße, offenen Verbindungen oder Abweichungen zwischen Platine und Schaltplan. Die Durchleitung von VBUS20 ist auf B.Cu 2,2 mm breit. F1 liegt nur im lokalen Abzweig. Die [elektrischen Prüfungen von A4](../KickUp-A4/README.md#prüfstand-und-offene-punkte) bleiben offen, insbesondere F1, C8/C9, Transientenschutz, Massepfad und Erwärmung unter Kettenlast.

**Keine Fertigungsfreigabe.** Der lokale Footprint basiert auf KiCads Molex_Nano-Fit_105314-xx04_2x02_P2.50mm_Horizontal mit gekürztem Siebdruck und eigenem Vorschaumodell. Die beiden runden 1,70-mm-Positionierbohrungen je Stecker sind vorläufig. Rundloch, mögliche Langlochform und Toleranzen anhand der [Molex-Zeichnung, Blatt 1, Option 2](https://www.molex.com/content/dam/molex/molex-dot-com/products/automated/en-us/salesdrawingpdf/105/105314/1053141204_sd.pdf#page=1) und eines Originalsteckers abgleichen. Eine gedruckte Schablone prüft den Bauraum, die Bohrungstoleranzen müssen separat geprüft werden.
