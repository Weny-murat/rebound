# [7.3.5 Destruction] Rain of Fire: six ticks baseline, five with Berserking

Client: Legion 7.3.5 build 26972. Cast/aura 5740, damage spell 42223.

## Fresh gameplay evidence, December 9

comparison.mp4 shows baseline first (0:00–0:12.0), then Berserking (0:12.0–0:26.6).
Both recordings use the native Combat Log, no pet and no Demonic Power.
The native buff area at top right stays visible. Each segment retains approximately 4–5 seconds of actual footage after its last
damage tick, so several expected tick intervals pass without another hit.
No held frames were added. Only idle edges and desktop /
Class Hall borders were cropped. No explanation cards, added counters, speed
changes, frame interpolation or cuts inside either cast. Full raw recordings
are retained locally. Earlier stuttering/cropped videos are superseded.

| Cast (client clock) | Haste at cast | Hits per target | Four-target total |
| --- | ---: | ---: | ---: |
| 10:06:35.915 | 19.2122% | 6 | 24 |
| 10:07:37.310, Berserking | 37.0941% | 5 | 20 |

Expected: eight ticks per continuously affected target (32 total for four).
Count SPELL_DAMAGE 42223, not its triggered SPELL_CAST_SUCCESS rows; critical
hits count once. Baseline pulse offsets: 1.034, 2.015, 2.982, 3.982, 4.982,
5.948 seconds. Berserking offsets: 1.066, 1.999, 3.000, 4.032, 4.966 seconds.
Original log excerpts and per-GUID summaries accompany the video.

Important limitation: these fresh dummy logs contain aura removals/reapplications.
They reproduce the same hit counts visually but are not a reset-free control.
Earlier 09:23:48.530 logs retained locally included target C54B6 with uninterrupted
aura 09:23:48.812–09:23:54.484 and five hits. Proc changes and Berserking expiry
also occur; this does not establish that one particular proc causes the issue.
Cast-time measurements come from a passive observer that never drew log text.

## Independent Legion references

Blizzard's September 26, 2016 hotfix states:

> Fixed a bug that prevented Rain of Fire from always doing all 8 ticks of damage on PvE and PvP targets.

[Blizzard announcement archived by Blue Tracker](https://www.bluetracker.gg/wow/topic/us-en/20749266229-class-balance-changes-september-26/)

Brusalk's Legion guide, labeled Patch 7.1.5, states:

> It "ticks" 8 times per target affected.

[Brusalk's Legion Destruction guide](https://www.mmo-champion.com/threads/2058233-Legion-Brusalk-s-Destro-Guide)

These support the eight-tick expectation, not a claim that the historical
retail bug and this server have the same code defect.

## SimC comparison and recording quality

Included SimC 735-02 inputs and outputs each produce one Rain of Fire cast and
eight ticks. Higher-haste input explicitly casts Berserking. This is a reference
model, not an exact gear/proc replay: SimC uses DBC25901/level113 target; live
client is build26972 and dummies are level110. No exact DPS-loss claim is made.
Please investigate duration/periodic interval scaling and dummy resets.

A separate host observer was taking VMware screenshots every ~2.7 seconds.
Stopping it removed the periodic .33–.37s freezes. Fresh raw recordings have
maximum frame gaps .100s (baseline) and .0667s (Berserking), no gaps or identical
frame runs >.150s. The final video decodes fully:794 frames, ~26.6s. It has not
been smoothed or retimed. DX11 alone did not fix the freezes.
