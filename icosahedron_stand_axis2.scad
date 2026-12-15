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
// The stand is hollow and open at the bottom (walls of thickness wall). Three
// reinforcements: a flat flange along the bottom rim, inwards (against
// squeezing the cylinder), a ring rib hanging under the top (against pressing
// the top), and a pin under the socket, ending pin_gap above the floor
// (against pressing the body down into the socket).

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
stand_r = 48;         // radius of the cylinder
stand_h = 30;         // height of the cylinder
socket_depth = 15;    // depth of the socket, below the top of the cylinder
wall = 0.81;          // wall thickness of the hollow stand (Shapeways full-color minimum: supported 0.8)
flange_w = 5;         // width of the flange along the bottom rim (thickness wall)
pin_r = 2.5;          // radius of the pin under the socket
pin_gap = 0.3;        // the pin ends this far above the floor, so the stand stands on its rim
rib_r = 43.5;         // radius of the ring rib under the top (between the socket and the outer wall)
rib_h = 6;            // height of the ring rib (thickness wall)
label_scale = 0.75;   // size of the permutation on the front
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
            // the flange
            translate([0, 0, -2]) difference() {
                cylinder(r = stand_r, h = wall + 2);
                translate([0, 0, -1]) cylinder(r = stand_r - flange_w, h = wall + 4);
            }
            // the ring rib under the top
            translate([0, 0, stand_h - rib_h]) difference() {
                cylinder(r = rib_r + wall / 2, h = rib_h + 1);
                translate([0, 0, -1]) cylinder(r = rib_r - wall / 2, h = rib_h + 3);
            }
            // the pin
            translate([0, 0, pin_gap]) cylinder(r = pin_r, h = stand_h);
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
module front() {
    sc = label_scale;
    for (ci = [0 : len(cycles) - 1]) {
        cy = cycles[ci];
        xs = sum([for (j = [0 : ci]) j < ci ? cycle_ws[j] + 3 : 0]) - perm_w / 2;
        paint("black") {
            on_wall(sc * (xs + pw / 2), z_perm) linear_extrude(1.6)
                text("(", size = sc * paren_size, halign = "center", valign = "center");
            on_wall(sc * (xs + cycle_ws[ci] - pw / 2), z_perm) linear_extrude(1.6)
                text(")", size = sc * paren_size, halign = "center", valign = "center");
        }
        for (j = [0 : len(cy) - 1])
            paint(colors[cy[j]]) on_wall(sc * (xs + pw + gap + dot_r + j * (2 * dot_r + gap)), z_perm)
                cylinder(r = sc * dot_r, h = 1.6);
    }
}

module stand_model() {
    paint(stand_color) body();
    front();
}

stand_model();

// sanity checks
assert(socket_depth < stand_h - wall - 2, "the socket must leave a floor under it");
assert(sum([for (cy = cycles) len(cy)]) == 5, "the cycles must list the five octahedra");
