# Rebound

Agents continuing this project: read [SHARED_MEMORY.md](SHARED_MEMORY.md) first
and update it with verified progress before handing work to another environment.

A browser-based Flutter workspace for planning and practicing World of Warcraft **Legion 7.3.5 PvE** keybindings. English UI; Turkish Q and English Q keyboards. No desktop application is required. **Rebound Bridge 0.35.0** also provides an experimental in-game planner: `/rb` → Add missing → Apply additions → Bind on bars. The web remains available while remaining editor features are ported.

## Use

1. Choose a specialization, Raid/M+ draft and set name.
2. Open **Talents**, **Keyboard settings** or **Macros** when needed; edit bindings in the main keyboard workspace.
3. Drafts save in this browser per spec and mode. Use **Profile & downloads → Download JSON** for a portable backup; **Import JSON** restores it.
4. Download the addon from the same menu and extract `ReboundBridge` into WoW `Interface/AddOns`.
5. **Copy to WoW**, then `/rb` → **Import / settings** → paste into Import text → Preview → Apply (saves and switches).

For character-specific racial/profession/pet actions, use **/rb → Import / settings → Settings & recovery → Character spells**,
copy the text into the web **Character spells** dialog, review, then **Add optional**.
Existing keys and locks are preserved. Player spells can be bound or placed on
Bar 6; pet actions use reviewed custom macros and require the matching active pet.

See the [Turkish user guide](docs/USER_GUIDE.tr.md), [feature set](docs/FEATURE_SET.md), [web delivery notes](docs/WEB_PLAN.md) and [client acceptance checklist](docs/client-verification.md). There is no public hosted URL yet.

The [WeakAuras generation proposal](docs/WEAKAURAS_PLAN.tr.md) describes shared
templates and spec-specific groups. Bridge 0.35.0 offers **all 36 Legion specs**
through `/rb → WeakAuras → Open WA import` for the reviewed WA 2.16.3 (schema 26) and schema 86 Legion ports.
Windwalker's last-attack reminder includes one custom Lua trigger; other trackers
use native aura/resource triggers. Custom Lua filters short cooldowns and provides compact
dynamic placement (32px mechanics, separate 24px recharge icons, 4px gaps). See the [all-spec coverage](docs/WEAKAURAS_ALL_SPECS.tr.md)
for the 756-talent inventory and explicit mechanic gaps. Package availability does
not imply exhaustive mechanic or live-client certification. Installation finishes in WeakAuras.

Start with the [documentation index](docs/README.md) and [current status](docs/STATUS.md).
Dated observations are in the [trial log](docs/LOCAL_TRIAL.tr.md).

## In-game action bars

`/rb` opens a control center. **Add missing → Apply additions** preserves
existing actions, duplicate buttons, keybindings, bar positions and personal macros.
Only missing actions enter empty **unbound** slots. Existing talent spells can be
upgraded to conditional macros in the same slot; their keys do not change.
All 36 specs reserve active-capable talent tiers, including currently passive
choices. Repeating Apply does not rearrange or duplicate actions.

New combat actions use bars 2–5 (2–4 when existing Utility overflow owns bar 5);
Utility uses bar 6 and any existing Utility overflow. Bar 1 is not repurposed.
If the appropriate area is full, Preview stops without changing the layout.
Hidden or misplaced existing actions are reported rather than silently moved.

**Bind on bars** opens ElvUI's `/kb`. Trinket slots 13/14 have persistent use
macros; changing equipment requires no macro edit. **Mounts / Utility → Macro
draft** offers Belt (6), Cloak (15) and an optional **Trinket burst** template.
The latter attempts slots 13 then 14; item shared cooldowns still apply. A chosen
burst spell may be added manually; Rebound does not choose a rotation for you.

**Save layout** stores bound and unbound actions, keys and presentation per spec /
binding set. **Restore saved** requires confirmation and rolls back on failure.
This local snapshot does not change talents or gear. Existing named import sets
and the web remain available through settings. Restart WoW for the new Lua file.

## Development

Tested toolchain: Flutter 3.50.1 / Dart 3.14.0. Python packages in `tools/requirements-test.txt` are only required for addon tests. End users need a browser and the WoW addon, not Flutter or Python.

```powershell
flutter pub get
dart run tools/build_planner_data.dart
python tools/test_planner.py
python tools/test_planner_ui.py
python tools/test_planner_sets.py
python tools/test_talent_generation.py
python tools/test_generate_safety.py
python tools/test_mount_utility.py
python tools/package_addon.py
flutter run -d chrome
```

## Validate and build

```powershell
flutter analyze
flutter test
python -m pip install --target build/test_deps -r tools/requirements-test.txt
python tools/test_bridge.py
python tools/test_binding_labels.py
python tools/test_loadouts.py
python tools/test_spellbook.py
python tools/test_aura_catalog.py
python tools/test_auras.py
python tools/package_addon.py
flutter build web --no-web-resources-cdn
```

Serve `build/web` over HTTP locally or HTTPS in production; do not open `index.html` via `file://`. For local release testing: `python -m http.server 8085 --bind 127.0.0.1 --directory build/web`. Deploy the directory as static files. A subpath deployment requires rebuilding with `--base-href /your-path/`. Browser clipboard access may require HTTPS; selectable import text remains available.

## Scope and limits

See the [36-spec spell coverage audit](docs/catalog-coverage-audit.md): travel, pet utility and race/profession coverage is not exhaustive.

Catalogs cover 12 classes/36 specs, selected talents, artifact actions reserved before learning, editable movement, excluded keys, recommendations, custom macros and speed/accuracy practice. Recommendations are heuristics, not encounter simulation. Browser/OS shortcuts can intercept key combinations.

The addon owns in-game bindings, native-bar placement, macro creation, saved sets and recovery. Game combat and talent restrictions still apply. Same-spec saved sets are supported; gear switching is not. Automated tests do not certify every spell/server/ElvUI version; real Legion client acceptance remains required.

Profiles stay in browser local storage; the app has no account or profile-upload backend. Clearing site data removes drafts. JSON downloads back up the active draft only. The web app does not scan game files or install addons automatically. The retired desktop implementation is available in Git history.

## Repository

- `lib/`: Flutter planner, model, catalog, editor and browser storage.
- `web/`: static web entry point and branding.
- `addon/ReboundBridge/`: Legion companion addon.
- `assets/downloads/ReboundBridge.zip`: reproducible addon download, rebuilt by `tools/package_addon.py`.
- `test/`, `tools/test_*.py`: Flutter and Lua regression checks.
- `docs/`: usage, scope, acceptance checklist and dated evidence.

Track `pubspec.lock`. Do not commit local profiles, build outputs or game SavedVariables.

WA catalog maintenance: edit `tools/aura_rules.py`, then run
`python tools/build_auras.py`. The offline generator updates the 33 additional
packages and coverage report; the original Destruction/WW/Frost packages keep
their hand-authored IDs. `python tools/build_auras.py --check` detects drift.
The checked-in evidence contains spell facts from the reviewed Legion WA template,
not an executable copy of the third-party addon. New aura IDs need evidence and
live acceptance, not just a matching name.

## Mounts and Utility macros (0.26.0)

`/rb → Utility → Mounts`: right click a collected mount, choose Ground/Flying/Aquatic,
and it appears in the first free Utility slot immediately. Preview & Apply creates the macro and places it
on Bar 6 without a key. Role choices are preferences; riding/zone restrictions
still apply. Smart mount builds swimming/flyable/ground conditions from these
choices. The picker is Rebound's own list, not a Blizzard Mount Journal hook.
Macro draft accepts a reviewed name/body and belt/cloak/trinket templates. Existing
macros with different bodies are never overwritten; use a new name. Identical
mount choices reuse the same macro; retired macros remain under the existing
recovery policy. Utility macros use named-set envelope V5 and require Bridge0.26.


## Server mechanic observation (0.27.0)
`/rb -> Practice` records a bounded Destruction/Backdraft experiment with manual
casts, five saved results and anonymized JSON export. Details v7.3.5.5572 source
was checked for optional read-only segment snapshots; no segment reset is used.
Trigger/consumption observations are not numeric talent/legendary certification.
See [scope and protocol](docs/MECHANIC_TEST_PLAN.tr.md). New Lua files require a
full client restart on installation. Live acceptance remains pending.

The control center also opens installed ExRT, Details and DBM tools. ExRT 3910
is the Legion-era release; a folder on disk does not mean it is enabled on the
current character. No automatic raid messages are sent.
