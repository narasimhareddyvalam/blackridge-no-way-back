# Scripted SUV attribution

The black SUV in `escalade/` is adapted from:

- **Title:** "2021 Cadillac Escalade"
- **Author:** David_Holiday (Sketchfab)
- **Source:** https://sketchfab.com/3d-models/8330bdf5cbaf4e25a9031990ca8621de
- **Licence:** Creative Commons Attribution 4.0 International,
  https://creativecommons.org/licenses/by/4.0/
- **Fetched:** 2026-12-20, through the Blender MCP add-on's Sketchfab import, by Claude Code at the
  author's word ("download the cars from internet, nice looking large suvs realistic cars"). The
  raw download, exported from Blender as imported, is
  `source_assets/sketchfab/escalade/escalade.glb` (not in Git).

Blackridge is not affiliated with Cadillac or General Motors.

## Changes

Claude Code made these changes on 2026-12-20 with `tools/art/convert_suv.py`:

- **Size and direction:** scaled by its length alone to GM's 5,382 mm (GM's "2021 Escalade
  specifications chart": wheelbase 3,071 mm, width 2,059 mm, height 1,948 mm, P275/50R22 tyres);
  its wheelbase comes out at 3,055 mm, its tyres at 834 mm, its body 2,089 mm wide without the
  mirrors and 1,970 mm high. Turned to face the game's forward direction (-Z), stood on its tyres.
- **Split into parts:** the body; the door mirrors; the four wheels; each head lamp and each tail
  lamp, which the game lights (`scripted_suv.gd`).
- **Removed:** the cabin (seats, dash, screens, trim, speaker grilles) and the spare wheel under
  the floor, which the tinted windows and the floor hide.
- **Repainted:** the body black (a black metallic paint, in place of the model's red); the black
  trim, chrome and tyres given their gloss; the windows made dark tinted glass, opaque. The
  shades are Claude Code's choice; the model's own colours are flat.
- **Slimmed:** from 678,830 triangles to 89,666; its one texture, the number plates, kept at its
  own 512 by 256 pixels, as WebP.
