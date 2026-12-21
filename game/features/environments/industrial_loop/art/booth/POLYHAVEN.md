# Poly Haven assets

Downloaded by `tools/assets/fetch_polyhaven.py` from the Poly Haven API.
All Poly Haven assets are CC0 (public domain): https://polyhaven.com/license
Attribution is not required; authors are recorded for credits.

| Type | Asset | Name | Resolution | Authors | Bytes |
| --- | --- | --- | --- | --- | --- |
| models | [security_camera_01](https://polyhaven.com/a/security_camera_01) | Security Camera 01 | 1k | Alexander Otterbeck, Yann Kervran | 1759323 |
| models | [exterior_aircon_unit](https://polyhaven.com/a/exterior_aircon_unit) | Exterior Aircon Unit | 1k | Monsta3D | 7667928 |
| models | [wall_clock](https://polyhaven.com/a/wall_clock) | Wall Clock | 1k | PierreB3D | 1564880 |
| models | [office_notepads](https://polyhaven.com/a/office_notepads) | Office Notepads | 1k | Ulan Cabanilla | 1332895 |
| models | [modified_thermos](https://polyhaven.com/a/modified_thermos) | Modified Thermos | 1k | Alex Weber | 2329536 |
| models | [medical_box](https://polyhaven.com/a/medical_box) | Medical Box | 1k | Ulan Cabanilla | 1975384 |

## Local names

The files are named for what they are in the game (`docs/DEVELOPMENT.md`, Naming; renamed by
`tools/assets/name_polyhaven_assets.py`). Each row's catalog ID is the asset linked above.

| Poly Haven asset | Here |
| --- | --- |
| security_camera_01 | `models/security_camera/` |
| exterior_aircon_unit, its texture sets `_01`, `_02`, `_rusted_01`, `_rusted_02` | `models/exterior_aircon_unit/textures/`: `casing`, `grille`, `rusted_casing`, `rusted_grille` (and `_01_opacity` as `grille_opacity`) |
