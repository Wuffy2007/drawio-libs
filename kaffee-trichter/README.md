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

# Variante 2: Bohnen-Rutsche mit Einfülltrichter und Standfüßen

![Vorschau Rutsche](vorschau-rutsche.png)

Hinten Auslauf nach unten, schräges Rohr, vorne Bogen nach oben in einen Trichter mit großer,
waagrechter Öffnung. Zwei Standfüße vorne, zusammen mit dem Auslauf ein stabiler Dreipunkt-Stand.

| Maß | Wert |
|---|---|
| Länge × Höhe × Breite | 125 × 110 × 90 mm |
| Öffnung oben | Ø 90 mm außen (ca. Ø 84 mm innen) |
| Trichterwände | 50° zur Waagrechten |
| Rohr / Auslauf | Ø 36 mm außen, Ø 31,2 mm innen |
| Rutschwinkel | ca. 38,6° |
| Wandstärke | 2,4 mm |

Dateien: `kaffee-rutsche.stl` (druckfertig), `kaffee-rutsche.scad` (parametrisch; die Neigung wird aus
Länge, Höhe und Trichtergröße automatisch berechnet).

Druck: aufrecht, Auslauf und Füße auf dem Druckbett, **keine Stützen nötig**. Die Füße stützen
den Trichter beim Druck gleich mit ab.

Parameter Standfüße: `einstecktiefe` (Auslauf ragt unter die Füße, z. B. in die Behälteröffnung;
dann kleine Stützen unter den Füßen), `fuss_loch_d` (Sackloch für Gummifüße/Schrauben).
