// Icosahedron with five triples of mutually perpendicular golden rectangles.
// Each triple uses all 12 vertices of the icosahedron; the 15 rectangles
// correspond to the 15 pairs of opposite edges.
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
plate_t = 0.3;        // half thickness of the rectangle plates (mm)
plate_alpha = 0.45;   // opacity of the rectangle plates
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
// three mutually perpendicular golden rectangles: (0,+-1,+-phi) and its
// cyclic permutations; short sides (length 2) are icosahedron edges,
// long sides have length 2*phi
rects = [
    [[0, -1, -phi], [0, 1, -phi], [0, 1, phi], [0, -1, phi]],
    [[-1, -phi, 0], [1, -phi, 0], [1, phi, 0], [-1, phi, 0]],
    [[-phi, 0, -1], [-phi, 0, 1], [phi, 0, 1], [phi, 0, -1]]
];

module object0() {
    for (R = rects) for (i = [0 : 3])
        strut(scale_mm * R[i], scale_mm * R[(i + 1) % 4], obj_strut);
}

// ---- assembly ----
for (k = [0 : 4]) if (objects_to_show[k] == 1)
    color(colors[k]) rotate(a = 72 * k, v = axis5) object0();
if (show_icosahedron &&
    (icosahedron_style == "wire" || icosahedron_style == "both"))
    color("white") wire(ico_v, ico_edges, ico_strut);
// transparent rectangle plates
for (k = [0 : 4]) if (objects_to_show[k] == 1)
    rotate(a = 72 * k, v = axis5)
        for (R = rects)
            color(colors[k], plate_alpha)
                hull() for (p = R) translate(scale_mm * p) sphere(plate_t, $fn = 6);
if (show_icosahedron &&
    (icosahedron_style == "transparent" || icosahedron_style == "both"))
    %icosahedron_solid();

// sanity checks
assert(len(ico_edges) == 30, "icosahedron: 30 edges");
assert(len(ico_faces) == 20, "icosahedron: 20 faces");
for (R = rects) assert(close(d(R[0], R[1]), 2) && close(d(R[1], R[2]), 2 * phi), "golden rectangle");
