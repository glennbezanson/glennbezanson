# JIB: glass-top gravity towel bracket

A 3D-printed bracket that hooks over the top edge of a frameless glass shower
panel and holds a towel **by one corner**, about 45 mm off the glass. The towel
hangs as one open layer instead of being folded over a hook, so quick-dry towels
can actually dry.

![Black bracket on glass, hero view](images/render_black_hero.jpg)

![Side profile](images/render_black_side.jpg)

## How it works

![Section through the bracket](images/how_it_works.png)

- **Saddle.** Sits over the glass edge. The shower-side leg is angled slightly
  inward, so it springs onto the glass and stays put.
- **Mast and foot pad.** Run down the room side of the glass. Only the clamp
  zone and the foot pad touch the glass; the face between them is relieved
  0.6 mm.
- **Jib, knee brace and head.** The jib is luffed up 9°. The brace
  triangulates the jib like a shelf bracket, so the towel's weight goes into
  the glass face through the foot instead of trying to twist the clip off.
- **Gravity lock.** Inside the head, a 16 mm ball sits in a wedge that narrows
  downward at 16°. Push the towel corner up into the slot underneath and the
  ball rolls up out of the way. Let go, and the towel's weight drags the ball
  down into the wedge. The harder the towel pulls, the tighter the grip. The
  wedge self-locks whenever friction is above tan(8°) ≈ 0.14, and cotton on
  glass, steel or PETG is well above that.
- **To take the towel off,** pull it out toward you, away from the glass. The
  fabric wraps under the ball and lifts it out of the wedge.
- **Sight window.** A slanted slot on each side follows the ball's path. It
  shows the marble and lets the pocket air out.

## Files

| File | What |
|---|---|
| `glass_towel_clip.scad` | Parametric source (OpenSCAD, Customizer-ready) |
| `stl/jib_towel_bracket_glass_3-8in_9.5mm.stl` | Bracket for 3/8" (9.5 mm) glass |
| `stl/jib_towel_bracket_glass_1-2in_12.7mm.stl` | Bracket for 1/2" (12.7 mm) glass |
| `stl/jib_towel_bracket_glass_3-8in_9.5mm_CAP-VERSION.stl` | No-pause version: the ball goes in through a side hole... |
| `stl/cap_for_cap_version.stl` | ...which this plug closes (press fit plus a drop of CA glue) |
| `stl/ball_16mm_printable.stl` | Printable ball, if you don't use a marble or steel ball |

## 1. Measure your glass

Measure the top edge with calipers. Most US frameless glass is 3/8" (9.5 mm)
or 1/2" (12.7 mm), and there's an STL for each. For any other thickness, set
`glass_t` in the `.scad` file and export it again. The spring leg absorbs about
±0.4 mm.

## 2. What you need

- **Filament:** PETG or ASA. Don't use PLA: it creeps under steady load in a
  warm, humid bathroom.
- **A 16 mm ball,** one per bracket:
  - a **5/8" chrome or stainless steel ball bearing.** This is the luxe option:
    it matches brushed-nickel or chrome fixtures.
  - a standard **16 mm glass marble.**
  - `ball_16mm_printable.stl`, printed in PETG or TPU.

  Measure your ball. If it isn't 16 mm, set `ball_d`.

## 3. Print

- Print it as exported, lying flat on its side. No supports needed.
- Use 0.2 mm layers, 4 perimeters and 25–30 % gyroid infill.
- **Pause at Z = 20.0 mm**, just before the first layer above 20 mm, and drop
  the ball into the pocket. Then resume.
  - PrusaSlicer/OrcaSlicer/Bambu Studio: right-click the layer slider at the
    first layer above 20 mm and choose "Add pause".
  - Cura: Extensions → Post Processing → "Pause at height".
- The pocket roof is an internal bridge (up to ~28 mm). A little sag there is harmless,
  because the ball rolls on the side walls.
- If your printer can't pause, use the CAP-VERSION STL and the cap.
- Colour suggestion: matte black or warm white with a chrome ball.

![White version](images/render_white_hero.jpg)

## 4. Hang it

- Slide the bracket down over the top edge of the **fixed** panel, with the
  head on the dry (bathroom) side. Keep it clear of the wall clamp hardware.
- It needs about 23 mm of clearance above the glass. The mast reaches about
  60 mm down the glass.
- **Flat, curtain-style hang:** use two brackets per towel, set a little
  narrower than the towel's width, one on each top corner.
- **Diamond hang:** use one bracket per towel, on one corner.
- **To load,** pinch the towel corner and push it straight up into the slot
  under the head, 2–3 cm deep, then let go.

## Tuning (in the `.scad` Customizer)

| Parameter | Default | Effect |
|---|---|---|
| `glass_t` | 9.5 | Your measured glass thickness |
| `preload` | 0.5 | Spring squeeze at the leg tip. Raise it if the bracket slides too easily |
| `liner` | 0 | Thickness of felt or silicone tape you stick inside each leg |
| `ball_d` | 16 | Ball diameter |
| `towel_max` | 8 | Thickest towel bunch the grip accepts. Raise it for plush towels |
| `standoff` | 45 | Distance between the glass and the towel |
| `jib_angle` / `brace_angle` | 9 / 32 | Luff of the jib, slope of the knee brace |
| `edge_style`, `edge_r`, `corner_r`, `joint_r`, `nose_r` | fillet, 3.5, 3.4, 7, 6.5 | Soft cast look by default. Use `chamfer` with small radii for crisp machined |
| `web_pockets` | false | I-beam style recessed web on the jib and brace |
| `ball_install` | pause | `cap` = no-pause version |

Status: designed and checked in CAD (meshes are watertight; the ball fits and
travels clear). It hasn't been printed yet. Print one, hang a wet towel on it
for a day, then print the set.
