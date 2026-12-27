"""Mechanische Vorprüfung der Courtyards aus Platzierung.csv (mm, Draufsicht)."""
import csv
import sys
from math import hypot
from pathlib import Path

# Rechtecke umschließen auch die Rundungen der Schienen.
frame = {
    'links': (0.2, 8.7, 6.8, 26),
    'rechts': (23.2, 8.7, 29.8, 26),
    'Quersteg': (6.8, 17.5, 23.2, 20.5),
}
front = {'C1': (15, 14, 4), 'H1': (3.5, 14, 2), 'H2': (26.5, 14, 2)}
# Für J3 zusätzlich 0,54 mm Reserve in Y vorsehen.
back = {'J3': (12.46, 21.46, 17.54, 25.08)}


def distance(a, b):
    x, y, u, v = a
    l, t, r, bottom = b
    return hypot(max(0, l-u, x-r), max(0, t-v, y-bottom))


def check(path):
    with path.open(encoding='utf-8') as stream:
        rows = list(csv.DictReader(stream, delimiter=';'))
    checks = []
    for row in rows:
        x, y, w, h = (float(row[key]) for key in ('Courtyard X', 'Courtyard Y', 'Breite', 'Tiefe'))
        rect = x, y, x+w, y+h
        ref = row['Ref']
        checks.append(('Rand', min(x, y, 30-x-w, 26-y-h), ref))
        if row['Seite'] == 'B':
            for part, box in {**frame, **back}.items():
                checks.append((part, distance(rect, box), ref))
        else:
            for part, (cx, cy, radius) in front.items():
                checks.append((part, distance(rect, (cx, cy, cx, cy))-radius, ref))
    for label in sorted({item[0] for item in checks}):
        _, clearance, ref = min(item for item in checks if item[0] == label)
        print(f'{label:10s} {clearance:6.3f} mm zu {ref}')
    if any(d <= 0 for _, d, _ in checks):
        raise SystemExit('Berührung oder Überschneidung')


if __name__ == '__main__':
    check(Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).with_name("Platzierung.csv"))
