# First client report: Destruction, build 26972

> Historical evidence, not current setup instructions. Desktop flows, artifact toggles and older commands described below belong to the reviewed versions. Use [the current guide](USER_GUIDE.tr.md) and [feature set](FEATURE_SET.md) for the current version.

Follow-up received 2026-11-28 is recorded below; the first table is historical.

Source: user-pasted `/reboundcheck` output, received 2026-11-27. This is observed
client data, not an automated assertion that an ability was cast successfully.

| Observation | What it establishes | What it does not establish |
| --- | --- | --- |
| Client 7.3.5 build 26972, spec 267 | Destruction on the intended version | Other specs' availability |
| Drain Life 234153 learned=true; Drain Soul 198590 learned=false | Current Destruction catalog can retain Drain Life | Affliction availability or successful healing cast |
| Dimensional Rift 196586 learned=false | `IsPlayerSpell` returned false in this state | Missing unlock versus unequipped artifact versus API behavior |
| Other three artifact IDs learned=false | No learned flag in this Destruction state | Whether those abilities work in their own specs |
| Shadowburn 17877 learned=false; Conflagrate 17962 learned=true | Baseline before an active Shadowburn selection | Whether selecting Shadowburn replaces Conflagrate |
| Demonic Circle 48018 learned=true; 48020 learned=false | Learned entry is 48018; tooltip describes recast teleport | A successful summon/teleport or slow removal |
| Sacrifice 108503 and Command Demon 119898 learned=true | Both entries are learned | Whether Sacrifice was cast, its buff is active, or a command is usable |
| Pet family=nil; all listed pet command variants learned=false | No family string and no player-learned flags for those variants | Pet absence; pet spells may not use the player-learned flag |
| Soulstone 20707 learned=true | Spell availability in this state | Mouseover or combat resurrection behavior |
| Healthstones in bags: 0 | No item available for the Healthstone-use test | Whether the item binding works after receiving a stone |
| All override fields=nil | No override result was printed | Whether the override API exists on this client |

The Shadowburn tooltip gives actual client values, unlike unresolved web values.
No damage/cooldown optimizer is inferred from this single character's stats.

## Applied conclusions

- Keep Drain Life in the Destruction catalog.
- Keep the single Demonic Circle binding to 48018; do not add 48020 as a second key.
- Keep Command Demon suppressed by default under Sacrifice until a usable retained
  command is demonstrated. A learned wrapper alone is insufficient.
- Do not automatically modify the user's saved profile or disable artifacts across
  specs based on this report. If Rift is also absent/unusable in the actual spellbook,
  disable the artifact toggle for that profile.
- Enhance `/reboundcheck` with API availability, `IsSpellKnown`, `IsUsableSpell`,
  pet existence and main-hand equipment to distinguish the remaining cases.

## Next observations

1. Run the updated report with the artifact equipped; check whether Rift appears
   and can be cast in the spellbook. A false usable flag alone can reflect target
   or state restrictions and must not be treated as proof of missing ownership.
2. Select Shadowburn and rerun; compare Shadowburn/Conflagrate before and after.
3. For Sacrifice, compare before/after actually casting it and try the command.
4. Create/receive a Healthstone, then test use and restore outside combat.
5. Follow the remaining manual checks in [client verification](client-verification.md).

## Follow-up: artifact equipped, pet sacrificed — 2026-11-28

Source: user-pasted Client report, client 7.3.5 build 26972, spec 267. The user
states that the artifact is equipped and the pet is sacrificed. The report has
no Bridge version or selected-talent rows, so it cannot establish the complete
seven-row talent selection. It remains useful evidence without requiring an update.

| Observation | Conclusion and limits |
| --- | --- |
| Main hand Scepter of Sargeras; Rift 196586 learned=true, known=true, usable=true | Artifact action is available in this reported state; keep the profile's artifact toggle on. Actual casting has not been tested. This supersedes the earlier unavailable-state observation, not its history. |
| Pet exists=false; Sacrifice 108503 learned=true; user reports sacrifice | Petless Sacrifice setup reported. The diagnostic does not inspect the Sacrifice buff directly. |
| Command Demon 119898 learned=true, known=true, usable=false | Supports keeping Command Demon out of automatic suggestions for this setup; no usable retained command demonstrated. |
| Drain Life learned/known=true; Drain Soul learned/known=false | Retain Drain Life for Destruction. |
| Shadowburn learned/known=false; Conflagrate learned/known=true | Shadowburn is unavailable in this setup; replacement behavior with that talent selected remains untested. |
| Demonic Circle 48018 and 48020 learned/known=false | Do not include Circle in this character's current test layout. The earlier report had 48018 learned=true; do not infer a global catalog removal. |
| Soulstone learned/known/usable=true | Available; mouseover resurrection behavior remains untested. |
| Other-spec and unlearned spells sometimes have usable=true | Usable alone is not ownership or successful-cast evidence. Learned/known checks remain necessary. |
| Override API available=true; each printed override equals its input ID | API is present, with no distinct replacement reported in this state. |
| Healthstones in bags=0 | Create a Healthstone before testing the item binding. |

Next guided step: create a Healthstone and confirm it is in the bags. Then match
the desktop profile to the actual talents, preview a small import, review movement
changes, and test use/restore. No saved profile or binding was changed based on
this report; it does not establish successful import, rollback or casting.

## Live macro verification — 2026-11-28

The installed Bridge was 0.7.0. Local read-only API queries resolved MD Banish
to index 122 (account macro limit 120), confirming character macros were visible.
The active import also resolved MD Battle Rez, MD Fear, MD Rain and Immolate.
The reproduced validation failure was `Macro text differs`: MD Banish had 79
bytes in the import and 80 from GetMacroInfo. Removing the API body's final LF
made the strings identical. The cache record parser omits this delimiter.

Bridge 0.8.1 normalizes terminal line breaks as well as CRLF, while preserving
spaces, command text and internal newlines. Regression tests accept terminal
LF/CRLF but reject changed targeting conditions or appended commands.

The same normalization was patched into the installed CustomMacros.lua after
backing it up, and into the running session without reloading the user's draft.
The unchanged five-macro import then reached `Preview ready` with Apply enabled.
Apply was not clicked; bindings, macro creation and actual casting remain untested
in this verification.

## Leveling bindings — 2026-11-29

Bridge 0.8.2 adds an opt-in `Reserve keys for unlearned spells in my active spec`
checkbox. Named spells in the current spec catalog can be previewed as RESERVED
and saved as direct SPELL bindings before learning them. No macro is created or
rewritten. Missing spell data and spells outside the active spec catalog remain
blocked. Existing custom/rez macro validation remains in force. Reservations do
not distinguish level locks from unavailable talents or artifact abilities; the
preview explicitly identifies these possibilities. A reserved key replaces its
previous binding immediately and can be restored with the normal backup.

Lua regression tests cover opt-in, catalog rejection, saved commands, restore and
preview invalidation. Learning/casting with a reserved binding still needs a live
7.3.5 client check; tests emulate the binding API and do not prove client casting.
