# Review-driven roadmap

Work advances in reviewable checkpoints. A stage is not complete merely because
its initial implementation exists.

1. **Spell and talent correctness — in progress.** Destruction first:
   [catalog review](destruction-review.md), missing actions, pet/talent conditions,
   then user approval of priorities. Follow with Affliction, Frost and Blood.
   Implementation checkpoint 2 covers Healthstone, pets, mode-aware control and
   all four artifact abilities: [review](combat-actions-review.md). Actual client
   evidence is still pending via **/rebound → Client report** and the manual checklist.
   The all-class expansion provides 12 classes / 36 specs and 756 talent choices,
   with explicit action allowlists, artifact gating, healer priorities, Druid
   affinities/Rebirth and Demonology Felguard. Evidence and icons are retained
   offline. All newly added specs still require real-client acceptance. Bridge
   0.5 reports per-spec candidates and actual spellbook IDs to expose gaps.
2. **Personal ergonomics — planned.** Per-key reach ratings, modifier preferences,
   individual spell binding locks; review suggestions against the actual movement layout.
3. **Profile safety — in progress.** Unsaved-change prompts implemented for spec
   changes, profile opening and normal application exit, including from practice.
   Save failure prevents the pending action. Widget tests cover save/discard/cancel
   and failed saves; physical Windows close-button / Alt+F4 verification remains.
   Last opened file, recovery snapshots and undo/redo remain planned.
4. **In-game import — planned.** Small controlled 7.3.5 profile, mouseover macros,
   reimport, rollback and keyboard mapping verification.
   Bridge 0.6 adds exact-name/body custom macros (V5), priority-based placement,
   spell replacement with key inheritance, and ElvUI macro labels. Automated
   validation covers missing/edited/duplicate macros, stale previews and rollback;
   user testing of actual burst/pet-control macros is pending.
5. **Practice and distribution — planned.** Weak-key practice, progress history,
   automated repository checks and downloadable release packages.
