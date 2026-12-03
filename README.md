# Rebound

Agents continuing this project: read [SHARED_MEMORY.md](SHARED_MEMORY.md) first
and update it with verified progress before handing work to another environment.

A browser-based Flutter workspace for planning and practicing World of Warcraft **Legion 7.3.5 PvE** keybindings. English UI; Turkish Q and English Q keyboards. No desktop application is required. The companion **Rebound Bridge 0.17.0** addon applies import strings in game.

## Use

1. Choose a specialization, Raid/M+ draft and set name.
2. Open **Talents**, **Keyboard settings** or **Macros** when needed; edit bindings in the main keyboard workspace.
3. Drafts save in this browser per spec and mode. Use **Profile & downloads → Download JSON** for a portable backup; **Import JSON** restores it.
4. Download the addon from the same menu and extract `ReboundBridge` into WoW `Interface/AddOns`.
5. **Copy to WoW**, then `/rb` → paste into Import text → Preview → Sets → Review / Save twice → Apply.

For character-specific racial/profession/pet actions, use **/rb → Character spells**,
copy the text into the web **Character spells** dialog, review, then **Add optional**.
Existing keys and locks are preserved. Player spells can be bound or placed on
Bar 6; pet actions use reviewed custom macros and require the matching active pet.

See the [Turkish user guide](docs/USER_GUIDE.tr.md), [feature set](docs/FEATURE_SET.md), [web delivery notes](docs/WEB_PLAN.md) and [client acceptance checklist](docs/client-verification.md). There is no public hosted URL yet.

The [WeakAuras generation proposal](docs/WEAKAURAS_PLAN.tr.md) describes shared
templates and spec-specific groups; this integration is not implemented yet.

Start with the [documentation index](docs/README.md) and [current status](docs/STATUS.md).
Dated observations are in the [trial log](docs/LOCAL_TRIAL.tr.md).

## Development

Tested toolchain: Flutter 3.50.1 / Dart 3.14.0. Python packages in `tools/requirements-test.txt` are only required for addon tests. End users need a browser and the WoW addon, not Flutter or Python.

```powershell
flutter pub get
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
