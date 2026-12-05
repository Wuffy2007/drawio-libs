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

# Variante 2: Bohnen-Rutsche mit Einfülltrichter und 4 Standfüßen

![Vorschau Rutsche](vorschau-rutsche.png)

Hinten Auslauf nach unten, schräges Rohr, vorne Bogen nach oben in einen Trichter mit großer,
waagrechter Öffnung. Das Ganze steht auf 4 Standfüßen.

| Maß | Wert |
|---|---|
| Länge × Breite × Höhe | 200 × 92 × 145 mm |
| Öffnung oben | Ø 90 mm außen |
| Trichterwände | 47° zur Waagrechten |
| Rohr / Auslauf | Ø 36 mm außen, Ø 31,2 mm innen |
| Rutschwinkel | ca. 30,6° (Innenboden rund) |
| Wandstärke | 2,4 mm |

Gestell:
- 4 Füße (Teller Ø 18 mm), Beine Ø 14 → 10 mm
- Bodenrahmen (8 × 4 mm) verbindet alle Füße und den Auslauf
- Vorderbeine mit Diagonalkreuz (quer) und Kniestreben (längs, ca. 55°)

Dateien: `kaffee-rutsche.stl` (druckfertig), `kaffee-rutsche.scad` (parametrisch; der Rutschwinkel wird
aus Länge, Höhe und Trichtergröße automatisch berechnet und muss >= 30° bleiben).

Druck **ohne Stützstrukturen**: aufrecht, Auslauf, Füße und Bodenrahmen liegen auf dem Druckbett.
Das Rohr hat oben einen leichten Spitzbogen und unten außen einen Kiel, damit keine Fläche
flacher als ca. 42° überhängt. Alle Streben stehen steiler als 45°.
Empfehlung: PETG, 0,2 mm Schicht, 3 Wandlinien, 20–30 % Infill (für Beine und Kiel), Brim 5 mm.

`fuss_loch_d` setzt ein Sackloch unten in die Füße (z. B. 3 mm für Gummifüße oder Schrauben).
