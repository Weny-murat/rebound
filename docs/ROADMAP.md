# Rebound roadmap

Current checkpoint: **Bridge 0.17.0 / local web client**, 2026-12-02.
This roadmap describes current work; dated code reviews remain historical evidence.
The web/addon checkpoint is committed. Development remains local; no public hosting is configured.

## Implemented, requiring real-client acceptance

- Web-only single workspace, local per-spec/mode drafts, JSON backup/import.
- Editable movement, exclusions and per-spell locks preserved by Generate.
- ElvUI row preview and click-only Bar 6 actions; grouped Portal/Teleport menus.
- Native slots/macros/targeting review, reclaimed extras, F8 visibility handling.
- Named Raid/M+ sets and talent confirmation; per-spec/binding-set backups and recovery.
- Curated 36-spec data and separate diagnostic/action allowlists.

## Remaining acceptance checks

1. Follow [LOCAL_TRIAL.tr.md](LOCAL_TRIAL.tr.md): locks, utility slots, reload,
   Raid/M+ separation, JSON round trip and import preview.
2. Use `/rb` in the 7.3.5 client: Destruction first, then a Mage for flyouts if
   available. Validate actual casts, clicks, placement, F8 and restore.
3. Record exact observations in the trial log. Fix failures and repeat only the
   affected scenarios. Do not mark a mock test as a live-client pass.
4. Review the diff and intended tracked files; commit/push only after the user
   asks to proceed following the trial. Keep local profiles, game SavedVariables,
   build packages, addon reference archives and user editor settings out of commits.

## Remaining data and product work

- Validate five source variants in the actual spellbook: Affliction Shadow Bolt;
  Assassination Sinister Strike/Eviscerate; Discipline Flash Heal; Arcane Invisibility.
- Character-specific race/profession/current-pet import is implemented. Fresh
  exports flag missing imported actions; individual removal preserves other keys
  and refuses locked bindings. Static exhaustive catalogs and state-dependent
  replacement rules remain unverified; do not infer ownership from an old export.
- Personal reach preferences, undo/history and practice progression.
- Optional adapters for ElvUI, WeakAuras and DBM after version-specific format,
  preview and restore research: [addon references](ADDON_IMPORTS.md).
- WeakAuras next prototype: shared templates, spec-specific groups and native
  import preview. Start with three Destruction trackers; see the
  [generation proposal](WEAKAURAS_PLAN.tr.md).
- PvP/rotation training and cloud profiles are future scope, not current features.

[Feature set](FEATURE_SET.md) · [game acceptance](client-verification.md) ·
[coverage audit](catalog-coverage-audit.md).
