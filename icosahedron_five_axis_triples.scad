// Icosahedron with five triples of mutually perpendicular 2-fold axes.
// Each axis joins the midpoints of two opposite edges; the 15 axes
// split into five mutually perpendicular triples.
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
// octahedron: midpoints of three mutually perpendicular pairs of opposite
// edges; e.g. the edge (0,1,phi)-(0,-1,phi) has midpoint (0,0,phi)
oct_v = [for (s = [-1, 1]) each [[s * phi, 0, 0], [0, s * phi, 0], [0, 0, s * phi]]];

module object0() {
    for (i = [0 : 2]) strut(scale_mm * oct_v[i], scale_mm * oct_v[i + 3], obj_strut);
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
