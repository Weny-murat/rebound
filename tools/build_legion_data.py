"""Build offline catalogs for every Legion spec from reviewed rules + sources.

python tools/build_legion_data.py --fetch   # refresh missing spell pages/icons
python tools/build_legion_data.py           # deterministic offline regeneration
Never executes JavaScript from the source. Fail closed on missing evidence.
"""
import argparse
import concurrent.futures
import hashlib
import html
import json
import pathlib
import re
import time
import urllib.request

from legion_rules import (CLASSES, LEGACY, LEGACY_ACTIONS, MAGE_TRAVEL, COMMON, SPECS, ACTIVE_TALENTS,
                          REPLACES, GRANTS, LEGACY_ARTIFACTS, ROLE_NAMES)

ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA = ROOT / 'assets/data'
ICONS = ROOT / 'assets/spells'
CACHE = ROOT / 'build/legion-cache'

def read(path):
    return json.loads(path.read_text(encoding='utf-8-sig'))

def write(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')

def fetch(url):
    for attempt in range(3):
        try:
            with urllib.request.urlopen(url, timeout=40) as response:
                return response.read()
        except Exception:
            if attempt == 2:
                raise
            time.sleep(attempt + 1)

def plain(text):
    return re.sub(r'\s+', ' ', html.unescape(re.sub('<[^>]+>', ' ', text))).strip()

def talent_rows(source, spec):
    rows = []
    for row in source['talents']:
        cells = []
        for cell in row:
            candidates = list(cell.values()) if isinstance(cell, dict) else cell
            chosen = next((t for t in candidates if int(t['spec']) == spec), None)
            chosen = chosen or next(t for t in candidates if int(t['spec']) == 0)
            cells.append(chosen)
        assert len(cells) == 3
        rows.append(cells)
    assert len(rows) == 7
    return rows

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--fetch', action='store_true')
    args = parser.parse_args()
    sources = {key: read(DATA / f'{key}_source.json') for key in CLASSES}
    records = []
    ids = {111898,30146,119914,20484,193759,*MAGE_TRAVEL}  # Demonology service / pet + Druid resurrection.
    for key, source in sources.items():
        for spec in source['specs']:
            sid = int(spec['id'])
            rows = talent_rows(source, sid)
            records.append((key, spec, rows))
            ids.update(int(t['id']) for row in rows for t in row)
            if sid in LEGACY:
                continue
            for group, values in {**COMMON[key], **SPECS[sid]}.items():
                ids.update([values] if group == 'artifact' else values)
            for values in COMMON[key].values():
                ids.update(values)
    for values in GRANTS.values():
        ids.update(values)
    metadata_path = DATA / 'legion_spell_metadata.json'
    details = read(metadata_path) if metadata_path.exists() else {}
    manifest = {int(x['spellId']):x for x in read(ICONS / 'sources.json')}
    CACHE.mkdir(parents=True, exist_ok=True)

    def get_spell(sid):
        url = f'https://legion-shoot.tauri.hu/?spell={sid}'
        cache = CACHE / f'{sid}.html'
        if not cache.exists():
            cache.write_bytes(fetch(url))
        page = cache.read_text(encoding='utf-8')
        title = re.search(r'<h1>(.*?)</h1>', page, re.S)
        icon = re.search(r'_\[' + str(sid) + r"\]\s*=\s*\{icon:'([^']+)'", page)
        tooltip = re.search(r'<div id="tooltip' + str(sid) + r'-generic-0"[^>]*>(.*?)</div>', page, re.S)
        if not title or not icon or not tooltip:
            raise ValueError(f'Invalid spell page {sid}')
        icon = icon.group(1)
        image_url = f'https://legion-static.tauri.hu/images/icons/large/{icon}.png'
        image_path = ICONS / f'{sid}.png'
        if not image_path.exists():
            image_path.write_bytes(fetch(image_url))
        image = image_path.read_bytes()
        if not image.startswith(b'\x89PNG\r\n\x1a\n'):
            raise ValueError(f'Invalid PNG {sid}')
        return sid, dict(name=plain(title.group(1)), description=plain(tooltip.group(1)),
                         source=url, icon=icon, image=image_url,
                         sha256=hashlib.sha256(image).hexdigest())

    missing = [sid for sid in sorted(ids) if str(sid) not in details or not (ICONS / f'{sid}.png').exists()]
    if missing and not args.fetch:
        raise SystemExit(f'{len(missing)} missing spell records; run with --fetch.')
    if missing:
        with concurrent.futures.ThreadPoolExecutor(max_workers=4) as pool:
            futures = {pool.submit(get_spell, sid):sid for sid in missing}
            failures = []
            for count, future in enumerate(concurrent.futures.as_completed(futures), 1):
                try:
                    sid, record = future.result()
                    details[str(sid)] = record
                except Exception as error:
                    failures.append((futures[future], str(error)))
                if count % 50 == 0:
                    write(metadata_path, details)
                    print(f'Spell evidence: {count}/{len(missing)}', flush=True)
        write(metadata_path, dict(sorted(details.items(), key=lambda item:int(item[0]))))
        if failures:
            raise SystemExit(str(failures))
    for sid in sorted(ids):
        record = details[str(sid)]
        manifest[sid] = dict(spellId=sid, **{k:record[k] for k in ['icon','source','image','sha256']})
    write(ICONS / 'sources.json', list(manifest.values()))

    active = {sid:group for group, values in ACTIVE_TALENTS.items() for sid in values}
    expanded = {}
    for key, spec, rows in records:
        sid = int(spec['id'])
        label = f'{CLASSES[key][1]} · {spec["name"]}'
        artifact = LEGACY_ARTIFACTS[sid] if sid in LEGACY else SPECS[sid]['artifact']
        levels = [99,100,102,104,106,108,110] if key == 'demon_hunter' else [56,57,58,60,75,90,100] if key == 'death_knight' else [15,30,45,60,75,90,100]
        record = dict(id=sid, classId=CLASSES[key][0], role=spec['role'], artifact=artifact,
                      talentLevels=levels, source=f'https://legion-shoot.tauri.hu/?talent-frag&c={CLASSES[key][0]}',
                      verification='source-reviewed; in-client validation pending')
        if sid not in LEGACY:
            abilities = {}
            for groups in (COMMON[key], SPECS[sid]):
                for group, values in groups.items():
                    if group == 'artifact':
                        continue
                    for index, spell_id in enumerate(values):
                        priority = (10 + min(index, 12) if group == 'core' else
                                    dict(defensive=28, interrupt=25, movement=35,
                                         control=None, cooldown=40, optional=None,
                                         dispel=26, taunt=24, resurrection=29)[group])
                        abilities[spell_id] = dict(id=spell_id, name=details[str(spell_id)]['name'],
                                                  role=ROLE_NAMES[group], priority=priority,
                                                  source=details[str(spell_id)]['source'])
            abilities[artifact] = dict(id=artifact, name=details[str(artifact)]['name'], role='Artifact',
                                       priority=19 if spec['role'] != 'tank' else 30,
                                       source=details[str(artifact)]['source'])
            record['abilities'] = list(abilities.values())
            record['talents'] = []
            for row in rows:
                converted = []
                for talent in row:
                    tid = int(talent['id'])
                    grants = GRANTS.get(tid, [tid] if tid in active else [])
                    # Existing Warlock talent behavior also applies to Demonology.
                    if key == 'warlock':
                        old = read(DATA / 'talents.json')
                        legacy = next((t for tree in old.values() for r in tree for t in r if t['id'] == tid), None)
                        if legacy:
                            item = dict(legacy)
                            if tid == 108501:
                                item['grants'] = [*item['grants'], dict(id=111898, name=details['111898']['name'])]
                            converted.append(item)
                            continue
                    group = 'core' if tid == 155580 else active.get(tid, 'optional')
                    priority = 18 if group == 'core' else dict(defensive=28, movement=35, control=None, cooldown=40, optional=None)[group]
                    converted.append(dict(id=tid, name=talent['name'], description=details[str(tid)]['description'],
                        grants=[dict(id=i, name=details[str(i)]['name'], role=ROLE_NAMES[group], priority=priority) for i in grants],
                        replaces=REPLACES.get(tid, []), source=details[str(tid)]['source']))
                record['talents'].append(converted)
        expanded[label] = record
    assert len(expanded) == 36
    travel = {str(i): ('PORTAL' if 'Portal:' in details[str(i)]['name'] else 'TELEPORT') for i in [193759,*MAGE_TRAVEL]}
    write(DATA / 'travel_menus.json', travel)
    (ROOT / 'lib/travel_menus.dart').write_text("// Generated by tools/build_legion_data.py.\nconst travelDestinations = <int, String>{" + ','.join(str(i)+": '"+kind+"'" for i,kind in travel.items()) + "};\n", encoding='utf-8')
    write(DATA / 'legion_catalog.json', expanded)
    encoded = json.dumps(expanded, ensure_ascii=False)
    (ROOT / 'lib/legion_catalog_data.dart').write_text(
        "// Generated by tools/build_legion_data.py. Do not edit.\nconst legionCatalogJson = r'''" + encoded + "''';\n", encoding='utf-8')
    # Diagnostic list includes every spec's baseline and talent-granted actions.
    legacy_trees = read(DATA / 'talents.json')
    castable_lines = ['ReboundSpecActions = {']
    lines = ['-- Generated by tools/build_legion_data.py. Read-only diagnostic IDs.', 'ReboundSpecSpells = {']
    for label, record in expanded.items():
        actions = {a['id'] for a in record.get('abilities', [])}
        castable = set(LEGACY_ACTIONS[record['id']]) if record['id'] in LEGACY else set(actions)
        if record['id'] in LEGACY:
            # Include the old catalog's source candidates for diagnostics only;
            # this deliberately does not add them to the castable allowlist.
            source = next(sources[k] for k in CLASSES if CLASSES[k][0] == record['classId'])
            spec = next(s for s in source['specs'] if int(s['id']) == record['id'])
            for group in ['-1', str(spec['order'])]:
                actions.update(int(a['id']) for a in source['spells'].get(group, []) if a['passive'] == '0')
        rows = record.get('talents', legacy_trees.get(label, []))
        actions.update(t['id'] for row in rows for t in row)
        actions.update(a['id'] for row in rows for t in row for a in t['grants'])
        actions.add(record['artifact'])
        castable.update(a['id'] for row in rows for t in row for a in t['grants'])
        castable.add(record['artifact'])
        castable_lines.append(f'  [{record["id"]}] = {{{",".join(map(str, sorted(castable)))}}},')
        # Probe source-specific discrepancies without authorizing their import.
        source = next(sources[k] for k in CLASSES if CLASSES[k][0] == record['classId'])
        spec = next(s for s in source['specs'] if int(s['id']) == record['id'])
        actions.update(int(a['id']) for a in source['spells'].get(str(spec['order']), []) if a['passive']=='0')
        lines.append(f'  [{record["id"]}] = {{{",".join(map(str, sorted(actions)))}}},')
    lines.append('}')
    castable_lines.append('}')
    lines.extend(['ReboundTravelDestinations = {', *('  ['+i+']=\"'+kind+'\",' for i,kind in travel.items()), '}'])
    lines.extend(['-- Reviewed player actions only; diagnostic probes above do not grant import permission.', *castable_lines])
    (ROOT / 'addon/ReboundBridge/SpecCatalog.lua').write_text('\n'.join(lines) + '\n', encoding='utf-8')
    write(DATA / 'legion_sources.json', [dict(
        classId=CLASSES[key][0], className=CLASSES[key][1],
        source=f'https://legion-shoot.tauri.hu/?talent-frag&c={CLASSES[key][0]}',
        retrieved='2026-11-27' if key in ['warlock','death_knight'] else '2026-11-28',
        sha256=hashlib.sha256((DATA / f'{key}_source.json').read_bytes()).hexdigest(),
        specs=[int(s['id']) for s in source['specs']]) for key, source in sources.items()])
    print(f'Built {len(expanded)} specs, {len(ids)} spell records, {len(expanded)*21} talent choices.', flush=True)

if __name__ == '__main__':
    main()
