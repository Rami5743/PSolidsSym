// Icosahedron with ten inscribed regular tetrahedra (families A and B).
// Object k is a pair of tetrahedra (one of A, one of B) inscribed in the
// same cube; their vertices are the 20 face centers, each used twice.
// The rotations permute the five pairs; the central inversion swaps the
// two tetrahedra of each pair.
//
// The rotation group G of the icosahedron (60 rotations) permutes the five
// objects; this gives an isomorphism of G with A_5. The stabilizer of one
// object consists of 12 rotations. Object k is object 0 rotated by 72*k
// degrees about a 5-fold axis; object k has the same color in all files
// of this series.

/* [Display] */
objects_to_show = [1, 1, 1, 1, 1];  // 1 = show, 0 = hide (object 0..4)
show_icosahedron = true;
icosahedron_style = "wire";   // [wire, transparent, both]

/* [Size] */
scale_mm = 30;        // icosahedron edge length = 2 * scale_mm
ico_strut = 1.2;      // strut radius of the icosahedron (mm)
obj_strut = 0.9;      // strut radius of the objects (mm)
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

// ---- icosahedron (edge length 2): cyclic permutations of (0, +-1, +-phi) ----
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

// 5-fold axis through the vertex (0, 1, phi); object k = object 0 rotated by 72*k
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

module icosahedron_solid() {
    faces = [
        for (f = ico_faces)
            let (a = ico_v[f[0]], b = ico_v[f[1]], cc = ico_v[f[2]],
                 n = cross(b - a, cc - a))
            (n * (a + b + cc) < 0) ? [f[0], f[1], f[2]] : [f[0], f[2], f[1]]
    ];
    scale(scale_mm) polyhedron(points = ico_v, faces = faces);
}

// ---- object 0 ----
// cube: face centers on the diagonals; the face {(0,1,phi),(phi,0,1),(1,phi,0)}
// has centroid (phi^2/3)(1,1,1)
c = phi * phi / 3;
cube_v = [for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) c * [x, y, z]];
// a regular tetrahedron: alternate vertices of the cube
tetA_v = [for (p = cube_v) if (p.x * p.y * p.z > 0) p];
tetB_v = [for (p = cube_v) if (p.x * p.y * p.z < 0) p];
tet_edges = edges_at(tetA_v, 2 * c * sqrt(2));

module object0() {
    wire(tetA_v, tet_edges, obj_strut);
    wire(tetB_v, tet_edges, obj_strut);
}

// ---- assembly ----
for (k = [0 : 4]) if (objects_to_show[k] == 1)
    color(colors[k]) rotate(a = 72 * k, v = axis5) object0();
if (show_icosahedron &&
    (icosahedron_style == "wire" || icosahedron_style == "both"))
    color("white") wire(ico_v, ico_edges, ico_strut);
if (show_icosahedron &&
    (icosahedron_style == "transparent" || icosahedron_style == "both"))
    %icosahedron_solid();

// sanity checks
assert(len(ico_edges) == 30, "icosahedron: 30 edges");
assert(len(ico_faces) == 20, "icosahedron: 20 faces");
assert(len(tet_edges) == 6, "tetrahedron: 6 edges");
