// THICK VERSION: walls 1.5 mm and struts 3.5 mm thick (for strength)
// Cube with its four main diagonals, without a stand: only the cube frame
// and the four diagonals.
//
// The four main diagonals of the cube (each joining two opposite vertices)
// are colored rods through the center. Every rotation of the cube permutes
// the four diagonals; this identifies the rotation group of the cube with
// the symmetric group S4. Diagonal k joins the vertex scale_mm * diag_v[k]
// to the opposite vertex; it has the same color in all files of this series.
//
// Orientation: by default the 4-fold axis through the face centers (0, 0, +-1)
// points up (+z), so the model stands on a face (up_axis, twist and center_z
// choose another position; the stands use this).

/* [Export] */
only_color = "";     // for a colored export: only the parts of this color ("" = all)
// the axis that points up (+z), in cube coordinates; the turn about it; the height of the center
up_axis = [0, 0, 1];
twist = 0;
center_z = 0;

/* [Size] */
scale_mm = 27.5;      // cube edge length = 2 * scale_mm
edge_r = 3.5 / 2;     // strut radius of the edges of the cube (mm): thick version
diag_r = 5 / 2;       // radius of the diagonals (mm)
// resolution: facets of at most $fa degrees or $fs mm (lower both for a faster preview)
$fa = 1;
$fs = 0.15;

colors = ["red", "gold", "limegreen", "deepskyblue"];
frame_color = "white";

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

module paint(c) { if (only_color == "" || only_color == c) color(c) children(); }

// a plain cylinder from a to b (no end caps): struts that meet at a point get one
// joint ball there instead of several coinciding end balls
module bar(a, b, r) {
    dd = b - a; L = norm(dd);
    translate(a) rotate([0, acos(dd[2] / L), atan2(dd[1], dd[0])]) cylinder(r = r, h = L);
}
joint_f = 1.25;   // joint ball radius / strut radius

u = up_axis / norm(up_axis);
// rotate the cube coordinates so that u points along +z, then turn by twist about z
module align() {
    w = cross(u, [0, 0, 1]);
    rotate(twist)
        if (norm(w) < 1e-9) children();
        else rotate(a = acos(u.z), v = w) children();
}

module frame() {   // cube coordinates (mm)
    for (e = cube_edges)
        bar(scale_mm * cube_v[e[0]], scale_mm * cube_v[e[1]], edge_r);
    for (v = cube_v) translate(scale_mm * v) sphere(joint_f * edge_r);
}

// the diagonals, cut off flush with the faces of the cube at the vertices
module diagonals() {
    for (k = [0 : 3])
        paint(colors[k]) intersection() {
            cube(2 * scale_mm, center = true);
            translate(-1.2 * scale_mm * diag_v[k])
                bar([0, 0, 0], 2.4 * scale_mm * diag_v[k], diag_r);
        }
}

module solid_model() {
    paint(frame_color) frame();
    diagonals();
}

translate([0, 0, center_z]) align() solid_model();
