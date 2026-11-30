# Local trial results — 0.15.4

Date: 2026-11-30. Local working tree; no commit, push or deployment performed.

## Automated checks

- `flutter analyze`: passed, no issues.
- `flutter test --reporter expanded`: 76 passed; local log: `build/prepush-tests.log`.
- `python tools/test_bridge.py`: passed, including diagnostic/action separation.
- `python tools/test_binding_labels.py`: passed, including exact custom-macro labels.
- `python tools/test_loadouts.py`: passed; includes native placement, recovery,
  saved sets, click-only slots and learned flyout discovery/restore.
- Release web build passed; local server returned HTTP 200. Refreshed
  `build/packages/Rebound-Web.zip`; bundled addon matches the source download.
- Local Markdown links checked: no broken targets.

Lua checks use mocked game APIs. They do not establish live-client compatibility.

## Browser smoke test

Brave, isolated `http://localhost:8085` origin; existing drafts at
`http://127.0.0.1:8085` were not modified.

- Destruction workspace loaded successfully.
- Incinerate locked on R remained on R after Generate.
- Bar 6 button 1 spell picker found and placed Demonic Gateway.
- Another Generate preserved Gateway on Bar 6 and the locked Incinerate binding.
- Page reload preserved both placements; a hard refresh loaded the corrected
  artifact hint from the rebuilt web client.
- Found and corrected an obsolete artifact hint telling users to disable the
  ability. The current hint explains that its macro works when available.

## Pending acceptance

Utility-template follow-up: `flutter analyze` passed; 80 Flutter tests passed
(`build/utility-tests.log`), including wizard review/save, manual placement,
JSON/export preservation, equipment slots, and mount-input validation.
Test mount ownership/flying permissions, potions and tinkered equipment in the
real client before treating their execution as verified.


- Manual JSON download/upload, Raid/M+ switching and Mage menu browser walkthrough
  (automated coverage exists; not recorded as manually passed here).
- Real Legion 7.3.5 import, native macro execution, F8 visibility, set switching,
  restore and native Portal/Teleport menu interaction.
- User review before any Git push.

Follow the [Turkish local trial](LOCAL_TRIAL.tr.md). Record actual client results
here after testing; unavailable characters/checks remain pending.

## Live client follow-up — Bridge 0.15.3

Reproduced an unresponsive main Preview button with a long Destruction set
import. Sets navigation and Review worked, isolating the footer hit-testing
problem. Raised footer controls above the scroll editors and set controls above
the review editor; added visible errors for failed set opening and cleared stale
set-panel status. Bridge and integrated loadout/recovery tests passed.

Backed up the three replaced addon files under
`backups/preview-fix-0.15.2`, installed the fix in the user's Legion addon,
reloaded the UI and restored the same import draft via clipboard. Clicking
Preview then opened Saved sets successfully in the live game. No set was saved
or applied, and no binding or talent changes were requested. Full application
and recovery acceptance remains pending.

## Live client follow-up — Bridge 0.15.4

Legion 7.3.5 build 26972, Destruction, ElvUI. Installed locally and reloaded.

- Fixed uncached legacy `ITEM Healthstone` resolution using item ID 5512.
- Added native mount-slot backup/restore, matching the mount cursor ID rather
  than relying on a journal index that can change. Filtered-out mounts stop
  preflight with guidance to clear journal filters.
- Raised header controls above long scroll editors; Learning UI is clickable.
- Fixed restoration of an old talent spell that is no longer learned: a checked
  cast macro restores its slot without changing the original backup.
- Corrected saved MDung Channel Demonfire from invalid `S1` to user-approved
  `S`. Invalid/duplicate keys are now rejected before set review/save.
- Live Restore native layout succeeded. Then Apply MDung succeeded: Saved sets
  showed `Active set: MDung`, the main panel showed `Saved`, and native ElvUI
  bars displayed the spell/key layout and six click-only utility placements.
  Channel Demonfire is S; Use Healthstone is Shift+E. No Healthstone was in bags
  during this check, and no combat spells/items were executed.
- Bridge and integrated loadout regression suites passed, including the above
  fallback, mount ordering/filtering, recovery and malformed-key cases.

Application and baseline restoration are now live-verified for this set.
Combat execution, a different-talent Raid/M+ switch, other specs and native
Portal/Teleport interaction remain pending. No Git push or deployment.

### Bar readability follow-up

Removed forced empty modifier rows, limited each row to its last assignment,
disabled empty-slot grids and increased native/utility buttons to 40px. Old
unbound primary slots are backed up before cleanup; click-only Bar 6 and
extra-bar manual-slot collision protection remain intact. Regression checks
cover empty rows, dimensions, cleanup backup and occupied-slot protection.
Installed locally. Live visual verification is pending: the game was already
disconnected (WOW51900319) when inspected. Reapply the saved set after login.
Existing WeakAuras personal/raid displays were found; none were changed.

### Reconnected live check

Reapplied MDung after login: 40px icons and removal of the empty modifier row
confirmed. Found remaining old extra-bar icons and a legacy secondary `6` key
on Gateway. Extended backed-up cleanup to unbound extra-bar slots and removed
inactive secondary bindings from assigned native buttons. Installed, reloaded
and reapplied successfully: only Gateway remains in that row, labelled Z.
F8 hide/show was exercised successfully outside combat. Integrated tests now
also verify restoration of obsolete extra-slot contents and secondary keys.

WeakAuras 2.16.3 options opened successfully. Legion Raid Core and four WR1440
support/mechanics displays were listed as Loaded. The Warlock group `Outline 1`
was Not Loaded: its Load tab requires Warlock / Affliction. This is appropriate
for its Affliction-specific contents; the current Destruction character does
not match. No dedicated Destruction group was visible. No aura settings changed;
raid trigger execution remains untested.

### Web-only cleanup

Removed the retired desktop tree, Load desktop menu/file handoff and unused
Cupertino icon dependency. Kept import-string formats, recovery and existing
command aliases compatible. Updated README/roadmap and download filename;
documented the proposed WeakAuras generator separately from implemented features.
Validation: Flutter analysis clean, 80 Flutter tests passed, bridge/loadout tests
passed, Markdown local links checked and release web build passed. The cleaned
addon download is rebuilt; this follow-up has not been installed/reloaded in the
running game or pushed to Git.
