// =====================================================================
//  JIB  -  glass-top gravity towel bracket
//  ---------------------------------------------------------------------
//  A small crane-style bracket that hooks over the top edge of a frameless
//  glass shower panel:
//
//    saddle ....... hooks over the glass edge (spring-fit to your thickness)
//    mast ......... runs down the room-side face of the glass
//    jib .......... straight arm, luffed up a few degrees, reaching out
//    knee brace ... diagonal strut from the mast foot up into the head,
//                   triangulating the whole thing like a shelf bracket
//    head ......... raked block with a rounded nose, holding a marble
//                   gravity-lock
//
//  Default style is soft and cast-looking (big joint fillets, rounded
//  edges). Set edge_style = "chamfer", smaller corner_r / joint_r and
//  web_pockets = true for a crisp machined look instead.
//
//  The towel corner is pushed up into the head from below; its own weight
//  wedges the marble tighter, so the towel hangs as one open layer ~45 mm
//  off the glass instead of being folded over a hook. Two brackets per towel
//  (one per top corner) = flat curtain hang; one = diamond hang.
//
//  Print: PETG/ASA, lying flat as exported, no supports. Pause at the
//         height echoed in the console and drop in the ball.
//  Units: mm.
// =====================================================================

/* [Your glass] */
// Measured glass thickness (calipers on the top edge). 3/8" = 9.5, 1/2" = 12.7
glass_t   = 9.5;
// Thickness of any pad/tape you plan to stick inside EACH leg (0 = none)
liner     = 0;
// Spring squeeze at the inner-leg tip (bigger = tighter on the glass)
preload   = 0.5;

/* [Towel grip] */
// Ball diameter: 16 = standard glass marble or 5/8" steel ball
ball_d     = 16;
// Thickest towel bunch the grip will swallow
towel_max  = 8;
// Distance from the glass face to the hanging towel
standoff   = 45;
// How the ball gets inside: "pause" = drop it in mid-print, "cap" = glue-in side cap
ball_install = "pause"; // [pause, cap]

/* [Style] */
// Jib luff angle (how much the arm rises as it reaches out)
jib_angle   = 9;    // [0:1:18]
// Knee-brace angle from horizontal
brace_angle = 32;   // [22:1:50]
// Edge treatment on both faces: soft fillet (cast look) or crisp chamfer (machined look)
edge_style  = "fillet"; // [fillet, chamfer]
// Size of that fillet / chamfer
edge_r      = 3.5;
// Radius on the outside corners of the profile
corner_r    = 3.4;
// Fillet where members meet (bigger = more cast/forged)
joint_r     = 7;
// Radius on the head's corners (the "nose" at the jib tip)
nose_r      = 6.5;
// Machined look: recess the web of the jib and brace, leaving a raised rim (I-beam)
web_pockets = false;
// Slanted window in each side of the head: shows the marble, vents the pocket
window      = true;

/* [Output] */
part = "assembly"; // [assembly, clip, ball, cap, print_plate]
// Preview colours only (assembly view)
body_colour = [0.16, 0.16, 0.17];
ball_colour = [0.82, 0.84, 0.86];

/* [Hidden] */
$fa = 3; $fs = 0.3;
eps = 0.01;
round_steps = 14;    // slices per rounded edge (~0.25 mm, about one print layer)

// ---------------- saddle / mast ----------------
fit_top   = 0.4;     // extra room at the top of the glass channel
leg_len   = 26;      // inner (shower-side) leg length
leg_in_t  = 4;
mast_t    = 7;       // mast thickness (room side of the glass)
bridge_t  = 4.5;     // material above the glass edge
flare_h   = 4;       // lead-in at the inner leg tip
flare     = 1.6;
relief    = 0.6;     // mast stands this far off the glass between clamp and foot
foot_h    = 9;       // height of the mast's foot pad that bears on the glass

// ---------------- jib / brace ----------------
jib_root  = 12;      // jib depth at the saddle
jib_tip   = 9;       // jib depth where it meets the head
strut_t   = 8;       // knee-brace thickness
rim       = 2.3;     // rim left around the web pockets
pocket_d  = 5;       // web pocket depth, each face
node_frac = 0.12;    // where the brace meets the head (0 = mouth, 1 = jib)

// ---------------- gravity head ----------------
ramp_angle = 16;     // wedge angle; self-locks while tan(angle/2) < friction (~0.14 here)
ball_clear = 1.0;    // ball play along the glass direction
wall       = 3.5;    // head walls
side_wall  = 3;      // head side walls (top/bottom while printing)
roof       = 4;      // material between pocket ceiling and jib top

R      = ball_d/2;
ta     = tan(ramp_angle);
tj     = tan(jib_angle);
W      = ball_d + ball_clear + 2*side_wall;        // body width (along glass)
travel = towel_max/ta;                             // ball travel for a full-thickness towel
g_rest = R + R/cos(ramp_angle);                    // wall->ramp gap at ball centre, no towel
yp     = standoff;                                 // pinch wall (towel line)

y_in_top = -(glass_t + 2*liner + fit_top) + liner; // inner face of channel at the top
y_in_tip = -(glass_t + 2*liner - preload) + liner; // ...and at the tip (squeeze)
y_sad_l  = y_in_top - leg_in_t;
y_sad_r  = liner + mast_t;

// The whole top edge is one straight line, rising at the luff angle.
z_A = bridge_t + 1.5;
function top(y) = z_A + (y - y_sad_l)*tj;

z_pt   = top(yp) - roof;                           // pocket ceiling at the pinch wall
z_rest = z_pt - 2 - R - travel;                    // ball centre, no towel
z_bot  = z_rest - R - 3;                           // pocket mouth
function gap(z) = g_rest + (z - z_rest)*ta;        // pocket width at height z
function ceil_r(z, i=0) = i > 4 ? z : ceil_r(top(yp + gap(z)) - roof, i+1);
z_ptr  = ceil_r(z_pt);                             // ceiling where it meets the ramp
function face_y(z) = yp + gap(z) + wall/cos(ramp_angle);   // head's outer (room) face

// Knee brace: from the mast foot up to the head's glass-side wall.
z_jibbot_head = top(yp - wall) - jib_tip;
z_node = z_bot + node_frac*(z_jibbot_head - z_bot);
y_foot = liner + mast_t/2;
z_foot = z_node - (yp - wall - y_foot)*tan(brace_angle);

// ---------------- helpers ----------------
module smooth(r, f) { offset(r=r) offset(delta=-r) offset(r=-f) offset(delta=f) children(); }

// Rounded extrusion. The bed-side edge uses a 45-degree-limited fillet so it
// prints cleanly; the top edge is a true fillet.
function inset_top(d, r) = r - sqrt(max(0, r*r - (r-d)*(r-d)));
function inset_bot(d, r) = let(d0 = r*(1 - 1/sqrt(2)))
    d >= d0 ? inset_top(d, r) : (r - r/sqrt(2)) + (d0 - d);

module rounded_extrude(h, r, steps=round_steps) {
    if (edge_style == "chamfer") {
        // 45-degree chamfers both faces: built as two lofted hulls per convex
        // piece would be ideal, but OpenSCAD can't loft concave shapes, so
        // use fine slices (one per ~0.2 mm layer).
        n  = max(2, ceil(r/0.2));
        dz = r/n;
        for (i = [0:n-1]) {
            translate([0,0,i*dz]) linear_extrude(dz + eps, convexity = 12)
                offset(delta = -(r - (i + 0.5)*dz)) children();
            translate([0,0,h - (i+1)*dz]) linear_extrude(dz + eps, convexity = 12)
                offset(delta = -(r - (i + 0.5)*dz)) children();
        }
        translate([0,0,r]) linear_extrude(h - 2*r, convexity = 12) children();
    } else {
        dz = r/steps;
        for (i = [0:steps-1]) {
            translate([0,0,i*dz]) linear_extrude(dz + eps, convexity = 12)
                offset(delta = -inset_bot(i*dz + dz/2, r)) children();
            translate([0,0,h - (i+1)*dz]) linear_extrude(dz + eps, convexity = 12)
                offset(delta = -inset_top(i*dz + dz/2, r)) children();
        }
        translate([0,0,r]) linear_extrude(h - 2*r, convexity = 12) children();
    }
}

// ---------------- 2D profile (x = away from glass, y = up) ----------------
module pocket_core() {
    polygon([[yp, z_bot], [yp + gap(z_bot), z_bot],
             [yp + gap(z_ptr), z_ptr], [yp, z_pt]]);
}

module pocket_2d() {            // the cavity, open at the bottom
    offset(r=3) offset(delta=-3)
        polygon([[yp, z_bot - 8], [yp + gap(z_bot - 8), z_bot - 8],
                 [yp + gap(z_ptr), z_ptr], [yp, z_pt]]);
}

function nose_z(z, i=0) = i > 6 ? z : nose_z(top(face_y(z)), i+1);
z_nose = nose_z(z_pt);

// Head block: walls around the pocket, top on the jib line, raked outer face,
// every corner rounded so the jib ends in a soft nose.
module head_2d() {
    yl = yp - wall;
    zb = z_bot - wall;
    offset(r = nose_r) offset(delta = -nose_r)
        polygon([[yl, zb], [face_y(zb), zb], [face_y(z_nose), z_nose], [yl, top(yl)]]);
}

module jib_2d() {               // ends inside the head; the head shapes the nose
    ye = yp + 6;
    polygon([[y_sad_l, top(y_sad_l)],
             [ye,      top(ye)],
             [ye,      top(ye) - jib_tip - 6],
             [yp - wall + 0.5, top(yp - wall) - jib_tip],
             [y_sad_r, top(y_sad_r) - jib_root],
             [y_sad_l, bridge_t - 1]]);
}

module saddle_mast_2d() {
    translate([y_sad_l, -leg_len]) square([y_sad_r - y_sad_l, leg_len + bridge_t + 1]);
    translate([liner, z_foot - strut_t/2]) square([mast_t, -z_foot + strut_t/2 + 1]);
}

module brace_2d() {
    hull() {
        translate([y_foot, z_foot]) circle(d = strut_t);
        translate([yp - wall + strut_t/2 - 0.5, z_node]) circle(d = strut_t);
    }
}

module outline_2d() {
    smooth(r = corner_r, f = joint_r) union() {
        saddle_mast_2d();
        jib_2d();
        brace_2d();
        head_2d();
    }
}

module channel_2d() {
    polygon([
        [liner, 0],
        [liner, -leg_len + 3],
        [liner + relief, -leg_len + 1],              // mast relief: only the clamp
        [liner + relief, z_foot + foot_h + 2],       // and the foot touch the glass
        [liner, z_foot + foot_h],
        [liner, z_foot - 30],
        [y_sad_l - 10, z_foot - 30],
        [y_sad_l - 10, -leg_len - eps],
        [y_in_tip - flare, -leg_len - eps],
        [y_in_tip, -leg_len + flare_h],
        [y_in_top, 0]]);
}

// What gets removed in the pocket section: everything outside the profile-
// minus-cavity, with that shape's corners rounded so the lips of the mouth
// (where the towel bends) come out smooth. Built as "big minus keep" so it
// never produces sliver polygons.
module pocket_cut_2d() {
    difference() {
        offset(delta = 3) outline_2d();
        offset(r = 1.5) offset(delta = -1.5) difference() { outline_2d(); pocket_2d(); }
    }
}

// Window in each side wall, a slanted slot that follows the path the ball's
// centre takes as thicker towel goes in. 7 mm wide: the ball stays put.
module window_2d(w = 7) {
    hull() {
        translate([yp + R - 0.5,             z_rest - 1.5])          circle(d = w);
        translate([yp + R + towel_max - 0.5, z_rest + travel - 0.5]) circle(d = w);
    }
}

// Recessed web on the jib and brace (not the saddle, mast or head).
module web_pockets_2d() {
    offset(r = 1) offset(delta = -1)          // drop slivers, round the ends
    difference() {
        offset(delta = -rim) outline_2d();
        offset(delta = rim) head_2d();
        translate([y_sad_l - 10, -leg_len - 10]) square([y_sad_r - y_sad_l + 10 + 6, 100]);
        translate([y_sad_l - 10, z_foot - 30]) square([y_sad_r - y_sad_l + 10 + 9, 100]);
    }
}

// ---------------- 3D parts ----------------
pocket_z0 = side_wall;                     // pocket floor while printing
pocket_h  = ball_d + ball_clear;
pause_z   = pocket_z0 + pocket_h;          // roof starts here

cap_d  = ball_d + 1;
cap_cz = z_pt - R - 2.5;
cap_cy = yp + gap(cap_cz)/2;

module clip() {
    difference() {
        rounded_extrude(W, edge_r) outline_2d();
        translate([0,0,-1]) linear_extrude(W + 2, convexity = 12) channel_2d();
        if (web_pockets) for (z = [-1, W - pocket_d])
            translate([0,0,z]) linear_extrude(pocket_d + 1, convexity = 12) web_pockets_2d();
        translate([0,0,pocket_z0]) linear_extrude(pocket_h, convexity = 12) pocket_cut_2d();
        if (window)
            translate([0, 0, -1]) linear_extrude(W + 2, convexity = 12)
                intersection() { window_2d(); offset(delta = -1.5) pocket_core(); }
        if (ball_install == "cap")
            translate([cap_cy, cap_cz, pocket_z0 + 1]) cylinder(d = cap_d, h = W);
    }
}

module cap() {   // glue-in plug for ball_install = "cap"
    t = W - pocket_z0 - pocket_h;
    cylinder(d1 = cap_d - 0.25 - 0.8, d2 = cap_d - 0.25, h = 0.4);
    translate([0,0,0.4]) cylinder(d = cap_d - 0.25, h = t - 0.4);
}

module ball() { sphere(d = ball_d, $fn = 64); }

// ---------------- echo the numbers you need ----------------
echo(str("Body: ", round(W*10)/10, " mm wide (along glass); towel hangs ",
         standoff, " mm off the glass"));
echo(str("Needs ", ceil(z_nose + 2), " mm clear above the glass top; mast reaches ",
         round(-z_foot + strut_t/2), " mm down the glass"));
echo(str("Ball rest centre at ", round(z_rest*10)/10, " mm (glass top = 0); mouth at ",
         round(z_bot*10)/10));
if (ball_install == "pause")
    echo(str(">>> PAUSE the print at Z = ", pause_z,
             " mm (before the first layer above that), drop in the ", ball_d, " mm ball, resume."));

// ---------------- output ----------------
module glass_mock() {
    color([0.75, 0.9, 0.95, 0.35])
        translate([-glass_t, -260, -260]) cube([glass_t, 300, 260]);
}

module towel_mock(d=2.2) {
    // one corner pinched between ball and pinch wall, single layer hanging free
    zb = z_rest + d/ta;
    color([0.55, 0.66, 0.80])
        translate([yp + 0.05, 0, 0]) rotate([90, 0, 90]) linear_extrude(d, convexity = 12)
            polygon([[W/2 - 3, zb + 3], [W/2 - 3, z_bot - 170], [-260, z_bot - 215],
                     [-260, z_bot - 40], [-120, z_bot - 8], [-W/2 + 1, zb + 3]]);
}

module assembled() {
    rotate([90,0,0]) translate([0,0,-W/2]) color(body_colour) clip();
    d = 2.2;
    zb = z_rest + d/ta;
    color(ball_colour) translate([yp + d + R, 0, zb]) ball();
    glass_mock();
    towel_mock(d);
}

if (part == "assembly")         assembled();
else if (part == "clip")        clip();
else if (part == "ball")        translate([0,0,R]) ball();
else if (part == "cap")         cap();
else if (part == "print_plate") { clip(); if (ball_install == "cap") translate([-25, 40, 0]) cap(); }
