# Rebound roadmap

Current delivery: **Bridge 0.17.0 / local Flutter web**.
See [Status](STATUS.md) for the current evidence and [Feature set](FEATURE_SET.md)
for implemented behavior. Public hosting is not configured.

## Next: accept the implemented workflow

1. With permission for live inputs, validate fixed/compact continuity and same
   key positions across specs, different-talent saved sets, scoped backups,
   restart/restore and combat F8 behavior.
2. Complete character-spell round trips, targeting/pet/flyout/utility execution
   and physical keyboard checks using the [acceptance checklist](client-verification.md).
3. Verify ambiguous spell replacements against the actual spec book. Do not
   equate 36-spec catalog coverage with deep mechanic or recommendation certification.
4. Record exact results in the [trial log](LOCAL_TRIAL.tr.md), fix observed failures
   and repeat affected scenarios. Preserve personal profiles and backups.

Live tests are deferred while the user needs the game in the background.

## Deferred: WeakAuras and automation

The user chose layout continuity before WeakAuras. When that next phase is requested,
use shared templates with spec-specific mechanics and native import review:
[WeakAuras proposal](WEAKAURAS_PLAN.tr.md). Track successful casts and actual buffs,
not just keypresses; WW Hit Combo stacks and the last successful combo attack are
recorded requirements. No all-class deep mechanics audit or generated pack exists.

CI and addon source/ZIP/version automation are deferred. Third-party ElvUI,
WeakAuras and DBM configuration adapters require version-specific format, preview
and restore research: [addon references](ADDON_IMPORTS.md).

## Later product work

- Personal reach preferences and richer ergonomics.
- Undo/history and persistent practice progression.
- PvP and rotation training.
- Optional static hosting, share links and cloud profiles if requested.

These are future features, not blockers that imply current code is unimplemented.
