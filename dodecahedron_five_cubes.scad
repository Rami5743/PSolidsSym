// Dodecahedron with five inscribed cubes.
// Each cube has its 8 vertices at 8 of the 20 vertices of the dodecahedron;
// its 12 edges are diagonals of the 12 pentagonal faces (one per face).
// Every vertex of the dodecahedron belongs to exactly two of the cubes.
//
// The rotation group G of the dodecahedron (60 rotations) permutes the five
// cubes; this gives an isomorphism of G with A_5. The stabilizer of one cube
// consists of 12 rotations. Cube k is cube 0 rotated by 72*k degrees about a
// 5-fold axis. The dodecahedron is placed dual to the icosahedron of the
// icosahedron_* files (its vertices point to the face centers of that
// icosahedron), so cube k has the same color here and there.

/* [Display] */
objects_to_show = [1, 1, 1, 1, 1];  // 1 = show, 0 = hide (cube 0..4)
show_dodecahedron = true;
dodecahedron_style = "wire";   // [wire, transparent, both]

/* [Size] */
scale_mm = 30;        // dodecahedron edge length = (2/phi) * scale_mm
dod_strut = 1.2;      // strut radius of the dodecahedron (mm)
obj_strut = 0.9;      // strut radius of the cubes (mm)
$fn = 16;

colors = ["red", "gold", "limegreen", "deepskyblue", "magenta"];

phi = (1 + sqrt(5)) / 2;

function d(a, b) = norm(a - b);
function close(x, y) = abs(x - y) < 1e-6;
// all pairs of points of P at distance L
function edges_at(P, L) = [
    for (i = [0 : len(P) - 2], j = [i + 1 : len(P) - 1])
        if (close(d(P[i], P[j]), L)) [i, j]
];

// ---- dodecahedron (edge length 2/phi): (+-1,+-1,+-1) and the cyclic
// permutations of (0, +-phi, +-1/phi) ----
dod_v = concat(
    [for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) [x, y, z]],
    [for (a = [-1, 1], b = [-1, 1]) each [
        [0, a * phi, b / phi],
        [a * phi, b / phi, 0],
        [b / phi, 0, a * phi]
    ]]
);
dod_edges = edges_at(dod_v, 2 / phi);

// 5-fold axis through the face center in direction (0, 1, phi);
// cube k = cube 0 rotated by 72*k
axis5 = [0, 1, phi];

module strut(a, b, r) {
    hull() {
        translate(a) sphere(r);
        translate(b) sphere(r);
    }
}

module wire(verts, edges, r) {
    for (e = edges) strut(scale_mm * verts[e[0]], scale_mm * verts[e[1]], r);
}

module dodecahedron_solid() {
    hull() for (p = dod_v) translate(scale_mm * p) cube(0.01, center = true);
}

// ---- cube 0: the vertices (+-1,+-1,+-1) of the dodecahedron ----
cube_v = [for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) [x, y, z]];
cube_edges = edges_at(cube_v, 2);

module object0() {
    wire(cube_v, cube_edges, obj_strut);
}

// ---- assembly ----
for (k = [0 : 4]) if (objects_to_show[k] == 1)
    color(colors[k]) rotate(a = 72 * k, v = axis5) object0();
if (show_dodecahedron &&
    (dodecahedron_style == "wire" || dodecahedron_style == "both"))
    color("white") wire(dod_v, dod_edges, dod_strut);
if (show_dodecahedron &&
    (dodecahedron_style == "transparent" || dodecahedron_style == "both"))
    %dodecahedron_solid();

// sanity checks
assert(len(dod_v) == 20, "dodecahedron: 20 vertices");
assert(len(dod_edges) == 30, "dodecahedron: 30 edges");
assert(len(cube_edges) == 12, "cube: 12 edges");
