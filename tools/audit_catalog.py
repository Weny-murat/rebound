"""Read-only coverage audit. Run dart run tools/audit_catalog.dart first.
Source passive=0 is only a candidate flag, not proof of an actionable spell.
"""
import json
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
runtime = json.loads((ROOT/'build/catalog-audit-runtime.json').read_text(encoding='utf-8'))
sources = {}
for path in (ROOT/'assets/data').glob('*_source.json'):
    data = json.loads(path.read_text(encoding='utf-8-sig'))
    for spec in data['specs']:
        sources[int(spec['id'])] = (path.stem.removesuffix('_source'), data, spec)
class_ids = {}
rows = []
for name, record in runtime.items():
    cls, data, spec = sources[record['id']]
    ids = {a['id'] for a in record['base']}
    granted = set()
    for talent in record['talents']:
        ids.add(talent['id'])
        granted.update(a['id'] for a in talent['grants'])
    ids.update(granted)
    travel = json.loads((ROOT/'assets/data/travel_menus.json').read_text(encoding='utf-8'))
    ids.update(int(i) for i,kind in travel.items() if kind in record.get('menus',[]))
    class_ids.setdefault(cls,set()).update(ids)
    missing = [a for a in data['spells'].get(spec['order'],[]) if str(a['passive']) == '0' and int(a['id']) not in ids and int(a['id']) not in {5225,210065}]
    rows.append(dict(spec=name,id=record['id'],base_count=len(record['base']),talent_granted_count=len(granted),spec_source_candidates=missing))
shared = {}
for cls, ids in class_ids.items():
    data = next(data for c,data,s in sources.values() if c == cls)
    shared[cls] = [a for a in data['spells'].get('-1',[]) if str(a['passive']) == '0' and int(a['id']) not in ids and int(a['id']) not in {5225,210065}]
(ROOT/'docs/catalog-audit-data.json').write_text(json.dumps({'method':'Source snapshots versus runtime catalogs; candidates are not verified omissions. Shared source mixes proc effects, artifacts and utility. No live-client certification.','specs':rows,'shared_candidates':shared},ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
portals=[a for a in shared['mage'] if 'Teleport:' in a['name'] or 'Portal:' in a['name']]
head='''# Spell coverage audit — 2026-11-30

Result: **the current catalog is not exhaustive beyond cosmetics**. The web list
is a curated keybind catalog, not a full imported player/pet spellbook.
Follow-up (Bridge 0.15.2): individual Mage destinations are intentionally grouped
under two native travel menus (Teleport / Portal). Tracking 5225/210065 was removed
at user request. Hunter pet utilities remain optional. Diagnostic IDs and
castable action IDs are now separate; this report shows the current runtime.

## Method and evidence

Compared the actual Dart runtime catalogs for all 36 specs with all 12 checked-in
Tauri talent/class snapshots. Counted base spells separately from talent-granted
actions. The source `passive=0` flag is not an active-button classifier: it includes
triggered damage/healing effects and replacement variants. A zero difference does
not certify completeness. Source data retrieved on 2026-11-28; selected candidate
spell pages were also read on 2026-11-30. The game client was not running a spellbook
scan for this audit. Local installation files alone do not establish learned
spells or faction/talent/book access.

Reproduce: `dart run tools/audit_catalog.dart`, then
`python tools/audit_catalog.py`. Full candidate rows and IDs are in
[catalog-audit-data.json](catalog-audit-data.json).

## Current utility policy (0.15.2)

'''
head+=f'- Mage: **Teleport and Portal** are two native flyout actions on Bar 6. Individual destination spells are no longer listed. Six additional destination variants (35715, 35717, 88344, 88346, 132620, 132627) absent from that snapshot were verified for flyout identification; they are not separate planner actions. Remaining missing travel IDs in the checked source: {len(portals)}. This includes faction variants; it does not mean every character can learn every entry. Examples: [Teleport: Stormwind 3561](https://legion-shoot.tauri.hu/?spell=3561), [Portal: Stormwind 10059](https://legion-shoot.tauri.hu/?spell=10059), Broken Isles Dalaran 224869/224871.\n'
head+='''- Hunter: [Play Dead 209997](https://legion-shoot.tauri.hu/?spell=209997), [Wake Up 210000](https://legion-shoot.tauri.hu/?spell=210000), and [Fetch 125050](https://legion-shoot.tauri.hu/?spell=125050) are now included. These are pet utility/book actions, not cosmetic spell effects. Their availability must still depend on what the character has learned.
- Druid: [Track Humanoids 5225](https://legion-shoot.tauri.hu/?spell=5225) and [Track Beasts 210065](https://legion-shoot.tauri.hu/?spell=210065) were intentionally removed at user request, including from older profiles.

## Source differences needing client validation, not blind addition

Affliction Shadow Bolt 232670; Assassination Sinister Strike 1752 and Eviscerate
196819; Discipline Flash Heal 2061; Arcane Invisibility 66. These IDs occur in
source spec buckets, but page existence and a cast time do not prove availability
alongside the spec's current replacement actions. The planner already includes
Drain Soul, Mutilate/Envenom, Shadow Mend and Greater Invisibility respectively.
Validate learned spellbook/overrides on build 26972 before adding duplicate or
unusable buttons.

Do not add proc IDs such as Warlock Rain of Fire 42223 / Seed detonation 27285,
DK diseases 55078/55095, or the many off-hand/periodic/healing effects just because
`passive=0`. Druid Half Moon/Full Moon and Shaman Windstrike are state-dependent
replacement actions; they need an explicit variant policy rather than permanent
independent key assignments.

## Existing coverage and product boundaries

- Destruction/Affliction already include Gateway, Ritual of Summoning, Soulwell,
  Healthstone creation/use, Soulstone, Eye of Kilrogg, Unending Breath, demon
  summons and Command Demon. Optional actions are available under All/Optional;
  not being automatically bound is different from being missing.
- Destruction, Frost DK and Blood DK have no missing non-passive IDs in their
  *spec-specific* snapshot buckets. This is not a claim that their shared,
  racial, pet, profession, quest or externally learned actions are complete.
- Talents show their granted actions only when selected. Replaced actions are
  hidden. The All filter means all actions available in the current build,
  not all talents from every possible build.
- Racial abilities and profession actions have no complete race/profession
  selection catalog. Pet-family-specific actions are not exhaustively modeled;
  Command Demon alone does not represent every pet spell.
- Class mount/forms and cosmetic book abilities are not fully covered. Decide
  their optional-library scope separately instead of filling combat keybinds.
- Add custom spell is a workaround for known actions, not proof of completeness;
  click-only import still requires the addon spec allowlist to include that ID.

## Runtime counts and spec-bucket candidates

Counts are data coverage counts, not independently verified usable buttons.
Talent-granted count is the union over all talent choices, including affinity grants.

| Spec | Base spells | Talent-granted IDs | Spec-bucket candidates |
| --- | ---: | ---: | --- |
'''
for row in rows:
    candidates=', '.join(a['id']+' '+a['name'] for a in row['spec_source_candidates']) or 'None in this source bucket'
    head+=f"| {row['spec']} | {row['base_count']} | {row['talent_granted_count']} | {candidates} |\n"
head+='''
## Recommended correction order

1. Completed: grouped native travel menus, retained Hunter utility, removal of
   tracking actions, icons, profile migration, click-only export and allowlist parity.
   Game acceptance is still required; list membership does not mean learned.
2. Capture spellbook reports for the four original specs and the source variants
   above. Separate learning/faction/form/pet requirements from recommendations.
3. Add race/profession/pet catalogs before claiming exhaustive coverage.
4. Retain the remaining raw candidates for manual classification. Do not turn
   source row counts or mock tests into a full-client coverage claim.
'''
(ROOT/'docs/catalog-coverage-audit.md').write_text(head,encoding='utf-8')
print(f'Audited {len(rows)} specs and {len(class_ids)} classes; {len(portals)} missing mage travel IDs; report written.')
