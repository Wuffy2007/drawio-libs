// =====================================================================
//  Bohnen-Rutsche für Kaffeevollautomaten
//  Hinten: Auslauf nach unten in den Bohnenbehälter
//  Mitte : schräges Rohr
//  Vorne : Bogen nach oben in einen Trichter mit großer, waagrechter
//          Öffnung oben, darunter zwei Standfüße
//  Für FDM-Druck: aufrecht drucken (Auslauf und Füße auf dem Druckbett),
//  keine Stützen nötig (bei einstecktiefe = 0).
//  Alle Maße in mm (Außenmaße).
// =====================================================================

/* [Hauptmaße] */
laenge       = 125;  // Gesamtlänge (Auslauf hinten -> Trichterrand vorne)
hoehe        = 110;  // Gesamthöhe (Unterkante -> Trichterrand)

/* [Einfülltrichter oben] */
trichter_d   = 90;   // Außendurchmesser der Öffnung oben
trichter_winkel = 40; // Wandneigung zur Senkrechten (<= 45 für Druck ohne Stützen)

/* [Rohr] */
rohr_d       = 36;   // Außendurchmesser Rohr und Auslauf
wand         = 2.4;  // Wandstärke
auslauf_len  = 10;   // gerades Stück am Auslauf

/* [Standfüße] */
fuesse       = true;
fuss_d_unten = 14;   // Durchmesser Fußteller
fuss_d_oben  = 9;    // Durchmesser oben am Trichter
fuss_spreiz  = 55;   // Winkel der Füße zur Längsachse (Draufsicht)
einstecktiefe = 0;   // wie weit der Auslauf unter die Füße ragt (>0 braucht Stützen unter den Füßen)
fuss_loch_d  = 0;    // Sackloch unten im Fuß (z. B. 3 für Gummifüße/Schrauben), 0 = aus
fuss_loch_t  = 8;    // Tiefe des Sacklochs

segmente = 72;       // Punkte pro Querschnitt
schritte = 20;       // Auflösung der Bögen und des Trichters

// ---------------------------------------------------------------------
r0  = rohr_d / 2;
R   = trichter_d / 2;
Rb  = r0 + 1;                                  // Biegeradien (Mittellinie)
hc  = (R - r0) / tan(trichter_winkel);         // Höhe des Trichterkegels

// Rutschwinkel so bestimmen, dass Länge UND Höhe genau passen (Bisektion)
function L_von(a) = (laenge - r0 - R - 2*Rb*(1 - sin(a))) / cos(a);
function H_von(a) = auslauf_len + 2*Rb*cos(a) + L_von(a)*sin(a) + hc;
function loese(lo, hi, n) = n == 0 ? (lo+hi)/2 :
    (H_von((lo+hi)/2) > hoehe ? loese(lo, (lo+hi)/2, n-1) : loese((lo+hi)/2, hi, n-1));
alpha = loese(1, 85, 40);
L     = L_von(alpha);
echo(str("Rutschwinkel: ", alpha, " Grad; gerades Rohr: ", L, " mm"));
assert(L >= 0, "Trichter zu groß für diese Länge");
assert(alpha >= 30, "Rutsche zu flach (<30 Grad): Höhe erhöhen oder Trichter verkleinern");

// Wichtige Punkte der Mittellinie [x, z]
P1 = [Rb*(1 - sin(alpha)), auslauf_len + Rb*cos(alpha)];        // Ende unterer Bogen
P2 = P1 + L*[cos(alpha), sin(alpha)];                            // Anfang oberer Bogen
P3 = P2 + [Rb*(1 - sin(alpha)), Rb*cos(alpha)];                  // Kegelanfang (senkrecht)

// Querschnitt: [P, th, r]  (th = Richtung der Mittellinie über der Horizontalen)
function profil(d, vor, nach) =
    let(
        dk = d / cos(trichter_winkel),          // Wand im Kegel waagrecht gemessen
        auslauf = [ [[0, -vor], 90, r0-d] ],
        bogen1  = [ for (i = [0:schritte]) let(th = 90 - (90-alpha)*i/schritte)
                    [[Rb - Rb*sin(th), auslauf_len + Rb*cos(th)], th, r0-d] ],
        C2      = P2 + Rb*[-sin(alpha), cos(alpha)],
        bogen2  = [ for (i = [0:schritte]) let(th = alpha + (90-alpha)*i/schritte)
                    [C2 + Rb*[sin(th), -cos(th)], th, r0-d] ],
        kegel   = [ for (i = [1:schritte]) let(t = i/schritte)
                    [P3 + [0, hc*t + (i == schritte ? nach : 0)], 90,
                     r0 + (R - r0)*t - (d + (dk - d)*t)] ]
    ) concat(auslauf, bogen1, bogen2, kegel);

function ring(q) = [ for (j = [0:segmente-1]) let(phi = 360*j/segmente, u = q[2]*cos(phi))
        [q[0][0] + sin(q[1])*u, q[2]*sin(phi), q[0][1] - cos(q[1])*u] ];

module loft(p) {
    n = segmente; k = len(p);
    pts = [ for (q = p) each ring(q) ];
    seiten = [ for (i = [0:k-2], j = [0:n-1])
               [i*n + j, (i+1)*n + j, (i+1)*n + (j+1)%n, i*n + (j+1)%n] ];
    anfang = [ [ for (j = [0:n-1]) j ] ];
    ende   = [ [ for (j = [n-1:-1:0]) (k-1)*n + j ] ];
    polyhedron(points = pts, faces = concat(anfang, seiten, ende), convexity = 6);
}

// Standfüße: schräge Stützen vom Druckbett zur Unterseite des Trichters
module fuesse_m() {
    rho_a = r0 + 6;                                      // Ansatzradius am Kegel
    z_a   = P3[1] + 6/tan(trichter_winkel) + 1;          // knapp in der Wand
    for (s = [-1, 1]) {
        phi = s*fuss_spreiz;
        oben  = [P3[0] + (rho_a-1)*cos(phi), (rho_a-1)*sin(phi), z_a];
        unten = [P3[0] + rho_a*cos(phi) + 5, s*(rho_a*abs(sin(phi)) + 8), einstecktiefe];
        difference() {
            hull() {
                translate(oben) sphere(d = fuss_d_oben, $fn = 32);
                translate(unten) cylinder(d = fuss_d_unten, h = 2, $fn = 48);
            }
            if (fuss_loch_d > 0)
                translate(unten - [0, 0, 0.01]) cylinder(d = fuss_loch_d, h = fuss_loch_t, $fn = 24);
        }
    }
}

difference() {
    union() {
        loft(profil(0, 0, 0));                 // außen
        if (fuesse) fuesse_m();
    }
    loft(profil(wand, 1, 2));                  // innen (an beiden Enden offen)
    translate([-500, -500, -100]) cube([1000, 1000, 100]);   // nichts unter z = 0
}
