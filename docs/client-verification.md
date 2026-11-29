# 7.3.5 client verification — Destruction reports received

These checks require the actual server/client. Automated mock tests are **not**
evidence of real-client compatibility. A user-supplied Destruction report from
build 26972 establishes some spell availability, not successful casts or imports.
See [initial and follow-up findings](client-report-26972-destruction.md).

## Read-only report

Start here before applying bindings. Bridge 0.5 covers every Legion spec; older
reports from the four-spec build remain useful for those specs. Update the entire
addon folder, including `SpecCatalog.lua`; reload the UI after updating an already
enabled addon, or restart the client when installing it for the first time.

1. Install the current `addon/ReboundBridge` folder and restart WoW or reload UI.
2. Select the intended spec/talents and summon the relevant pet.
3. Open `/rebound` and click **Client report**; copy the selected report with Ctrl+C.
4. Paste the entire report as text in chat, with your class/spec and summoned pet.
   It contains client build, class/spec, selected talents, pet existence/family,
   equipped main/off hand, spell availability/usability/overrides/descriptions and Healthstone
   count. It contains no character/account name and performs no writes or casts.
5. Repeat for Supremacy Doomguard/Infernal and Sacrifice if used. Run after casting
   Sacrifice as well as selecting its talent: talent selection alone is not the buff.

Bridge 0.5 combines the current spec's source candidates with player spellbook
IDs. A candidate in the report is not a claim that it is learned or castable.
This reveals unexpected server-specific spell IDs without auto-binding them.
For new specs, compare baseline, each chosen active talent, artifact toggle and
talent replacements before importing. Healers should check their dispel and heal
targets; Druids should check form-dependent actions and Rebirth; Demonology should
check Felguard/Felstorm and independently selected Service pets. Repeat in the
relevant form or with the appropriate pet when usability changes.

The report is in a separate output view, never in the import text field. It
invalidates any prior preview; **Import text** returns to your preserved draft.

## Manual behavior checks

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
| Healthstone | With stone in bags and health missing, bound item uses a charge; it does not create a stone | Latest report count=0; next guided step is creating a stone |
| No Healthstone | Preview warns if item name is cached; missing cache blocks preview and asks to inspect/create a stone | Pending |
| Soulstone mouseover | Dead friendly mouseover has priority, then dead friendly target; check group-frame mouseover and actual combat resurrection rules | Pending |
| Raise Ally mouseover | Same target priority, respecting game resource/combat restrictions | Pending |
| Restore | Previous spell, item, macro and movement bindings restored after a small import | Pending |
| Physical input | Turkish/English Q, Shift/Alt/Ctrl, side buttons and arrow movement trigger the intended keys | Pending |

When reporting a failure include the client report, selected talents, pet and the
small import payload. Avoid changing several unrelated variables between attempts.
