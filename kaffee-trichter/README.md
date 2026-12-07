# Einfülltrichter für Kaffeebohnen (Kaffeevollautomat unter Regal)

Versetzter Trichter: Auslauf hinten über dem Bohnenbehälter, Einfüllöffnung ragt nach vorne.

![Vorschau](vorschau.png)

| Maß | Wert |
|---|---|
| Länge | 125 mm |
| Höhe | 110 mm |
| Breite | 95 mm |
| Auslauf | Ø 45 mm außen / Ø 40,2 mm innen, 25 mm lang |
| Wandstärke | 2,4 mm |
| Neigung der Rutsche | ca. 45–47° |

## Dateien
- `kaffee-trichter.stl` – druckfertig
- `kaffee-trichter.scad` – parametrisch (OpenSCAD), Maße oben in der Datei ändern

## Druckempfehlung
- Ausrichtung: aufrecht, Auslauf auf dem Druckbett, **keine Stützen nötig**
- Material: PETG (lebensmittelecht erhältlich) oder PLA
- Schichthöhe 0,2 mm, 0,4-mm-Düse, Wandlinien 6 (= volle Wand), kein Infill nötig
- Optional Brim für bessere Haftung (kleine Auflagefläche)

---

# Variante 2: Bohnen-Rutsche unter dem Regal durch, Trichter vor dem Regal

![Vorschau Rutsche](vorschau-rutsche.png)

Gerades, schräges Rohr: hinten auf Deckelhöhe waagrecht abgeschnitten (Öffnung liegt flach über
dem Bohnenbehälter), läuft knapp unter der Regalkante durch und geht vor dem Regal in einen
Trichter mit großer Öffnung über. Steht auf 4 Standfüßen auf dem Wassertankdeckel.

Koordinaten: x = 0 = Mitte des bisherigen senkrechten Auslaufs, z = 0 = Wassertankdeckel.

| Maß | Wert |
|---|---|
| Gesamtlänge | ca. 242 mm (x = −55 … 187) |
| Öffnung hinten (auf Deckelhöhe) | x = −55 … +14, 36 mm breit |
| Rohr an der Regalkante (x = 92) | Oberkante 103 mm (Regal 108 mm → 5 mm Luft) |
| Trichter | Ø 90 mm, ab x = 97 (5 mm vor der Regalkante), Rand 154 mm hoch |
| Rutschwinkel | 35° |
| Rohr | Ø 36 mm außen, Ø 31,2 mm innen, Wand 2,4 mm |

Gestell: 4 Füße (Teller Ø 18 mm) auf Bodenrahmen (8 × 4 mm), Vorderbeine mit Diagonalkreuz und
Kniestreben, Mittelschiene bis zum Rohrende.

Anpassen in `kaffee-rutsche.scad`: `regal_x` (Regalkante), `regal_z` (Unterkante Regal),
`luft`, `rutsch_winkel`, `trichter_d`, `fuss_hinten_x` (Hinterbeine müssen auf dem Wassertankdeckel stehen).

Druck **ohne Stützstrukturen**: aufrecht, Rohrende, Füße und Bodenrahmen auf dem Druckbett.
Empfehlung: PETG, 0,2 mm Schicht, 3 Wandlinien, 20–30 % Infill, Brim 5 mm.
