# The gas station's store: attribution

The store Ethan walks into and pays in, in Mission 3 (the author, 2026-12-20, watching the
walkthrough film: "the drocery store is fake as fuck. get already available assets where ethan
can walk into and pay. add a new cashier character."). Each model was fetched through the Blender
MCP add-on's Sketchfab import by Claude Code on 2026-12-20; the raw files are in
`source_assets/sketchfab/snack_shelf/`, `drinks_cooler/`, `shop_counter/` and `cash_register/`
(not in Git). Each is converted by `tools/art/convert_station_store.py`: sized to the real thing,
slimmed, its textures at most 1024 pixels (the register's 512) as WebP, its parts joined into one;
placed by `town_station.gd`'s `_furnish`. All are licensed CC BY 4.0
(https://creativecommons.org/licenses/by/4.0/).

- `snack_shelf/snack_shelf.glb`: "Snack Aisle Shelf 3D Model" by qanitaarif0207,
  https://sketchfab.com/3d-models/bb33ff49ced440778ebc2a567fab1fc7 (its mesh made with Tripo by
  its author, as its node names show). Changed: sized 1.52 m tall (a 60 in gondola), slimmed to
  4,000 triangles; seventeen in the store: two gondola runs back to back, three along the west
  wall, two behind the counter.
- `drinks_cooler/drinks_cooler.glb`: "Commercial Fridge" by foon.,
  https://sketchfab.com/3d-models/2174e1e4f1f24f1a95aa110ee060f473. Changed: sized 2.0 m tall (a
  one-door glass merchandiser's 78 5/8 in), its glass's tint image (an indexed-colour image Blender
  could not write as WebP) replaced by a clear tint; eight along the back wall.
- `shop_counter/shop_counter.glb`: "Counter" by gorzi90,
  https://sketchfab.com/3d-models/47e1be52888640f89ab6dd8eeb008b35. Changed: sized 0.915 m tall (a
  sales counter's 36 in), slimmed to 4,016 triangles; its doors and drawer on the cashier's side.
- `cash_register/cash_register.glb`: "Cash Register" by wasabicats,
  https://sketchfab.com/3d-models/87562962d47e48b28cc1b874fa46a47f. Changed: sized 0.42 m across;
  on the counter.
