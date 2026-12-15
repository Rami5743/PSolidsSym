// THICK VERSION: walls 1.5 mm and struts 3.5 mm thick (for strength)
// Icosahedron with its five inscribed regular octahedra as solids, without
// a stand: only the icosahedron frame and the five octahedra.
//
// Each octahedron has its 6 vertices at 6 of the 30 edge midpoints of the
// icosahedron, so the octahedra hang on the icosahedron frame without any
// extra struts. The five octahedra are solid in appearance, but printed as
// one hollow shell of thickness wall_t (the union of the octahedra minus the
// union of the octahedra shrunk by wall_t towards the center), with two
// escape holes for the powder near the lower vertex, facing down.
// The 20 face planes of the compound are each shared by two octahedra
// (coplanar faces), but the overlap of the two triangles lies inside the
// other octahedra, so every visible point of the surface has one color.
// Octahedron k is octahedron 0 rotated by 72*k degrees about the 5-fold
// axis through (0, 1, phi); it has the same color in all files of this series.
//
// Orientation: by default the 5-fold axis through (0, 1, phi) points up (+z),
// so the model is shown standing on a vertex, with the escape holes at the
// bottom (up_axis chooses another axis; the stands use this).

/* [Export] */
only_color = "";     // for a colored export: only the parts of this color ("" = all)
// the axis that points up (+z), in icosahedron coordinates, and the height of the center
up_axis = [0, 1, (1 + sqrt(5)) / 2];
center_z = 0;

/* [Size] */
scale_mm = 30;        // icosahedron edge length = 2 * scale_mm
// Thicknesses: Shapeways Nylon 12 Full Color (MJF, Natural finish) minimums + 5%:
// supported wire 1.0, supported wall 0.8, escape holes 2.0 (several) / 4.0 (single)
ico_strut = 3.5 / 2;  // strut radius of the icosahedron (mm): thick version
wall_t = 1.5;         // wall thickness of the hollow octahedra (mm): thick version
hole_d = 4.2;         // diameter of the two escape holes (mm): the single-hole minimum 4.0 + 5%
// resolution: facets of at most $fa degrees or $fs mm (lower both for a faster preview)
$fa = 1;
$fs = 0.15;

colors = ["red", "gold", "limegreen", "deepskyblue", "magenta"];
frame_color = "white";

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

// the two escape holes (icosahedron coordinates, mm): from inside the
// hollow of the octahedra, parallel to the 5-fold axis, down to the outside
holes = [[[0.0, -13.09, -32.59], [0.0, -15.11, -35.86]], [[-0.0, -21.77, -23.81], [-0.0, -24.5, -28.23]]];

// ---- helpers ----
module paint(c) { if (only_color == "" || only_color == c) color(c) children(); }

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

// rotate the icosahedron coordinates so that up_axis points along +z
module align() {
    u = up_axis / norm(up_axis);
    w = cross(u, [0, 0, 1]);
    if (norm(w) < 1e-9) children();
    else rotate(a = acos(u.z), v = w) children();
}

module frame() {   // icosahedron coordinates (mm)
    for (e = ico_edges)
        bar(scale_mm * ico_v[e[0]], scale_mm * ico_v[e[1]], ico_strut);
    for (v = ico_v) translate(scale_mm * v) sphere(joint_f * ico_strut);
}

// solid regular octahedron with the vertices scale_mm * oct_v
oct_faces = [for (sx = [1, -1], sy = [1, -1], sz = [1, -1])
    let (ix = sx > 0 ? 0 : 3, iy = sy > 0 ? 1 : 4, iz = sz > 0 ? 2 : 5)
        sx * sy * sz > 0 ? [ix, iz, iy] : [ix, iy, iz]];
module oct_solid(f = 1) { polyhedron(scale_mm * f * oct_v, oct_faces); }

// the five octahedra shrunk by wall_t (all faces are at the inradius)
oct_inr = scale_mm * phi / sqrt(3);
module cavity() {
    for (k = [0 : 4]) rotate(a = 72 * k, v = axis5) oct_solid(1 - wall_t / oct_inr);
}

// two escape holes, parallel to the axis, from the cavity down to the outside
module escape_holes() {
    // thick version: the inner end is moved 3 mm deeper into the cavity, so that
    // the hole does not end near the thicker wall's inner surface
    for (h = holes) strut(h[0] + 3 * (h[0] - h[1]) / norm(h[0] - h[1]), h[1], hole_d / 2);
}

module octahedra() {
    for (k = [0 : 4])
        paint(colors[k]) difference() {
            rotate(a = 72 * k, v = axis5) oct_solid();
            cavity();
            escape_holes();
        }
}

// ---- the model ----
module solid_model() {   // icosahedron coordinates (mm), centered at the origin
    paint(frame_color) frame();
    octahedra();
}
translate([0, 0, center_z]) align() solid_model();

// sanity checks
assert(len(ico_edges) == 30, "icosahedron: 30 edges");
assert(len(oct_edges) == 12, "octahedron: 12 edges");
