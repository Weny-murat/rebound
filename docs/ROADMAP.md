# Rebound roadmap

Current delivery: **Bridge 0.28.0 / in-game planner + retained Flutter web**.
See [Status](STATUS.md) for the current evidence and [Feature set](FEATURE_SET.md)
for implemented behavior. Public hosting is not configured.

## Current priority: close web-to-addon gaps (7 December assessment)

The user authorized priorities 1 and 2. Version 0.25.0 implements editable saved/
last-applied Rebound sets, Save/Save as, separate mode drafts and the spell/flyout
Utility editor. Existing macro bodies are preserved. Mount/custom-macro Utility authoring shipped in 0.26; bag-item selection and key-bound/replacement authoring remain open. Live acceptance of the new flows is still needed.

| Order | Work | Evidence / acceptance |
| --- | --- | --- |
| 1 | Load saved sets and current applied layout into editable drafts; named Save/Save as; separate Raid/M+ drafts | Implemented in 0.25.0; mock migration/round-trip/no-write checks pass. Last-applied record does not capture later manual game edits. |
| 2 | Shared action model and Utility/Bar 6 editor | Spell/Mage-flyout editor and Utility-only export implemented in 0.25.0, preserving existing validation/capacity/rollback. Mount/custom-macro Utility types shipped in 0.26; bag-item selection remains open. |
| 3 | In-game macro editor/templates and mount selection | Web has exact-body/replacement macros, mount/environment/items/belt/cloak/trinket templates. Planner now authors/exports V5 Utility macros and mount presets. Key-bound/replacement macro editing remains open. Preserve personally edited macros. |
| 4 | Portable addon profile import/export and web-profile migration | Existing import strings apply sets; browser JSON preserves planner preferences. Add an editor-profile format for locks, blocked keys, movement, talents, utility and macro choices. SavedVariables alone is not portable sharing. |
| 5 | Keyboard/native layout parity | Add TR/EN physical labels and native Fixed/Compact choice + bar-slot preview in Planner. Compact draft window is not the native bar layout. Keep current ergonomic rules; manual extra keys do not enlarge Generate's pool automatically. |
| 6 | Character context and catalog parity | Player/profession book and talent grants already read in game. Pet choice is manual; pet-command editor and unlearned artifact planning are incomplete. Detect current pet/equipment/learned state, display missing items, distinguish current from planned choices without resetting user assignments. |
| 7 | Practice | Port web speed/accuracy exercise after daily workflows work. Rotation/real-fight learning is new research, not existing web parity. |

## Proposed in-game mount workflow

Rebound Mounts list reads the player's collected mounts. Right click offers
Use as ground / flying / aquatic, Add directly to Utility, or Add to smart mount.
Use a direct mount action for a simple single-mount button; generate a macro for
conditional ground/flying/aquatic selection. Show exact macro and target Utility
slot in one review, then create/place outside combat. Do not assign a key unless
requested, silently overwrite occupied slots, or duplicate the managed macro on
each selection. Empty/full bars and macro capacity must be visible outcomes.

Integrating these choices into Blizzard's Mount Journal right-click menu is a
second step: verify the exact 7.3.5 build UI first. A Rebound-owned mount selector
can ship independently. Mount IDs/spell IDs are identities; filtered display
indices are not. Existing LearningGuide mount restoration already demonstrates
this distinction. Mount type/location restrictions and smart-macro conditions
need actual 7.3.5 testing; current wiki signatures are not proof for this client.

Related future conveniences: bag item -> Utility (flask/potion/Healthstone),
equipment slot -> macro (belt/cloak/trinket), spellbook -> Utility, Mage learned
travel menus, live cooldown/count/tooltips, explicit Apply diff and one-step undo.
These are proposed, not implemented. A combat-clickable compact HUD would require
a separate secure action-bar implementation; current compact view is only a draft.

Web retains offline planning/practice, large-screen comparison and file workflows.
Keep it until addon parity and migration are verified; no public hosting requested.

API references for feasibility only:
[Mount information](https://warcraft.wiki.gg/wiki/API_C_MountJournal.GetMountInfoByID),
[mount capabilities and 7.0.3 history](https://warcraft.wiki.gg/wiki/API_C_MountJournal.GetMountInfoExtraByID),
[combat restrictions](https://warcraft.wiki.gg/wiki/API_InCombatLockdown).

## Acceptance still needed

Validate same-key/spec continuity, different-talent sets, scoped backups,
restart/restore, combat visibility and actual macro/utility execution on the
client. User theme approval is visual acceptance, not this full test matrix.
Live input remains deferred unless the user authorizes foreground game control.

## Active: all-spec acceptance and mechanic gaps

All36spec packages are implemented with1020tracker definitions, compact dynamic
placement and separate mechanic/recharge lanes. Follow [all-spec coverage](WEAKAURAS_ALL_SPECS.tr.md)
for outstanding mechanisms; availability is not full mechanic certification.
The user will request updates as they test. Prioritize reproducible failures,
then source-supported gaps; preserve personal profiles and aura edits.

CI and addon source/ZIP/version automation are deferred. Third-party ElvUI,
WeakAuras and DBM configuration adapters require version-specific format, preview
and restore research: [addon references](ADDON_IMPORTS.md).

## Later product work

- Personal reach preferences and richer ergonomics.
- Undo/history and persistent practice progression.
- PvP and rotation training.
- Optional static hosting, share links and cloud profiles if requested.

These are future features, not blockers that imply current code is unimplemented.

## 0.26.0 progress and next suggestions

Implemented: Rebound mount picker + right-click roles, Smart mount, Utility custom
macro drafts and belt/cloak/trinket templates, typed V5 Utility macro transport.
Mock actual Apply/native placement/repeat/restore passes; live mount usage pending.
Next useful additions for discussion: shared Utility across specs/modes (mounts
need not be configured repeatedly), bag item selection with counts, portable
profiles/migration, and spell-replacement/key-bound macro editing. Do not begin
all suggestions merely because they are listed here. Blizzard Journal context
menu integration and managed old-macro cleanup remain separate research work.


## Mechanic testing proposal (7 December)

See [Destruction mechanic test plan](MECHANIC_TEST_PLAN.tr.md): optional Details
comparison plus a Rebound event recorder, reproducible talent/legendary tests,
and explicit uncertainty. 0.27.0 ships the bounded recorder, Backdraft observation experiment and read-only Details segment context. Numeric reduction, other talent/legendary experiments and live acceptance remain open.
