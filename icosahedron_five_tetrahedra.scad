// Icosahedron with five regular tetrahedra (set family = "tetrahedra_B" for the mirror image).
// This is icosahedron_five_families.scad with a different default family.
//
//
// The rotation group G of the icosahedron (60 rotations) acts on each family
// below by permuting its 5 objects; this gives an isomorphism of G with A_5.
// All families are built from the same coordinate frame (three mutually
// perpendicular 2-fold axes) rotated by 72*k degrees about a 5-fold axis,
// so object k has the same color in every family, and the bijections
// between families (cube k <-> octahedron k <-> ...) commute with G.
//
// Families (stabilizer of one object = 12 rotations in each case):
//   cubes              vertices at 8 of the 20 face centers
//   octahedra          vertices at 6 of the 30 edge midpoints
//   tetrahedra_A       one tetrahedron in each cube (alternate vertices)
//   tetrahedra_B       the other tetrahedron in each cube (mirror image of A)
//   tetrahedra_10      A and B together
//   golden_rectangles  three perpendicular golden rectangles, vertices at
//                      icosahedron vertices, short sides = icosahedron edges
//   axes               three perpendicular 2-fold axes (edge midpoint to
//                      opposite edge midpoint)

/* [Display] */
family = "tetrahedra_A"; // [all, cubes, octahedra, tetrahedra_A, tetrahedra_B, tetrahedra_10, golden_rectangles, axes]
objects_to_show = [1, 1, 1, 1, 1];  // 1 = show, 0 = hide (object 0..4)
show_icosahedron = true;
icosahedron_style = "wire";   // [wire, transparent, both]
show_labels = true;           // family names, in "all" mode

/* [Size] */
scale_mm = 30;        // icosahedron edge length = 2 * scale_mm
ico_strut = 1.2;      // strut radius of the icosahedron (mm)
obj_strut = 0.9;      // strut radius of the objects (mm)
plate_t = 0.3;        // half thickness of the golden rectangle plates (mm)
plate_alpha = 0.45;   // opacity of the golden rectangle plates
$fn = 16;

colors = ["red", "gold", "limegreen", "deepskyblue", "magenta"];
families = ["cubes", "octahedra", "tetrahedra_A", "tetrahedra_B",
            "tetrahedra_10", "golden_rectangles", "axes"];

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

// ---- object 0 of each family, in the coordinate frame ----

// cube: face centers on the diagonals; face {(0,1,phi),(phi,0,1),(1,phi,0)}
// has centroid (phi^2/3)(1,1,1)
c = phi * phi / 3;
cube_v = [for (x = [-1, 1], y = [-1, 1], z = [-1, 1]) c * [x, y, z]];
cube_edges = edges_at(cube_v, 2 * c);

// octahedron: midpoints of the edges (0,+-1,phi)-type, e.g. (0,0,phi)
oct_v = [for (s = [-1, 1]) each [[s * phi, 0, 0], [0, s * phi, 0], [0, 0, s * phi]]];
oct_edges = edges_at(oct_v, phi * sqrt(2));

// tetrahedra: alternate vertices of the cube
tetA_v = [for (p = cube_v) if (p.x * p.y * p.z > 0) p];
tetB_v = [for (p = cube_v) if (p.x * p.y * p.z < 0) p];
tet_edges = edges_at(tetA_v, 2 * c * sqrt(2));

// golden rectangles: (0,+-1,+-phi) and its cyclic permutations
rects = [
    [[0, -1, -phi], [0, 1, -phi], [0, 1, phi], [0, -1, phi]],
    [[-1, -phi, 0], [1, -phi, 0], [1, phi, 0], [-1, phi, 0]],
    [[-phi, 0, -1], [-phi, 0, 1], [phi, 0, 1], [phi, 0, -1]]
];

// 5-fold axis through the vertex (0, 1, phi)
axis5 = [0, 1, phi];

// ---- drawing primitives ----
module strut(a, b, r) {
    hull() {
        translate(a) sphere(r);
        translate(b) sphere(r);
    }
}

module wire(verts, edges, r) {
    for (e = edges) strut(scale_mm * verts[e[0]], scale_mm * verts[e[1]], r);
}

module rectangle_plate(R, col) {
    color(col, plate_alpha)
        hull() for (p = R) translate(scale_mm * p) sphere(plate_t, $fn = 6);
}

// object 0 of a family (edges only; plates are drawn separately because
// transparent geometry must come last)
module object0(fam) {
    if (fam == "cubes") wire(cube_v, cube_edges, obj_strut);
    if (fam == "octahedra") wire(oct_v, oct_edges, obj_strut);
    if (fam == "tetrahedra_A" || fam == "tetrahedra_10") wire(tetA_v, tet_edges, obj_strut);
    if (fam == "tetrahedra_B" || fam == "tetrahedra_10") wire(tetB_v, tet_edges, obj_strut);
    if (fam == "golden_rectangles")
        for (R = rects) for (i = [0 : 3])
            strut(scale_mm * R[i], scale_mm * R[(i + 1) % 4], obj_strut);
    if (fam == "axes")
        for (i = [0 : 2]) strut(scale_mm * oct_v[i], scale_mm * oct_v[i + 3], obj_strut);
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

module scene(fam) {
    for (k = [0 : 4]) if (objects_to_show[k] == 1)
        color(colors[k]) rotate(a = 72 * k, v = axis5) object0(fam);
    if (show_icosahedron &&
        (icosahedron_style == "wire" || icosahedron_style == "both"))
        color("white") wire(ico_v, ico_edges, ico_strut);
    // transparent parts last
    if (fam == "golden_rectangles")
        for (k = [0 : 4]) if (objects_to_show[k] == 1)
            rotate(a = 72 * k, v = axis5)
                for (R = rects) rectangle_plate(R, colors[k]);
    if (show_icosahedron &&
        (icosahedron_style == "transparent" || icosahedron_style == "both"))
        %icosahedron_solid();
}

// ---- assembly ----
spacing = 4.6 * scale_mm;
columns = 4;

if (family == "all") {
    for (i = [0 : len(families) - 1])
        translate([(i % columns) * spacing, -floor(i / columns) * spacing, 0]) {
            scene(families[i]);
            if (show_labels)
                color("black")
                    translate([0, -2.15 * scale_mm, 0])
                        linear_extrude(1)
                            text(families[i], size = 0.28 * scale_mm,
                                 halign = "center", valign = "center");
        }
} else {
    scene(family);
}

// sanity checks
assert(len(ico_edges) == 30, "icosahedron: 30 edges");
assert(len(ico_faces) == 20, "icosahedron: 20 faces");
assert(len(cube_edges) == 12, "cube: 12 edges");
assert(len(oct_edges) == 12, "octahedron: 12 edges");
assert(len(tet_edges) == 6, "tetrahedron: 6 edges");
