# Client acceptance — Bridge 0.23.0

Target: Legion 7.3.5 build 26972. This is a checklist, not a declaration that every
scenario passed. See the [dated trial log](LOCAL_TRIAL.tr.md) for observed results
and [current status](STATUS.md) for priorities. Mock tests are not live acceptance.
Live game inputs are currently deferred at the user's request; resume only when authorized.

## Prepare

1. Back up the current web draft with Download JSON and preserve game SavedVariables.
2. Follow the [user guide](USER_GUIDE.tr.md) to install the complete current addon
   folder and restart WoW. Confirm Bridge 0.23.0 in `/rb → Client report`.
3. Use a small disposable layout outside combat. Record spec/talents/pet, key
   commands, native slots and ElvUI profile before changing them.
4. Current named-set exports start `REBOUND_SET:4:70305` and contain
   `LAYOUT:FIXED` or `LAYOUT:COMPACT`. Binding payload versions are a separate protocol.
5. Review Preview / Sets / Review before Save and Apply. Compare actual behavior,
   not just success messages. Preserve the small payload and report on failure.

Client report is read-only. A diagnostic candidate or usable=true does not prove
ownership or a successful cast. Compare learned/known, actual spellbook and cast
behavior. Capture before/after reports for talents, forms and active pets; selecting
Sacrifice is not the same as casting it. Original [Destruction evidence](client-report-26972-destruction.md)
remains useful only for the reported conditions.

## Web checks

- Lock Incinerate on R, exclude another physical key, free a movement key and
  Generate: preserve the lock/exclusion and allow the freed key for a suitable spell.
- Put Gateway/Ritual on Bar 6. Generate and reload must preserve click-only placement.
  The lock/Gateway scenario passed in the browser on November 30; recheck changed paths.
- Download/upload JSON; change Raid/M+ and spec, then return. Confirm each draft,
  talents, macros and locks. A renamed draft is not a second browser save slot.
- Compare Fixed/Compact previews. Old JSON without continuity fields stays off;
  new profiles default on. Changing the setting alone must not reassign existing keys.
- Mage shows one Portal and one Teleport menu, both Bar 6 only. Old individual
  destinations migrate without altering unrelated locks. Tracking additions stay absent.

## Game acceptance matrix

Previous observations below are scoped to the tested version and Destruction
setup. All other scenarios remain pending on the current client.

| Scenario | Required observation | Evidence / remaining boundary |
| --- | --- | --- |
| Native import and basic restore | Actual slots and keys match reviewed actions | MDung Apply and native restore observed Nov 30; current 0.17 retest pending |
| Fixed/Compact continuity | Main columns `1 2 3 4 5 Q E R T F G S`; S at button 12, reserved gaps do not shift other rows; Compact packs rows | 0.17 mock coverage only; live pending |
| Extras and Bar 6 | Reclaim inactive extra keys, preserve active/manual actions; utility position independent | Old icon/secondary-key cleanup observed Nov 30; churn/collision acceptance pending |
| F8 | Hide/show learning bars; Bar 6 remains visible; hidden bars do not intercept clicks; combat requests apply after combat | Outside-combat hide/show and Bar 6 observed Dec 1; combat/click-interception pending |
| Different-talent M+ → Raid → M+ | Confirm talents, bodies, bindings and Restore previous set under game restrictions | Same MDung reapply/restore only observed Dec 1; different sets pending |
| Spec A → B → A / binding sets | Separate recoverable backups survive both spec and account/character binding contexts | Mock coverage only |
| Restore last import / native layout | Former actions and keys return; first native backup remains distinct | Full spell/item/macro/movement round trip and restart pending |
| Failure recovery | Profile/settings/slots recover or a retryable backup remains; missing ElvUI never destroys backup | Mock coverage only |
| Review and macro capacity | First review does not mutate; stale preview rejected; full scopes block placement; retained partial macros reported | Live pending |
| Targeting | Soulstone/Raise Ally prioritize dead friendly mouseover then target; other friendly/enemy/empty targets obey preview | Real casts, group frames and combat rez pending |
| Healthstone | Create and use are separate; missing health consumes a charge and heals | Dec 1: Create from Bar 6, Life Tap F, Shift+E use and 3 → 2 charges observed; absent/uncached stone handling pending |
| Warlock talents/artifact | Verify Shadowburn replacement, Circle summon/teleport and Rift cast | Availability reports only; cast/replacement pending |
| Pet/Sacrifice/Service | Correct pet action, suppression/availability, independent Service summon | No-pet unusable Command Demon report supports suppression; pet behavior pending |
| Mage flyouts | Only learned destinations, actual destination selection, restoration | Mock coverage only |
| Utility templates | Actual ground/flying/aquatic mount, consumable and equipment usage | Ownership, permissions, inventory and execution pending |
| Forms/vehicles/other ElvUI profiles | Correct pages, labels and unchanged unrelated profile | Live pending |
| Physical keys | TR/EN Q, modifier combinations, side mouse and remapped movement agree with planner | Live pending |

## Character spells round trip — pending

1. Copy `/rb → Character spells` into the matching web spec. Review and add a racial,
   profession book action and current pet ability. Existing keys/locks must remain.
2. Bind the player action or place it on Bar 6, export, apply and cast. Pet additions
   are key-only cast macros requiring the matching pet/client language.
3. Export again with a missing pet or a different character. Missing entries should
   be flagged, not silently deleted. Locked removal must fail; other keys must remain.
4. An edited pet macro must survive reimport/removal; a same-name/different-body
   conflict must stop addition. Changing pasted text must invalidate the prior review.
5. Extra Bar 6 spells absent from the current active player/profession book must be
   rejected. A saved export is not live ownership synchronization.

Validate suspicious source variants in their actual specs before adding defaults:
Affliction 232670, Assassination 1752/196819, Discipline 2061, Arcane 66.

Record date, Bridge/client versions, class/spec/talents/pet, exact actions and observed
results in the trial log. Mark unavailable characters/conditions as pending. Do not
label an entire class accepted from a single successful action.

## Destruction WeakAuras P0 — 0.18.0, live pending

Restart WoW fully, then `/rb → Auras → Open WA import` outside combat. This port
requires WA 2.16.3/schema 26 and build 26972. Cancel the first preview: no group
should be installed. Reopen and finish Import in WA. Verify:

- Fractional shards agree with the game resource; reload retains the group.
- Immolate uses only your own aura 157736; Missing appears only on a living,
  attackable target. Another Warlock's DoT must not satisfy it; switch/clear targets.
- Conflagrate shows actual charges and recharge, with no GCD-only cooldown.
- Switch spec: group unloads. Return: group loads. Out-of-combat visibility is intentional.
- Move/resize or edit a child in `/wa`; opening Auras again does not overwrite it
  or create a second group. Partial installation/name/UID conflicts stop import.
- Existing personal groups, keybindings, talents and native slots remain unchanged.

Current packages use presentation-only custom Lua; WW also uses a successful-cast trigger. Follow the [user guide](USER_GUIDE.tr.md) for manual
backup/removal. Automated tests (including source-backed mock execution) do not
certify the native WA import UI, actual aura ID/caster behavior or rendering.
