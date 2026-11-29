# Rebound

A Windows Flutter app for planning and practicing World of Warcraft **Legion
7.3.5 PvE** keybindings, with an experimental in-game import addon.

The interface is English. Keyboard layout is a separate preference: Turkish Q
and English Q are supported, with classic and simple keyboard views.

## Requirements and setup

Tested with Flutter **3.50.1**, Dart **3.14.0**, Windows, and Visual Studio with
the **Desktop development with C++** workload. Python 3 is needed only for addon
tests and asset maintenance. No WoW installation is required to run the planner.

```powershell
git clone <your-repository-url> rebound
cd rebound
flutter pub get
flutter run -d windows
```

`pubspec.lock` is tracked to retain resolved application dependencies. Assets and
talent data are included; rebuilding does not require downloading them again.

## Checks and release build

```powershell
flutter analyze
flutter test
python -m pip install --target build/test_deps -r tools/requirements-test.txt
python tools/test_bridge.py
flutter build windows
```

Close any running release executable before rebuilding. Output:
`build/windows/x64/runner/Release/rebound.exe`. Distribute the **entire Release
directory**, including its DLLs and `data`, not the executable alone.

## Features

- All 12 Legion classes and 36 specializations, including tanks and healers.
- Curated castable actions and 756 talent choices from version-specific sources;
  source coverage is separate from real-client certification.
- Seven talent rows per spec, active spell grants and replacement spells.
- Each spec's artifact action is gated by the profile's artifact-unlocked toggle.
- Demonology Felguard / Service Felguard, Druid affinity grants and Rebirth macros,
  healer/dispel/interrupt priorities, and Demon Hunter talent levels.
- Use Healthstone as an item action, separate from Create Healthstone.
- Raid and Dungeon / Mythic+ recommendation modes, pet-specific Command Demon
  handling, and an independent Grimoire of Service pet selector.
- Drag and drop, searchable key menus, and hover key capture with modifiers.
- Configurable movement and strafe bindings, movement locking, excluded keys,
  and reset to default.
- Only occupied keyboard layers are shown, in Normal → Shift → Alt → Ctrl order,
  two boards per row. Used combined-modifier layers follow these.
- Standard mouse and two side buttons; speed/accuracy practice with 20 answers.
- Profile JSON loading, saving and Save as; visible active file path.
- Optional mouseover combat resurrection macro binding during addon import.
- Custom macro actions: paste the exact in-game macro name/text, choose a priority,
  and automatically place a standalone burst/trinket macro or replace a spell with
  its pet/target-control macro while inheriting the spell's key.

## Recommendation behavior

Recommendations are explicit PvE heuristics, not a rotation or encounter simulator.
Core rotation gets Normal keys first. Nearby letters precede numbers; Shift
letters precede Shift+1–5. Defensives, interrupts and combat cooldowns use Shift.
Freed movement keys join the easy-key pool; occupied movement and excluded keys
are not used by automatic suggestions, including their modifier combinations.

Soulstone and Raise Ally receive combat resurrection priority. Preparation spells,
Doomguard and Infernal remain available under **All / Optional** but are not
automatically bound. Selecting Sacrifice suppresses pet-dependent recommendations.
Service has its own pet choice, separate from the active permanent pet. Supremacy
adds permanent Doomguard/Infernal options. Only Felhunter/Doomguard commands get
interrupt priority; taunt, healing and knockback have separate treatment.
Manual inclusion overrides defaults. Dungeon mode adds control recommendations;
Raid keeps those situational spells optional. Mode changes preserve existing keys.

Talent changes preserve remaining bindings and assign new spells to vacant keys.
**Generate recommended layout** explicitly rebuilds spell placement. Movement
preferences remain intact. Exclusion changes also regenerate recommendations.

## Profiles and personal backups

The default profile is `%APPDATA%/Rebound/profile.json`, loaded at startup.
**Load profile** opens another JSON file; **Save profile** writes the active file;
**Save as** creates a separate profile. An invalid input file leaves the current
layout intact. Other profile files can be reopened using Load profile.

Personal profiles are separate from the source repository. Save them to a backed-up
location of your choice. `/profiles/`, `/backups/` and root `profile.json` are ignored
by Git. Switching specs, opening another profile, and normal window closing prompt
to Save, Continue without saving, or Cancel when the profile has changed. Failed
saves cancel the pending action. Save writes the current profile to the displayed
active path before switching; the new spec then has unsaved changes. Use Save as
to keep it in a separate file. Closing from practice uses the same protection.
Forced process termination and power loss cannot show this prompt.

## WoW addon

### Custom macros

Use **Custom macros → Add macro** in the desktop app. Enter a display name, the
unique in-game macro name, and the complete macro text. For burst/trinkets leave
**Use instead of spell** on **Standalone action**. For a spell with pet/target
conditions, select that spell: its direct binding is replaced by the macro and
its existing key is inherited. Linked macros follow talent/artifact availability.

Lower priority values are allocated first. Priorities 1–22 prefer Normal keys;
23–99 prefer Shift, then Alt/Ctrl. Presets: Frequent 10, Emergency 28, Burst 40,
Utility 60. Saving edits preserves existing keys; **Generate recommended layout**
rebuilds placement using the new priority. Macros also support manual key capture,
drag/drop, inclusion/exclusion and practice. Edit/delete them in the macro panel.
Deleting from the profile does not delete the in-game macro.

Custom macros require **Bridge 0.6 / export V5**. Keep/create the macro in WoW
using the exact name and text pasted in the app. Preview checks both account and
character slots, rejects duplicate names or different bodies, and shows the decoded
macro text. Apply rechecks name, body and slot before changing bindings. Macro text
is never executed or edited by binding import. Bridge 0.8 adds a separate reviewed **Create macros** action for missing custom macros. Its commands run only through the
normal game macro when you press the assigned key. Normal game restrictions still
apply to `/use`, `/cast`, targeting and multiple cooldowns.

V5 uses `CUSTOM:NAME_HEX:BODY_HEX=KEY` (UTF-8 bytes, LF line endings), alongside
existing movement, spell, item and combat-rez rows. V1–V4 remain supported. Macro
profiles allow 32 custom actions, name lengths up to 64 UTF-8 bytes and bodies up
to 1024 bytes; WoW may impose a smaller editor limit. The total import is limited
to 80 assignments. The hex format preserves newlines and conditions without
treating a macro command as another import row.

ElvUI labels appear on the **exact macro button**, not the plain spell it casts.
An old direct spell binding bypasses `/petattack` and other macro commands; use
the replacement-spell option and reimport to bind the macro itself.

### Import and restore

Copy `addon/ReboundBridge` into WoW `Interface/AddOns`, restart WoW, then open
**`/rebound`**. This is the single entry command. In the desktop app choose
**Export to WoW → Copy text**, then in the addon choose **Import text** and paste
with Ctrl+V. **1. Preview** shows every change in a scrollable view; **2. Apply
changes** saves the reviewed bindings. **Client report** generates copyable
diagnostics without replacing your import draft. **Help / first import** explains
the whole flow in the same panel. Preview also lists changes in game chat. Apply
updates the current account/character binding set; Restore restores the last import.
Account-wide binding changes also affect other characters using that binding set.

**Show bindings on ElvUI bars** in `/rebound` enables cyan key labels at the top
left of matching buttons. It is on by default and remembers your preference.
Place the spell, Healthstone item, or exact bound macro on your bar as usual.
Labels read the current direct bindings; they do not move buttons or replace
ElvUI's own hotkey text. `S-E` means Shift+E, `C-R` Ctrl+R, `A-F` Alt+F,
and `M4` mouse button 4. A mouseover Soulstone macro's key appears on that macro,
not on the plain Soulstone spell. Paging and binding changes refresh the labels.
### Automatic mouseover macros

Native bar setup creates `RB_M<spellID>` macros for explicitly classified targeted
heals, absorbs, dispels, DoTs, crowd control and resurrection. Friendly spells try
living friendly mouseover, friendly target, then self. Hostile DoTs/control try
living hostile mouseover, then hostile target. Penance/Holy Shock accept either
mouseover type before target. Resurrection requires a dead friendly unit;
Soulstone also supports applying its buff to a living ally. Targeted direct attacks and channels also use hostile mouseover, then hostile
target. Ground-targeted and player-centered abilities keep their original targeting. This is an explicit spell
list, not a blanket conversion of every ability tagged Healing or Utility.

Run `/reboundui` after upgrading to migrate unchanged generated `RB_S` macros to
mouseover versions. Old macros are retained for restore; arbitrary custom macros
are never rewritten. Macro capacity is checked before slot changes; no macros are
automatically deleted. Native cooldowns, fixed key positions and unlearned markers
continue to work. The generated macro body is visible/editable in WoW `/macro`.

### Native ElvUI learning bars

Bridge 0.11 uses real ElvUI action buttons. Run `/reboundui` (or **Learning UI**
in `/rebound`) to copy/select the separate **Rebound** profile and arrange the
current spell, item and macro assignments in fixed rows by modifier.
The three default rows (Normal, Shift, Alt) use these 12 columns; Ctrl is shown only when used:
`1 2 3 4 5 Q E R T F G S`. Unassigned positions can hold manually dragged actions; imports preserve these.
A new binding that conflicts with a manual action stops before replacement.
Adding or removing assignments does not shift other icons. Other keys use 12 extra positions, assigned
once and remembered account-wide in ReboundSettings. Exhausting those positions
stops setup before changing bars. Utility Bar 6 remains separate.
Buttons show icons and native hotkeys without spell names. ElvUI/WoW provide
clicks, global cooldown, cooldown swipes, charges and tooltips.

Known spells and available items go directly into action slots. When pickup is
unavailable, Rebound creates a `#showtooltip` + `/cast` or `/use` macro, including
unlearned spells that become usable later. Existing custom macros keep their
complete bodies. Macro capacity and conflicting names are checked before moving
slots. Five combat bars are available; layouts requiring more are rejected. Bar 6 is
reserved for 12 manually placed utility actions (mounts, toys, etc.) at the right
edge (hidden when empty at setup; enable Bar 6 in ElvUI to fill it). It stays visible when F8 hides combat bars. Move/configure it through ElvUI;
subsequent imports preserve its contents and placement. The native stance bar is
enabled to the left of the main bars; WoW hides it when there are no forms/stances. Unlearned spells and exact
Rebound spell macros have a dark overlay and amber `!`, removed automatically
when the spell becomes learned. Custom multi-action macros are not classified.

**F8** hides/shows these bars, including during combat. The previous F8 binding
is recorded. Further desktop imports refresh the native placement automatically.
`/reboundui restore` restores the recorded slots, keys and previous ElvUI profile
on the same character/spec/binding set. Generated macros remain for review.
The original profile is preserved; action slots themselves are character data,
so switching ElvUI profiles alone does not undo placement. Use the restore command.

Update the full addon folder. Existing installations can use `/reload`; first
installation of Bindings.xml requires a client restart. Lua 5.1 tests:
`python tools/test_learning_guide.py`, `python tools/test_bridge.py`, and
`python tools/test_binding_labels.py`.

V2 replaces all six movement actions, including secondary movement keys; unassigned
movement actions are cleared. V1 spell-only exports remain readable. Action bar
slots are not rearranged. The addon rejects combat-time imports, unlearned spells,
duplicate keys and stale previews. Failed application attempts roll bindings back.

V4 adds typed `ITEM:5512=KEY` Healthstone bindings and supports V3 macro rows.
The addon validates the item ID and cached item name, warns when no Healthstone
is in your bags, and uses an item binding rather than pretending it is a learned
spell. If item data is not cached, create/inspect a Healthstone and preview again.
Old V1–V3 exports remain supported. Install the updated addon for V4 imports.

For mouseover combat resurrection, copy the text from the app and create the macro
in game with the exact shown name (`ReboundSoulstone` / `ReboundRaiseAlly` /
`ReboundRebirth`). Enable
the checkbox to produce a V3 export. The addon validates the macro before binding
the key to it. Missing or changed macro text is rejected. The macro prioritizes a
dead friendly mouseover, then a dead friendly target; use normal Soulstone for
preparation on living targets. Displayed macro text uses English spell names;
localized clients require localized names. The conditional form is documented in
the [Blizzard UI and Macro forum](https://us.forums.blizzard.com/en/wow/t/useful-macro-templates/42937).

The addon is covered by Lua 5.1 mock-API tests, but **has not been verified in a real
7.3.5 client**. Check physical keyboard mappings and mouseover behavior in game.

## Repository map

| Path | Purpose |
| --- | --- |
| `lib/` | Flutter interface, profiles and recommendation rules |
| `test/` | Model, widget, profile-file and binding tests |
| `addon/ReboundBridge/` | WoW addon and metadata |
| `assets/` | Keyboard art, spell icons, source manifests and talent source data |
| `tools/` | Asset importers, recommendation preview and Lua tests |
| `windows/` | Windows Flutter runner and build configuration |

`tools/build_talents.py` rebuilds the four talent trees from checked-in source data
and fetches supporting spell data. `tools/fetch_spell_icons.ps1` refreshes starter
icons. These are explicit maintenance tasks, not required build steps.

`tools/build_legion_data.py` regenerates the remaining 32 trees, castable catalogs,
all-spec metadata and addon diagnostic IDs offline from checked-in evidence.
Use `--fetch` only to fetch missing spell evidence/icons after changing
`tools/legion_rules.py`. That file is an explicit allowlist: source "active" flags
alone are insufficient because triggered effects share the same flag. The original
four specs keep their established rules and existing saved bindings.

Coverage: Warrior (Arms/Fury/Protection), Paladin (Holy/Protection/Retribution),
Hunter (Beast Mastery/Marksmanship/Survival), Rogue (Assassination/Outlaw/Subtlety),
Priest (Discipline/Holy/Shadow), Death Knight (Blood/Frost/Unholy), Shaman
(Elemental/Enhancement/Restoration), Mage (Arcane/Fire/Frost), Warlock
(Affliction/Demonology/Destruction), Monk (Brewmaster/Mistweaver/Windwalker),
Druid (Balance/Feral/Guardian/Restoration), Demon Hunter (Havoc/Vengeance).

## Git backup

This project can be committed without build output, editor caches or personal
profiles. Before committing, review `git status` and `git diff --cached`.

```powershell
git add .
git commit -m "Describe the change"
# Once, after creating your own remote repository:
git remote add origin <your-repository-url>
git push -u origin main
```

For an offline history backup:

```powershell
New-Item -ItemType Directory -Force backups
git bundle create backups/rebound.bundle --all
git bundle verify backups/rebound.bundle
# Restore into a new directory:
git clone backups/rebound.bundle restored-rebound
```

A bundle includes committed history and refs, not uncommitted changes or ignored
profiles. Copy it to another device or backup service for protection against disk
loss. No remote is configured automatically.

## Data credits and limitations

See [assets/ATTRIBUTION.md](assets/ATTRIBUTION.md) and the per-file source manifests.
Spell icons belong to Blizzard Entertainment; the keyboard image has its own
CC BY-SA 4.0 license. No blanket license over third-party assets is implied.

Catalogs cover curated combat and utility actions for all specs, not every racial,
profession spell, pet-family action, faction portal or cosmetic spell. PvP talents,
rotation simulation and importing existing game bindings are not implemented. Turkish
special characters and unsupported keys are visible but cannot be exported.

Current review checkpoints: [roadmap](docs/ROADMAP.md) and
[Destruction spell audit](docs/destruction-review.md). These separate verified
catalog changes from proposed priorities and outstanding real-client checks.

Use **/rebound → Client report** with the updated addon to copy a read-only report for
the remaining version-specific checks. It changes no bindings and casts nothing.
See [client verification](docs/client-verification.md).

Bridge 0.5 reports the current class/spec, selected talents, both equipped weapon
slots and current spec's catalog plus spellbook IDs. It preserves the import draft
and changes no bindings. Copy the entire addon folder, including `SpecCatalog.lua`,
when updating. Numeric source tooltip values can be unresolved; they are never
used as damage, cooldown or healing simulation inputs.


### Direct WoW folder transfer (Bridge 0.7)

Under **WoW sync → WoW folder connection**, choose the Legion directory
containing `Wow.exe` or `Wow-64.exe` and `Data`. The app remembers this path.
**Send to WoW** installs the bundled Bridge and writes the current profile to
`Interface/AddOns/ReboundBridge/DesktopImport.lua`; no clipboard step is needed.
First installation or a changed addon file list requires a full game restart
and enabling Rebound Bridge. Subsequent sends require `/reload`, then
`/rebound → Load desktop → Preview → Apply`. Nothing is automatically applied.
The receiver rejects a desktop profile for a different active spec and rejects
spec changes between preview and apply. Select the intended character before
applying: this folder handoff contains one latest profile, not a per-character queue.

Existing managed addon files are backed up under `WoW/ReboundBackups/bridge-*`
before updates. The installer preserves unrelated files, WTF settings and game
macros. Macro names/text must still match; sending alone does not create or rename game macros. Bridge 0.8 can create missing custom macros in-game after review. The desktop profile itself still uses the normal Save
button. File-transfer tests use temporary game directories; live Legion reload
behavior remains to be verified in the user's client.


### Workspace navigation

The desktop workspace separates **Character**, **Keybinds**, **Macros**, and
**WoW sync** into persistent tabs. Save/Load controls and unsaved status stay
visible above the workspace. Movement details are collapsed by default in the
spell library. Switching tabs retains editor state and disables keyboard focus
in hidden sections. Profile paths are available on the saved-status tooltip.


### Read characters and create macros (Bridge 0.8)

After installing Bridge 0.8, fully restart WoW once. Log into the character and
`/reload` to flush its snapshot to disk. In **WoW sync → Read characters**, select
the named character/realm. **Use character build** imports its spec, selected talents
and learned artifact availability, using the existing unsaved-change guard.
Equipment and known catalog spell IDs are collected in the snapshot; this is not
a live inventory feed. Same-spec imports retain custom macros and ergonomic edits.
Other-spec imports start from that spec while retaining keyboard/movement preferences.
The latest snapshot time is displayed; characters never visited with Bridge have
no snapshot. Refresh via `/reload` and Read characters. Folder selection also scans.

The character library lists both general and character-specific macros by their
actual names and slots. Select one to populate the macro editor, choose a replacement
spell/priority, then save. This removes manual copying and name guessing.

For a new custom macro, write its name/text in **Macros → Add macro**, include it
in recommendations and **Send to WoW**. In-game: `/reload → /rebound → Load desktop
→ Create macros`. First click previews names and full bodies; click **Create macros**
again to confirm. New macros use character slots only (conservative limits: 16 UTF-8
bytes for names, 255 for bodies). Existing names with different bodies or duplicate
names are rejected, never overwritten. Combat and full slots block creation.
Then **Preview → Apply** binds the macros. Creating never executes macro text.
If the client creation API fails midway, already-created macros remain and the
message reports partial progress; bindings have not changed. Retrying skips exact matches.
The Lua and Dart tests cover snapshot decoding, macro scopes, UI selection, profile
protection and mocked creation. Real-client validation remains pending.


When Bridge character snapshots are absent, Read characters also reads existing
Legion `VER 3` `macros-cache.txt` files. Each character includes its account's
shared macros. These are labelled **saved cache** with the file date; names and
bodies are preserved, and cache record IDs are never presented as live slots.
Cached characters cannot load spec/talents until a full Bridge snapshot exists.
An available full snapshot takes precedence over cache files to avoid merging
stale macro bodies. Game files are read only. Unsaved or server-only macro changes
may not yet be present in the local cache.


In **Macros**, **Add macro** opens a blank editor; **Choose from WoW** opens the
saved game macro library directly using the remembered folder (or asks for one
if missing). Already-added macro names are hidden from the picker and remain
editable in the profile's Macros tab. The library also offers **New macro**.
