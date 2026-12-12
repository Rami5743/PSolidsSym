// Icosahedron with five regular tetrahedra (family A) on a turntable
// that rotates about one rotation axis of the icosahedron.
//
// Stationary parts (dark): base with an arc slot and a curved arrow
// marked with the basic rotation angle, the axle (= the rotation axis),
// and a cap with the permutation label and an arrowhead.
// Rotating part (rotor): turntable + mast + icosahedron + tetrahedra.
// A pin under the turntable runs in the arc slot of the base, so the rotor
// turns by exactly the basic angle, from one end of the slot to the other.
// The turntable sits on a 608 ball bearing (8 x 22 x 7 mm) on an 8 mm axle.
//
// Orientation: the axis points up (towards the arrowhead). The rotation is
// counterclockwise seen from above (right-hand rule), as the base arrow
// shows. The label gives the permutation of the five tetrahedra induced by
// this rotation, as a product of disjoint cycles; each cycle is the list of
// the colors in it, in parentheses. A cycle (a b c) means that the
// rotation takes tetrahedron a to the position of b, b to c, and c to a.
// Read the label from its front (the side of the colored dots).

/* [This version] */
axis_name = "5-fold axis through two opposite vertices";
axis_dir = [0, 1, (1 + sqrt(5)) / 2];  // in icosahedron coordinates
step_angle = 72;                       // basic rotation angle (degrees)
// permutation of the rotation by +step_angle, as disjoint cycles of
// object indices (0..4 = colors[0..4]); fixed points omitted
cycles = [[0, 1, 2, 3, 4]];

/* [Display] */
part = "assembly";   // [assembly, base, rotor, cap]
turn = 0;            // preview the rotor turned by this angle (0..step_angle)
show_bearing = true;
connectors = true;   // struts holding each tetrahedron vertex to its face

/* [Size] */
scale_mm = 30;        // icosahedron edge length = 2 * scale_mm
ico_strut = 1.2;      // strut radius of the icosahedron (mm)
obj_strut = 0.9;      // strut radius of the tetrahedra (mm)
con_strut = 0.6;      // strut radius of the connectors (mm)
$fn = 24;

colors = ["red", "gold", "limegreen", "deepskyblue", "magenta"];
stand_color = "dimgray";
frame_color = "white";

// ---- mechanical dimensions (mm) ----
axle_r = 4;           // 8 mm axle (steel rod or printed)
fit_r = 0.05;         // radial allowance of a snug hole for the axle
clr = 0.3;            // radial clearance of the rotor around the axle
brg_od = 22; brg_w = 7;   // 608 bearing
base_r = 55; base_h = 10;
boss_r = 6;           // seat for the inner race, 1 mm high
flange_r = 32; flange_h = 4;
hub_r = 15;
mast_r = 7;
bush_r = 7; bush_len = 10;
pin_r = 2.5; pin_path_r = 24; slot_depth = 4; slot_clr = 0.4;
a0 = -90 - step_angle / 2;   // start angle of the travel (arrow centered at the front)
arrow_r = 41; arrow_w = 3; arrow_head_len = 9; arrow_head_w = 8;
label_h = 18; label_t = 4; dot_r = 4.5; paren_size = 13;

phi = (1 + sqrt(5)) / 2;

function d(a, b) = norm(a - b);
function close(x, y) = abs(x - y) < 1e-6;
function edges_at(P, L) = [
    for (i = [0 : len(P) - 2], j = [i + 1 : len(P) - 1])
        if (close(d(P[i], P[j]), L)) [i, j]
];

// ---- icosahedron (edge length 2) ----
ico_v = [
    for (s1 = [-1, 1], s2 = [-1, 1]) each [
        [0, s1, s2 * phi],
        [s1, s2 * phi, 0],
        [s2 * phi, 0, s1]
    ]
];
ico_edges = edges_at(ico_v, 2);
ico_faces = [
    for (i = [0 : 9], j = [i + 1 : 10], k = [j + 1 : 11])
        if (close(d(ico_v[i], ico_v[j]), 2) &&
            close(d(ico_v[j], ico_v[k]), 2) &&
            close(d(ico_v[i], ico_v[k]), 2)) [i, j, k]
];

// ---- tetrahedra: tetrahedron k = tetrahedron 0 rotated by 72*k about axis5 ----
axis5 = [0, 1, phi];
c = phi * phi / 3;
cube_v = [for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) c * [x, y, z]];
tet_v = [for (p = cube_v) if (p.x * p.y * p.z > 0) p];
tet_edges = edges_at(tet_v, 2 * c * sqrt(2));

// ---- the chosen axis ----
u = axis_dir / norm(axis_dir);
h_exit = max([for (v = ico_v) v * u]);      // where the axis leaves the icosahedron
top_anchors = [for (v = ico_v) if (close(v * u, h_exit)) v];
bot_anchors = [for (v = ico_v) if (close(v * u, -h_exit)) v];

// ---- heights along the axis (z) ----
z_brg = base_h + 1;                    // bottom of the bearing
z_hub_top = z_brg + brg_w + 4;
z_bot = z_hub_top + 23;                // lower exit point of the axis
zc = z_bot + h_exit * scale_mm;        // center of the icosahedron
z_top = zc + h_exit * scale_mm;        // upper exit point
z_cap = z_top + bush_len;              // bottom of the cap
cap_sleeve = 14;
z_axle_top = z_cap + cap_sleeve - 2;
z_label = z_cap + cap_sleeve;

// ---- helpers ----
module strut(a, b, r) {
    hull() {
        translate(a) sphere(r);
        translate(b) sphere(r);
    }
}

// rotate the icosahedron coordinates so that u points along +z
module align() {
    w = cross(u, [0, 0, 1]);
    if (norm(w) < 1e-9) children();
    else rotate(a = acos(u.z), v = w) children();
}

module arc_band(r1, r2, a0, a1, h) {   // annular sector, angles in degrees
    n = max(2, ceil(abs(a1 - a0) / 3));
    linear_extrude(h)
        polygon(concat(
            [for (i = [0 : n]) let (a = a0 + (a1 - a0) * i / n) r2 * [cos(a), sin(a)]],
            [for (i = [n : -1 : 0]) let (a = a0 + (a1 - a0) * i / n) r1 * [cos(a), sin(a)]]
        ));
}

module arc_slot(r, a0, a1, w, h) {      // slot of width w along an arc, rounded ends
    n = max(2, ceil(abs(a1 - a0) / 3));
    for (i = [0 : n - 1]) {
        a = a0 + (a1 - a0) * i / n;
        b = a0 + (a1 - a0) * (i + 1) / n;
        hull() {
            translate(r * [cos(a), sin(a), 0]) cylinder(r = w / 2, h = h);
            translate(r * [cos(b), sin(b), 0]) cylinder(r = w / 2, h = h);
        }
    }
}

// ---- rotor ----
// white frame: icosahedron, connectors, struts from the axis exits to the
// nearest vertices (none for a vertex axis), in icosahedron coordinates (mm)
module frame() {
    for (e = ico_edges)
        strut(scale_mm * ico_v[e[0]], scale_mm * ico_v[e[1]], ico_strut);
    for (a = top_anchors) strut(scale_mm * h_exit * u, scale_mm * a, ico_strut);
    for (a = bot_anchors) strut(-scale_mm * h_exit * u, scale_mm * a, ico_strut);
    if (connectors)
        for (f = ico_faces) {
            cen = (ico_v[f[0]] + ico_v[f[1]] + ico_v[f[2]]) / 3;
            for (i = [0 : 2])
                strut(scale_mm * cen,
                      scale_mm * (ico_v[f[i]] + ico_v[f[(i + 1) % 3]]) / 2, con_strut);
        }
}

module tetrahedra() {
    for (k = [0 : 4])
        color(colors[k]) rotate(a = 72 * k, v = axis5)
            for (e = tet_edges)
                strut(scale_mm * tet_v[e[0]], scale_mm * tet_v[e[1]], obj_strut);
}

module rotor() {
    color(frame_color) difference() {
        union() {
            translate([0, 0, zc]) align() frame();
            // turntable: flange and hub
            translate([0, 0, z_brg]) cylinder(r = flange_r, h = flange_h, $fn = 96);
            translate([0, 0, z_brg]) cylinder(r = hub_r, h = z_hub_top - z_brg);
            // mast up to the lower exit point, ending in a bushing
            translate([0, 0, z_hub_top]) cylinder(r = mast_r, h = z_bot + 3 - z_hub_top);
            // upper bushing
            translate([0, 0, z_top - bush_len + 3]) cylinder(r = bush_r, h = bush_len);
            // pin running in the arc slot of the base (at angle a0 when turn = 0)
            rotate(a0) translate([pin_path_r, 0, base_h - slot_depth + 0.5])
                cylinder(r = pin_r, h = z_brg - (base_h - slot_depth + 0.5) + 0.01);
            // pointer at angle a0, pointing at the tail of the base arrow
            rotate(a0) translate([0, 0, z_brg])
                linear_extrude(flange_h)
                    polygon([[flange_r - 3, -3], [arrow_r - arrow_w / 2 - 1.5, 0], [flange_r - 3, 3]]);
        }
        // axle clearance
        translate([0, 0, -1]) cylinder(r = axle_r + clr, h = z_top + 20);
        // bearing pocket (press fit on the outer race) and relief over the inner race
        translate([0, 0, z_brg - 0.01]) cylinder(r = brg_od / 2, h = brg_w + 0.01);
        translate([0, 0, z_brg - 0.01]) cylinder(r = boss_r + 1, h = brg_w + 1);
    }
    translate([0, 0, zc]) align() tetrahedra();
}

// ---- stationary parts ----
module base() {
    color(stand_color) difference() {
        union() {
            cylinder(r = base_r, h = base_h, $fn = 120);
            translate([0, 0, base_h]) cylinder(r = boss_r, h = 1);
        }
        // axle socket
        translate([0, 0, 3]) cylinder(r = axle_r + fit_r, h = base_h + 2);
        // arc slot: the pin travels from angle a0 to angle a0 + step_angle
        translate([0, 0, base_h - slot_depth])
            arc_slot(pin_path_r, a0, a0 + step_angle, 2 * (pin_r + slot_clr), slot_depth + 1);
    }
    // curved arrow from angle a0 to a0 + step_angle (counterclockwise) and its label
    head_a = arrow_head_len / arrow_r * 180 / PI;
    color("black") translate([0, 0, base_h]) rotate(a0) {
        arc_band(arrow_r - arrow_w / 2, arrow_r + arrow_w / 2, 0, step_angle - head_a, 1);
        linear_extrude(1)
            polygon([
                (arrow_r - arrow_head_w / 2) * [cos(step_angle - head_a), sin(step_angle - head_a)],
                arrow_r * [cos(step_angle), sin(step_angle)],
                (arrow_r + arrow_head_w / 2) * [cos(step_angle - head_a), sin(step_angle - head_a)]
            ]);
        rotate(step_angle / 2)
            translate([arrow_r + 8, 0, 0]) rotate(90)
                linear_extrude(1)
                    text(str(step_angle, "°"), size = 6.5, halign = "center", valign = "center");
    }
}

module axle() {
    color("black") translate([0, 0, 3]) cylinder(r = axle_r, h = z_axle_top - 3);
}

// label: "(" dots ")" for each cycle, on the front face (-y)
pw = 0.45 * paren_size;     // horizontal room for one parenthesis
gap = 2;
function cycle_w(cy) = 2 * pw + len(cy) * 2 * dot_r + (len(cy) + 1) * gap;
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
cycle_ws = [for (cy = cycles) cycle_w(cy)];
label_w = sum(cycle_ws) + 3 * (len(cycles) - 1) + 8;

module label() {
    x0 = -label_w / 2 + 4;
    color("white") translate([-label_w / 2, -label_t / 2, z_label])
        cube([label_w, label_t, label_h]);
    for (ci = [0 : len(cycles) - 1]) {
        cy = cycles[ci];
        xs = x0 + sum([for (j = [0 : ci]) j < ci ? cycle_ws[j] + 3 : 0]);
        translate([0, -label_t / 2, z_label + label_h / 2]) rotate([90, 0, 0]) {
            color("black") {
                translate([xs + pw / 2, 0]) linear_extrude(1)
                    text("(", size = paren_size, halign = "center", valign = "center");
                translate([xs + cycle_ws[ci] - pw / 2, 0]) linear_extrude(1)
                    text(")", size = paren_size, halign = "center", valign = "center");
            }
            for (j = [0 : len(cy) - 1])
                color(colors[cy[j]])
                    translate([xs + pw + gap + dot_r + j * (2 * dot_r + gap), 0])
                        cylinder(r = dot_r, h = 1);
        }
    }
}

module cap() {
    color(stand_color) difference() {
        translate([0, 0, z_cap]) cylinder(r = 7, h = cap_sleeve);
        translate([0, 0, z_cap - 1]) cylinder(r = axle_r + fit_r, h = cap_sleeve - 1);
    }
    label();
    // arrowhead marking the direction of the axis
    color(stand_color) {
        translate([0, 0, z_label + label_h - 1]) cylinder(r = 3, h = 6);
        translate([0, 0, z_label + label_h + 5]) cylinder(r1 = 9, r2 = 0, h = 15);
    }
}

module bearing608() {
    color("silver") translate([0, 0, z_brg]) {
        difference() { cylinder(r = 11, h = 7); translate([0, 0, -1]) cylinder(r = 9.3, h = 9); }
        difference() { cylinder(r = 6.2, h = 7); translate([0, 0, -1]) cylinder(r = 4, h = 9); }
        for (i = [0 : 7]) rotate(45 * i) translate([7.75, 0, 3.5]) sphere(1.9);
    }
}

// ---- assembly ----
if (part == "assembly") {
    base();
    axle();
    if (show_bearing) bearing608();
    rotate(max(0, min(step_angle, turn))) rotor();
    cap();
}
if (part == "base") base();
if (part == "rotor") rotor();
if (part == "cap") cap();

// sanity checks
assert(len(ico_edges) == 30 && len(ico_faces) == 20, "icosahedron");
assert(len(tet_edges) == 6, "tetrahedron: 6 edges");
assert(len(top_anchors) >= 1 && len(bot_anchors) >= 1, "axis anchors");
