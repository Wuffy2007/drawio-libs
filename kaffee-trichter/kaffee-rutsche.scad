// =====================================================================
//  Bohnen-Rutsche für Kaffeevollautomaten (Form nach Vorlage-Foto)
//  Einfüllmund vorne (aufgeweitet, schräg nach vorne/oben offen),
//  schräges Rohr, Bogen nach unten, Auslauf hinten in den Bohnenbehälter.
//  Für FDM-Druck: aufrecht drucken (Auslauf auf dem Druckbett).
//  Alle Maße in mm (Außenmaße).
// =====================================================================

/* [Hauptmaße] */
laenge       = 125;  // Gesamtlänge (hinten -> vorne)
hoehe        = 110;  // Gesamthöhe (Auslaufende -> Oberkante Mund)

/* [Rohr] */
rohr_d       = 36;   // Außendurchmesser Rohr und Auslauf
wand         = 2.4;  // Wandstärke
bogen_r      = 19;   // Biegeradius (Mittellinie), muss > rohr_d/2 sein
auslauf_len  = 10;   // gerades Stück am Auslauf (steckt im Behälter)

/* [Einfüllmund] */
mund_breite  = 72;   // Außenbreite des Mundes (quer)
mund_hoehe   = 44;   // Außenhöhe des Mundes (in Rutschrichtung gesehen)
mund_len     = 45;   // Länge der Aufweitung

segmente = 72;       // Punkte pro Querschnitt
schritte = 20;       // Auflösung von Bogen und Aufweitung

// ---------------------------------------------------------------------
r0  = rohr_d / 2;
rm  = mund_hoehe / 2;

// Neigung so bestimmen, dass Länge UND Höhe genau passen (Bisektion)
function L_von(a) = (laenge - r0*(1+sin(a)) - bogen_r*(1-sin(a))) / cos(a);
function H_von(a) = auslauf_len + bogen_r*cos(a) + L_von(a)*sin(a) + (2*rm - r0)*cos(a);
function loese(lo, hi, n) = n == 0 ? (lo+hi)/2 :
    (H_von((lo+hi)/2) > hoehe ? loese(lo, (lo+hi)/2, n-1) : loese((lo+hi)/2, hi, n-1));
alpha = loese(5, 80, 40);
L     = L_von(alpha);
L1    = L - mund_len;    // gerades Rohr vor der Aufweitung
echo(str("Rutschwinkel: ", alpha, " Grad; gerades Rohr: ", L1, " mm"));
assert(L1 >= 0, "Mund zu lang für diese Länge");
assert(bogen_r > r0 + 0.5, "bogen_r muss größer als rohr_d/2 sein");
assert(alpha >= 30, "Rutsche zu flach (<30 Grad) – Höhe erhöhen oder Mund verkleinern");

// Querschnitt k: [P, th, rn, ry, off]
//   P   = Punkt auf der Mittellinie [x, z]
//   th  = Richtung der Mittellinie (Grad über der Horizontalen)
//   rn  = Halbachse in der Ebene, ry = Halbachse quer
//   off = Versatz nach oben, damit die Unterkante gerade weiterläuft
function ease(t) = t*t*(3 - 2*t);

function profil(d, vor, nach) =
    let(
        auslauf = [ [[0, -vor], 90, r0-d, r0-d, 0] ],
        bogen = [ for (i = [0:schritte]) let(th = 90 - (90-alpha)*i/schritte)
                  [[bogen_r - bogen_r*sin(th), auslauf_len + bogen_r*cos(th)], th, r0-d, r0-d, 0] ],
        P1  = [bogen_r*(1-sin(alpha)), auslauf_len + bogen_r*cos(alpha)],
        dir = [cos(alpha), sin(alpha)],
        mund = [ for (i = [0:schritte]) let(t = i/schritte, e = ease(t),
                   rn = r0 + (rm - r0)*e, ry = r0 + (mund_breite/2 - r0)*e)
                  [P1 + (L1 + mund_len*t + (i == schritte ? nach : 0))*dir,
                   alpha, rn - d, ry - d, rn - r0] ]
    ) concat(auslauf, bogen, mund);

function ring(q) = [ for (j = [0:segmente-1]) let(
        phi = 360*j/segmente, th = q[1], u = q[2]*cos(phi) - q[4])
        [q[0][0] + sin(th)*u, q[3]*sin(phi), q[0][1] - cos(th)*u] ];

module loft(p) {
    n = segmente; k = len(p);
    pts = [ for (q = p) each ring(q) ];
    seiten = [ for (i = [0:k-2], j = [0:n-1])
               [i*n + j, (i+1)*n + j, (i+1)*n + (j+1)%n, i*n + (j+1)%n] ];
    anfang = [ [ for (j = [0:n-1]) j ] ];
    ende   = [ [ for (j = [n-1:-1:0]) (k-1)*n + j ] ];
    polyhedron(points = pts, faces = concat(anfang, seiten, ende), convexity = 6);
}

difference() {
    loft(profil(0, 0, 0));          // außen
    loft(profil(wand, 1, 2));       // innen (an beiden Enden offen)
}
