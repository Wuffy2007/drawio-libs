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

Gerades, schräges Rohr: hinten auf Deckelhöhe waagrecht abgeschnitten, die Öffnung liegt flach
über dem Bohnenbehälter. Das Rohr läuft knapp unter der Regalkante durch und mündet vor dem Regal
in einen Trichter mit senkrechter Rückwand (an der Regalkante) und schräger Vorderwand.
Steht auf 4 Standfüßen auf dem Wassertankdeckel.

Koordinaten: x = 0 = Mitte des bisherigen senkrechten Auslaufs, z = 0 = Wassertankdeckel.

| Maß | Wert |
|---|---|
| Gesamtlänge | ca. 305 mm (x = −97 … 208), 120 mm breit |
| Öffnung hinten (auf Deckelhöhe) | x = −97 … −28, 40 mm breit |
| Rohr an der Regalkante (x = 92) | Oberkante 104 mm (Regal 108 mm → 4 mm Luft) |
| Trichteröffnung | x = 96 … 208 × 120 mm breit, Rand auf 156 mm, außen mit 12-mm-Kiel |
| Rutschwinkel | ca. 28,8° (steilstes, was Regal und Behälterkante zulassen) |
| Rohr | oval, 40 × 22 mm außen, ca. 35 × 17 mm innen, Wand 2,4 mm |

`kaffee-rutsche.step`: derselbe Körper als STEP-Volumenkörper für Autodesk Fusion 360
(Datei → Öffnen bzw. Hochladen). Facettiert, ohne Konstruktionsverlauf – Änderungen in Fusion per
Direktmodellierung, oder die Maße hier in der `.scad` ändern und neu exportieren.

Anpassen in `kaffee-rutsche.scad`: `regal_x`, `regal_z`, `luft`, `oeffnung_vorne`, `rohr_breite`, `rohr_hoehe`, `trichter_b`,
`trichter_vorne`, `trichter_z`, `fuss_hinten_x`. Der Rutschwinkel wird automatisch so steil wie
möglich gewählt.

Ein Mittelpfosten auf einer Mittelschiene trägt die Kielspitze unter dem Trichter, damit sie beim
Druck nicht in der Luft beginnt (schichtweise auf freischwebende Inseln geprüft: keine).

Druck **ohne Stützstrukturen**: aufrecht, Rohrende, Füße und Bodenrahmen auf dem Druckbett.
Empfehlung: PETG, 0,2 mm Schicht, 3 Wandlinien, 20–30 % Infill, Brim 5 mm.
