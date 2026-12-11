// =====================================================================
//  JIB  -  glass-top gravity towel bracket
//  ---------------------------------------------------------------------
//  A crane-style bracket that hooks over the top edge of a frameless
//  glass shower panel:
//
//    saddle ....... sits over the glass edge
//    legs ......... one down each face of the glass, the same length, each
//                   ending in a foot pad; the shower-side leg is sprung so
//                   the two pads clamp the glass
//    jib .......... straight arm, luffed up a few degrees, reaching out
//    knee brace ... diagonal strut from the mast foot up into the head,
//                   triangulating the whole thing like a shelf bracket
//    head ......... raked block holding a toothed roller on a toothed
//                   track: the gravity lock
//
//  Push a towel corner up into the slot under the head. The roller rolls
//  up its track out of the way; let go and the towel's weight rolls it back
//  down the wedge, so the harder the towel pulls the tighter it grips. The
//  towel hangs as one open layer ~45 mm off the glass instead of being
//  folded over a hook. Two brackets per towel (one per top corner) = flat
//  curtain hang; one = diamond hang.
//
//  Print: PETG/ASA, lying flat as exported, no supports. Pause at the
//         height echoed in the console and drop the roller in, standing on end.
//  Units: mm.
// =====================================================================

/* [Your glass] */
// Measured glass thickness (calipers on the top edge). 3/8" = 9.5, 1/2" = 12.7
glass_t   = 9.5;
// Thickness of any pad/tape you plan to stick inside EACH leg (0 = none)
liner     = 0;
// Spring squeeze at the shower-side foot pad (bigger = tighter on the glass)
preload   = 0.5;

/* [Towel grip] */
// Distance from the glass face to the hanging towel
standoff   = 45;
// Thickest towel bunch (squashed) the grip will take
towel_max  = 14;
// Roller pitch diameter
roller_d   = 22;
// Roller length = width of towel gripped
roller_len = 26;
// Wedge angle of the toothed track. Teeth stop the roller skidding; it locks while tan(angle/2) is below the towel-on-teeth friction (0.32 at 36)
grip_angle = 36;   // [26:1:42]

/* [Style] */
// Jib luff angle (how much the arm rises as it reaches out)
jib_angle   = 9;    // [0:1:18]
// Knee-brace angle from horizontal
brace_angle = 32;   // [22:1:50]
// Shower-side leg: "match" runs it as far down as the mast; "short" is a plain spring clip
inner_leg   = "match"; // [match, short]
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
// Slanted window in each side of the head: shows the roller, vents the pocket
window      = true;

/* [Output] */
part = "assembly"; // [assembly, clip, roller, print_plate]
// Towel thickness shown in the assembly view
show_towel  = 3;
// Preview colours only (assembly view)
body_colour   = [0.16, 0.16, 0.17];
roller_colour = [0.82, 0.84, 0.86];

/* [Hidden] */
$fa = 3; $fs = 0.3;
eps = 0.01;
round_steps = 14;    // slices per rounded edge (~0.25 mm, about one print layer)

// ---------------- saddle / legs ----------------
fit_top     = 0.4;   // extra room at the top of the glass channel
short_leg   = 26;    // shower-side leg length when inner_leg = "short"
mast_t      = 7;     // mast thickness (room side of the glass)
leg_in_t    = inner_leg == "match" ? mast_t : 4;   // shower-side leg thickness
bridge_t    = 4.5;   // material above the glass edge
flare_h     = 4;     // lead-in at the shower-side leg tip
flare       = 1.6;
relief      = 0.6;   // legs stand this far off the glass between clamp zone and foot
foot_h      = 9;     // foot pad height above the brace node
top_contact = 12;    // clamp zone just under the glass edge

// ---------------- jib / brace ----------------
jib_root  = 12;      // jib depth at the saddle
jib_tip   = 9;       // jib depth where it meets the head
strut_t   = 8;       // knee-brace thickness
rim       = 2.3;     // rim left around the web pockets
pocket_d  = 5;       // web pocket depth, each face
node_frac = 0.12;    // where the brace meets the head (0 = mouth, 1 = jib)

// ---------------- head: roller + toothed track ----------------
tooth_h   = 0.7;     // tooth half-height: tips at pitch + h, roots at pitch - h
mesh_c    = 0.35;    // radial clearance between roller and track teeth
end_clear = 0.8;     // roller end play, each end
push      = 2;       // extra lift above towel_max before the roller meets the roof
funnel    = 3;       // lead-in flare of the room-side lip
funnel_h  = 4;
win_w     = 9;       // sight-window width (roller can't pass it)
wall      = 3.5;     // head walls
side_wall = 3;       // head side walls (bottom/top while printing)
roof      = 4;       // material between pocket ceiling and jib top

Rp      = roller_d/2;
Rt      = Rp + tooth_h;                       // tip radius
Rr      = Rp - tooth_h;                       // root radius
n_teeth = max(8, round(PI*roller_d/3));
pitch   = PI*roller_d/n_teeth;
ta = tan(grip_angle);  sa = sin(grip_angle);  ca = cos(grip_angle);
tj = tan(jib_angle);
u_trk = [sa, ca];                             // up the track
n_trk = [ca, -sa];                            // out of the pocket, into the track

pocket_h = roller_len + 2*end_clear;
W        = pocket_h + 2*side_wall;            // body width (along the glass)
yp       = standoff;                          // pinch wall = towel line

y_in_top = -(glass_t + 2*liner + fit_top) + liner;  // shower-side face of the slot, top
y_in_tip = -(glass_t + 2*liner - preload) + liner;  // ...at the foot pad (squeeze)
y_sad_l  = y_in_top - leg_in_t;
y_sad_r  = liner + mast_t;

// The whole top edge is one straight line, rising at the luff angle.
z_A = bridge_t + 1.5;
function top(y) = z_A + (y - y_sad_l)*tj;

// Roller centre for a towel of (squashed) thickness d: its tips touch the
// towel on the pinch wall, its teeth sit in the track.
d_top  = towel_max + push;
z_rest = top(yp + Rt + d_top) - roof - (Rt + 1.5)/cos(jib_angle) - d_top/ta;
function rc(d) = [yp + Rt + d, z_rest + d/ta];
y_v    = yp + 2*Rt + d_top + 1;               // pocket's room-side wall above the track

// Track: pitch line is Rp out from the roller-centre path.
t_tip  = -(tooth_h - mesh_c);                 // track tooth tips (towards the roller)
t_root =   tooth_h + mesh_c;                  // track tooth roots
P0     = rc(0) + Rp*n_trk;                    // pitch point with no towel
function trk(s, t) = P0 + s*u_trk + t*n_trk;
chord  = sqrt(Rt*Rt - pow(Rp + t_tip, 2));    // how far roller tips reach past the tip line
s_lo   = -(chord + 1);                        // track starts here...
s_E    = (y_v - P0.x - t_tip*ca)/sa;          // ...and ends at the wall above it
s_K    = (y_v - P0.x - t_root*ca)/sa;
z_lip  = z_rest - Rt;                         // throat = bottom of the roller at rest
s_D    = (z_lip - P0.y + t_tip*sa)/ca;
D      = trk(s_D, t_tip);                     // room-side lip of the throat
zb     = z_lip - funnel_h;                    // bottom of the head
F      = [D.x + funnel, zb];                  // room-side lip at the mouth
E      = trk(s_E, t_tip);
K      = trk(s_K, t_root);

// Head's raked room-side face: one wall thickness outside the line F-K.
hv     = (K - F)/norm(K - F);
ho     = [hv.y, -hv.x];
Fo     = F + wall*ho;
function face_at(z) = Fo.x + (z - Fo.y)*hv.x/hv.y;
y_out  = y_v + wall;
z_knee = Fo.y + (y_out - Fo.x)*hv.y/hv.x;

// Knee brace: from the mast foot up to the head's glass-side wall.
z_jibbot_head = top(yp - wall) - jib_tip;
z_node = zb + node_frac*(z_jibbot_head - zb);
y_foot = liner + mast_t/2;
z_foot = z_node - (yp - wall - y_foot)*tan(brace_angle);
z_end  = inner_leg == "match" ? z_foot - strut_t/2 : -short_leg;   // bottom of both legs
z_pad  = z_foot + foot_h;                                          // top of the foot pads

// ---------------- helpers ----------------
module smooth(r, f) { offset(r=r) offset(delta=-r) offset(r=-f) offset(delta=f) children(); }

// Rounded extrusion. The bed-side edge uses a 45-degree-limited fillet so it
// prints cleanly; the top edge is a true fillet.
function inset_top(d, r) = r - sqrt(max(0, r*r - (r-d)*(r-d)));
function inset_bot(d, r) = let(d0 = r*(1 - 1/sqrt(2)))
    d >= d0 ? inset_top(d, r) : (r - r/sqrt(2)) + (d0 - d);

module rounded_extrude(h, r, steps=round_steps) {
    if (edge_style == "chamfer") {
        // 45-degree chamfers both faces, in fine slices (one per ~0.2 mm layer):
        // OpenSCAD can't loft concave shapes.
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
// The roller pocket, open at the bottom. Its room side runs along the track's
// tooth-tip line; the tooth gaps are cut separately so no rounding touches them.
module pocket_poly() {
    F2 = F + (F - D)*2.5;                     // carry the funnel on through the bottom
    polygon([[yp, F2.y], F2, D, E, [y_v, top(y_v) - roof], [yp, top(yp) - roof]]);
}
module pocket_2d() { offset(r = 3) offset(delta = -3) pocket_poly(); }

module track_gaps_2d() {
    n = ceil((s_E - s_lo)/pitch) + 1;
    intersection() {
        union() for (k = [0:n-1]) let(s = s_lo + k*pitch)
            polygon([trk(s, t_tip - 0.3), trk(s + pitch/2, t_root), trk(s + pitch, t_tip - 0.3)]);
        translate([yp, zb - 50]) square([y_v - yp, 200]);
    }
}

// Head block: walls around the pocket, top on the jib line, raked room-side
// face turning vertical at the knee, every corner rounded.
module head_2d() {
    yl = yp - wall;
    offset(r = nose_r) offset(delta = -nose_r)
        polygon([[yl, zb], [face_at(zb), zb], [y_out, z_knee], [y_out, top(y_out)], [yl, top(yl)]]);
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

// Saddle block, shower-side leg and mast as solid slabs; channel_2d() carves
// the glass slot out of them afterwards.
module saddle_mast_2d() {
    translate([y_sad_l, -top_contact - 6]) square([y_sad_r - y_sad_l, top_contact + 6 + bridge_t + 1]);
    hull() {                                   // shower-side leg, round-ended like the mast
        translate([y_sad_l, z_end + leg_in_t/2])
            square([y_in_tip + 2 - y_sad_l, -z_end - leg_in_t/2 + bridge_t + 1]);
        translate([y_sad_l + leg_in_t/2, z_end + leg_in_t/2]) circle(d = leg_in_t);
    }
    translate([liner, z_foot]) square([mast_t, -z_foot + 1]);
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

// Glass slot. Each leg touches the glass only in the clamp zone under the edge
// and at its foot pad; the faces between are relieved. The shower-side pad is
// set in by the preload, so the leg springs onto the glass.
module channel_2d() {
    if (inner_leg == "match")
        polygon([
            [liner, 0],
            [liner, -top_contact],
            [liner + relief, -top_contact - 2],
            [liner + relief, z_pad + 2],
            [liner, z_pad],
            [liner, z_end - 30],
            [y_sad_l - 10, z_end - 30],
            [y_sad_l - 10, z_end - eps],
            [y_in_tip - flare, z_end - eps],
            [y_in_tip, z_end + flare_h],
            [y_in_tip, z_pad],
            [y_in_top - relief, z_pad + 2],
            [y_in_top - relief, -top_contact - 2],
            [y_in_top, -top_contact],
            [y_in_top, 0]]);
    else
        polygon([
            [liner, 0],
            [liner, -short_leg + 3],
            [liner + relief, -short_leg + 1],
            [liner + relief, z_pad + 2],
            [liner, z_pad],
            [liner, z_foot - 30],
            [y_sad_l - 10, z_foot - 30],
            [y_sad_l - 10, -short_leg - eps],
            [y_in_tip - flare, -short_leg - eps],
            [y_in_tip, -short_leg + flare_h],
            [y_in_top, 0]]);
}

// What gets removed in the pocket section: everything outside the profile-
// minus-cavity, with that shape's corners rounded so the lips of the mouth
// (where the towel bends) come out smooth. Built as "big minus keep" so it
// never produces sliver polygons. Then the track's tooth gaps.
module pocket_cut_2d() {
    difference() {
        offset(delta = 3) outline_2d();
        offset(r = 1.5) offset(delta = -1.5) difference() { outline_2d(); pocket_2d(); }
    }
    track_gaps_2d();
}

// Window in each side wall, a slanted slot along the path the roller's
// centre takes as thicker towel goes in.
module window_2d() {
    intersection() {
        hull() { translate(rc(0)) circle(d = win_w); translate(rc(towel_max)) circle(d = win_w); }
        offset(delta = -2) pocket_poly();
    }
}

// Recessed web on the jib and brace (not the saddle, legs or head).
module web_pockets_2d() {
    offset(r = 1) offset(delta = -1)          // drop slivers, round the ends
    difference() {
        offset(delta = -rim) outline_2d();
        offset(delta = rim) head_2d();
        translate([y_sad_l - 10, z_end - 10]) square([y_sad_r - y_sad_l + 10 + 6, 200]);
        translate([y_sad_l - 10, z_foot - 30]) square([y_sad_r - y_sad_l + 10 + 9, 100]);
    }
}

// ---------------- 3D parts ----------------
pocket_z0 = side_wall;                     // pocket floor while printing
pause_z   = pocket_z0 + pocket_h;          // roof starts here

module clip() {
    difference() {
        rounded_extrude(W, edge_r) outline_2d();
        translate([0,0,-1]) linear_extrude(W + 2, convexity = 12) channel_2d();
        if (web_pockets) for (z = [-1, W - pocket_d])
            translate([0,0,z]) linear_extrude(pocket_d + 1, convexity = 12) web_pockets_2d();
        translate([0,0,pocket_z0]) linear_extrude(pocket_h, convexity = 12) pocket_cut_2d();
        if (window)
            translate([0, 0, -1]) linear_extrude(W + 2, convexity = 12) window_2d();
    }
}

module roller_2d() {
    polygon([for (i = [0:2*n_teeth - 1]) let(a = i*180/n_teeth, r = i % 2 == 0 ? Rt : Rr)
             [r*cos(a), r*sin(a)]]);
}

// Toothed roller, printed standing on end. Chamfered ends.
module roller() {
    ch = 0.8;
    intersection() {
        linear_extrude(roller_len, convexity = 4) roller_2d();
        rotate_extrude($fn = 96)
            polygon([[0, 0], [Rt - ch, 0], [Rt + 0.5, ch + 0.5], [Rt + 0.5, roller_len - ch - 0.5],
                     [Rt - ch, roller_len], [0, roller_len]]);
    }
}

// Roller in place in the clip's own frame, for a towel of thickness d, turned
// so a tooth gap sits over the nearest track tooth (meshed).
function roll_angle(d) = let(sc = d/sa, r = sc - s_lo, delta = r - floor(r/pitch)*pitch)
    -grip_angle - delta/Rp*180/PI - 180/n_teeth;
module roller_in_clip(d) {
    c = rc(d);
    translate([c.x, c.y, pocket_z0 + end_clear]) rotate([0, 0, roll_angle(d)]) roller();
}

// ---------------- echo the numbers you need ----------------
echo(str("Body: ", round(W*10)/10, " mm wide (along glass); towel hangs ",
         standoff, " mm off the glass"));
echo(str("Grip: towel up to ", towel_max, " mm squashed; mouth ", round(F.x - yp), " x ",
         pocket_h, " mm, throat ", round(D.x - yp)));
echo(str("Needs ", ceil(top(y_out)) + 1, " mm clear above the glass top; ",
         inner_leg == "match" ? str("both legs reach ", round(-z_end))
                              : str("mast reaches ", round(-z_foot + strut_t/2), ", shower-side leg ", short_leg),
         " mm down the glass"));
echo(str(">>> PAUSE the print at Z = ", pause_z,
         " mm (before the first layer above that), stand the roller on end in the pocket, resume."));
echo(str("GEOM W=", W, " yp=", yp, " Rt=", Rt, " ta=", ta, " z_rest=", z_rest, " zb=", zb,
         " z_end=", z_end, " glass_t=", glass_t, " y_out=", y_out, " pz0=", pocket_z0 + end_clear));

// ---------------- output ----------------
module glass_mock() {
    color([0.75, 0.9, 0.95, 0.35])
        translate([-glass_t, -260, -260]) cube([glass_t, 300, 260]);
}

module towel_mock(d=3) {
    // one corner pinched between roller and pinch wall, single layer hanging free
    zt = rc(d).y + 4;
    color([0.55, 0.66, 0.80])
        translate([yp + 0.05, 0, 0]) rotate([90, 0, 90]) linear_extrude(d, convexity = 12)
            polygon([[W/2 - 3, zt], [W/2 - 3, zb - 170], [-260, zb - 215],
                     [-260, zb - 40], [-120, zb - 8], [-W/2 + 1, zt]]);
}

module assembled() {
    rotate([90,0,0]) translate([0,0,-W/2]) {
        color(body_colour) clip();
        color(roller_colour) roller_in_clip(show_towel);
    }
    glass_mock();
    towel_mock(show_towel);
}

if (part == "assembly")           assembled();
else if (part == "clip")          clip();
else if (part == "roller")        roller();
else if (part == "roller_placed") roller_in_clip(show_towel);
else if (part == "print_plate")   { clip(); translate([y_out + 22, 0, 0]) roller(); }
