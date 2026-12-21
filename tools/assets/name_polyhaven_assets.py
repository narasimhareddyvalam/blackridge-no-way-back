"""Gives the Poly Haven assets the game uses names that say what they are.

tools/assets/fetch_polyhaven.py saves each asset under its catalog ID ("barrel_03", "fern_02"),
whose number only tells one catalog entry from another. This renames each such folder and its
files to the thing it is in the game ("steel_drum", "fern"), keeping Poly Haven's map suffixes
(_diff, _nor_gl, _arm, _rough, _opacity and the resolution). The catalog ID stays in the asset
lists in tools/assets/*.json, which fetch by it, and in each POLYHAVEN.md, which links to it.
For every renamed file this:
1. moves the folder and the files with `git mv`, so their import settings and uids stay;
2. points the .gltf files' "uri" fields and the .import files at the new names;
3. replaces the catalog ID in the scripts and scenes under game/ and tools/ that name it.
Run it again after fetching; it skips what is already named. Then run Godot's import
(`Godot --headless --path game --import`) and tools/tests/check_names.py.
Usage, from the repository root: python3 tools/assets/name_polyhaven_assets.py
"""

from pathlib import Path
import re
import subprocess


ROOT = Path(__file__).resolve().parents[2]
FEATURES = ROOT / 'game/features'
DEPOT = 'environments/depot_yard/polyhaven/'
LOOP = 'environments/industrial_loop/polyhaven/'
BOOTH = 'environments/industrial_loop/art/booth/models/'
ASSETS = [
    (DEPOT + 'models', 'barrel_03', 'steel_drum'),
    (DEPOT + 'models', 'cardboard_box_01', 'cardboard_box'),
    (DEPOT + 'models', 'utility_box_01', 'blue_utility_box'),
    (DEPOT + 'textures', 'asphalt_02', 'asphalt'),
    (DEPOT + 'textures', 'concrete_floor_worn_001', 'worn_concrete_floor'),
    (DEPOT + 'textures', 'concrete_wall_006', 'concrete_wall'),
    (DEPOT + 'textures', 'metal_plate_02', 'rusty_metal_plate'),
    (LOOP + 'models', 'dry_branches_medium_01', 'dry_branches'),
    (LOOP + 'models', 'fern_02', 'fern'),
    (LOOP + 'models', 'rock_moss_set_02', 'mossy_rocks'),
    (LOOP + 'models', 'tree_stump_01', 'tree_stump'),
    (LOOP + 'models', 'utility_box_02', 'green_utility_box'),
    (LOOP + 'models', 'wine_bottles_01', 'wine_bottles'),
    (LOOP + 'textures', 'brushed_concrete_03', 'brushed_concrete'),
    (LOOP + 'textures', 'forest_leaves_04', 'forest_leaves'),
    (LOOP + 'textures', 'rock_wall_02', 'rock_wall'),
    (BOOTH, 'security_camera_01', 'security_camera'),
]
AIRCON = [('exterior_aircon_unit_01_opacity', 'exterior_aircon_unit_grille_opacity'),
          ('exterior_aircon_unit_01', 'exterior_aircon_unit_casing'),
          ('exterior_aircon_unit_02', 'exterior_aircon_unit_grille'),
          ('exterior_aircon_unit_rusted_01', 'exterior_aircon_unit_rusted_casing'),
          ('exterior_aircon_unit_rusted_02', 'exterior_aircon_unit_rusted_grille')]
FILES = [
    (DEPOT + 'models/exterior_aircon_unit', AIRCON),
    (BOOTH + 'exterior_aircon_unit', AIRCON),
    (LOOP + 'models/wine_bottles', [
        ('wine_bottles_label_clearwater_crystals_01', 'wine_bottles_label_clearwater_crystals'),
        ('wine_bottles_label_ftero_vinea_01', 'wine_bottles_label_ftero_vinea_cabernet'),
        ('wine_bottles_label_ftero_vinea_02', 'wine_bottles_label_ftero_vinea_champagne'),
        ('wine_bottles_label_intertwine_01', 'wine_bottles_label_intertwine')]),
    ('missions/last_run/art/home/textures', [('gravel_concrete_03', 'gravel_concrete')]),
]
CODE = ('.gd', '.tscn', '.tres', '.py')


def git(*arguments):
    subprocess.run(['git', *arguments], cwd=ROOT, check=True)


def resource(path):
    return 'res://' + str(path.relative_to(ROOT / 'game'))


def move(source, target):
    git('mv', str(source), str(target))
    settings = Path(str(target) + '.import')
    if Path(str(source) + '.import').exists():
        git('mv', str(source) + '.import', str(settings))
    if settings.exists():
        text = settings.read_text().replace(resource(source), resource(target))
        settings.write_text(text.replace(source.name, target.name))


def point_uris(folder, old, new):
    for model in folder.rglob('*.gltf'):
        text = model.read_text()
        updated = re.sub(r'("uri"\s*:\s*")([^"]*)"',
                         lambda match: f'{match.group(1)}{match.group(2).replace(old, new)}"', text)
        if updated != text:
            model.write_text(updated)


def rename_files(folder, old, new):
    for item in sorted(folder.rglob(old + '*')):
        if item.is_file() and item.suffix != '.import':
            move(item, item.with_name(new + item.name[len(old):]))
    point_uris(folder, old, new)


def rename_asset(parent, old, new):
    source, target = FEATURES / parent / old, FEATURES / parent / new
    if not source.exists():
        return False
    git('mv', str(source), str(target))
    for settings in target.rglob('*.import'):
        text = settings.read_text()
        settings.write_text(text.replace(resource(source) + '/', resource(target) + '/'))
    rename_files(target, old, new)
    print(f'{parent}/{old} -> {new}')
    return True


def replace_in_code(renamed):
    listed = subprocess.run(['git', 'ls-files', 'game', 'tools'], cwd=ROOT, capture_output=True,
                            text=True, check=True).stdout.split('\n')
    for item in listed:
        path = ROOT / item
        if not item.endswith(CODE) or not path.is_file() or path == Path(__file__):
            continue
        text = path.read_text()
        updated = text
        for old, new in renamed:
            token = r'(?<![A-Za-z0-9])' + re.escape(old) + r'(?![A-Za-z0-9])'
            updated = re.sub(token, new, updated)
        if updated != text:
            path.write_text(updated)
            print(f'{item}: names updated')


def main():
    renamed = [(old, new) for parent, old, new in ASSETS if rename_asset(parent, old, new)]
    for folder, pairs in FILES:
        for old, new in pairs:
            if any((FEATURES / folder).rglob(old + '*')):
                rename_files(FEATURES / folder, old, new)
                renamed.append((old, new))
    replace_in_code(renamed)
    print(f'{len(renamed)} names given')


if __name__ == '__main__':
    main()
