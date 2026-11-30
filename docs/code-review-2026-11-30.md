# Code review and open work — 2026-11-30

> Historical evidence, not current setup instructions. Desktop flows, artifact toggles and older commands described below belong to the reviewed versions. Use [the current guide](USER_GUIDE.tr.md) and [feature set](FEATURE_SET.md) for the current version.

Reviewed source: `6aee527`, Bridge 0.11.2. Findings describe that source baseline.
The follow-up status below records subsequent implementation. P1 means address before
relying on native-layout recovery; P2 means a functional gap or verification need.

## Follow-up: Bridge 0.12.0

R1, R2 and R4 are implemented and covered by `tools/test_recovery.py`: actual
bridge Apply/Restore handlers run with native setup, including profile-update
failure, failed recovery/retry, missing ElvUI, spec A/B/A, distinct binding sets,
legacy migration and serialized backup aliases. Native setup includes F8 in its
transaction. Recovery preserves AceDB tables/defaults and retains failed snapshots.
The main `/rb` menu now exposes Restore native layout separately from
Restore last import. Existing backups cannot recover data already lost in 0.11.2.
Live-client acceptance remains pending. R3, R5 and R6 remain open; none of their
functional changes is included in this recovery checkpoint.
Validation of the follow-up: bridge, label and integrated recovery scripts passed
(the latter also runs the guide suite); all four folder-installer Flutter tests
passed. A Windows release was built and its three changed bundled addon files
were compared byte-for-byte with source. No game installation was modified.

## Scope and evidence

Follow-up **0.13.0** also implements R3/R5/R6. Extras are scoped and reclaimed
for inactive keys, native visibility uses a state driver with combat requests
deferred, and Learning UI now requires a reviewed preview/confirmation with a
mouseover preference. Automatic native import plans are included in bridge
Preview and revalidated before mutation. `tools/test_native_workflows.py` covers
these paths and runs the existing recovery/guide suites. Real-client acceptance
is pending, especially visibility/paging; the historical findings below describe
0.11.2 and must not be mistaken for the current implementation status.

Read planner/model and recommendation changes, macro validation, profile lifecycle,
save/load, trainer, character snapshot/cache reader, folder installer, addon
import/restore, macro creation, labels and native bar lifecycle. Compared these
with tests and recorded client evidence. Catalog structure and generation rules
were inspected; this is not spell-by-spell certification of 36 specs or proof
that recommendation priorities are optimal.

- `flutter analyze`: no issues; `flutter test --reporter compact`: 74 passed.
- `tools/test_bridge.py`, `tools/test_binding_labels.py` and
  `tools/test_learning_guide.py`: passed under Lua 5.1.
- Additional in-memory probes using the guide mock reproduced R2/R3/R4. R1 was
  reproduced by composing native setup with the exact binding-only restore
  behavior, not by an end-to-end click test of both panels.
- No game files changed, no release built, no live-client session run.

## Confirmed implementation gaps

### R1 — P1: last-import restore does not restore native action contents

Sources: [import/restore](../addon/ReboundBridge/ReboundBridge.lua),
[native placement](../addon/ReboundBridge/LearningGuide.lua).

With native mode enabled, bind E to A at slot 55, then import E = B. The backup
contains E's old `MULTIACTIONBAR2BUTTON7` command. Automatic native setup replaces
slot 55 with B. **Restore last import** restores the same slot command, leaving B
in the slot, yet reports success. The key can still cast the replacement spell.

Required: last-import snapshots covering keys and slots, with owner/spec/binding-set
guards. Keep first-native-setup restore distinct. Add integrated Apply → native
Setup → Restore tests, including failure halfway through recovery.

### R2 — P1: profile-update failure leaves partial ElvUI state

Source: `LearningGuide.lua`, `profile()`, `Setup()` and `restoreBackup()`.

Inject failure in `E:UpdateAll(true)` after `SetProfile('Rebound')`. Setup restores
slots/keys but leaves Rebound selected. On first setup failure, `nativeBackup` is
never saved, so the normal native restore command cannot recover the profile
change. Bar settings can also have changed before the failure.

Required: snapshot/recover active profile and touched settings alongside slots/keys,
retain recovery state before mutation, and test profile switch/copy/update failures.
A failed recovery must retain its backup and report incomplete steps.

### R3 — P2: removed extra keys never release capacity

Source: `LearningGuide.lua`, `Plan()` and `ReboundSettings.nativeExtraKeys`.

The 12 extra-key positions are remembered account-wide and copied into every plan.
Entries are never removed. With 12 historical entries and empty bars, one new
extra key fails with "positions are full". Removing an assignment, as suggested
by the error, does not reclaim a position.

Required: reviewed reset/reclaim or an allocation policy preserving current positions
while reclaiming unused entries. Test more than 12 historical keys across specs.

### R4 — P1: only one native backup survives across specs/binding sets

Source: `LearningGuide.lua`, `Setup()` backup merge and `Restore()` guard.

The backup is per character, not a map by spec and binding set. Setup in another
spec/set replaces `nativeBackup`; returning to the original spec cannot restore
its original snapshot. The guard prevents applying a mismatched backup but does
not preserve earlier recovery data. An A → B → A mock probe reproduced the lost
backup and rejected restore; actual dual-spec switching was not exercised in game.

Required: scope backups and managed-slot ownership by character/spec/set, or block
context changes until restored. Test A → B → A and both binding sets.

### R5 — P2: hiding native bars only sets alpha

Source: `LearningGuide.lua`, `Refresh()` and `Toggle()`.

F8 sets alpha to zero without hiding frames or disabling mouse input. Invisible
buttons can remain clickable. The implementation is confirmed; actual click
interception and combat-safe visibility require a live ElvUI test.

Required: define visual practice mode versus true hiding. For true hiding, use
client-compatible secure visibility and test combat, mouseover and old button areas.

### R6 — P2: native targeting and macro limits need an explicit preview

Sources: `LearningGuide.lua`, `SpellMacroBody()` / `Plan()`;
[macro model](../lib/custom_macro.dart), retired desktop connection (available in Git history).

Native setup converts classified attacks as well as healing/control/resurrection
into mouseover macros, changing direct-binding targeting and consuming macro slots.
A valid desktop export does not prove that native setup fits available capacity.
Creation preflights capacity, but later API failure retains created macros.
The editor accepts 64/1024-byte name/body values; creation permits only 16/255.
These limits are intentional but are not surfaced early enough in the workflow.

Required: preview targeting, macro counts and creation limits before native changes;
provide a targeting preference. Test both macro scopes, localization and modified
generated bodies. Do not silently rewrite custom macros.

## Coverage gaps — not all are demonstrated bugs

- Existing native tests cover binding failure, not complete ElvUI profile recovery.
  Separate import/guide suites do not establish integrated last-import undo.
- Installer tests cover successful transfer, invalid root, absent assets and
  downgrade prevention. Add injected mid-write/rollback failures; sequential
  multi-file writes are not crash/power-loss atomic.
- Check failed native restore with missing ElvUI and retain recoverable state.
- Verify pet/vehicle/possess pages, Druid forms, alternate binding sets and other
  ElvUI profiles. `Refresh()` changes alpha without checking the active profile.
- Character data is a disk snapshot, not a live connection. Exercise malformed
  records, stale timestamps and partially unreadable account trees.
- Verify Windows close/Alt+F4 save guards and Turkish Q physical input.
- Catalog tests cover structure and selected replacements, not all talent
  combinations, level/form conditions, tooltips or priority decisions.
- No repository CI workflow currently enforces these checks on pushes.

## Product work remaining

| Area | Implemented | Remaining |
| --- | --- | --- |
| Ergonomics | Movement locking/editing, exclusions, ordered modifiers | Reach ratings, modifier preferences, individual spell locks |
| Profiles | JSON save/load/save-as, unsaved prompts | Last-opened file, recovery history, undo/redo, versioned schema |
| Training | Random prompts, 20 correct answers, speed/accuracy | Persistent stats, weak-key practice, hint controls, rotation practice |
| Game support | 36 specs, talents, artifacts, selected pet rules | Per-spec client acceptance, broader racial/profession/pet-family coverage, PvP |
| Integration | Folder handoff, character/macros from disk, direct/native bindings | Integrated recovery, native preview, native restore through the main menu |
| Distribution | Local Windows build procedure | CI, versioned downloads, upgrade/recovery acceptance |

Recommended order: R1/R2/R4 recovery → R3 capacity → R5/R6 native behavior →
small live-client acceptance matrix → personal ergonomics/training. See the
[roadmap](ROADMAP.md). Documentation of a gap does not mean it has been fixed.
