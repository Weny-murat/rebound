# [7.3.5] Rain of Fire loses ticks as haste increases

## Summary

On the tested stationary training dummies, Rain of Fire produced 6 damage ticks
at approximately 20.64% haste and 5 at approximately 38.74% haste. The local
SimulationCraft 735-02 reference produced 8 ticks per cast at both haste levels.
The primary dummy was kept in combat by an Imp, with no observed reset during
the effect. Please investigate the interaction between effect duration and
periodic tick interval.

## Environment

- Test date: 8 December 2026.
- Client: Legion 7.3.5, build 26972; Destruction Warlock, level 110, Troll.
- Targets: stationary Rebellious Imp training dummies. Three targets inside RoF.
- Spell: Rain of Fire cast/aura 5740; damage event 42223.
- Spell power: 36654; baseline haste approximately 20.6429%.
- Higher-haste trial: Berserking; observed haste approximately 38.7394%.
- Reference: local SimulationCraft 735-02, DBC build 25901. This is a retail
  reference model, not proof of this server's intended implementation.

## Reproduction

1. Use a Destruction Warlock with sufficient Soul Shards and about 20.64% haste.
2. Keep a stationary primary dummy in combat using an Imp. Keep the character,
   targets and ground targeting position stationary.
3. Cast Rain of Fire once. Do not overlap another Rain of Fire.
4. Count player-owned damage events for spell 42223 on that one primary target.
   Record its combat state and aura 5740 application/removal to exclude reset.
5. Repeat after recovery, activating Berserking before the cast. Confirm haste
   at cast time and ensure no unrelated temporary haste proc changes the trial.
6. Compare with the supplied single-cast SimC profiles and JSON output.

## Actual versus reference

| Trial | Haste | Live ticks per target | SimC ticks | Primary aura duration |
| --- | ---: | ---: | ---: | ---: |
| 42: Imp maintains primary combat | 20.6429% | 6 | 8 | 6.483 s |
| 45: Berserking, same position | 38.7394% | 5 | 8 | 5.768 s |

Earlier trial 41 also produced 6 ticks per target on each of two successful
casts. Its third cast failed for insufficient resources and is excluded.
Each primary-target result in trials 42/45 was also seen on the two other
affected targets. Side-target aura churn was observed, so the continuously
maintained primary target is the stronger reset control.

Primary-target event times below are seconds relative to the recorder start,
not wall-clock times. Damage includes critical hits where marked.

| Trial | Aura applied | Damage events: time / amount | Aura removed |
| --- | ---: | --- | ---: |
| 42 | 8.724 | 9.541/54031; 10.438/55471; 11.421/114652 (crit); 12.572/56776; 13.439/63235; 14.389/62950 | 15.207 |
| 45 | 13.128 | 13.844/58785; 14.846/56137; 15.856/60089; 16.822/59155; 17.846/57416 | 18.896 |

The live tick interval remains approximately 1 second. The higher-haste aura
duration is close to 8 / 1.387394 = 5.766 seconds. This suggests duration may
be haste-scaled while the tick interval is not correspondingly shortened.
This is a hypothesis for investigation, not a verified server-code diagnosis.

## SimulationCraft comparison

The attached profiles isolate one Rain of Fire cast. Both JSON files contain
`sim.players[0].stats` entry `name=rain_of_fire`, with
`num_executes.mean=1` and `num_tick_results.mean=8`.

The higher-haste profile uses a static haste rating to reproduce approximately
38.739% haste; it does not simulate the full Berserking buff sequence. Profiles
match relevant damage stats/ranks but are not full character/APL/HP replicas.
Target level and DBC build also differ; do not use their total DPS as proof of
an exact live DPS deficit. One iteration is sufficient to expose this model's
tick count, but not a statistical damage comparison.

Live noncritical ticks in trial 42 were 54031â€“63235, within the previously
sampled matched reference range of approximately 53669â€“63842. The main observed
issue is missing ticks, not an established per-tick coefficient error.

Relative to eight equal expected ticks, 6 and 5 represent 25% and 37.5% fewer
damage opportunities per cast. These percentages are **not measured overall
character DPS losses**, nor exact realized cast-damage losses under crit/mastery RNG.

## Actual gameplay footage (new reproduction)

Two 36-second **real VM gameplay screen recordings** are supplied. They contain
no reconstructed game frames or generated hit events. `rain-of-fire-gameplay.mp4`
concatenates the two complete clips: baseline at 00:00, Berserking at 00:36.
The two individual clips are also included. Host desktop/taskbar, the top
Class Hall strip and the right-side Windows activation text are spatially
cropped out. Final frame size is 1000 x 912 (crop x=0, y=28 from the original
1360 x 940 game capture). No recorded combat interval is removed and playback
speed is unchanged. Original uncropped recordings are retained locally.

ElvUI, WeakAuras, Details and other addons were temporarily disabled. Rebound
remained loaded solely to show a temporary, read-only live combat-log filter.
The panel consumes `COMBAT_LOG_EVENT_UNFILTERED`, displays player-owned spell
42223 damage on the selected dummy, and records the cast-time haste. It is
**not the native chat Combat Log tab** and does not generate damage events.
Character/pet-owner names and chat are hidden. The temporary observer source is
included for review. Original addon settings/files were restored afterward.

| Gameplay clip | Haste at cast | Primary hits | Hit times relative to successful cast |
| --- | ---: | ---: | --- |
| Baseline | 20.6431% | 6 | 0.779, 1.783, 2.793, 3.760, 4.777, 5.747 s |
| Berserking | 38.7396% | 5 | 0.967, 2.199, 3.016, 3.963, 4.918 s |

Native `WoWCombatLog.txt` damage rows independently match all eleven displayed
hit amounts. The redacted excerpts are included. A second full-health dummy in
the same stationary group was selected for the Berserking clip to avoid the
low health left by resource preparation; the ground cast position did not move.
The Imp keeps the selected primary target in combat.

**Haste procs occur after casting in these videos.** The panel separates
`Cast haste` from `Now`; neither clip is a fixed-haste isolation experiment.
Use the earlier controlled recordings 42/45 and their supplied evidence for
that comparison. The new footage demonstrates the repeated missing-tick result;
it does not establish the exact server algorithm or prove a dynamic-haste cause.
No overall character DPS deficit is inferred from the video totals.

## Attachments and limitations

- `rain-of-fire-gameplay.mp4`: combined actual footage (72 seconds).
- `rain-baseline-game.mp4`, `rain-haste-game.mp4`: complete-duration, spatially cropped individual clips.
- `gameplay-evidence.json`: anonymized events observed in the two new clips.
- `native-combat-log-redacted.txt`: matching native damage-log excerpts.
- `CaptureTrial.lua`: temporary observer source; review only, no installation needed.
- `controlled-trials-evidence.json`: selected earlier trial 42/45 evidence.
- Two `.simc` profiles and their original `.json`/`.txt` outputs.

The previous log-animation video is superseded and not included in this package.
Reproduced on training dummies; ordinary enemies and a zero-haste control were
not tested. No claim that every target type behaves identically. Please verify
against the server's intended Legion implementation before assigning root cause.
