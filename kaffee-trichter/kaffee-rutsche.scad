// =====================================================================
//  Bohnen-Rutsche für Kaffeevollautomaten unter einem Regal
//
//  Hinten: gerades, schräges Rohr über dem Bohnenbehälter, auf Deckelhöhe
//          waagrecht abgeschnitten (Öffnung liegt flach über dem Behälter)
//  Mitte : Rohr läuft knapp unter der Regalvorderkante durch
//  Vorne : vor dem Regal Bogen nach oben in einen Trichter mit großer
//          Öffnung oben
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

/* [Regal] */
regal_x      = 92;   // Regalvorderkante (x ab Mitte bisheriger Auslauf)
regal_z      = 108;  // Unterkante Regal über dem Wassertankdeckel
luft         = 5;    // Sicherheitsabstand zum Regal

/* [Rohr] */
rutsch_winkel = 35;  // Gefälle des Rohres (>= 30)
rohr_d       = 36;   // Außendurchmesser Rohr
wand         = 2.4;  // Wandstärke
bogen_r      = 22;   // Biegeradius vorne (Mittellinie)

/* [Einfülltrichter vor dem Regal] */
trichter_d   = 90;   // Außendurchmesser der Öffnung oben
trichter_winkel = 43; // Wandneigung zur Senkrechten (<= 45 für Druck ohne Stützen)

/* [Standfüße und Rahmen] */
fuss_spur    = 74;   // Abstand der Füße quer (Mitte zu Mitte)
fuss_hinten_x = 55;  // Position der Hinterbeine (auf dem Wassertankdeckel)
fuss_teller_d = 18;  // Durchmesser Fußteller
fuss_teller_h = 3;   // Höhe Fußteller
bein_d_unten = 14;   // Beindurchmesser unten
bein_d_oben  = 10;   // Beindurchmesser oben
strebe_d     = 8;    // Durchmesser der Verstrebungen
rahmen_b     = 8;    // Breite Bodenrahmen
rahmen_h     = 4;    // Höhe Bodenrahmen
fuss_loch_d  = 0;    // Sackloch unten im Fuß (z. B. 3 für Gummifüße/Schrauben), 0 = aus
fuss_loch_t  = 8;    // Tiefe des Sacklochs

segmente = 72;       // Punkte pro Querschnitt (gerade Zahl)
schritte = 20;       // Auflösung von Bogen und Trichter

// ---------------------------------------------------------------------
alpha = rutsch_winkel;
r0  = rohr_d / 2;
R   = trichter_d / 2;
Rb  = bogen_r;
hc  = (R - r0) / tan(trichter_winkel);         // Höhe des Trichterkegels

// Spitzbogen-/Kielwinkel je nach Rohrneigung th: so steil, dass keine
// Fläche flacher als 42° zur Waagrechten wird (bei th >= 42° rund)
function psi(th) = acos(min(1, cos(42) / cos(th)));
a_first = r0 / cos(psi(alpha));                 // First/Kiel: Abstand von der Achse

// Rohrachse: der First (Oberkante) läuft an der Regalkante luft mm unter dem Regal
K = [regal_x, regal_z - luft];
function achse_z(x) = K[1] - a_first/cos(alpha) + (x - K[0])*tan(alpha);
function achse_x(z) = K[0] + (z - K[1] + a_first/cos(alpha)) / tan(alpha);
tv = [cos(alpha), sin(alpha)];
nv = [-sin(alpha), cos(alpha)];

// Trichter steht ganz vor dem Regal
P3x = regal_x + luft + R;
P2  = [P3x - Rb*(1 - sin(alpha)), achse_z(P3x - Rb*(1 - sin(alpha)))];
C2  = P2 + Rb*nv;
P3  = P2 + [Rb*(1 - sin(alpha)), Rb*cos(alpha)];
hoehe = P3[1] + hc;

// Rohrende hinten (unter z = 0 beginnen, wird bei z = 0 abgeschnitten)
S0  = [achse_x(-a_first/cos(alpha) - 3), -a_first/cos(alpha) - 3];
x_first0 = K[0] - K[1]/tan(alpha);                          // First schneidet z = 0
x_kiel0  = K[0] - (K[1] - 2*a_first/cos(alpha))/tan(alpha); // Kiel schneidet z = 0
function kiel_z(x) = achse_z(x) - a_first/cos(alpha);

echo(str("Öffnung hinten auf Deckelhöhe: x = ", x_first0, " bis ", x_kiel0, " (", x_kiel0 - x_first0, " mm lang)"));
echo(str("Trichterrand: x = ", P3x - R, " bis ", P3x + R, ", Höhe ", hoehe));
echo(str("Gesamtlänge: ", P3x + R - x_first0, " mm"));
assert(alpha >= 30, "Rutsche zu flach");
assert(P2[0] - a_first*sin(alpha) >= regal_x, "Bogen beginnt noch unter dem Regal");
assert(segmente % 2 == 0, "segmente muss gerade sein");

// Querschnitt: [P, th, r, kiel]
function profil(d, vor, nach) =
    let(
        dk = d / cos(trichter_winkel),          // Wand im Kegel waagrecht gemessen
        k  = d == 0,                            // Kiel nur außen
        rohr    = [ [S0 - vor*tv, alpha, r0-d, k] ],
        bogen2  = [ for (i = [0:schritte]) let(th = alpha + (90-alpha)*i/schritte)
                    [C2 + Rb*[sin(th), -cos(th)], th, r0-d, k] ],
        kegel   = [ for (i = [1:schritte]) let(t = i/schritte)
                    [P3 + [0, hc*t + (i == schritte ? nach : 0)], 90,
                     r0 + (R - r0)*t - (d + (dk - d)*t), k] ]
    ) concat(rohr, bogen2, kegel);

function radius(r, phi, ps, kiel) =
    let(a_oben = abs(180 - phi), a_unten = min(phi, 360 - phi))
    (a_oben < ps) ? r / cos(ps - a_oben) :
    (kiel && a_unten < ps) ? r / cos(ps - a_unten) : r;

function ring(q) = let(th = q[1], ps = psi(th))
    [ for (j = [0:segmente-1]) let(phi = 360*j/segmente,
          rho = radius(q[2], phi, ps, q[3]), u = rho*cos(phi))
      [q[0][0] + sin(th)*u, rho*sin(phi), q[0][1] - cos(th)*u] ];

module loft(p) {
    n = segmente; k = len(p);
    pts = [ for (q = p) each ring(q) ];
    seiten = [ for (i = [0:k-2], j = [0:n-1])
               [i*n + j, (i+1)*n + j, (i+1)*n + (j+1)%n, i*n + (j+1)%n] ];
    anfang = [ [ for (j = [0:n-1]) j ] ];
    ende   = [ [ for (j = [n-1:-1:0]) (k-1)*n + j ] ];
    polyhedron(points = pts, faces = concat(anfang, seiten, ende), convexity = 6);
}

// ---------------------------------------------------------------------
//  Gestell
// ---------------------------------------------------------------------
yf = fuss_spur / 2;

// Ansatzpunkte am Körper
vorn_oben  = function(s) let(phi = s*55, rho = r0 + 6)
    [P3[0] + (rho-1)*cos(phi), (rho-1)*sin(phi), P3[1] + 6/tan(trichter_winkel) + 1];
hinten_oben = function(s) [fuss_hinten_x, s*8, achse_z(fuss_hinten_x) - r0/cos(alpha) + 3];

// Fußpunkte
vorn_unten  = function(s) [P3[0] + 18, s*yf, 0];
hinten_unten = function(s) [fuss_hinten_x - 5, s*yf, 0];

function lerp(a, b, t) = a + (b - a)*t;

module stab(a, b, da, db) {
    hull() { translate(a) sphere(d = da, $fn = 24); translate(b) sphere(d = db, $fn = 24); }
}
module schiene(a, b) {   // flache Bodenschiene
    hull() for (p = [a, b]) translate([p[0], p[1], 0]) cylinder(d = rahmen_b, h = rahmen_h, $fn = 24);
}

module gestell() {
    for (s = [-1, 1]) {
        // Fußteller
        for (p = [vorn_unten(s), hinten_unten(s)])
            translate(p) cylinder(d = fuss_teller_d, h = fuss_teller_h, $fn = 48);
        // Beine
        stab(vorn_unten(s), vorn_oben(s), bein_d_unten, bein_d_oben);
        stab(hinten_unten(s), hinten_oben(s), bein_d_unten, bein_d_oben);
        // Diagonalkreuz zwischen den Vorderbeinen (Fuß links -> Bein rechts oben)
        stab(vorn_unten(-s), lerp(vorn_unten(s), vorn_oben(s), 0.75), strebe_d, strebe_d);
        // Kniestrebe längs: von der Seitenschiene schräg (ca. 55°) zum Vorderbein
        let(zk = 0.6 * vorn_oben(s)[2], ziel = lerp(vorn_unten(s), vorn_oben(s), 0.6),
            dy = abs(s*yf - ziel[1]), dh = zk / tan(55),
            dx = sqrt(max(0, dh*dh - dy*dy)))
            stab([ziel[0] - dx, s*yf, 0], ziel, strebe_d, strebe_d);
        // Seitenschiene vorne <-> hinten
        schiene(vorn_unten(s), hinten_unten(s));
    }
    // Querschienen vorne und hinten
    schiene(vorn_unten(-1), vorn_unten(1));
    schiene(hinten_unten(-1), hinten_unten(1));
    // Mittelschiene zum Rohrende
    schiene([x_kiel0 - 4, 0], [hinten_unten(1)[0], 0]);
}

module fussloecher() {
    if (fuss_loch_d > 0)
        for (s = [-1, 1], p = [vorn_unten(s), hinten_unten(s)])
            translate(p - [0, 0, 0.01]) cylinder(d = fuss_loch_d, h = fuss_loch_t, $fn = 24);
}

// ---------------------------------------------------------------------
difference() {
    union() {
        loft(profil(0, 0, 0));                 // außen
        gestell();
    }
    loft(profil(wand, 5, 2));                  // innen (an beiden Enden offen)
    fussloecher();
    translate([-500, -500, -100]) cube([1000, 1000, 100]);   // nichts unter z = 0
}
