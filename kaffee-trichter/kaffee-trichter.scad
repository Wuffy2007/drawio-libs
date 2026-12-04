// =====================================================================
//  Versetzter Einfülltrichter für Kaffeebohnen (Kaffeevollautomat)
//  Für FDM-3D-Druck – stützenfrei, Druck aufrecht (Auslauf unten)
//
//  Idee: Der Auslauf sitzt hinten (über dem Bohnenbehälter unter dem
//  Regal), die große Einfüllöffnung ragt nach vorne. Die Rückwand ist
//  senkrecht, die gesamte Neigung liegt in der vorderen "Rutsche".
//  So kann man von vorne nachfüllen, ohne den Automaten vorzuziehen.
//
//  Alle Maße in mm. Passe vor allem "auslauf_d" an die Öffnung
//  deines Bohnenbehälters an!
// =====================================================================

/* [Hauptmaße] */
laenge      = 125;   // Gesamtlänge (hinten -> vorne)
hoehe       = 110;   // Gesamthöhe inkl. Auslauf
breite      = 95;    // Breite der Einfüllöffnung (außen)

/* [Auslauf] */
auslauf_d   = 45;    // Außendurchmesser Auslaufrohr
auslauf_len = 25;    // Länge des geraden Auslaufrohrs

/* [Wand] */
wand        = 2.4;   // Wandstärke (6 Perimeter bei 0,4-mm-Düse)
eck_r       = 15;    // Eckenradius der Einfüllöffnung

$fn = 96;

// ---------------------------------------------------------------------
Ro = auslauf_d / 2;                 // Auslauf außen
Ri = Ro - wand;                     // Auslauf innen
x_hinten = -Ro;                     // Rückwand (senkrecht, bündig mit Auslauf)
x_vorne  = laenge - Ro;             // Vorderkante Öffnung
hb       = breite / 2;
h_trichter = hoehe - auslauf_len;   // Höhe des Trichterteils

// Neigungen (für korrekte Wandstärke senkrecht zur Fläche)
rutsch_winkel = atan(h_trichter / (x_vorne - Ro));   // Vorderwand zur Horizontalen
seiten_winkel = atan((hb - Ro) / h_trichter);         // Seitenwand zur Senkrechten
echo(str("Neigung Rutsche: ", rutsch_winkel, " Grad (>= 45 empfohlen)"));

inset_vorne  = wand / sin(rutsch_winkel);
inset_seite  = wand / cos(seiten_winkel);
inset_hinten = wand;

module rrect(x0, x1, h, r) {
    hull() for (x = [x0 + r, x1 - r], y = [-h + r, h - r])
        translate([x, y]) circle(r = r);
}

module scheibe(z) { translate([0, 0, z]) linear_extrude(height = 0.01) children(); }

module aussen() {
    // Auslaufrohr
    cylinder(r = Ro, h = auslauf_len + 0.01);
    // Trichterkörper
    hull() {
        scheibe(auslauf_len) circle(r = Ro);
        scheibe(hoehe - 0.01) rrect(x_hinten, x_vorne, hb, eck_r);
    }
}

module innen() {
    translate([0, 0, -1]) cylinder(r = Ri, h = auslauf_len + 1.02);
    hull() {
        scheibe(auslauf_len) circle(r = Ri);
        scheibe(hoehe - 0.01)
            rrect(x_hinten + inset_hinten, x_vorne - inset_vorne,
                  hb - inset_seite, max(1, eck_r - wand));
    }
    // oben offen
    translate([0, 0, hoehe - 0.02]) linear_extrude(height = 2)
        rrect(x_hinten + inset_hinten, x_vorne - inset_vorne,
              hb - inset_seite, max(1, eck_r - wand));
}

difference() {
    aussen();
    innen();
}
