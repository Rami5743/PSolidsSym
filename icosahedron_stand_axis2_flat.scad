// WITHOUT RELIEF: the permutation is printed in color only, flush with the surface.
//
// Stand for the icosahedron with the five solid octahedra
// (icosahedron_solid_octahedra.scad), for the axis of order 2:
// the axis through the midpoints of two opposite edges of the icosahedron (basic rotation by 180 degrees).
//
// The stand is a cylinder. Its top has a socket that fits the bottom of the
// icosahedron exactly when the icosahedron is put in with this rotation axis
// vertical (along z): the socket is the lower part of the convex hull of the
// joint balls of the icosahedron frame, enlarged by the clearance clr. The
// basic rotation is counterclockwise seen from above. The front shows the
// permutation of the five octahedra induced by this rotation, as a product
// of disjoint cycles: each
// cycle is the list of the colors in it, in parentheses, and a fixed
// octahedron is a cycle of length 1. A cycle (a b c) means that the rotation
// takes octahedron a to the position of b, b to c, and c to a.
// The permutation belongs to this particular axis: the socket also fits the
// icosahedron with any other axis of the same kind vertical, and for such
// an axis the permutation is a different one of the same cycle type.
//
// The stand is hollow and open at the bottom (walls of thickness wall). Two
// reinforcements: a ring rib hanging under the top (against pressing the
// top), and a pin under the socket, ending pin_gap above the floor (against
// pressing the body down into the socket). The rib, the pin and the outer
// wall meet the top with rounded inner corners of radius fillet_r.

/* [This version] */
axis_dir = [0, 0, 1];  // in icosahedron coordinates
step_angle = 180;                 // basic rotation angle (degrees)
// permutation of the rotation by +step_angle, as disjoint cycles of
// object indices (0..4 = colors[0..4]); fixed points as cycles of length 1
cycles = [[1, 2], [3, 4], [0]];

/* [Export] */
only_color = "";     // for a colored export: only the parts of this color ("" = all)

/* [Size] */
scale_mm = 30;        // icosahedron edge length = 2 * scale_mm (as in the icosahedron file)
ball_r = 1.25 * 0.9;  // radius of the joint balls of the icosahedron frame (as in the icosahedron file)
clr = 0.3;            // clearance between the icosahedron and the socket
stand_r = 44.5;       // radius of the cylinder
stand_h = 16.3;       // height of the cylinder: the bottom of the icosahedron socket ends 0.5 mm above the floor
socket_depth = 15;    // depth of the socket, below the top of the cylinder
wall = 0.81;          // wall thickness of the hollow stand (Shapeways full-color minimum: supported 0.8)
pin_r = 2.5;          // radius of the pin under the socket
pin_gap = 0.3;        // the pin ends this far above the floor, so the stand stands on its rim
rib_r = 41;           // radius of the ring rib under the top (middle of the widest part of the top)
rib_h = 6;            // height of the ring rib (thickness wall); 0: no ring rib
fillet_r = 1.5;       // radius of the rounded corners where the ring rib and the pin join the stand
label_scale = 0.75;   // size of the permutation on the front
relief = false;       // true: the permutation is raised; false: printed in color only, flush with the surface (it stands 0.1 mm out)
// resolution: facets of at most $fa degrees or $fs mm (lower both for a faster preview)
$fa = 1;
$fs = 0.15;

colors = ["red", "gold", "limegreen", "deepskyblue", "magenta"];
stand_color = "dimgray";

phi = (1 + sqrt(5)) / 2;
ico_v = [
    for (s1 = [-1, 1], s2 = [-1, 1]) each [
        [0, s1, s2 * phi],
        [s1, s2 * phi, 0],
        [s2 * phi, 0, s1]
    ]
];

u = axis_dir / norm(axis_dir);
h_bot = min([for (v = ico_v) v * u]) * scale_mm;   // lowest vertex (center of the icosahedron = origin)
R_sock = ball_r + clr;
// the center of the icosahedron, when it sits in the socket
zc = stand_h - socket_depth - (h_bot - R_sock);

module paint(c) { if (only_color == "" || only_color == c) color(c) children(); }

// rotate the icosahedron coordinates so that u points along +z
module align() {
    w = cross(u, [0, 0, 1]);
    if (norm(w) < 1e-9) children();
    else rotate(a = acos(u.z), v = w) children();
}

// convex hull of the joint balls, enlarged by r: centered at the origin
module hull_balls(r) {
    hull() for (v = ico_v) translate(scale_mm * v) sphere(r, $fn = 48);
}

module arc_band(r1, r2, a_start, a_end, h) {   // annular sector, angles in degrees
    n = max(2, ceil(abs(a_end - a_start) / 0.5));
    linear_extrude(h)
        polygon(concat(
            [for (i = [0 : n]) let (a = a_start + (a_end - a_start) * i / n) r2 * [cos(a), sin(a)]],
            [for (i = [n : -1 : 0]) let (a = a_start + (a_end - a_start) * i / n) r1 * [cos(a), sin(a)]]
        ));
}

// ---- the body ----
module body() {
    difference() {
        cylinder(r = stand_r, h = stand_h);
        translate([0, 0, zc]) align() hull_balls(R_sock);
        // the hollow: open at the bottom, walls of thickness wall
        difference() {
            translate([0, 0, -1]) cylinder(r = stand_r - wall, h = stand_h - wall + 1);
            translate([0, 0, zc]) align() hull_balls(R_sock + wall);
            // the ring rib under the top, joined to the top with rounded corners of radius fillet_r
            if (rib_h > 0) rotate_extrude() offset(r = -fillet_r) offset(delta = fillet_r) union() {
                translate([rib_r - wall / 2, stand_h - rib_h]) square([wall, rib_h + 1]);
                translate([rib_r - wall / 2 - 3 * fillet_r, stand_h - wall + 0.01]) square([wall + 6 * fillet_r, wall + 1]);
            }
            // the pin, joined to the bottom of the socket with a rounded corner of radius fillet_r
            // (only where the socket ends well above the floor; otherwise the floor itself supports it)
            if (stand_h - socket_depth - wall - pin_gap > 2 * fillet_r) {
                translate([0, 0, pin_gap]) cylinder(r = pin_r, h = stand_h);
                rotate_extrude() difference() {
                    translate([pin_r - 0.3, stand_h - socket_depth - wall - fillet_r]) square([fillet_r + 0.3, stand_h]);
                    translate([pin_r + fillet_r, stand_h - socket_depth - wall - fillet_r]) circle(fillet_r + 0.05);
                }
            }
            // the outer wall, joined to the top with a rounded inner corner of radius fillet_r
            rotate_extrude() difference() {
                translate([stand_r - wall - fillet_r, stand_h - wall - fillet_r]) square([fillet_r + 0.01, fillet_r + 0.01]);
                translate([stand_r - wall - fillet_r, stand_h - wall - fillet_r]) circle(fillet_r + 0.05);
            }
        }
    }
}

// ---- the front: the permutation ----
dot_r = 4.5; paren_size = 13; pw = 0.45 * paren_size; gap = 2;
function cycle_w(cy) = 2 * pw + len(cy) * 2 * dot_r + (len(cy) + 1) * gap;
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
cycle_ws = [for (cy = cycles) cycle_w(cy)];
perm_w = sum(cycle_ws) + 3 * (len(cycles) - 1);
z_perm = 0.5 * stand_h;
module on_wall(x, z) {   // x = arc length from the front, to the right as seen from outside
    rotate(-90 + x / stand_r * 180 / PI)
        translate([stand_r - 0.6, 0, z]) rotate([90, 0, 90]) children();   // sunk 0.6 into the curved wall
}
// a piece of the permutation: raised (relief), or cut to a thin shell of the wall (flush with it)
module relief_cut() {
    if (relief) children();
    else intersection() {
        children();
        rotate_extrude() translate([stand_r - 0.4, 0]) square([0.5, stand_h]);
    }
}
module front() {
    sc = label_scale;
    for (ci = [0 : len(cycles) - 1]) {
        cy = cycles[ci];
        xs = sum([for (j = [0 : ci]) j < ci ? cycle_ws[j] + 3 : 0]) - perm_w / 2;
        paint("black") {
            relief_cut() on_wall(sc * (xs + pw / 2), z_perm) linear_extrude(1.6)
                text("(", size = sc * paren_size, halign = "center", valign = "center");
            relief_cut() on_wall(sc * (xs + cycle_ws[ci] - pw / 2), z_perm) linear_extrude(1.6)
                text(")", size = sc * paren_size, halign = "center", valign = "center");
        }
        for (j = [0 : len(cy) - 1])
            paint(colors[cy[j]]) relief_cut() on_wall(sc * (xs + pw + gap + dot_r + j * (2 * dot_r + gap)), z_perm)
                cylinder(r = sc * dot_r, h = 1.6);
    }
}

// ---- the back: a QR code of the link https://shorturl.at/Ihhya ----
// QR code version 2, error correction M: 25 x 25 modules; qr_runs lists the
// dark modules of each row as [row (from the top), first column, length].
qr_n = 25;
qr_runs = [[0, 0, 7], [0, 11, 1], [0, 14, 2], [0, 18, 7], [1, 0, 1],
    [1, 6, 1], [1, 8, 1], [1, 13, 1], [1, 15, 1], [1, 18, 1], [1, 24, 1],
    [2, 0, 1], [2, 2, 3], [2, 6, 1], [2, 10, 1], [2, 12, 1], [2, 15, 1],
    [2, 18, 1], [2, 20, 3], [2, 24, 1], [3, 0, 1], [3, 2, 3], [3, 6, 1],
    [3, 9, 1], [3, 11, 1], [3, 14, 1], [3, 18, 1], [3, 20, 3], [3, 24, 1],
    [4, 0, 1], [4, 2, 3], [4, 6, 1], [4, 8, 1], [4, 10, 1], [4, 15, 2],
    [4, 18, 1], [4, 20, 3], [4, 24, 1], [5, 0, 1], [5, 6, 1], [5, 9, 1],
    [5, 11, 5], [5, 18, 1], [5, 24, 1], [6, 0, 7], [6, 8, 1], [6, 10, 1],
    [6, 12, 1], [6, 14, 1], [6, 16, 1], [6, 18, 7], [7, 9, 1], [7, 13, 1],
    [7, 15, 2], [8, 0, 1], [8, 2, 1], [8, 4, 1], [8, 6, 1], [8, 11, 1],
    [8, 13, 4], [8, 20, 1], [8, 23, 1], [9, 0, 2], [9, 3, 2], [9, 9, 4],
    [9, 16, 3], [9, 24, 1], [10, 2, 1], [10, 5, 2], [10, 8, 1], [10, 11, 1],
    [10, 13, 1], [10, 16, 1], [10, 19, 1], [10, 22, 3], [11, 0, 1],
    [11, 3, 1], [11, 7, 3], [11, 11, 4], [11, 17, 1], [11, 19, 1],
    [11, 23, 1], [12, 2, 1], [12, 4, 3], [12, 9, 1], [12, 12, 1],
    [12, 17, 3], [12, 21, 1], [12, 23, 2], [13, 3, 2], [13, 9, 3],
    [13, 16, 3], [13, 21, 1], [13, 24, 1], [14, 0, 1], [14, 2, 1],
    [14, 6, 1], [14, 8, 2], [14, 12, 1], [14, 14, 1], [14, 17, 1],
    [14, 19, 1], [14, 22, 3], [15, 1, 2], [15, 4, 2], [15, 7, 1],
    [15, 10, 2], [15, 13, 4], [15, 18, 1], [15, 20, 1], [15, 23, 1],
    [16, 0, 1], [16, 2, 1], [16, 4, 1], [16, 6, 1], [16, 9, 1], [16, 12, 2],
    [16, 16, 6], [17, 8, 1], [17, 10, 2], [17, 16, 1], [17, 20, 2],
    [17, 23, 2], [18, 0, 7], [18, 9, 2], [18, 14, 3], [18, 18, 1],
    [18, 20, 2], [18, 23, 2], [19, 0, 1], [19, 6, 1], [19, 9, 1],
    [19, 11, 1], [19, 13, 1], [19, 16, 1], [19, 20, 2], [20, 0, 1],
    [20, 2, 3], [20, 6, 1], [20, 8, 1], [20, 10, 1], [20, 12, 2],
    [20, 16, 6], [21, 0, 1], [21, 2, 3], [21, 6, 1], [21, 10, 1],
    [21, 12, 1], [21, 15, 1], [21, 19, 4], [22, 0, 1], [22, 2, 3],
    [22, 6, 1], [22, 8, 1], [22, 10, 1], [22, 14, 4], [22, 20, 1],
    [22, 24, 1], [23, 0, 1], [23, 6, 1], [23, 10, 2], [23, 13, 1],
    [23, 16, 2], [23, 20, 2], [23, 23, 1], [24, 0, 7], [24, 8, 1],
    [24, 11, 1], [24, 13, 1], [24, 15, 2], [24, 19, 1], [24, 23, 2]];
qr_m = 0.5;           // size of a module (mm)
qr_quiet = 2;         // quiet zone around the code (modules)
qr_patch = 0.1;       // the code is printed in color: it stands only this far out of the wall, flush in effect
qr_grow = 0.05;       // each dark run is grown by this on every side, so that modules touching only at a corner overlap (a manifold mesh)
// a piece of a tube: angles a0..a1 (degrees), heights z0..z1, radii r0..r1
module tube_piece(a0, a1, z0, z1, r0, r1) {
    rotate(a0) rotate_extrude(angle = a1 - a0) translate([r0, z0]) square([r1 - r0, z1 - z0]);
}
module back() {
    side = (qr_n + 2 * qr_quiet) * qr_m;
    da = qr_m / stand_r * 180 / PI;          // angle of one module
    a_left = 90 - qr_n / 2 * da;              // the back is at 90 degrees; seen from outside, the angle grows to the right
    z_top = stand_h / 2 + qr_n / 2 * qr_m;   // top of the first row
    fn = floor(360 / da);                    // one facet per module
    // the dark modules cut out of one patch (white: the rest of the patch), so the code is flat
    // and only the color shows; cutting both from the same patch keeps their outer faces identical
    module patch() tube_piece(90 - side / 2 / stand_r * 180 / PI, 90 + side / 2 / stand_r * 180 / PI,
                              stand_h / 2 - side / 2, stand_h / 2 + side / 2, stand_r - 0.3, stand_r + qr_patch, $fn = fn);
    module dark() for (t = qr_runs)
        tube_piece(a_left + t[1] * da - qr_grow / stand_r * 180 / PI, a_left + (t[1] + t[2]) * da + qr_grow / stand_r * 180 / PI,
                   z_top - (t[0] + 1) * qr_m - qr_grow, z_top - t[0] * qr_m + qr_grow,
                   stand_r - 1, stand_r + 1, $fn = fn);
    paint("white") difference() { patch(); dark(); }
    paint("black") intersection() { patch(); dark(); }
}

module stand_model() {
    paint(stand_color) body();
    front();
    back();
}

stand_model();

// sanity checks
assert(socket_depth + wall + 0.4 <= stand_h, "the socket must end above the floor");
assert(sum([for (cy = cycles) len(cy)]) == 5, "the cycles must list the five octahedra");
