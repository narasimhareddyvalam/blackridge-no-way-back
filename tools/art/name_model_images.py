"""Gives the images inside the game's downloaded models the names in model_image_names.json.

Godot extracts each image embedded in a .glb next to it as <model>_<image name>.<ext> and keeps
its import settings in a .import file beside it. The vendors' names ("Material__12163_baseColor",
"Ch33_1001_Diffuse") said nothing, so each image is named for the surface it covers and the
channel it holds ("grille_mesh_base_color", "body_normal"). For every model in the table this:
1. renames the images inside the .glb (only its JSON chunk changes; the geometry, the clips and
   the image bytes stay as they were);
2. moves each extracted texture and its .import to the new name with `git mv`, so its import
   settings and its uid stay; the file is found by its bytes, which are the image's own;
3. updates the few files under game/ and tools/ that name an extracted texture directly (every
   texture moved since the last commit, as `git diff --cached` lists them).
Run it again after re-converting a model; it skips names already given. Then run Godot's import
(`Godot --headless --path game --import`) and tools/tests/check_names.py.
Usage, from the repository root: python3 tools/art/name_model_images.py
"""

from pathlib import Path
import hashlib
import json
import struct
import subprocess


ROOT = Path(__file__).resolve().parents[2]
GAME = ROOT / 'game'
TABLE = Path(__file__).with_name('model_image_names.json')
TEXT = ('.gd', '.tscn', '.tres', '.py', '.md', '.cfg')


def read_model(path):
    raw = path.read_bytes()
    size = struct.unpack_from('<I', raw, 12)[0]
    return json.loads(raw[20:20 + size]), raw[20 + size:]


def write_model(path, document, rest):
    text = json.dumps(document, separators=(',', ':'), ensure_ascii=False).encode()
    text += b' ' * (-len(text) % 4)
    chunk = struct.pack('<I', len(text)) + b'JSON' + text
    path.write_bytes(struct.pack('<III', 0x46546C67, 2, 12 + len(chunk) + len(rest)) + chunk + rest)


def image_bytes(document, rest, index):
    view = document['bufferViews'][document['images'][index]['bufferView']]
    start = 8 + view.get('byteOffset', 0)
    return rest[start:start + view['byteLength']]


def extracted(model, data, old, index):
    digest = hashlib.sha1(data).hexdigest()
    found = [item for item in model.parent.iterdir()
             if item.name.startswith(model.stem + '_') and item.suffix != '.import'
             and item.with_name(item.name + '.import').exists()
             and hashlib.sha1(item.read_bytes()).hexdigest() == digest]
    if len(found) > 1:
        base = model.stem + '_' + old.rsplit('.', 1)[0]
        found = [item for item in found if item.stem in (base, f'{base}_{index}')]
    return found[0] if len(found) == 1 else None


def git(*arguments):
    subprocess.run(['git', *arguments], cwd=ROOT, check=True)


def rename(model_path, rows):
    model = GAME / model_path
    document, rest = read_model(model)
    images = document.get('images', [])
    if len(images) != len(rows):
        raise SystemExit(f'{model_path}: {len(images)} images, the table has {len(rows)}')
    changed = False
    for index, (old, new) in enumerate(rows):
        current = images[index].get('name', '')
        if current == new:
            continue
        if current != old:
            raise SystemExit(f'{model_path}: image {index} is "{current}", expected "{old}"')
        source = extracted(model, image_bytes(document, rest, index), old, index)
        images[index]['name'] = new
        changed = True
        if source is None:
            print(f'{model_path}: image {index} "{new}" has no extracted texture yet')
            continue
        target = source.with_name(f'{model.stem}_{new}{source.suffix}')
        if target.exists() and not target.samefile(source):
            raise SystemExit(f'{target} already exists')
        git('mv', str(source), str(target))
        git('mv', str(source) + '.import', str(target) + '.import')
        settings = Path(str(target) + '.import')
        settings.write_text(settings.read_text().replace(source.name, target.name))
    if changed:
        write_model(model, document, rest)
        print(f'{model_path}: images named')


def renamed_textures():
    status = subprocess.run(['git', 'diff', '--cached', '-M', '--name-status'], cwd=ROOT,
                            capture_output=True, text=True, check=True).stdout.split('\n')
    moved = {}
    for line in status:
        parts = line.split('\t')
        if parts[0].startswith('R') and not parts[1].endswith('.import'):
            moved[Path(parts[1]).name] = Path(parts[2]).name
    return moved


def update_references(moved):
    listed = subprocess.run(['git', 'ls-files', 'game', 'tools'], cwd=ROOT, capture_output=True,
                            text=True, check=True).stdout.split('\n')
    for item in listed:
        path = ROOT / item
        if not item.endswith(TEXT) or not path.is_file() or path == TABLE:
            continue
        text = path.read_text()
        updated = text
        for old, new in moved.items():
            updated = updated.replace(old, new)
        if updated != text:
            path.write_text(updated)
            print(f'{item}: references updated')


def main():
    for model_path, rows in json.loads(TABLE.read_text()).items():
        rename(model_path, rows)
    moved = renamed_textures()
    update_references(moved)
    print(f'{len(moved)} textures renamed since the last commit')


if __name__ == '__main__':
    main()
