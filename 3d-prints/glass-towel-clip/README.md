# JIB: glass-top gravity towel bracket

A 3D-printed bracket that hooks over the top edge of a frameless glass shower
panel and holds a towel **by one corner**, about 45 mm off the glass. The towel
hangs as one open layer instead of being folded over a hook, so quick-dry towels
can actually dry.

![Black bracket on glass, hero view](images/render_black_hero.jpg)

![Side profile](images/render_black_side.jpg)

![From the shower side: the inner leg matches the mast](images/render_black_shower.jpg)

## How it works

![Section through the bracket](images/how_it_works.png)

- **Saddle and twin legs.** The saddle sits over the glass edge, with one leg
  down each face of the glass. Both legs are the same length and end in matching
  rounded feet. Each leg touches the glass only in a clamp zone just under the
  edge and at its foot pad; the faces in between are relieved 0.6 mm. The
  shower-side pad is set in 0.5 mm, so that leg springs onto the glass and the
  two pads clamp it.
- **Jib, knee brace and head.** The jib is luffed up 9°. The brace
  triangulates the jib like a shelf bracket, so the towel's weight goes into
  the glass face through the room-side foot instead of trying to twist the
  clip off.
- **Gravity lock.** Inside the head, a 22 mm toothed roller sits on a toothed
  track that leans 36° and opens upward. Push a towel corner up into the slot
  underneath and the roller rolls up its track out of the way. Let go, and the
  towel's weight rolls it back down the wedge: the harder the towel pulls, the
  tighter the grip.
  - The track teeth stop the roller from skidding. It locks as long as the
    towel doesn't slip on the roller's teeth, which needs friction above
    tan(18°) ≈ 0.32. Teeth biting into terry or waffle weave give a lot more
    than that.
  - The mouth is 19 × 28 mm and the grip takes up to 14 mm of squashed towel.
- **To take the towel off,** pull it out toward you, away from the glass. The
  fabric wraps under the roller and rolls it up the track. If it's stubborn,
  push the corner up a little first.
- **Sight window.** A slanted slot in each side follows the roller's path. It
  shows the roller and lets the pocket air out.

## Files

| File | What |
|---|---|
| `glass_towel_clip.scad` | Parametric source (OpenSCAD, Customizer-ready) |
| `stl/jib_towel_bracket_glass_3-8in_9.5mm.stl` | Bracket for 3/8" (9.5 mm) glass |
| `stl/jib_towel_bracket_glass_1-2in_12.7mm.stl` | Bracket for 1/2" (12.7 mm) glass |
| `stl/jib_roller_22mm.stl` | The toothed roller. One per bracket, same for both glass sizes |

## 1. Measure your glass

Measure the top edge with calipers. Most US frameless glass is 3/8" (9.5 mm)
or 1/2" (12.7 mm), and there's an STL for each. For any other thickness, set
`glass_t` in the `.scad` file and export it again. The spring leg absorbs about
±0.4 mm.

## 2. Print

- **Filament:** PETG or ASA. Don't use PLA: it creeps under steady load in a
  warm, humid bathroom.
- **Roller:** print it standing on end, no supports, **100 % infill**. Its
  weight helps it drop onto the towel. Silk silver PETG gives the luxe,
  nickel-hardware look; matching the body colour looks good too.
- **Bracket:** print it as exported, lying flat on its side. No supports.
  Use 0.2 mm layers, 4 perimeters and 25–30 % gyroid infill.
- **Pause at Z = 30.6 mm**, just before the first layer above 30.6 mm. Stand the
  roller on end in the pocket, then resume.
  - PrusaSlicer/OrcaSlicer/Bambu Studio: right-click the layer slider at the
    first layer above 30.6 mm and choose "Add pause".
  - Cura: Extensions → Post Processing → "Pause at height".
- The pocket roof is an internal bridge (up to ~40 mm). Slow the bridge speed and
  turn the fan up. The roller sits 1.6 mm below the roof, so a little sag is
  harmless.
- Colour suggestion: matte black or warm white with a silver roller.

![White version](images/render_white_hero.jpg)

## 3. Hang it

- Slide the bracket down over the top edge of the **fixed** panel, with the
  head on the dry (bathroom) side. Keep it clear of the wall clamp hardware.
- It needs about 24 mm of clearance above the glass. Both legs reach 58 mm
  down the glass.
- **Flat, curtain-style hang:** use two brackets per towel, set a little
  narrower than the towel's width, one on each top corner.
- **Diamond hang:** use one bracket per towel, on one corner.
- **To load,** pinch the towel corner and push it straight up into the slot
  under the head, 3–4 cm deep, keeping it against the glass-side wall. Then let
  go.

## Tuning (in the `.scad` Customizer)

| Parameter | Default | Effect |
|---|---|---|
| `glass_t` | 9.5 | Your measured glass thickness |
| `preload` | 0.5 | Spring squeeze at the shower-side foot pad. Raise it if the bracket slides too easily |
| `liner` | 0 | Thickness of felt or silicone tape you stick inside each leg |
| `towel_max` | 14 | Thickest squashed towel bunch the grip accepts. The head grows with it |
| `roller_d` / `roller_len` | 22 / 26 | Roller pitch diameter and length (the width of towel gripped) |
| `grip_angle` | 36 | Track angle. Smaller grips harder but makes the head taller |
| `standoff` | 45 | Distance between the glass and the towel |
| `inner_leg` | match | `match` = shower-side leg as long as the mast; `short` = plain 26 mm spring clip |
| `jib_angle` / `brace_angle` | 9 / 32 | Luff of the jib, slope of the knee brace |
| `edge_style`, `edge_r`, `corner_r`, `joint_r`, `nose_r` | fillet, 3.5, 3.4, 7, 6.5 | Soft cast look by default. Use `chamfer` with small radii for crisp machined |
| `web_pockets` | false | I-beam style recessed web on the jib and brace |

Status: designed and checked in CAD (meshes are watertight; the roller rolls
the full length of its track without touching anything but its teeth). It
hasn't been printed yet. Print one, hang a wet towel on it for a day, then
print the set.
