# Spell coverage audit — 2026-11-30

Result: **the current catalog is not exhaustive beyond cosmetics**. The web list
is a curated keybind catalog, not a full imported player/pet spellbook.
Follow-up (Bridge 0.15.2): individual Mage destinations are intentionally grouped
under two native travel menus (Teleport / Portal). Tracking 5225/210065 was removed
at user request. Hunter pet utilities remain optional. Diagnostic IDs and
castable action IDs are now separate; this report shows the current runtime.

## Method and evidence

Compared the actual Dart runtime catalogs for all 36 specs with all 12 checked-in
Tauri talent/class snapshots. Counted base spells separately from talent-granted
actions. The source `passive=0` flag is not an active-button classifier: it includes
triggered damage/healing effects and replacement variants. A zero difference does
not certify completeness. Source data retrieved on 2026-11-28; selected candidate
spell pages were also read on 2026-11-30. The game client was not running a spellbook
scan for this audit. Local installation files alone do not establish learned
spells or faction/talent/book access.

Reproduce: `dart run tools/audit_catalog.dart`, then
`python tools/audit_catalog.py`. Full candidate rows and IDs are in
[catalog-audit-data.json](catalog-audit-data.json).

## Current utility policy (0.15.2)

- Mage: **Teleport and Portal** are two native flyout actions on Bar 6. Individual destination spells are no longer listed. Six additional destination variants (35715, 35717, 88344, 88346, 132620, 132627) absent from that snapshot were verified for flyout identification; they are not separate planner actions. Remaining missing travel IDs in the checked source: 0. This includes faction variants; it does not mean every character can learn every entry. Examples: [Teleport: Stormwind 3561](https://legion-shoot.tauri.hu/?spell=3561), [Portal: Stormwind 10059](https://legion-shoot.tauri.hu/?spell=10059), Broken Isles Dalaran 224869/224871.
- Hunter: [Play Dead 209997](https://legion-shoot.tauri.hu/?spell=209997), [Wake Up 210000](https://legion-shoot.tauri.hu/?spell=210000), and [Fetch 125050](https://legion-shoot.tauri.hu/?spell=125050) are now included. These are pet utility/book actions, not cosmetic spell effects. Their availability must still depend on what the character has learned.
- Druid: [Track Humanoids 5225](https://legion-shoot.tauri.hu/?spell=5225) and [Track Beasts 210065](https://legion-shoot.tauri.hu/?spell=210065) were intentionally removed at user request, including from older profiles.

## Source differences needing client validation, not blind addition

Affliction Shadow Bolt 232670; Assassination Sinister Strike 1752 and Eviscerate
196819; Discipline Flash Heal 2061; Arcane Invisibility 66. These IDs occur in
source spec buckets, but page existence and a cast time do not prove availability
alongside the spec's current replacement actions. The planner already includes
Drain Soul, Mutilate/Envenom, Shadow Mend and Greater Invisibility respectively.
Validate learned spellbook/overrides on build 26972 before adding duplicate or
unusable buttons.

Do not add proc IDs such as Warlock Rain of Fire 42223 / Seed detonation 27285,
DK diseases 55078/55095, or the many off-hand/periodic/healing effects just because
`passive=0`. Druid Half Moon/Full Moon and Shaman Windstrike are state-dependent
replacement actions; they need an explicit variant policy rather than permanent
independent key assignments.

## Existing coverage and product boundaries

- Destruction/Affliction already include Gateway, Ritual of Summoning, Soulwell,
  Healthstone creation/use, Soulstone, Eye of Kilrogg, Unending Breath, demon
  summons and Command Demon. Optional actions are available under All/Optional;
  not being automatically bound is different from being missing.
- Destruction, Frost DK and Blood DK have no missing non-passive IDs in their
  *spec-specific* snapshot buckets. This is not a claim that their shared,
  racial, pet, profession, quest or externally learned actions are complete.
- Talents show their granted actions only when selected. Replaced actions are
  hidden. The All filter means all actions available in the current build,
  not all talents from every possible build.
- Racial abilities and profession actions have no complete race/profession
  selection catalog. Pet-family-specific actions are not exhaustively modeled;
  Command Demon alone does not represent every pet spell.
- Class mount/forms and cosmetic book abilities are not fully covered. Decide
  their optional-library scope separately instead of filling combat keybinds.
- Add custom spell is a workaround for known actions, not proof of completeness;
  click-only import still requires the addon spec allowlist to include that ID.

## Runtime counts and spec-bucket candidates

Counts are data coverage counts, not independently verified usable buttons.
Talent-granted count is the union over all talent choices, including affinity grants.

| Spec | Base spells | Talent-granted IDs | Spec-bucket candidates |
| --- | ---: | ---: | --- |
| Warlock · Destruction | 28 | 16 | None in this source bucket |
| Warlock · Affliction | 27 | 16 | 232670 Shadow Bolt |
| Death Knight · Frost | 19 | 7 | None in this source bucket |
| Death Knight · Blood | 22 | 7 | None in this source bucket |
| Warrior · Arms | 20 | 8 | None in this source bucket |
| Warrior · Fury | 18 | 6 | None in this source bucket |
| Warrior · Protection | 17 | 5 | None in this source bucket |
| Paladin · Holy | 24 | 9 | None in this source bucket |
| Paladin · Protection | 21 | 8 | None in this source bucket |
| Paladin · Retribution | 22 | 11 | None in this source bucket |
| Hunter · Beast Mastery | 33 | 9 | None in this source bucket |
| Hunter · Marksmanship | 33 | 11 | None in this source bucket |
| Hunter · Survival | 34 | 11 | None in this source bucket |
| Rogue · Assassination | 29 | 5 | 1752 Sinister Strike, 196819 Eviscerate |
| Rogue · Outlaw | 28 | 8 | None in this source bucket |
| Rogue · Subtlety | 28 | 3 | None in this source bucket |
| Priest · Discipline | 24 | 10 | 2061 Flash Heal |
| Priest · Holy | 26 | 7 | None in this source bucket |
| Priest · Shadow | 24 | 6 | None in this source bucket |
| Death Knight · Unholy | 22 | 8 | None in this source bucket |
| Shaman · Elemental | 25 | 13 | None in this source bucket |
| Shaman · Enhancement | 24 | 12 | None in this source bucket |
| Shaman · Restoration | 29 | 12 | None in this source bucket |
| Mage · Arcane | 21 | 9 | 66 Invisibility |
| Mage · Fire | 19 | 8 | None in this source bucket |
| Mage · Frost | 21 | 10 | None in this source bucket |
| Warlock · Demonology | 29 | 17 | None in this source bucket |
| Monk · Brewmaster | 22 | 12 | None in this source bucket |
| Monk · Windwalker | 23 | 15 | None in this source bucket |
| Monk · Mistweaver | 23 | 15 | None in this source bucket |
| Druid · Balance | 25 | 25 | None in this source bucket |
| Druid · Feral | 27 | 22 | None in this source bucket |
| Druid · Guardian | 26 | 20 | None in this source bucket |
| Druid · Restoration | 29 | 21 | None in this source bucket |
| Demon Hunter · Havoc | 16 | 6 | None in this source bucket |
| Demon Hunter · Vengeance | 18 | 8 | None in this source bucket |

## Recommended correction order

### Character-specific library — 2026-12-02

Bridge 0.16.0 adds `/rb → Character spells` and the matching web review dialog.
Active player/general and profession-book entries can be added as optional spells;
current-pet entries become optional cast macros. No existing keys/locks are reset,
and manual status survives JSON and Reset to default. Additional Bar 6 spells are
accepted only when present in the active player/profession book for the same spec.
Pet macros do not assert current ownership and require the corresponding pet.
This closes the manual-entry gap for character-specific actions without claiming
a static exhaustive racial/profession/pet catalog. Recipe inventories, equipment
tinkers and other pets are not inferred. Source replacement candidates remain
unverified; only the player can deliberately add those from actual book evidence.

### Client evidence improvement — 2026-12-01

Bridge 0.15.5 separates active spellbook entries outside the catalog from diagnostic
probes and passive spells. Hidden/off-spec tabs, future spells and flyout contents
are excluded from that candidate list. Current pet slots are reported separately;
they are not interpreted using player spell knowledge. The report remains read-only
and does not enable recommendations or authorize additional imports. Profession
book enumeration and full racial/pet catalog support remain outstanding.
API behavior follows the [7.3.5 Blizzard spellbook UI source](https://github.com/Gethe/wow-ui-source/blob/7.3.5/FrameXML/SpellBookFrame.lua).

Live Destruction evidence on this client: outside-catalog active book candidates
were 686 Shadow Bolt, 5019 Shoot, 6603 Auto Attack, 26297 Berserking and 195710
Honorable Medallion. No pet was present. These five are not five missing rotation
buttons: racial support is missing; weapon/basic actions, PvP and possible
replacement behavior require separate treatment. In particular, do not infer that
686 should replace Incinerate or that the Affliction 232670 candidate is confirmed.

1. Completed: grouped native travel menus, retained Hunter utility, removal of
   tracking actions, icons, profile migration, click-only export and allowlist parity.
   Game acceptance is still required; list membership does not mean learned.
2. Capture spellbook reports for the four original specs and the source variants
   above. Separate learning/faction/form/pet requirements from recommendations.
3. Add race/profession/pet catalogs before claiming exhaustive coverage.
4. Retain the remaining raw candidates for manual classification. Do not turn
   source row counts or mock tests into a full-client coverage claim.
