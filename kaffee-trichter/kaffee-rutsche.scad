// =====================================================================
//  Bohnen-Rutsche für Kaffeevollautomaten unter einem Regal
//
//  Hinten: gerades, schräges Rohr, auf Deckelhöhe waagrecht abgeschnitten;
//          die Öffnung liegt flach über dem Bohnenbehälter
//  Mitte : Rohr läuft knapp unter der Regalvorderkante durch
//  Vorne : Trichter vor dem Regal: senkrechte Rückwand an der Regalkante,
//          schräge Vorderwand, große längliche Öffnung oben
//  Unten : 4 Standfüße auf einem Bodenrahmen (auf dem Wassertankdeckel),
//          Vorderbeine verstrebt
//
//  Koordinaten: x = 0 ist die Mitte des bisherigen (senkrechten) Auslaufs,
//  x wächst nach vorne; z = 0 ist der Wassertankdeckel.
//
//  Für FDM-Druck ohne Stützstrukturen: aufrecht drucken (Rohrende, Füße
//  und Bodenrahmen liegen auf dem Druckbett). Alle Überhänge <= ca. 45°:
//  das Rohr hat dafür oben einen leichten Spitzbogen und unten einen Kiel,
//  alle Streben stehen steiler als 45°.
//  Alle Maße in mm (Außenmaße).
// =====================================================================

/* [Regal und Bohnenbehälter] */
regal_x      = 92;   // Regalvorderkante
regal_z      = 108;  // Unterkante Regal über dem Wassertankdeckel
luft         = 4;    // Sicherheitsabstand zum Regal
oeffnung_vorne = -28; // vorderes Ende der Öffnung (muss über dem Bohnenbehälter liegen)

/* [Rohr, oval] */
rohr_breite  = 40;   // Außenbreite des ovalen Rohres
rohr_hoehe   = 22;   // Außenhöhe (quer zur Rohrachse gemessen)
wand         = 2.4;  // Wandstärke

/* [Einfülltrichter vor dem Regal] */
trichter_vorne = 208; // Vorderkante der Öffnung oben
trichter_z   = 156;  // Höhe des Trichterrands
trichter_b   = 120;  // Breite der Öffnung
trichter_eck_r = 20; // Eckenradius der Öffnung
boden_winkel = 47;   // Neigung der Trichter-Vorderwand (>= 45)
trichter_kiel = 12;  // Kiel unter dem Trichter (macht die Unterseite druckbar)

/* [Standfüße und Rahmen] */
fuss_spur    = 90;   // Abstand der Füße quer (Mitte zu Mitte)
fuss_hinten_x = 55;  // Position der Hinterbeine (müssen auf dem Wassertankdeckel stehen)
fuss_teller_d = 18;  // Durchmesser Fußteller
fuss_teller_h = 3;   // Höhe Fußteller
bein_d_unten = 14;   // Beindurchmesser unten
bein_d_oben  = 10;   // Beindurchmesser oben
strebe_d     = 8;    // Durchmesser der Verstrebungen
rahmen_b     = 8;    // Breite Bodenrahmen
rahmen_h     = 4;    // Höhe Bodenrahmen
fuss_loch_d  = 0;    // Sackloch unten im Fuß (z. B. 3 für Gummifüße/Schrauben), 0 = aus
fuss_loch_t  = 8;    // Tiefe des Sacklochs

$fn = 72;

// ---------------------------------------------------------------------
//  Geometrie
// ---------------------------------------------------------------------
b0 = rohr_hoehe / 2;  c0 = rohr_breite / 2;        // Halbachsen außen
bi = b0 - wand;       ci = c0 - wand;               // Halbachsen innen
K  = [regal_x, regal_z - luft];          // First muss hier unter dem Regal durch

// Spitzbogen/Kiel: keine Fläche flacher als 42° zur Waagrechten
function psi(al) = acos(min(1, cos(42) / cos(al)));
// First/Kiel-Abstand zur Achse (Tangenten unter psi an die Ellipse)
function spitze(b, c, ps) = sqrt(b*b + c*c*tan(ps)*tan(ps));
function a_von(al) = spitze(b0, c0, psi(al));
// Höhe des Firsts an der Regalkante, wenn der Kiel bei oeffnung_vorne auf z = 0 liegt
function first_an_K(al) = (K[0] - oeffnung_vorne)*tan(al) + 2*a_von(al)/cos(al);
function loese(lo, hi, n) = n == 0 ? lo :
    (first_an_K((lo+hi)/2) > K[1] ? loese(lo, (lo+hi)/2, n-1) : loese((lo+hi)/2, hi, n-1));
alpha = loese(5, 60, 40);                // steilstes mögliches Gefälle

a   = a_von(alpha);
psi_a = psi(alpha);
t   = [cos(alpha), sin(alpha)];
nv  = [-sin(alpha), cos(alpha)];
kiel_z  = function(x) (x - oeffnung_vorne)*tan(alpha);
A   = function(s) [oeffnung_vorne, 0] + a*nv + s*t;     // Rohrachse (s = 0: Kiel auf z = 0)

// Trichter: Rückwand senkrecht bei x_hinten, Vorderwand mit boden_winkel
x_hinten = regal_x + luft;
tb  = tan(boden_winkel);
xq  = (trichter_z - trichter_vorne*tb + oeffnung_vorne*tan(alpha)) / (tan(alpha) - tb);
sQ  = (xq - oeffnung_vorne) / cos(alpha);              // Kiel trifft die Vorderwand
sR  = (x_hinten + a*sin(alpha) - A(0)[0]) / cos(alpha); // First genau an der Rückwand
s0  = -(2*a/cos(alpha) + 2) / sin(alpha);              // Rohranfang sicher unter z = 0

x_first0 = oeffnung_vorne - 2*a*sin(alpha) - 2*a*cos(alpha)/tan(alpha);

echo(str("Rutschwinkel: ", alpha, " Grad"));
echo(str("Öffnung hinten auf Deckelhöhe: x = ", x_first0, " bis ", oeffnung_vorne));
echo(str("Trichter: x = ", x_hinten, " bis ", trichter_vorne, ", Rand auf z = ", trichter_z,
         ", Rohr mündet bei x = ", xq));
assert(alpha >= 22, "Gefälle zu flach – Regal zu niedrig für diese Anordnung");
assert(sR < sQ, "Trichter zu klein: trichter_vorne vergrößern oder trichter_z erhöhen");

// ---------------------------------------------------------------------
//  Rohrquerschnitt und Rohr
// ---------------------------------------------------------------------
// Ovaler Querschnitt (lokal: +x = oben/First, -x = unten/Kiel, y = quer)
function prof_pts(b, c, kiel) = let(n = $fn, wt = atan(c/b*tan(psi_a)), sp = spitze(b, c, psi_a))
    concat(
    [[sp, 0]],                                                       // First (oben)
    [ for (i = [0:n-1]) let(w = 360*i/n)
        if (w > wt + 0.5 && w < 360 - wt - 0.5 &&
            !(kiel && abs(w - 180) < wt + 0.5)) [b*cos(w), c*sin(w)]
        else if (kiel && i == n/2) [-sp, 0] ]);                          // Kiel (unten)
module prof(b, c, kiel) { polygon(prof_pts(b, c, kiel)); }

module rohr(s_von, s_bis) {
    P = A(s_von);
    multmatrix([[nv[0], 0, t[0], P[0]],
                [0,    -1, 0,    0   ],
                [nv[1], 0, t[1], P[1]],
                [0,     0, 0,    1   ]])
        linear_extrude(height = s_bis - s_von) children();
}

module rrect(x0, x1, hb, r) {
    hull() for (x = [x0 + r, x1 - r], y = [-hb + r, hb - r]) translate([x, y]) circle(r = r);
}

module trichter_aussen() {
    hull() {
        translate([0, 0, trichter_z - 0.01]) linear_extrude(0.01)
            rrect(x_hinten, trichter_vorne, trichter_b/2, trichter_eck_r);
        rohr(sR, sR + 0.01) prof(b0 - 0.05, c0 - 0.05, true);   // minimal kleiner: keine Doppelflächen
        rohr(sQ, sQ + 0.01) prof(b0 - 0.05, c0 - 0.05, true);
        // Kiel unter dem Trichter (nur außen)
        for (q = [A(sR) - a*nv, A(sQ) - a*nv])
            translate([q[0], 0, q[1] - trichter_kiel]) cube(0.02, center = true);
    }
}
module trichter_innen() {
    e = wand / sin(boden_winkel);
    hull() {
        translate([0, 0, trichter_z - 0.01]) linear_extrude(2)
            rrect(x_hinten + wand, trichter_vorne - e, trichter_b/2 - wand*1.2,
                  trichter_eck_r - wand);
        rohr(sR, sR + 0.01) prof(bi + 0.05, ci + 0.05, false);
        rohr(sQ, sQ + 0.01) prof(bi + 0.05, ci + 0.05, false);
    }
}

// ---------------------------------------------------------------------
//  Gestell
// ---------------------------------------------------------------------
yf = fuss_spur / 2;
xf = trichter_vorne - 28;                                 // Vorderfüße
boden_z = function(x) trichter_z - (trichter_vorne - x)*tb; // Vorderwand außen (Mitte)
vorn_unten  = function(s) [xf, s*yf, 0];
vorn_oben   = function(s) [xf - 4, s*12, boden_z(xf - 4) + 6];
hinten_unten = function(s) [fuss_hinten_x - 5, s*yf, 0];
hinten_oben  = function(s) [fuss_hinten_x, s*7, kiel_z(fuss_hinten_x) + 4];
function lerp(p, q, u) = p + (q - p)*u;

module stab(p, q, dp, dq) {
    hull() { translate(p) sphere(d = dp, $fn = 24); translate(q) sphere(d = dq, $fn = 24); }
}
module schiene(p, q) {
    hull() for (v = [p, q]) translate([v[0], v[1], 0]) cylinder(d = rahmen_b, h = rahmen_h, $fn = 24);
}

module gestell() {
    for (s = [-1, 1]) {
        for (p = [vorn_unten(s), hinten_unten(s)])
            translate(p) cylinder(d = fuss_teller_d, h = fuss_teller_h, $fn = 48);
        stab(vorn_unten(s), vorn_oben(s), bein_d_unten, bein_d_oben);
        stab(hinten_unten(s), hinten_oben(s), bein_d_unten, bein_d_oben);
        // Diagonalkreuz quer zwischen den Vorderbeinen
        stab(vorn_unten(-s), lerp(vorn_unten(s), vorn_oben(s), 0.75), strebe_d, strebe_d);
        // Kniestrebe längs (ca. 55°)
        let(ziel = lerp(vorn_unten(s), vorn_oben(s), 0.6),
            dy = abs(s*yf - ziel[1]), dh = ziel[2] / tan(55),
            dx = sqrt(max(0, dh*dh - dy*dy)))
            stab([ziel[0] - dx, s*yf, 0], ziel, strebe_d, strebe_d);
        schiene(vorn_unten(s), hinten_unten(s));
    }
    schiene(vorn_unten(-1), vorn_unten(1));
    schiene(hinten_unten(-1), hinten_unten(1));
    // Mittelschiene und Mittelpfosten: trägt die Kielspitze unter dem Trichter,
    // damit sie beim Druck nicht in der Luft beginnt
    kspitze = A(sR) - a*nv - [0, trichter_kiel];
    schiene([hinten_unten(1)[0], 0], [vorn_unten(1)[0], 0]);
    translate([kspitze[0], 0, 0]) cylinder(d1 = 14, d2 = 8, h = kspitze[1] + 3, $fn = 32);
}

module fussloecher() {
    if (fuss_loch_d > 0)
        for (s = [-1, 1], p = [vorn_unten(s), hinten_unten(s)])
            translate(p - [0, 0, 0.01]) cylinder(d = fuss_loch_d, h = fuss_loch_t, $fn = 24);
}

// ---------------------------------------------------------------------
difference() {
    union() {
        rohr(s0, sR + 0.5) prof(b0, c0, true);        // ab sR übernimmt die Trichterhülle
        trichter_aussen();
        gestell();
    }
    rohr(s0 - 5, sR + 0.5) prof(bi, ci, false);
    trichter_innen();
    fussloecher();
    translate([-500, -500, -100]) cube([1000, 1000, 100]);   // nichts unter z = 0
}
