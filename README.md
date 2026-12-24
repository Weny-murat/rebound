# Rebound

Agents continuing this project: read [SHARED_MEMORY.md](SHARED_MEMORY.md) first
and update it with verified progress before handing work to another environment.

A browser-based Flutter workspace for planning and practicing World of Warcraft **Legion 7.3.5 PvE** keybindings. English UI with Turkish Q and English Q keyboards. No desktop application is required. **Rebound Bridge 0.66.0** also provides an experimental in-game planner via `/rb` → Actions & tools → Add missing → Apply additions → Bind on bars. The web remains available while remaining editor features are ported.

Restart the Legion client after installing 0.66.0 so all three new Lua files load.
**/rb → Settings** offers a 15-second preview for display, chat, borders and combat
indicators. Use `/rb profiles` to share or restore a layout without importing
bindings, action slots or macros. UI scale and glow are client-wide and opt-in.

Use **`/rb edit`** outside combat to preview standalone unit frames and a class resource bar. Choose **Compact PvE** for a starting layout or **Enable in game** for individual items, then **Apply & close**. Each character and specialization has its own layout. Matching Blizzard frames are hidden by default. Choose **Blizzard: keep** in Unlock UI → Items to show both. See the [Turkish guide](docs/USER_GUIDE.tr.md#edit-mode).

## Use

1. Choose a specialization, Raid/M+ draft and set name.
2. Open **Talents**, **Keyboard settings** or **Macros** when needed; edit bindings in the main keyboard workspace.
3. Drafts save in this browser per spec and mode. Use **Profile & downloads → Download JSON** for a portable backup; **Import JSON** restores it.
4. Choose **New install** for [Bridge + WeakAuras 2.16.3](assets/downloads/Rebound-Legion.zip) or **Update** for [Bridge only](assets/downloads/ReboundBridge.zip) with existing WA. Extract the folders into WoW `Interface/AddOns`. Never downgrade a schema 86 profile.
5. **Copy to WoW**, then `/rb` → **Actions & tools → Import / tools** → paste into Import text → Preview → Apply (saves and switches).

For character-specific racial/profession/pet actions, use **/rb → Actions & tools → Import / tools → Settings & recovery → Character spells**,
copy the text into the web **Character spells** dialog, review, then **Add optional**.
Existing keys and locks are preserved. Player spells can be bound or placed on
Bar 6; pet actions use reviewed custom macros and require the matching active pet.

See the [Turkish user guide](docs/USER_GUIDE.tr.md), [feature set](docs/FEATURE_SET.md), [web delivery notes](docs/WEB_PLAN.md) and [client acceptance checklist](docs/client-verification.md). There is no public hosted URL yet.

The [WeakAuras generation proposal](docs/WEAKAURAS_PLAN.tr.md) describes shared
templates and spec-specific groups. Bridge 0.61.0 offers **all 36 Legion specs**
through `/rb → WeakAuras → Open WA import` for the reviewed WA 2.16.3 (schema 26) and schema 86 Legion ports.
For a matching older schema 86 group, use **Update WA package** and confirm
**Update** in WeakAuras. Keep **Conditions**, **Display**, **Trigger** and
**Load Conditions** selected. Leave **Size & Position** unchecked to keep placement.
[Destruction v23](docs/WEAKAURAS_DESTRUCTION.tr.md) uses ReboundBridge for queued
SFX voice reminders. Custom Lua also handles talent checks and Windwalker's last attack. Custom Lua filters short cooldowns and provides compact
fixed positions across target and proc changes (32px mechanics, separate 24px recharge icons, 4px gaps). See the [all-spec coverage](docs/WEAKAURAS_ALL_SPECS.tr.md)
for the 756-talent inventory and explicit mechanic gaps. Package availability does
not imply exhaustive mechanic or live-client certification. Installation finishes in WeakAuras.

Hunter v13 keeps Focus independent and shows tracked combat cooldowns even
when ready. Cyan counts charges, gold counts stacks, and white shows time left.
Back up any customizations and reimport only the relevant Rebound
Hunter group. On WA 2.16.3 the panel reports current visibility and a sample
taken 1.5 seconds into combat.

Start with the [documentation index](docs/README.md) and [current status](docs/STATUS.md).
Dated observations are in the [trial log](docs/LOCAL_TRIAL.tr.md).

## In-game action bars

`/rb` opens a control center. **Start fresh → Apply reset** clears shortcuts for
bars 1–6 and direct spell, item and macro bindings represented on those bars.
Plain number-row keys (1 through 0, minus and equals) keep their bindings.
Unused ones return to bar 1. Modified keys such as Shift+1 can still be cleared.
Use **Enable bars** for Blizzard action buttons and the secure Utility bar.
Use **/rb → Unlock UI** to drag a bar. Right-click it for scale, columns
and button count. **12 buttons / 4 columns** gives three rows of four.
The stock Rebound WA group now aligns automatically before the first save.
**Align WA** repeats this for unlocked icons. Matching power and channel bars
are hidden in play and in the WeakAuras preview. Target frames show up to eight debuffs, prioritizing yours
and your pet's. Cast and channel fills advance on every rendered frame.
Move the two BigWigs timer stacks independently with `/rb bw`. Positions
apply at runtime per character and spec. The BigWigs profile stays intact.
Right-click timed buffs or internal cooldowns to set their origin and growth.
Choose **Lock & save** to keep changes or **Cancel** to discard them.
**Restore bars** returns the buttons to their previous parents and anchors.
It fills gaps while keeping movement keys and existing button positions.
Review the key list and binding scope first. Account bindings affect all characters.
Use **Bind on bars** to rebind. **Undo reset** restores the layout and keys from
before the last reset, replacing subsequent edits. Manual saves are separate.

**Add missing → Apply additions** preserves
existing actions, duplicate buttons, keybindings, bar positions and personal macros.
Only missing actions enter empty **unbound** slots. Existing talent spells can be
upgraded to conditional macros in the same slot; their keys do not change.
All 36 specs reserve active-capable talent tiers, including currently passive
choices. Repeating Apply does not rearrange or duplicate actions.

New combat actions use bars 2–5 (2–4 when existing Utility overflow owns bar 5);
Utility uses bar 6 and any existing Utility overflow. Bar 1 is not repurposed.
If the appropriate area is full, Preview stops without changing the layout.
Hidden or misplaced existing actions are reported rather than silently moved.

**Bind on bars** opens Rebound's hover binding mode. Save to commit or press Esc to cancel. Trinket slots 13/14 have persistent use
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

The addon owns in-game bindings, native-bar placement, macro creation, saved sets and recovery. Game combat and talent restrictions still apply. Same-spec saved sets are supported; gear switching is not. Automated tests do not certify every spell or server build; real Legion client acceptance remains required.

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

## Mounts and Utility macros

Open `/rb → Mounts / Utility`, select a free button, then choose a mount and its role.
Rebound places the macro on that Bar 6 button immediately. Role choices are preferences; riding/zone restrictions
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

### Boss mods

Use `/rb test` outside combat or **Boss mods → Test bars** to preview three
countdowns and dungeon alerts for 20 seconds. Repeat to stop. Voice cues and
the two-second chime use bundled Ogg files on the SFX channel. Toggle them
with **Sound on/off**. The Destruction results command is `/rb test results`.

Use /reload after upgrading from 0.47.x through 0.59.2. For existing groups, follow the WeakAuras update steps above. Non-Hunter cooldowns remain
visible while recharging after combat. Havoc uses one icon for the effect and remaining cooldown, without the NPC name.
The Warlock tier 5 macro shows Demon Skin as a passive tooltip and casts only
Burning Rush or Dark Pact when selected.
Rebound observes boss casts and learns timings per character, realm, encounter,
difficulty, phase and occurrence. Three consistent measurements enable an
estimate. Il'gynoth has selected initial timers and phase rules. Other encounters
learn from boss-unit cast starts. This does not replace the full DBM catalog.
**/rb → Boss mods** opens automatic observations and **Test bars**. Optional
DBM comparison logs and manual corrections remain under **DBM logs**.

### Utility and main bar

Choose an action and a free button in either order. Changes take effect immediately. Right-click to remove an unchanged Rebound Utility action. Done closes the window. Existing central shortcuts stay intact. The compact Rebound preset places Bar 1 at the top of the central rows.

### Group tools

Bridge 0.65 runs without ElvUI. Disable other action bar replacements before testing.
Use `/rb cast`, `/rb buffs` and `/rb icd` to place the independent cast, buff
and estimated internal cooldown panels. `/rb matte` opens BigWigs settings.
Choose **Bars → Style → Rebound Matte** to try the optional style.

The full package pins the Legion 2.16.3 port by Dutchbag and includes the original WA license. Run `python tools/check_addon_install.py "<Legion>/Interface/AddOns"` on both PCs to check the ZIP, installed Bridge and five WA modules against the 2.16.3 reference. This does not inspect saved groups or imply that another build is incompatible.
Check the installed spec group in `/rb` under WeakAuras. Current templates are
Destruction v23 and all other specs v16. Combined effect icons
show remaining cooldown even for short spells. Selected short timers and charge trackers bypass the 45s standalone filter.

Use `/rb move`, `/rb unlock` or **/rb → Unlock UI** outside combat. See Rebound frames, encounter tools, action bars and the current spec's aura slots together. Drag the aligned row as a unit. Shift-drag ungrouped icons by category. **Separate** resolves overlaps in the selected party or raid scene where space permits. Locked items stay fixed. Use **Undo** or **Lock & save**. Live aura positioning requires the stock Rebound WA group. The preview works without WA. Use `/rb raidcd` to enable and position the detached raid list. It starts disabled.

Each multi-action row inherits its own Legion action page. The default main page shows 72 distinct slots across the six bars. Paging the main row hides the corresponding fixed row. Pet actions retain their own bindings and can be positioned under **/rb → Pet actions**. The standalone resource bar suppresses the matching Rebound WA display and the matching player power strip at runtime.

Party cooldown icons sit to the left of each health bar with interrupts closest to the bar. Debuffs sit on the right. The default 40-player raid layout uses four columns of ten.

Use /rb test pt, /rb test raid or /rb test raid40 to add 5, 20 or 40 sample units to the alerts demo. Switch directly or use /rb test to stop. These non-interactive previews reuse the cooldown display without changing live ElvUI headers or reports.

The Rebound profile places class icons or NPC levels inside the player and target frames and softens bright health colors. Compact boss timers sit right of center. Timed buffs and internal cooldowns default to the left of the minimap. Separate reserves space for the stock minimap and quest tracker. Default action rows use 29-pixel buttons. Expired rows collapse and new entries join below the remaining ones.

Dungeon alerts cover visible hostile trash casts and channels on all
party-instance difficulties, including solo. Enemy nameplate badges identify concurrent
casts and highlight the highest-priority local response. Only critical live recommendations trigger audio.
The Legion DBM and LittleWigs lists include interrupts, movement warnings
and a small set of targeted damage spells eligible for defensive advice.
The [Legion MDT snapshot](https://github.com/Nnoggie/MythicDungeonTools/tree/b49fde222f325f6c421c585c39985b920383ef68/Legion)
supplies 267 NPC IDs and boss exclusions. Advice requires a live unit.
Stuns and breakable controls
are tracked per NPC type and ability. Neither MDT, DBM nor WA is required.
No automatic casting or group messages. Live testing is pending.

**Group tools** shows
a sample party while solo. Its timers never enter the dungeon report.
Rebound provides class-colored group health bars and party cooldown columns. Raid cooldowns are optional and independent of raid frames.
Party icons track individual cooldowns including Anti-Magic Shell and Dark Pact.
Your own spells use client cooldowns and charges. Other members use class defaults,
available inspection data and observed casts. Rebound never requests an inspection.
Remote timers marked `~` are estimates from observed casts. A question mark means
the cooldown is unknown. Battle rez charges and personal lust lockout use client data.
Open **/rb → Group tools** for local dungeon reports, the off switch and ExRT.
No WA reimport is needed. Live party and raid verification is pending.

The control center also opens installed ExRT, Details and DBM tools. ExRT 3910
is the Legion-era release; a folder on disk does not mean it is enabled on the
current character. No automatic raid messages are sent.
