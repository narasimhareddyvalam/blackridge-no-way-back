"""Checks that ASSETS.md accounts for every asset in the game, with where it came from.

ASSETS.md sorts every asset under game/ by origin: made for this game, generated for it by an AI
service from our prompts, downloaded and changed, or downloaded and used as downloaded. Each row of
its tables names one or more paths in backticks in its first column and its origin in another.
A path is under game/features/ unless it begins with "game/"; a path ending in "/" is a folder.
A model's row also covers what Godot extracts beside it (<model>_<image>.<ext>) and its .bin.

This check:
- lists every asset Git tracks under game/: models, images, sounds, skies, fonts, shaders and
  clip libraries (game/animations/*.tres);
- gives each the origin of the row that names it most closely: the file, its model, or the
  deepest folder holding it;
- fails on an asset no row covers, a row whose path does not exist, a path given two origins,
  and a number in ASSETS.md's summary table that differs from the count;
- fails on a row naming a script (.gd) that builds no meshes: its source must construct a mesh
  (a MeshInstance3D, MultiMesh, ArrayMesh, SurfaceTool or primitive mesh made with .new(), or the
  shared builder's Build.box or Build.cylinder), so a script listed as building parts does.

Usage, from the repository root: python3 -I tools/tests/check_assets.py
"""

from pathlib import Path
import re
import subprocess


ROOT = Path(__file__).resolve().parents[2]
REGISTER = ROOT / 'ASSETS.md'
ORIGINS = ('Made', 'Generated', 'Downloaded and changed', 'Downloaded as-is')
KINDS = {
    'Models': ('.glb', '.gltf'),
    'Images': ('.png', '.jpg', '.jpeg', '.webp'),
    'Sounds': ('.wav', '.ogg', '.mp3'),
    'Skies': ('.hdr', '.exr'),
    'Fonts': ('.ttf', '.otf'),
    'Shaders': ('.gdshader', '.gdshaderinc'),
}
MODEL_DATA = ('.bin',)
CLIPS = 'game/animations/'
TICKED = re.compile(r'`([^`]+)`')
BUILDS = re.compile(r'(MeshInstance3D|MultiMeshInstance3D|MultiMesh|ArrayMesh|SurfaceTool'
                    r'|ImmediateMesh|BoxMesh|CylinderMesh|PlaneMesh|QuadMesh|SphereMesh|PrismMesh'
                    r'|CapsuleMesh|TorusMesh|TextMesh)\.new\(|Build\.(box|cylinder)\(')
failures = []


def check(condition, message):
    if not condition:
        failures.append(message)
        print('FAIL: ' + message)


def kind_of(path):
    if path.startswith(CLIPS) and path.endswith('.tres'):
        return 'Clip libraries'
    for kind, endings in KINDS.items():
        if path.lower().endswith(endings):
            return kind
    if path.lower().endswith(MODEL_DATA):
        return 'Model data'
    return None


def tracked():
    listing = subprocess.run(['git', 'ls-files', 'game'], cwd=ROOT, capture_output=True,
                             text=True, check=True).stdout.split('\n')
    return [path for path in listing if path]


def full(path):
    return path if path.startswith('game/') else 'game/features/' + path


def cells(line):
    return [cell.strip() for cell in line.strip().strip('|').split('|')]


def origin_of(row):
    for cell in row[1:]:
        text = cell.replace('*', '').strip()
        if text in ORIGINS:
            return text
    return None


def read_register():
    rows, summary = [], {}
    header = None
    for number, line in enumerate(REGISTER.read_text(encoding='utf-8').splitlines(), 1):
        if not line.startswith('|'):
            header = None
            continue
        if set(line.strip()) <= set('|-: '):
            continue
        row = cells(line)
        if header is None:
            header = row
            continue
        origin = origin_of(row)
        paths = [full(path) for path in TICKED.findall(row[0])]
        if header and header[0] == 'Origin' and row[0].replace('*', '') in ORIGINS:
            summary[row[0].replace('*', '')] = dict(zip(header[1:], row[1:]))
            continue
        if paths:
            check(origin is not None, f'ASSETS.md:{number}: a row with paths and no origin')
            rows.append((number, paths, origin))
    return rows, summary


def covers(rule, path):
    if path == rule:
        return True
    if rule.endswith('/'):
        return path.startswith(rule)
    if rule.endswith(('.glb', '.gltf')):
        folder, name = rule.rsplit('/', 1)
        stem = name.rsplit('.', 1)[0]
        here, file = path.rsplit('/', 1)
        return here == folder and (file.startswith(stem + '_') or file == stem + '.bin')
    return False


files = tracked()
assets = [path for path in files if kind_of(path)]
rows, summary = read_register()

given = {}
for number, paths, origin in rows:
    for path in paths:
        exists = path in files if not path.endswith('/') else any(
            item.startswith(path) for item in files)
        check(exists, f'ASSETS.md:{number}: {path} does not exist')
        if exists and path.endswith('.gd'):
            check(BUILDS.search((ROOT / path).read_text(encoding='utf-8')) is not None,
                  f'ASSETS.md:{number}: {path} builds no meshes')
        if path in given and origin:
            check(given[path] == origin,
                  f'ASSETS.md:{number}: {path} is "{origin}" here and "{given[path]}" before')
        given.setdefault(path, origin)

counts = {origin: {} for origin in ORIGINS}
for asset in assets:
    best = max((rule for rule in given if covers(rule, asset)), key=len, default=None)
    check(best is not None, f'{asset} is in no row of ASSETS.md')
    if best and given[best]:
        tally = counts[given[best]]
        kind = kind_of(asset)
        tally[kind] = tally.get(kind, 0) + 1
        tally['All files'] = tally.get('All files', 0) + 1

for origin in ORIGINS:
    stated = summary.get(origin)
    check(stated is not None, f'ASSETS.md\'s summary has no row for "{origin}"')
    for column, value in (stated or {}).items():
        number = counts[origin].get(column, 0)
        written = value.replace(',', '')
        check(written.isdigit() and int(written) == number,
              f'ASSETS.md\'s summary: {origin}, {column}: written {value}, counted {number}')

for origin in ORIGINS:
    parts = ', '.join(f'{kind} {number}' for kind, number in sorted(counts[origin].items()))
    print(f'{origin}: {parts}')
print(f'ASSETS RESULT: {len(assets)} assets checked, {len(failures)} failures')
raise SystemExit(1 if failures else 0)
