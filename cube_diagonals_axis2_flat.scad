// WITHOUT RELIEF: the permutation and the QR code are printed in color only, flush with the surface.
//
// Cube with its four main diagonals, on a stand with a ring, for rotating
// it by the basic rotation about one rotation axis: the 2-fold axis through the midpoints of two opposite edges (rotation by 180 degrees).
//
// The four main diagonals of the cube (each joining two opposite vertices)
// are colored rods through the center. Every rotation of the cube permutes
// the four diagonals; this identifies the rotation group of the cube with
// the symmetric group S4. Diagonal k joins the vertex scale_mm * diag_v[k]
// to the opposite vertex; it has the same color in all files of this series.
//
// Two parts, printed together already threaded on each other (print in
// place), with clearance gaps of at least clr between them:
//  - the stand: a disk standing on the floor, the neck, the cube with the
//    diagonals, the axis rod (black) through the whole model, and the
//    arrowhead on top of it. The rim of the disk has one arc groove, open
//    at the bottom.
//  - the ring: a thin-walled cylinder without a floor, standing on the
//    floor around the stand; the part of the stand that it hides is a
//    (hollow, open at the bottom) cylinder of the same shape, with the
//    clearance clr between them on all sides. The top of the ring has a
//    straight hole; the neck rises only inside the hole. The pointer is on
//    the neck, just above the lip. One stop tooth on the inner wall runs in
//    the groove of the disk. The ring cannot come off: its lip is too small
//    to pass over the cube.
// To rotate: hold the ring and turn the cube. The groove is exactly
// step_angle wider than the tooth, so the rotation stops after exactly one
// step, at both ends. The arrow on the lip shows the direction, and the
// number below it the angle, of the step; the front of the ring shows the
// permutation. The pointer on the neck points at the tail of the arrow
// before the rotation and at its head after it. The model is printed at
// mid-travel (turn = step_angle / 2).
//
// Orientation: the axis points up (towards the arrowhead). The rotation is
// counterclockwise seen from above (right-hand rule), as the arrow on the
// ring shows. The front of the ring gives the permutation of the four
// diagonals induced by this rotation, as a product of disjoint cycles
// (fixed points as cycles of length 1); each cycle is the list of the
// colors in it, in parentheses. A cycle (a b c) means that the rotation
// takes diagonal a to the position of b, b to c, and c to a.

/* [This version] */
axis_dir = [1, 0, 1];  // in cube coordinates
step_angle = 180;                       // basic rotation angle (degrees)
// permutation of the rotation by +step_angle, as disjoint cycles of
// diagonal indices (0..3 = colors[0..3]); fixed points as cycles of length 1
cycles = [[0, 3], [1], [2]];
// the neck ends in a ball around the lower point where the axis leaves the
// cube (the midpoint of the lower edge)
face_anchors = false;   // struts in the lower face from its center to its corners
twist = 30;         // turn of the cube about the axis (degrees), for the view from the front

/* [Display] */
part = "assembly";   // [assembly, stand, ring]   assembly = the print
only_color = "";     // for a colored export: only the parts of this color ("" = all)
turn = 90;           // the stand turned by this angle (0..step_angle); print at step_angle / 2
lift = 0;            // preview the stand lifted by this height (0..clr)

/* [Size] */
scale_mm = 27.5;      // cube edge length = 2 * scale_mm
edge_r = 2.5 / 2;     // strut radius of the edges of the cube (mm)
diag_r = 5 / 2;       // radius of the diagonals (mm)
rod_r = 4 / 2;        // radius of the axis rod (mm); inside the diagonal when the axis is one
axis_head_r = 6;      // the arrowhead on top of the axis: base radius and height (mm)
axis_head_h = 12;
// resolution: facets of at most $fa degrees or $fs mm (lower both for a faster preview)
$fa = 1;
$fs = 0.15;

colors = ["red", "gold", "limegreen", "deepskyblue"];
stand_color = "white";
ring_color = "dimgray";
rod_color = "black";

// ---- mechanical dimensions (mm) ----
clr = 0.7;            // print-in-place clearance (Shapeways full-color MJF: >= 0.6; kept above the minimum for the large sliding surfaces)
// the ring is a thin-walled cylinder without a floor (wall ring_wall, top
// lip_h, total height ring_top_h); the part of the stand hidden by it is a
// cylinder of the same shape, with the clearance clr between them
ring_top_h = 13;
ring_wall = 1.05;     // unsupported wall
lip_h = 1.05;         // unsupported wall
disk_r = 45;                             // the cylinder of the stand, on the floor
disk_h = ring_top_h - lip_h - clr;
groove_depth = 4;                        // radial depth of the groove in the rim of the disk
tooth_h = 4;                             // height of the stop tooth (from the floor)
groove_h = tooth_h + clr;                // height of the groove (open at the bottom)
tooth_a = 10;                            // angular width of the stop tooth (degrees)
tooth_at = 90;                           // angle of the stop tooth (at the back)
// groove, in stand coordinates: the stand can turn from 0 to step_angle
groove_a0 = tooth_at - tooth_a / 2 - step_angle;
groove_a1 = tooth_at + tooth_a / 2;
tooth_in_r = disk_r - groove_depth + clr;
ring_in_r = disk_r + clr;
ring_out_r = ring_in_r + ring_wall;
z_lip = disk_h + clr;                    // bottom of the lip
ring_h = z_lip + lip_h;
hole_r = 24;                             // radius of the (straight) hole in the top of the ring
flange_r = hole_r - clr;                 // radius of the neck at the disk: it rises only inside the hole
neck_h = 29 - lip_h - clr;   // height of the neck from the top of the ring to the center of the ball
neck_top_r = 8;       // radius of the neck at its top = radius of the ball there
a0 = -90 - step_angle / 2;               // tail of the arrow (arrow centered at the front)
ptr_h = 3;           // height of the pointer
ptr_w = 8;           // width of the base of the pointer
arrow_w = 2.5; arrow_head_len = 7; arrow_head_w = 6;
label_gap = 12;       // from the upper exit point of the axis to the label (or to the arrowhead)
label_h = 18; label_t = 4; dot_r = 4.5; paren_size = 13;
top_label = false;    // an extra permutation label under the arrowhead (the permutation is on the ring)
ring_label_scale = 0.6;   // size of the permutation on the front of the ring, relative to the top label
relief = false;       // true: the permutation and the QR code is raised; false: printed in color only, flush with the surface (it stands 0.1 mm out)
angle_text_size = 7;  // the angle, on the top of the ring below the arrow
bold_font = "Liberation Sans:style=Bold";
// hollow base: the disk and the lower part of the neck are a shell of
// thickness base_t, open at the bottom, with radial ribs inside
base_t = 0.84;        // wall thickness of the hollow base: supported wall
base_solid_r = 12;    // the neck is solid where its radius is below this
n_ribs = 6; rib_t = 0.84;

function d(a, b) = norm(a - b);
function close(x, y) = abs(x - y) < 1e-6;
function edges_at(P, L) = [
    for (i = [0 : len(P) - 2], j = [i + 1 : len(P) - 1])
        if (close(d(P[i], P[j]), L)) [i, j]
];

// ---- cube (edge length 2) ----
cube_v = [for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) [x, y, z]];
cube_edges = edges_at(cube_v, 2);
// the four main diagonals, by their upper endpoints (going around the top face)
diag_v = [[1, 1, 1], [-1, 1, 1], [-1, -1, 1], [1, -1, 1]];

// ---- the chosen axis ----
u = axis_dir / norm(axis_dir);
h_exit = max([for (v = cube_v) v * u]);     // where the axis leaves the cube
bot_face = [for (v = cube_v) if (close(v * u, -h_exit)) v];

// ---- heights along the axis (z = 0 is the floor) ----
z_neck = ring_h;                       // bottom of the neck = the top of the ring
z_bot = z_neck + neck_h;               // center of the ball at the top of the neck
zc = z_bot + h_exit * scale_mm;        // center of the cube
z_top = zc + h_exit * scale_mm;        // upper exit point
z_label = z_top + label_gap;
z_arrow = top_label ? z_label + label_h : z_top + label_gap;   // bottom of the arrowhead

// ---- helpers ----
module strut(a, b, r) {
    hull() {
        translate(a) sphere(r);
        translate(b) sphere(r);
    }
}

// a plain cylinder from a to b (no end caps): struts that meet at a point get one
// joint ball there instead of several coinciding end balls
module bar(a, b, r) {
    d = b - a; L = norm(d);
    translate(a) rotate([0, acos(d[2] / L), atan2(d[1], d[0])]) cylinder(r = r, h = L);
}
joint_f = 1.25;   // joint ball radius / strut radius

// rotate the cube coordinates so that u points along +z
module align() {
    w = cross(u, [0, 0, 1]);
    rotate(twist)
        if (norm(w) < 1e-9) children();
        else rotate(a = acos(u.z), v = w) children();
}

module arc_band(r1, r2, a_start, a_end, h) {   // annular sector, angles in degrees
    n = max(2, ceil(abs(a_end - a_start) / 0.5));
    linear_extrude(h)
        polygon(concat(
            [for (i = [0 : n]) let (a = a_start + (a_end - a_start) * i / n) r2 * [cos(a), sin(a)]],
            [for (i = [n : -1 : 0]) let (a = a_start + (a_end - a_start) * i / n) r1 * [cos(a), sin(a)]]
        ));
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
    paint("white") translate([-label_w / 2, -label_t / 2, z_label])
        cube([label_w, label_t, label_h]);
    for (ci = [0 : len(cycles) - 1]) {
        cy = cycles[ci];
        xs = x0 + sum([for (j = [0 : ci]) j < ci ? cycle_ws[j] + 3 : 0]);
        translate([0, -label_t / 2, z_label + label_h / 2]) rotate([90, 0, 0]) {
            paint("black") {
                translate([xs + pw / 2, 0]) linear_extrude(1)
                    text("(", size = paren_size, halign = "center", valign = "center");
                translate([xs + cycle_ws[ci] - pw / 2, 0]) linear_extrude(1)
                    text(")", size = paren_size, halign = "center", valign = "center");
            }
            for (j = [0 : len(cy) - 1])
                paint(colors[cy[j]])
                    translate([xs + pw + gap + dot_r + j * (2 * dot_r + gap), 0])
                        cylinder(r = dot_r, h = 1);
        }
    }
}

module frame() {   // cube coordinates (mm)
    for (e = cube_edges)
        bar(scale_mm * cube_v[e[0]], scale_mm * cube_v[e[1]], edge_r);
    for (v = cube_v) translate(scale_mm * v) sphere(joint_f * edge_r);
    if (face_anchors) {
        for (v = bot_face) bar(-scale_mm * h_exit * u, scale_mm * v, edge_r);
        translate(-scale_mm * h_exit * u) sphere(joint_f * edge_r);
    }
}

// the diagonals, cut off flush with the faces of the cube at the vertices
module diagonals() {
    for (k = [0 : 3])
        paint(colors[k]) intersection() {
            cube(2 * scale_mm, center = true);
            strut(-1.2 * scale_mm * diag_v[k], 1.2 * scale_mm * diag_v[k], diag_r);
        }
}

// smooth body of revolution from the disk (radius flange_r, horizontal
// tangent) to radius neck_top_r (vertical tangent) at the lower exit point
// below the center, where it continues smoothly into a ball of that radius;
// the profile is a quarter ellipse
neck_n = 120;
neck_pts = concat(
    [[0, 0]],
    [for (i = [0 : neck_n]) let (t = 90 * i / neck_n)
        [flange_r - (flange_r - neck_top_r) * sin(t), (neck_h + 0.01) * (1 - cos(t))]],
    // upper half of the ball (the lower half is inside the neck)
    [for (i = [1 : neck_n]) let (t = 90 * i / neck_n)
        [neck_top_r * cos(t), neck_h + 0.01 + neck_top_r * sin(t)]]
);
module neck() { rotate_extrude() polygon(neck_pts); }

// profile (r, z) of the disk and the neck, z = 0 the floor
module body_profile() {
    square([disk_r, disk_h]);
    square([flange_r, z_neck]);   // inside the hole, the stand rises to the top of the ring
    translate([0, z_neck - 0.01]) polygon(neck_pts);
}
// the hollow of the base: the body offset inwards by base_t, open at the
// bottom, inside the rim (which holds the stop groove), below the height
// where the neck radius is base_solid_r; minus the radial ribs
z_cav_top = z_neck + neck_h * (1 - cos(asin((flange_r - base_solid_r) / (flange_r - neck_top_r))));
module base_cavity() {
    difference() {
        rotate_extrude() intersection() {
            offset(delta = -base_t) union() {
                body_profile();
                mirror([1, 0]) body_profile();
                translate([-disk_r, -10]) square([2 * disk_r, 10.01]);
            }
            union() {   // inside the rim; the rim is thicker where the stop groove is
                translate([0, -1]) square([disk_r - groove_depth - base_t, z_cav_top + 1]);
                translate([0, groove_h + base_t]) square([disk_r - base_t, z_cav_top]);
            }
        }
        for (k = [0 : n_ribs - 1]) rotate(k * 360 / n_ribs + 180 / n_ribs)
            translate([0, -rib_t / 2, -2]) cube([disk_r, rib_t, z_cav_top + 4]);
    }
}

ptr_tip_r = flange_r - 0.3;            // the pointer ends at the edge of the hole
arrow_r = hole_r + 2 + arrow_head_w / 2;

// cone, stem, retaining disc, turntable with the neck, stop pin and pointer
module paint(c) { if (only_color == "" || only_color == c) color(c) children(); }

// ---- part 1: the stand ----
// disk with the stop groove (open at the bottom, radial end faces), the
// neck, and on the neck, just above the lip, the pointer at angle a0
module stand_base() {
    paint(stand_color) difference() {
        union() {
            cylinder(r = disk_r, h = disk_h);
            // inside the hole of the ring the stand rises to the top of the
            // ring (flush with it), and the neck starts there
            cylinder(r = flange_r, h = z_neck);
            translate([0, 0, z_neck - 0.01]) neck();
        }
        translate([0, 0, -1])
            arc_band(disk_r - groove_depth, disk_r + 1, groove_a0, groove_a1, groove_h + 1);
        base_cavity();
    }
    // pointer: on the base of the neck, up to the edge of the hole,
    // pointing at the tail of the arrow
    paint("black") rotate(a0) translate([0, 0, z_neck - 0.01])
        linear_extrude(ptr_h)
            polygon([[neck_top_r, -ptr_w / 2], [ptr_tip_r, 0], [neck_top_r, ptr_w / 2]]);
}

module stand() {
    stand_base();
    paint(stand_color) translate([0, 0, zc]) align() frame();
    // the axis: rod through the model up to the label, then the arrowhead
    paint(rod_color) {
        translate([0, 0, z_bot - 1]) cylinder(r = rod_r, h = z_arrow - z_bot + 1.5);   // overlaps the cone
        translate([0, 0, z_arrow]) cylinder(r1 = axis_head_r, r2 = 0, h = axis_head_h);
    }
    translate([0, 0, zc]) align() diagonals();
    if (top_label) label();
}

// ---- part 2: the ring ----
module ring() {
    paint(ring_color) {
        // thin-walled cylinder without a floor, with a straight hole of
        // radius hole_r in its top; the neck rises only inside the hole
        rotate_extrude() difference() {
            square([ring_out_r, ring_h]);
            offset(r = clr) square([disk_r, disk_h]);
            translate([-1, -1]) square([hole_r + 1, ring_h + 2]);
        }
        // stop tooth (radial side faces), in the groove of the disk
        arc_band(tooth_in_r, ring_in_r + 0.5, tooth_at - tooth_a / 2, tooth_at + tooth_a / 2, tooth_h);
    }
    // curved arrow on the lip, from angle a0 to a0 + step_angle (counterclockwise)
    head_a = arrow_head_len / arrow_r * 180 / PI;
    paint("black") translate([0, 0, ring_h - 0.01]) rotate(a0) {
        arc_band(arrow_r - arrow_w / 2, arrow_r + arrow_w / 2, 0, step_angle - head_a, 1);
        linear_extrude(1)
            polygon([
                (arrow_r - arrow_head_w / 2) * [cos(step_angle - head_a), sin(step_angle - head_a)],
                arrow_r * [cos(step_angle), sin(step_angle)],
                (arrow_r + arrow_head_w / 2) * [cos(step_angle - head_a), sin(step_angle - head_a)]
            ]);
    }
    // the angle, on the top of the ring below (outside) the middle of the arrow
    paint("black") rotate(a0 + step_angle / 2)
        translate([arrow_r + arrow_w / 2 + 3.5 + angle_text_size / 2, 0, ring_h - 0.01])
            rotate(90) linear_extrude(1)
                text(str(step_angle, "°"), size = angle_text_size, font = bold_font,
                     halign = "center", valign = "center");
    ring_label();
    ring_qr();
}

// ---- a QR code of the link https://shorturl.at/Ihhya, on the top of the ring at the back ----
// QR code version 2, error correction M: qr_n x qr_n modules; qr_runs lists the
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
qr_m = 0.65;          // size of a module (mm)
qr_quiet = 2;         // quiet zone around the code (modules)
qr_patch = 0.4;       // the white patch stands this far out of the top of the ring
qr_dot = 0.6;         // the dark modules stand this far out of the white patch
qr_grow = 0.1;        // each dark run is grown by this on every side, so that modules touching only at a corner overlap (a manifold mesh)
qr_side = (qr_n + 2 * qr_quiet) * qr_m;
qr_rc = (hole_r + ring_out_r) / 2;      // distance of the center of the code from the axis
// the code without relief: the dark modules cut out of one patch sunk into the top of the ring
module qr_patch_flat() translate([-qr_side / 2, -qr_side / 2, -0.3]) cube([qr_side, qr_side, 0.4]);
module qr_dark() for (t = qr_runs)
    translate([(t[1] - qr_n / 2) * qr_m - qr_grow, (qr_n / 2 - t[0] - 1) * qr_m - qr_grow, -1])
        cube([t[2] * qr_m + 2 * qr_grow, qr_m + 2 * qr_grow, 2]);
module ring_qr() {
    // read from the back: the top of the code points to the axis
    if (relief) translate([0, qr_rc, ring_h - 0.01]) rotate(180) {
        paint("white") translate([-qr_side / 2, -qr_side / 2, 0]) cube([qr_side, qr_side, qr_patch]);
        paint("black") for (t = qr_runs)
            translate([(t[1] - qr_n / 2) * qr_m - qr_grow, (qr_n / 2 - t[0] - 1) * qr_m - qr_grow, qr_patch - 0.1])
                cube([t[2] * qr_m + 2 * qr_grow, qr_m + 2 * qr_grow, qr_dot + 0.1]);
    }
    else translate([0, qr_rc, ring_h]) rotate(180) {
        paint("white") difference() { qr_patch_flat(); qr_dark(); }
        paint("black") intersection() { qr_patch_flat(); qr_dark(); }
    }
}

// the permutation on the front of the outer wall of the ring, centered
// below the arrow, in the same layout as the top label
module on_wall(x) {   // x = arc length from the front, to the right as seen from outside
    rotate(a0 + step_angle / 2 + x / ring_out_r * 180 / PI)
        translate([ring_out_r - 0.6, 0, ring_h / 2]) rotate([90, 0, 90]) children();   // sunk 0.6 into the curved wall
}
// a piece of the permutation: raised (relief), or cut to a thin shell of the wall (flush with it)
module relief_cut() {
    if (relief) children();
    else intersection() {
        children();
        rotate_extrude() translate([ring_out_r - 0.4, 0]) square([0.5, ring_h]);
    }
}
module ring_label() {
    sc = ring_label_scale;
    w = label_w - 8;
    for (ci = [0 : len(cycles) - 1]) {
        cy = cycles[ci];
        xs = sum([for (j = [0 : ci]) j < ci ? cycle_ws[j] + 3 : 0]) - w / 2;
        paint("black") {
            relief_cut() on_wall(sc * (xs + pw / 2)) linear_extrude(1.6)
                text("(", size = sc * paren_size, halign = "center", valign = "center");
            relief_cut() on_wall(sc * (xs + cycle_ws[ci] - pw / 2)) linear_extrude(1.6)
                text(")", size = sc * paren_size, halign = "center", valign = "center");
        }
        for (j = [0 : len(cy) - 1])
            paint(colors[cy[j]]) relief_cut() on_wall(sc * (xs + pw + gap + dot_r + j * (2 * dot_r + gap)))
                cylinder(r = sc * dot_r, h = 1.6);
    }
}

// ---- assembly (= the print: both parts as printed, stand on the floor) ----
if (part == "assembly") {
    ring();
    translate([0, 0, max(0, min(clr, lift))]) rotate(max(0, min(step_angle, turn))) stand();
}
if (part == "stand") stand();
if (part == "ring") ring();

// sanity checks
assert(len(cube_edges) == 12, "cube: 12 edges");
assert(abs(round(360 / step_angle) * step_angle - 360) < 1e-6, "step_angle must divide 360");
assert(groove_a1 - groove_a0 < 360 - 20, "the groove must leave the disk in one piece");
assert(groove_h + clr < disk_h - 2, "the groove must stay below the top of the disk");
assert(hole_r < disk_r - groove_depth, "the top of the ring must cover the rim of the disk");
assert(hole_r - flange_r >= clr - 1e-6, "the neck must rise inside the hole");
assert(arrow_r + arrow_head_w / 2 < ring_out_r - 1, "the arrow must fit on the lip");
assert(qr_rc - qr_side / 2 > hole_r + 0.5 && norm([qr_rc + qr_side / 2, qr_side / 2]) < ring_out_r - 0.3, "the QR code must fit on the top of the ring");
