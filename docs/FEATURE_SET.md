# Rebound feature set

Current source: **Bridge 0.27.0**, 2026-12-07. English web UI for Legion 7.3.5 PvE.
Implemented behavior is distinct from acceptance on the actual game server.

| Area | Implemented | Current boundary |
| --- | --- | --- |
| Workspace | One keyboard editor; talent, macro and keyboard dialogs | Browser-local drafts |
| Catalog | 12 classes, 36 specs, talent grants/replacements, artifact reservations | Curated, not a complete race/profession/pet spellbook |
| Character spells | Read-only player/profession/current-pet spellbook export; reviewed optional additions; JSON persistence | Current character/spec only; no automatic recommendation or automatic refresh; pet macros are key-only |
| Recommendations | Raid/M+, pet/talent rules, movement/exclusions, Normal/Shift/Alt/Ctrl priorities | Heuristics; no rotation simulation or measured reach model |
| Continuity | Fixed 12-column native rows with reserved vertical gaps; shared role-key preferences | New profiles default on; old profiles preserve compact behavior; extra-key slots remain capacity-based |
| Binding locks | Per-spell lock from list or key menu; Generate preserves locks | Removed talent actions lose their lock; explicit reset clears locks |
| Input | TR/EN Q, keyboard appearances, editable movement, side-mouse buttons, drag/drop/menu/hover capture | Browser/OS shortcuts may intercept input |
| Local profiles | Browser drafts per spec and mode, JSON upload/download | One draft per spec/mode; renaming does not create another draft; no cloud sync |
| Practice | 20-correct-answer speed/accuracy exercise | No saved progression or rotation practice |
| Macros | Custom/replacement actions, previewed exact bodies, mouseover combat resurrection | Game macro limits apply; creation does not execute a macro |
| Transfer | Copy/paste import string and downloadable companion addon; `/rb` entry | No game-folder scan, automatic installation or live sync |
| Saved sets | Per-character/spec named sets, talents/macros/bindings, Apply and Restore previous set | Same spec, maximum 10 names per spec; no gear switching; game talent restrictions apply |
| ElvUI preview | Fixed modifier rows, extra-key preview, 12 Bar 6 click-only positions | Not a live mirror; extra-key positions depend on available game slots; no arbitrary geometry |
| Travel | Two Mage entries: Teleport and Portal, using native learned-destination flyouts | Click-only Bar 6 menus; no web key assignment to a grouped menu |
| Optional utility | Hunter Play Dead/Wake Up/Fetch; existing class utility | Individual Mage destinations and the two Druid tracking additions are intentionally absent |
| Native apply | Spell/item/macro placement, unlearned spell macro fallback, collision checks, reviewed targeting | Bar 6 accepts spells/travel menus and reviewed macro records; direct item picker pending |
| Recovery | Last-import keys/slots/settings, first-native backup, spec/binding-set isolation | Generated macros remain; failed recovery retains a retryable backup |
| F8 | Native bar visibility, deferred changes during combat | Utility Bar 6 stays visible |
| Diagnostics | Client report, learned/known/usable flags, `catalogAction` flag | Diagnostic probes do not grant permission to import an unlearned action |
| WeakAuras packages | `/rb → Auras` selects an independent group for any of the 36 Legion specs with talent-gated mechanics; 1020 tracker definitions, compact mechanic/recharge lanes and presentation-only custom Lua; WW last-attack history adds a custom trigger; opens native WA preview | Legion schema 26 (2.16.3) and reviewed schema 86 port; 756-talent inventory includes unresolved mechanics; live acceptance pending; general updates deferred; replace the Rebound group via a fresh import for template changes |
| Other third-party adapters | Local ElvUI/WeakAuras/DBM source references saved | ElvUI profile/DBM adapters and web WA string encoder not implemented |

## Import and migration

Legacy binding payloads V1–V5 remain supported. Named-set envelopes V1 carry
metadata; V2 adds click-only spell slots; V3 adds typed Portal/Teleport flyouts;
V4 adds required FIXED/COMPACT layout metadata. New web exports require Bridge 0.17.0.
A native flyout is found in the actual
spellbook using known destination IDs; no fixed flyout ID or English name is assumed.

Old JSON individual travel slots collapse into one menu per kind. Their direct
keybindings and Druid tracking additions are removed; unrelated bindings and
locks stay intact. This migration is reported in the web UI. Original asset/source
records may remain in the repository for evidence even when not shown as actions.

## Verification boundary

**Macros → Items & utility** builds reviewed manual-placement macros for separate
ground/flying/aquatic mounts, an environment-based mount, named/ID consumables,
and belt/cloak/trinket slots. No automatic ownership or bag detection is performed
by the browser. The web templates use custom-macro keybinding import; the in-game 0.26 Utility editor additionally accepts reviewed custom macros on Bar 6. Direct item selection remains pending. Healthstone use is already a separate catalog
action in every spec. Real-client utility template acceptance remains pending.


Flutter tests cover editor/profile/model behavior. Lua 5.1 mock tests cover import,
macro preflight, slot recovery, saved sets and flyout placement. They cannot prove
real casts, native flyout interaction, Turkish physical keys or ElvUI behavior in
the game. Use the [game checklist](client-verification.md) for acceptance and the
[trial log](LOCAL_TRIAL.tr.md) for dated evidence.

[User guide](USER_GUIDE.tr.md) · [coverage audit](catalog-coverage-audit.md) ·
[remaining work](ROADMAP.md).

## In-game planner (0.25.0)

Separate character/spec/Raid-M+ drafts with legacy migration; saved-set Edit,
Save/Save as without game writes, last-applied Rebound set editing and previous
draft restore. Planner metadata preserves locks/exclusions/inclusion/preferences.
Utility editor supports 12 click-only spells and Mage flyouts, key/slot exclusivity,
locked-key protection and Utility-only sets. Generate skips Utility actions.
Imported custom/rez macros preserve exact bodies, initially locked; new macro
authoring and item/mount/custom-macro Utility await the next phase. Existing
native/mouseover/fixed-compact settings survive editing. Active-set editing is not
a live scan of later manual changes. 900 web parity scenarios and mock round-trip,
UI/migration/native tests pass; live acceptance of these workflows remains open.

## Utility mount/macro extension (0.26.0)

Rebound-owned collected mount picker, right-click role selection, conditional smart
mount, custom macro draft and equipment-slot templates. Utility macros serialize
as typed CUSTOM records in named-set V5; legacy V1–V4 sets still decode. Exact
bodies are reviewed; missing macros created only on Apply, existing different
bodies rejected. Bar6 placement/capacity/ownership/rollback retained. Same mount
selection reuses its name. No Blizzard Journal hook, automatic flight certification,
automatic old-macro cleanup, bag picker or spell-replacement macro editor yet.
