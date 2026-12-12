// Icosahedron with the five inscribed cubes.
//
// The 20 face centers of the icosahedron are the vertices of a dodecahedron.
// These 20 points split into 5 sets of 8, each set being the vertex set of a cube.
// So every cube has its 8 vertices at the centers of 8 faces of the icosahedron.
// The 5-fold rotation of the icosahedron about a vertex axis permutes the 5 cubes
// cyclically, so cube k is cube 0 rotated by 72*k degrees about that axis.

/* [Display] */
show_icosahedron = true;
icosahedron_style = "wire";   // [wire, transparent, both]
cubes_to_show = [1, 1, 1, 1, 1];  // 1 = show, 0 = hide (cube 0..4)

/* [Size] */
scale_mm = 30;        // icosahedron edge length = 2 * scale_mm
ico_strut = 1.2;      // strut radius of the icosahedron (mm)
cube_strut = 0.9;     // strut radius of the cubes (mm)
$fn = 16;

cube_colors = ["red", "gold", "limegreen", "deepskyblue", "magenta"];

phi = (1 + sqrt(5)) / 2;

// Icosahedron vertices (edge length 2): cyclic permutations of (0, +-1, +-phi).
ico_v = [
    for (s1 = [-1, 1], s2 = [-1, 1]) each [
        [0, s1, s2 * phi],
        [s1, s2 * phi, 0],
        [s2 * phi, 0, s1]
    ]
];

function d(a, b) = norm(a - b);
function close(x, y) = abs(x - y) < 1e-6;

// Edges: pairs of vertices at distance 2.
ico_edges = [
    for (i = [0 : 10], j = [i + 1 : 11])
        if (close(d(ico_v[i], ico_v[j]), 2)) [i, j]
];

// Faces: triples of pairwise adjacent vertices.
ico_faces = [
    for (i = [0 : 9], j = [i + 1 : 10], k = [j + 1 : 11])
        if (close(d(ico_v[i], ico_v[j]), 2) &&
            close(d(ico_v[j], ico_v[k]), 2) &&
            close(d(ico_v[i], ico_v[k]), 2)) [i, j, k]
];

// Cube 0: vertices at the face centers lying on the diagonals (+-1, +-1, +-1).
// The face {(0,1,phi), (phi,0,1), (1,phi,0)} has centroid (phi^2/3)(1,1,1).
c = phi * phi / 3;
cube_v = [for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) c * [x, y, z]];
cube_edges = [
    for (i = [0 : 6], j = [i + 1 : 7])
        if (close(d(cube_v[i], cube_v[j]), 2 * c)) [i, j]
];

// 5-fold axis through the vertex (0, 1, phi).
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
    // orient each face outward
    faces = [
        for (f = ico_faces)
            let (a = ico_v[f[0]], b = ico_v[f[1]], cc = ico_v[f[2]],
                 n = cross(b - a, cc - a))
            (n * (a + b + cc) < 0) ? [f[0], f[1], f[2]] : [f[0], f[2], f[1]]
    ];
    scale(scale_mm) polyhedron(points = ico_v, faces = faces);
}

module the_cube(k) {
    color(cube_colors[k])
        rotate(a = 72 * k, v = axis5)
            wire(cube_v, cube_edges, cube_strut);
}

// ---- assembly ----
for (k = [0 : 4]) if (cubes_to_show[k] == 1) the_cube(k);

if (show_icosahedron) {
    if (icosahedron_style == "wire" || icosahedron_style == "both")
        color("white") wire(ico_v, ico_edges, ico_strut);
    if (icosahedron_style == "transparent" || icosahedron_style == "both")
        %icosahedron_solid();
}

// sanity checks
assert(len(ico_edges) == 30, "icosahedron should have 30 edges");
assert(len(ico_faces) == 20, "icosahedron should have 20 faces");
assert(len(cube_edges) == 12, "cube should have 12 edges");
