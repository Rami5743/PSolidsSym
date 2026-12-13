// Icosahedron with its five inscribed regular octahedra, on a stand that
// lets it rotate about one rotation axis of the icosahedron.
//
// Each octahedron has its 6 vertices at 6 of the 30 edge midpoints of the
// icosahedron, so the octahedra hang on the icosahedron frame without any
// extra struts. Octahedron k is octahedron 0 rotated by 72*k degrees about
// the 5-fold axis through (0, 1, phi); it has the same color in all files
// of this series.
//
// The whole model is ONE print: the base and the rotor are printed together,
// already interlocked, with clearance gaps between them (print-in-place).
//
// Stationary part (dark): the base, with a conical cup, a closed cavity
// under it (with powder escape holes in its floor), an arc slot, and a
// curved arrow marked with the basic rotation angle.
// Rotating part (rotor): a cone sitting in the cup, a stem through the
// throat of the cup ending in a retaining disc inside the cavity (so the
// rotor cannot be pulled out), the turntable with a smooth neck, the
// icosahedron with the octahedra, the axis rod (black) through the whole
// model, and on top of it the permutation label and the arrowhead.
// (The axis rod has to rotate with the model: octahedron edges cross the
// axis, and they are fused to the rod.)
// Plain bearing: after printing, the rotor drops by its weight until its
// cone rests on the cup (a drop of clr / sin(45 deg)); the cone contact
// centers the rotor. All gaps are at least clr in the printed position.
// A pin under the turntable runs in the arc slot of the base, so the rotor
// turns by exactly the basic angle, from one end of the slot to the other.
//
// Orientation: the axis points up (towards the arrowhead). The rotation is
// counterclockwise seen from above (right-hand rule), as the base arrow
// shows. The label gives the permutation of the five octahedra induced by
// this rotation, as a product of disjoint cycles; each cycle is the list of
// the colors in it, in parentheses. A cycle (a b c) means that the
// rotation takes octahedron a to the position of b, b to c, and c to a.
// Read the label from its front (the side of the colored dots).

/* [This version] */
axis_dir = [0, 1, (1 + sqrt(5)) / 2];  // in icosahedron coordinates
step_angle = 72;                       // basic rotation angle (degrees)
// permutation of the rotation by +step_angle, as disjoint cycles of
// object indices (0..4 = colors[0..4]); fixed points omitted
cycles = [[0, 1, 2, 3, 4]];

/* [Display] */
part = "assembly";   // [assembly, base, rotor]   assembly = the print
turn = step_angle / 2;   // rotor position (0..step_angle); printed in the middle,
                         // so that the pin touches neither end of the slot
seated = false;      // preview the rotor dropped onto the cup (after printing)

/* [Size] */
scale_mm = 30;        // icosahedron edge length = 2 * scale_mm
ico_strut = 1.2;      // strut radius of the icosahedron (mm)
obj_strut = 0.9;      // strut radius of the octahedra (mm)
rod_r = 2.5;          // radius of the axis rod (mm)
$fn = 24;

colors = ["red", "gold", "limegreen", "deepskyblue", "magenta"];
stand_color = "dimgray";
frame_color = "white";
rod_color = "black";

// ---- mechanical dimensions (mm) ----
clr = 0.7;            // print-in-place clearance (Shapeways full-color MJF: >= 0.6)
base_r = 55; base_h = 16;
cone_r0 = 7; cone_r1 = 14; cone_h = 7;   // conical cup, 45 degree half angle
drop = clr * sqrt(2);                    // vertical gap of the cones as printed
floor_t = 2;          // floor of the cavity
disc_r = 11; disc_t = 2.5;               // retaining disc
gap_low = drop + 0.4; // under the disc: more than the drop
cav_h = gap_low + disc_t + clr;
z_cav_top = floor_t + cav_h;
stem_r = cone_r0 - clr;                  // stem through the throat
// powder escape holes in the cavity floor, just outside the disc
esc_d = 4; esc_n = 4; esc_path_r = disc_r + 0.5 + esc_d / 2;
cav_r = esc_path_r + esc_d / 2 + 0.5;    // cavity around the disc
flange_gap = drop + clr + 0.3;           // under the flange, as printed
flange_r = 32; flange_h = 4;
neck_h = 29;          // height of the neck from the flange to the lower exit point
neck_top_r = 8;       // radius of the neck at the lower exit point = radius of the ball there
pin_r = 2.5; pin_path_r = 24; slot_depth = 4; slot_clr = clr;
a0 = -90 - step_angle / 2;   // start angle of the travel (arrow centered at the front)
slot_clr_a = slot_clr / pin_path_r * 180 / PI;   // clearance as an angle on the pin path
arrow_r = 41; arrow_w = 3; arrow_head_len = 9; arrow_head_w = 8;
label_gap = 12;       // from the upper exit point of the axis to the label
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

// ---- octahedra: octahedron k = octahedron 0 rotated by 72*k about axis5 ----
axis5 = [0, 1, phi];
// midpoints of three mutually perpendicular pairs of opposite edges;
// e.g. the edge (0,1,phi)-(0,-1,phi) has midpoint (0,0,phi)
oct_v = [for (s = [-1, 1]) each [[s * phi, 0, 0], [0, s * phi, 0], [0, 0, s * phi]]];
oct_edges = edges_at(oct_v, phi * sqrt(2));

// ---- the chosen axis ----
u = axis_dir / norm(axis_dir);
h_exit = max([for (v = ico_v) v * u]);      // where the axis leaves the icosahedron
top_anchors = [for (v = ico_v) if (close(v * u, h_exit)) v];
bot_anchors = [for (v = ico_v) if (close(v * u, -h_exit)) v];

// ---- heights along the axis (z) ----
z_flange = base_h + flange_gap;        // bottom of the turntable (as printed)
z_neck = z_flange + flange_h;          // bottom of the neck
z_bot = z_neck + neck_h;               // lower exit point of the axis
zc = z_bot + h_exit * scale_mm;        // center of the icosahedron
z_top = zc + h_exit * scale_mm;        // upper exit point
z_label = z_top + label_gap;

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

module arc_band(r1, r2, a_start, a_end, h) {   // annular sector, angles in degrees
    n = max(2, ceil(abs(a_end - a_start) / 3));
    linear_extrude(h)
        polygon(concat(
            [for (i = [0 : n]) let (a = a_start + (a_end - a_start) * i / n) r2 * [cos(a), sin(a)]],
            [for (i = [n : -1 : 0]) let (a = a_start + (a_end - a_start) * i / n) r1 * [cos(a), sin(a)]]
        ));
}

module arc_slot(r, a_start, a_end, w, h) {      // slot of width w along an arc, rounded ends
    n = max(2, ceil(abs(a_end - a_start) / 3));
    for (i = [0 : n - 1]) {
        a = a_start + (a_end - a_start) * i / n;
        b = a_start + (a_end - a_start) * (i + 1) / n;
        hull() {
            translate(r * [cos(a), sin(a), 0]) cylinder(r = w / 2, h = h, $fn = 48);
            translate(r * [cos(b), sin(b), 0]) cylinder(r = w / 2, h = h, $fn = 48);
        }
    }
}

// ---- label: "(" dots ")" for each cycle, on the front face (-y) ----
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

// ---- rotor ----
module frame() {   // icosahedron coordinates (mm)
    for (e = ico_edges)
        strut(scale_mm * ico_v[e[0]], scale_mm * ico_v[e[1]], ico_strut);
    // struts from the axis exits to the nearest vertices (none for a vertex axis)
    for (a = top_anchors) strut(scale_mm * h_exit * u, scale_mm * a, ico_strut);
    for (a = bot_anchors) strut(-scale_mm * h_exit * u, scale_mm * a, ico_strut);
}

module octahedra() {
    for (k = [0 : 4])
        color(colors[k]) rotate(a = 72 * k, v = axis5)
            for (e = oct_edges)
                strut(scale_mm * oct_v[e[0]], scale_mm * oct_v[e[1]], obj_strut);
}

// smooth body of revolution from the flange (radius flange_r, horizontal
// tangent) to radius neck_top_r (vertical tangent) at the lower exit point,
// where it continues smoothly into a ball of that radius around the lower
// vertex; the profile is a quarter ellipse
module neck() {
    n = 48;
    rotate_extrude($fn = 96)
        polygon(concat(
            [[0, 0]],
            [for (i = [0 : n]) let (t = 90 * i / n)
                [flange_r - (flange_r - neck_top_r) * sin(t), (neck_h + 0.01) * (1 - cos(t))]],
            // upper half of the ball (the lower half is inside the neck)
            [for (i = [1 : n]) let (t = 90 * i / n)
                [neck_top_r * cos(t), neck_h + 0.01 + neck_top_r * sin(t)]]
        ));
}

// cone, stem, retaining disc, turntable with the neck, stop pin and pointer
module turntable() {
    color(frame_color) {
        // retaining disc in the cavity, stem through the throat
        translate([0, 0, floor_t + gap_low]) cylinder(r = disc_r, h = disc_t, $fn = 96);
        translate([0, 0, floor_t + gap_low + disc_t - 0.01])
            cylinder(r = stem_r, h = base_h - cone_h + drop - (floor_t + gap_low + disc_t) + 0.02, $fn = 96);
        // cone resting in the cup (printed drop higher), collar up to the flange
        translate([0, 0, base_h - cone_h + drop])
            cylinder(r1 = cone_r0, r2 = cone_r1, h = cone_h, $fn = 96);
        translate([0, 0, base_h + drop - 0.01])
            cylinder(r = cone_r1, h = z_flange - base_h - drop + 0.02, $fn = 96);
        // turntable: flange and neck
        translate([0, 0, z_flange]) cylinder(r = flange_r, h = flange_h, $fn = 96);
        translate([0, 0, z_neck - 0.01]) neck();
        // pin running in the arc slot of the base (at angle a0 when turn = 0)
        rotate(a0) translate([pin_path_r, 0, base_h - slot_depth + drop + clr])
            cylinder(r = pin_r, h = z_flange - (base_h - slot_depth + drop + clr) + 0.01, $fn = 48);
        // pointer at angle a0, pointing at the tail of the base arrow
        rotate(a0) translate([0, 0, z_flange])
            linear_extrude(flange_h)
                polygon([[flange_r - 3, -3], [arrow_r - arrow_w / 2 - 1.5, 0], [flange_r - 3, 3]]);
    }
}

module rotor() {
    turntable();
    color(frame_color) translate([0, 0, zc]) align() frame();
    // the axis: rod through the model up to the label, then the arrowhead
    color(rod_color) {
        translate([0, 0, z_bot - 1]) cylinder(r = rod_r, h = z_label - z_bot + 1.01);
        translate([0, 0, z_label + label_h - 0.01]) cylinder(r = 3, h = 5);
        translate([0, 0, z_label + label_h + 5]) cylinder(r1 = 9, r2 = 0, h = 15);
    }
    translate([0, 0, zc]) align() octahedra();
    label();
}

// ---- stationary part ----
module base() {
    color(stand_color) difference() {
        cylinder(r = base_r, h = base_h, $fn = 120);
        // conical cup, throat, cavity for the retaining disc
        translate([0, 0, base_h - cone_h])
            cylinder(r1 = cone_r0, r2 = cone_r1, h = cone_h, $fn = 96);
        translate([0, 0, base_h - 0.01]) cylinder(r = cone_r1, h = 1, $fn = 96);
        translate([0, 0, z_cav_top - 0.01]) cylinder(r = cone_r0, h = base_h - cone_h - z_cav_top + 0.02, $fn = 96);
        translate([0, 0, floor_t]) cylinder(r = cav_r, h = cav_h, $fn = 96);
        // powder escape holes from the cavity through the bottom
        for (i = [0 : esc_n - 1])
            rotate(360 * i / esc_n) translate([esc_path_r, 0, -1])
                cylinder(d = esc_d, h = floor_t + 2);
        // arc slot: the pin center travels from angle a0 to angle a0 + step_angle;
        // the slot ends are pulled in by the clearance, so the travel is exact
        translate([0, 0, base_h - slot_depth])
            arc_slot(pin_path_r, a0 + slot_clr_a, a0 + step_angle - slot_clr_a,
                     2 * (pin_r + slot_clr), slot_depth + 1);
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

// ---- assembly ----
if (part == "assembly") {
    base();
    translate([0, 0, seated ? -drop : 0]) rotate(max(0, min(step_angle, turn))) rotor();
}
if (part == "base") base();
if (part == "rotor") rotor();

// sanity checks
assert(len(ico_edges) == 30, "icosahedron: 30 edges");
assert(len(oct_edges) == 12, "octahedron: 12 edges");
assert(len(top_anchors) >= 1 && len(bot_anchors) >= 1, "axis anchors");
assert(z_cav_top < base_h - cone_h - 1.5, "ledge above the cavity too thin");
assert(cav_r < pin_path_r - pin_r - slot_clr - 1, "cavity reaches the slot");
