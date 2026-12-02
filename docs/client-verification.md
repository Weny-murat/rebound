# 7.3.5 client verification — Bridge 0.17.0

Begin with the [local trial](LOCAL_TRIAL.tr.md). Current acceptance results are
recorded in [the trial log](local-trial-results.md); dated reports below are historical evidence.

These checks require the actual server/client. Automated mock tests are **not**
evidence of real-client compatibility. A user-supplied Destruction report from
build 26972 establishes some spell availability, not successful casts or imports.
See [initial and follow-up findings](client-report-26972-destruction.md).

## Read-only report

Start here before applying bindings. The current report covers every Legion spec; older
reports from the four-spec build remain useful for those specs. Update the entire
addon folder, including all files listed in the current `.toc`. Restart the client
for first installation or changed file lists/bindings declarations; `/reload` is
sufficient for ordinary content updates to already loaded files.

1. Install the current `addon/ReboundBridge` folder and restart WoW or reload UI.
2. Select the intended spec/talents and summon the relevant pet.
3. Open `/rb` and click **Client report**; copy the selected report with Ctrl+C.
4. Paste the entire report as text in chat, with your class/spec and summoned pet.
   It contains client build, class/spec, selected talents, pet existence/family,
   equipped main/off hand, spell availability/usability/overrides/descriptions and Healthstone
   count. It contains no character/account name and performs no writes or casts.
5. Repeat for Supremacy Doomguard/Infernal and Sacrifice if used. Run after casting
   Sacrifice as well as selecting its talent: talent selection alone is not the buff.

The current report combines the current spec's source candidates with player spellbook
IDs. A candidate in the report is not a claim that it is learned or castable.
This reveals unexpected server-specific spell IDs without auto-binding them.
For new specs, compare baseline, each chosen active talent, artifact availability and
talent replacements before importing. Healers should check their dispel and heal
targets; Druids should check form-dependent actions and Rebirth; Demonology should
check Felguard/Felstorm and independently selected Service pets. Repeat in the
relevant form or with the appropriate pet when usability changes.

The report is in a separate output view, never in the import text field. It
invalidates any prior preview; **Import text** returns to your preserved draft.

## Manual behavior checks

The 2026-11-30 [code review](code-review-2026-11-30.md) found native restore
and profile rollback gaps. Bridge 0.12.0 addresses R1/R2/R4 in code and integrated
mock tests; live acceptance is still pending. Direct and native layout restore are
separate tests; a success message alone is not evidence of full recovery.

Use a small test profile and review the addon preview outside combat. Record the
observed result rather than assuming the planner's recommendation proves it.

| Check | Expected observation | Status |
| --- | --- | --- |
| Artifact availability | Check learned flag against equipped artifact and actual spellbook availability | 2026-11-28: Scepter equipped, Rift learned/known/usable=true; actual cast pending |
| Drain Life / Drain Soul | Spellbook and report establish which action exists for each Warlock spec | Destruction: Drain Life learned=true, Drain Soul learned=false; other specs pending |
| Shadowburn / Conflagrate | Compare learned/override values and usable spellbook entries before/after talent; decide replacement behavior from this client | Pending |
| Demonic Circle | One binding summons then teleports as described by the source; verify movement-slow removal separately | Earlier 48018 learned=true; latest setup learned=false. Cast/teleport test with ability learned pending |
| Command Demon | Felhunter interrupts; Doomguard Shadow Lock; Infernal Meteor Strike; Imp healing; Voidwalker taunt; Succubus knockback | Pending |
| Sacrifice | Determine whether a usable pet command is retained on this server; default remains suppressed until proven | 2026-11-28: user reports sacrificed pet, pet exists=false, Command Demon learned=true but usable=false; supports suppression in this setup |
| Service | Permanent pet is unchanged when the independently selected Service demon is summoned | Pending |
| Healthstone | With stone in bags and health missing, bound item uses a charge; it does not create a stone | 2026-12-01 Destruction: created from Bar 6, Life Tap F lowered health, Shift+E restored health and reduced charges 3 → 2; cooldown displayed |
| No Healthstone | Preview warns if item name is cached; missing cache blocks preview and asks to inspect/create a stone | Pending |
| Soulstone mouseover | Dead friendly mouseover has priority, then dead friendly target; check group-frame mouseover and actual combat resurrection rules | Pending |
| Raise Ally mouseover | Same target priority, respecting game resource/combat restrictions | Pending |
| Restore | Previous spell, item, macro and movement bindings restored after a small import | Pending |
| Physical input | Turkish/English Q, Shift/Alt/Ctrl, side buttons and arrow movement trigger the intended keys | Pending |

When reporting a failure include the client report, selected talents, pet and the
small import payload. Avoid changing several unrelated variables between attempts.

## Native ElvUI acceptance — pending

Saved sets are implemented. Verify M+ → Raid → M+ on the same spec with different
talents and actions, rested/tome restrictions, refusal during combat, delayed
talent confirmation, timeout, logout persistence and Restore previous set.
Test that sparse talent metadata leaves other rows unchanged. Talent changes
are server operations and may be partial even when binding application is stopped.

Use a disposable small layout and record both key commands and slot contents
before/after. These scenarios have not been accepted in the actual client.

| Scenario | Required observation |
| --- | --- |
| Direct import then Learning UI | Fixed positions, exact actions, native hotkeys and cooldowns agree |
| Reimport A → B then Restore last import | Old action A and its key return; R1 automated regression passes |
| Failed native setup | Slots, keys and ElvUI profile/settings recover, or retain a retryable backup; R2 mocks pass |
| Spec A → B → A | Original backup survives separately for each spec/set; R4 mocks pass |
| Extra-key churn | Historical keys are reclaimed, active keys/manual actions stay in place; 0.13 mocks pass |
| F8 outside/inside combat | Real hide/show outside combat, queued request after combat; confirm hidden bars do not intercept clicks |
| Native preview/confirm | First click makes no changes, second applies reviewed bodies/positions; stale review is rejected |
| Mouseover | Friendly/enemy/dead/empty mouseover and targets follow the documented rules |
| Macro capacity | Full scopes block placement; partial creation reports retained macros |
| Pet/vehicle/form changes | Correct active pages, native labels and availability markers |
| Other ElvUI profile | Rebound refresh/toggle does not unexpectedly affect it |
| Restart and restore | Backup, active profile and bindings remain consistent |

Keep dated Destruction report observations separate from these pending behavior
checks. Source changes do not establish successful in-game results.

## Current web/native additions

Verify Generate preserves spell locks; Bar 6 click-only spells stay unbound; JSON reload and per-mode drafts preserve both. Test grouped Mage Portal/Teleport flyouts and restore on a Mage, with learned destinations. Individual travel entries and the two tracking additions must be absent. Old JSON destination migration retires those direct keys while preserving other locks.

## 0.17.0 character spellbook acceptance — pending

After fully restarting WoW, copy `/rb → Character spells` into the matching web
spec. Review and add Berserking; check existing bindings/locks are unchanged.
Bind it or place it on Bar 6, export a named set and apply. Repeat with a profession
book action and a currently summoned pet ability; pet macros require the matching
pet and use the client language. Test a missing pet and a different character/race:
book export is a snapshot, not automatic ownership synchronization. Extra Bar 6
player spells must be rejected when absent from the current active spellbook.
No live inputs were sent on 2026-12-02 at the user's request to keep the game in
the background. The 84 Flutter tests and Lua suites do not replace these checks.
