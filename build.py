"""Build the full Roblox place from the local source files. Python 3.9+, standard library."""
from pathlib import Path
from xml.etree import ElementTree as ET
import json

ROOT = Path(__file__).resolve().parent
TARGET = ROOT / 'dist' / 'Stormkeepers-Sunrise-Lighting.rbxlx'


def clean(node):
    for tag in node.iter():
        if len(tag) and tag.text and not tag.text.strip():
            tag.text = None
        if tag.tail and not tag.tail.strip():
            tag.tail = None


def rebuild():
    base = ET.parse(ROOT / 'place.xml').getroot()
    files = json.loads((ROOT / 'files.json').read_text(encoding='utf-8'))
    for node in list(base.iter('Item')):
        key = node.get('referent')
        if key not in files:
            continue
        path = ROOT / files.pop(key)
        if path.suffix == '.rbxmx':
            models = ET.parse(path).findall('Item')
            if len(models) != 1 or models[0].get('class') != node.get('class'):
                raise ValueError(f'{path.name} must have one top-level {node.get("class")}')
            model = models[0]
            if any(x.get('class').endswith('Script') for x in model.iter('Item')):
                raise ValueError(f'Keep game code in src. Found embedded scripts in {path.name}')
            # Studio can change model IDs on export. Keep the root reference stable.
            old_id = model.get('referent')
            if old_id != key:
                for tag in model.iter('Ref'):
                    if tag.text == old_id:
                        tag.text = key
            node.extend(list(model))
        elif path.suffix == '.lua':
            code = path.read_text(encoding='utf-8-sig')
            if not code.strip():
                raise ValueError(f'{path.name} is empty')
            node.find('Properties/ProtectedString[@name="Source"]').text = code
        else:
            raise ValueError(f'Unknown source type {path}')
    if files:
        raise ValueError(f'Unplaced source files: {files}')
    refs = set()
    for node in base.iter('Item'):
        key = node.get('referent')
        if not key or key in refs or node.find('Properties/string[@name="Name"]') is None:
            raise ValueError(f'Missing name or duplicate object ID: {key}')
        refs.add(key)
    for tag in base.iter('Ref'):
        if tag.text not in refs and tag.text not in ('null', 'nil'):
            raise ValueError(f'Broken reference: {tag.text}')
    clean(base)
    TARGET.parent.mkdir(exist_ok=True)
    tmp = TARGET.with_suffix('.tmp')
    ET.ElementTree(base).write(tmp, encoding='utf-8', short_empty_elements=False)
    ET.parse(tmp)
    tmp.replace(TARGET)
    print(f'Built {TARGET} ({len(refs):,} instances)')


if __name__ == '__main__':
    rebuild()
