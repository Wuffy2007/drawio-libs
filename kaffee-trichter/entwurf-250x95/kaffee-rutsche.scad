// =====================================================================
//  Bohnen-Rutsche für Kaffeevollautomaten unter einem Regal
//
//  Vorne : Einfülltrichter mit großer Öffnung oben
//  Mitte : gerades, schräges Rohr (30°)
//  Hinten: schräger Auslauf, der unter die Maschinenoberkante in die
//          Öffnung des Bohnenbehälters ragt (einstecktiefe)
//  Unten : 4 Standfüße auf einem Bodenrahmen, Vorderbeine verstrebt
//
//  Zwei Druckteile, beide OHNE Stützstrukturen:
//   teil = "haupt"   -> Trichter, Rohr, Füße (steht auf Rohrende, Füßen, Rahmen)
//   teil = "auslauf" -> Auslaufstück, wird von unten in das Rohrende gesteckt
//   teil = "zusammen"-> nur zur Ansicht
//  Das Rohr hat oben einen leichten Spitzbogen und unten einen Kiel, damit
//  keine Fläche flacher als ca. 42° überhängt. Innen bleibt der Boden rund.
//
//  z = 0 ist die Standfläche der Füße (Oberkante Maschine).
//  Alle Maße in mm.
// =====================================================================

teil = "haupt";      // [haupt, auslauf, zusammen]

/* [Hauptmaße] */
laenge       = 250;  // Gesamtlänge (Auslaufende hinten -> Trichterrand vorne)
hoehe        = 95;   // Höhe über der Standfläche (muss unter das Regal passen)
einstecktiefe = 30;  // wie tief der Auslauf unter die Standfläche ragt
rutsch_winkel = 30;  // Gefälle des Rohres (>= 30 empfohlen)

/* [Einfülltrichter] */
trichter_l   = 80;   // Länge der Öffnung oben (vorne-hinten)
trichter_b   = 90;   // Breite der Öffnung oben
boden_winkel = 47;   // Neigung des Trichterbodens vorne (>= 45)

/* [Rohr] */
rohr_d       = 36;   // Außendurchmesser Rohr
wand         = 2.4;  // Wandstärke

/* [Steckverbindung Auslauf] */
zapfen_h     = 15;   // Höhe des Steckzapfens über der Standfläche
zapfen_wand  = 1.8;  // Wandstärke des Zapfens
spiel        = 0.25; // Spiel (radial) zwischen Zapfen und Aufnahme
kragen       = 2.4;  // Verstärkung außen am Rohrende
kragen_h     = 22;   // Höhe der Verstärkung

/* [Standfüße und Rahmen] */
fuss_spur    = 74;   // Abstand der Füße quer (Mitte zu Mitte)
fuss_teller_d = 18;  // Durchmesser Fußteller
fuss_teller_h = 3;   // Höhe Fußteller
bein_d_unten = 14;
bein_d_oben  = 10;
strebe_d     = 8;    // Durchmesser der Verstrebungen
rahmen_b     = 8;    // Breite Bodenrahmen
rahmen_h     = 4;    // Höhe Bodenrahmen
fuss_loch_d  = 0;    // Sackloch unten im Fuß (z. B. 3 für Gummifüße), 0 = aus
fuss_loch_t  = 8;

$fn = 72;

// ---------------------------------------------------------------------
//  Geometrie
// ---------------------------------------------------------------------
al  = rutsch_winkel;
T   = einstecktiefe;
H   = hoehe;
r0  = rohr_d / 2;
ri  = r0 - wand;
psi = acos(min(1, cos(42) / cos(al)));   // Spitzbogen/Kiel-Winkel
a   = r0 / cos(psi);                     // Abstand Kielspitze/Firstspitze von der Achse
t   = [cos(al), sin(al)];                // Achsrichtung [x, z]
nv  = [-sin(al), cos(al)];               // Normale nach oben

xa  = a / sin(al);                       // Achse bei z = -T (hinterster Punkt bei x = 0)
A   = function(s) [xa, -T] + s*t;
tb  = tan(boden_winkel);
// Achsposition, an der der Kiel genau auf der Trichterboden-Linie liegt
sQ  = (H + T + a*cos(al) - (laenge - xa - a*sin(al))*tb) / (sin(al) - cos(al)*tb);
kielQ  = A(sQ) - a*nv;
firstQ = A(sQ) + a*nv;
rand_hinten = laenge - trichter_l;
rueckwand = atan2(firstQ[0] - rand_hinten, H - firstQ[1]);   // >0: hängt nach hinten über
kiel_z  = function(x) (x - xa - a*sin(al))*tan(al) - T - a*cos(al);   // Kiellinie
boden_z = function(x) H - (laenge - x)*tb;                             // Trichterboden außen
x_kiel0 = xa + a*sin(al) + (T + a*cos(al))/tan(al);                    // Kiel schneidet z = 0

echo(str("Trichterboden beginnt bei x = ", kielQ[0], ", z = ", kielQ[1]));
echo(str("Rückwand Überhang: ", rueckwand, " Grad"));
echo(str("Rohr kreuzt die Standfläche zwischen x = ",
         xa - a*sin(al) + (T - a*cos(al))/tan(al), " und ", x_kiel0));
assert(al >= 25, "Gefälle zu flach");
assert(kielQ[0] < laenge - 15, "Trichter zu flach: einstecktiefe erhöhen");
assert(firstQ[1] < H - 5, "Rohr stößt oben an: einstecktiefe erhöhen");
assert(rueckwand <= 42, "Trichterrückwand hängt zu stark über: trichter_l verkleinern oder einstecktiefe erhöhen");

// ---------------------------------------------------------------------
//  Bausteine
// ---------------------------------------------------------------------
// Rohrquerschnitt (lokal: +x = oben/First, -x = unten/Kiel)
function prof_pts(r, kiel) = let(n = $fn) concat(
    [[r/cos(psi), 0]],                                               // First (oben)
    [ for (i = [0:n-1]) let(w = 360*i/n)
        if (w > psi + 0.5 && w < 360 - psi - 0.5 &&
            !(kiel && abs(w - 180) < psi + 0.5)) [r*cos(w), r*sin(w)]
        else if (kiel && i == n/2) [-r/cos(psi), 0] ]);                  // Kiel (unten)
module prof(r, kiel) { polygon(prof_pts(r, kiel)); }

// Querschnitt entlang der Rohrachse von s0 bis s1 ziehen
module rohr(s0, s1) {
    P = A(s0);
    multmatrix([[nv[0], 0, t[0], P[0]],
                [0,    -1, 0,    0   ],
                [nv[1], 0, t[1], P[1]],
                [0,     0, 0,    1   ]])
        linear_extrude(height = s1 - s0) children();
}
module zwischen(z0, z1) {
    intersection() { children(); translate([-500, -500, z0]) cube([1000, 1000, z1 - z0]); }
}
s_ende = sQ + 0.01;

module trichter_aussen() {
    hull() {
        translate([laenge - trichter_l/2, 0, H - 0.01]) linear_extrude(0.01)
            scale([trichter_l/2, trichter_b/2]) circle(r = 1);
        rohr(sQ, s_ende) prof(r0, true);
    }
}
module trichter_innen() {
    e = wand / sin(boden_winkel);
    hull() {
        translate([laenge - trichter_l/2 - e/2 + wand/2, 0, H - 0.01]) linear_extrude(2)
            scale([trichter_l/2 - (e + wand)/2, trichter_b/2 - wand*1.2]) circle(r = 1);
        rohr(sQ, s_ende) prof(ri, false);
    }
}

// ---------------------------------------------------------------------
//  Gestell
// ---------------------------------------------------------------------
yf = fuss_spur / 2;
xf = laenge - 28;                       // Vorderfüße
xr = x_kiel0 + 14;                      // Hinterfüße (knapp vor der Behälteröffnung)
vorn_unten = function(s) [xf, s*yf, 0];
vorn_oben  = function(s) [xf - 4, s*14, boden_z(xf - 4) + 8];
function lerp(p, q, u) = p + (q - p)*u;

module stab(p, q, dp, dq) {
    hull() { translate(p) sphere(d = dp, $fn = 24); translate(q) sphere(d = dq, $fn = 24); }
}
module schiene(p, q) {
    hull() for (v = [p, q]) translate([v[0], v[1], 0]) cylinder(d = rahmen_b, h = rahmen_h, $fn = 24);
}

module gestell() {
    for (s = [-1, 1]) {
        // Fußteller
        for (p = [vorn_unten(s), [xr, s*yf, 0]])
            translate(p) cylinder(d = fuss_teller_d, h = fuss_teller_h, $fn = 48);
        // Vorderbeine
        stab(vorn_unten(s), vorn_oben(s), bein_d_unten, bein_d_oben);
        // Diagonalkreuz quer
        stab(vorn_unten(-s), lerp(vorn_unten(s), vorn_oben(s), 0.75), strebe_d, strebe_d);
        // Kniestrebe längs (ca. 55°)
        let(ziel = lerp(vorn_unten(s), vorn_oben(s), 0.6),
            dy = abs(s*yf - ziel[1]), dh = ziel[2] / tan(55),
            dx = sqrt(max(0, dh*dh - dy*dy)))
            stab([ziel[0] - dx, s*yf, 0], ziel, strebe_d, strebe_d);
        // Seitenschiene
        schiene([xr, s*yf], [xf, s*yf]);
    }
    // vordere Querschiene
    schiene([xf, -yf], [xf, yf]);
    // hinterer Steg: von Fuß zu Fuß, in der Mitte bis an den Rohrkiel
    hull() {
        for (s = [-1, 1]) translate([xr, s*yf, 0]) cylinder(d = rahmen_b, h = fuss_teller_h, $fn = 24);
        translate([xr, 0, 0]) cylinder(d = 10, h = kiel_z(xr) + 4, $fn = 24);
    }
}

module fussloecher() {
    if (fuss_loch_d > 0)
        for (s = [-1, 1], p = [vorn_unten(s), [xr, s*yf, 0]])
            translate(p - [0, 0, 0.01]) cylinder(d = fuss_loch_d, h = fuss_loch_t, $fn = 24);
}

// ---------------------------------------------------------------------
//  Teile
// ---------------------------------------------------------------------
r_zapfen   = ri + zapfen_wand;          // Zapfen außen
r_aufnahme = r_zapfen + spiel;          // Aufnahme im Hauptteil

module hauptteil() {
    difference() {
        union() {
            zwischen(0, 500) rohr(0, sQ - 0.3) prof(r0, true);   // endet knapp im Trichter (saubere Geometrie)
            zwischen(0, kragen_h) rohr(0, s_ende) prof(r0 + kragen, true);
            trichter_aussen();
            gestell();
        }
        rohr(-5, sQ - 0.3) prof(ri, false);
        trichter_innen();
        // Aufnahme für den Zapfen, oben in kleinen Stufen (~45°) auslaufend
        for (k = [0:2])
            zwischen(-1, zapfen_h + 0.4 + k*(r_aufnahme - ri)/3)
                rohr(-5, s_ende) prof(r_aufnahme - k*(r_aufnahme - ri)/3, true);
        fussloecher();
        translate([-500, -500, -100]) cube([1000, 1000, 100]);
    }
}

module auslaufteil() {
    difference() {
        union() {
            zwischen(-T, 0) rohr(-T/sin(al) - 2*a, s_ende) prof(r0, true);
            zwischen(0, zapfen_h) rohr(0, s_ende) prof(r_zapfen, true);
        }
        rohr(-T/sin(al) - 2*a - 5, s_ende) prof(ri, false);
    }
}

if (teil == "haupt") hauptteil();
else if (teil == "auslauf") translate([0, 0, T]) auslaufteil();   // auf dem Druckbett
else { hauptteil(); color("orange") auslaufteil(); }
