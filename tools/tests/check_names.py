"""Checks that the game's files, and the names inside its models, follow one naming convention.

The convention (docs/DEVELOPMENT.md, "Naming"):
- every file under game/ is lowercase snake_case and says what it holds; no vendor IDs,
  default names or bare numbers ("Material_005", "lambert2", "Ch33_1001", "_03");
- every image inside a model is named the same way, because Godot extracts it next to the model
  as <model>_<image>.<ext>;
- every animation clip inside a model is a PascalCase verb phrase ("Walk", "EnterVan",
  "TurnLeft90"), with Godot's "-loop" suffix where it cycles;
- takes of one sound that the game picks among at random are numbered after the first, which
  keeps the plain name (step_wet.wav, step_wet_2.wav, step_wet_3.wav): a take's number may end a
  name only when that first take is beside it.

Folders and clips kept as built for earlier assignments are listed in KEPT and KEPT_CLIPS and
reported, not checked.
Usage, from the repository root: python3 tools/tests/check_names.py
"""

from pathlib import Path
import json
import re
import struct
import subprocess


ROOT = Path(__file__).resolve().parents[2]
KEPT = {
    'game/shaders/': 'Assignment 5, hand-written by the author; agents never touch it',
    'game/experiments/': 'Assignment 5 trials kept as submitted',
}
KEPT_CLIPS = {}
SPECIAL = {'README.md', 'ATTRIBUTION.md', 'POLYHAVEN.md', 'MATERIALS.md', 'LICENSE', 'LICENSE.md',
           'LICENSE.txt', 'OFL.txt', '.gitkeep', '.gdignore'}
NUMBERS = {
    '1980': 'the model year of the tractor unit',
}
VAGUE = re.compile(r'^(material|mat|lambert\d*|object|untitled|new|copy|temp|tmp|final'
                   r'|scratch|wip|backup|bak|v\d+|ch\d+|[mf]\d{3}|cf\d{3})$')
SNAKE = re.compile(r'^[a-z0-9]+(_[a-z0-9]+)*$')
CLIP = re.compile(r'^[A-Z][a-z]+([A-Z][a-z]*)*(90|180)?$')
failures = []


def check(condition, message):
    if not condition:
        failures.append(message)
        print('FAIL: ' + message)


def bad_words(stem):
    words = stem.split('_')
    vague = [word for word in words if VAGUE.match(word)]
    numbers = [word for word in words if word.isdigit() and word not in NUMBERS]
    return vague + numbers


def is_take(path):
    folder, name = path.rsplit('/', 1)
    stem, _, extensions = name.partition('.')
    first, _, number = stem.rpartition('_')
    return number.isdigit() and first and (ROOT / folder / f'{first}.{extensions}').exists()


def check_file(path):
    name = path.rsplit('/', 1)[-1]
    if name in SPECIAL:
        return
    stem, _, extensions = name.partition('.')
    check(SNAKE.match(stem) and re.match(r'^[a-z0-9.]+$', extensions),
          f'{path}: not lowercase snake_case')
    words = bad_words(stem.rpartition('_')[0] if is_take(path) else stem)
    check(not words, f'{path}: names nothing ({", ".join(words)})')


def model_document(path):
    raw = path.read_bytes()
    size = struct.unpack_from('<I', raw, 12)[0]
    return json.loads(raw[20:20 + size])


def check_model(path):
    document = model_document(ROOT / path)
    for index, image in enumerate(document.get('images', [])):
        name = image.get('name', '')
        extracted = name.rsplit('.', 1)[0] if '.' in name else name
        check(SNAKE.match(extracted) and not bad_words(extracted),
              f'{path}: image {index} "{name}" names nothing clearly')
    for animation in document.get('animations', []):
        name = animation.get('name', '')
        clip = re.sub(r'[-_](loop|cycle)$', '', name)
        if clip in KEPT_CLIPS:
            print(f'KEPT: {path}: clip "{name}" ({KEPT_CLIPS[clip]})')
            continue
        check(CLIP.match(clip), f'{path}: clip "{name}" is not a PascalCase verb phrase')


tracked = subprocess.run(['git', 'ls-files', 'game'], cwd=ROOT, capture_output=True, text=True,
                         check=True).stdout.split('\n')
checked = 0
for path in sorted(item for item in tracked if item):
    if any(path.startswith(folder) for folder in KEPT) or not (ROOT / path).exists():
        continue
    checked += 1
    check_file(path)
    if path.endswith('.glb'):
        check_model(path)
for folder, reason in KEPT.items():
    print(f'KEPT: {folder} ({reason})')
print(f'NAMES RESULT: {checked} files checked, {len(failures)} failures')
raise SystemExit(1 if failures else 0)
