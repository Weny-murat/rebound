# WeakAuras — 36 spec kapsamı

Bridge 0.66.10 · Legion 7.3.5 build 26972. Hiçbir spec popülerliğe göre atlanmadı.
Bu dosya `python tools/build_auras.py` ile üretilir; test/mock sonucu canlı kabul değildir.

**36 paketin bulunması, bütün mekaniklerin eksiksiz olduğu anlamına gelmez.**
Kaynaklar ve talent kapıları katalogla eşleştirilir. Native proc, buff, DoT, kaynak ve CD
takipleri vardır; özel karar/snapshot/guardian/gear mekanikleri aşağıda açıkça bekler.
İlk üç elle hazırlanmış paketin ayrıntıları [Destruction](WEAKAURAS_DESTRUCTION.tr.md)
ve [WW/Frost](WEAKAURAS_SPEC_AUDIT.tr.md) denetimlerindedir.

Healer grup auraları yalnız oyuncunun uyguladıklarını sayar: etkilenen kişi sayısı ve
ilk sona erecek eşleşme gösterilir. Bu, raid frame veya heal önerisi değildir.
Hunter savaşta hazır ve bekleyen becerileri gösterir. Seçili kısa süreler ve birleşik ikonlar 45 sn filtresinden muaftır.
Brewmaster Stagger, native WA Power99 ile UnitStagger / maksimum can değerini okur.
Her göstergenin sabit yeri vardır. Hedef veya proc değişince diğer ikonlar kaymaz.

Aynı becerinin aktif etkisi ve bekleme süresi tek ikonda sırayla görünür.
Tablodaki sayılar birleştirme sonrasındaki gösterge sayılarıdır. Öncelikli süreler son 3 saniyede renk değiştirir.
Hunter paketlerinde kullanım hakları ve sonraki hak süresi ayrı gösterilir.
Custom Lua görünür ikonları yerleştirir ve aktif etkiye öncelik verir.

## Paketler

| Spec | Gösterge | Öncelikli etkiler | Seçili bağımsız süreler | Açık mekanikler |
| --- | --- | --- | --- | --- |
| Warrior · Arms (71) | 21 | Overpower!, Shattered Defenses, Colossus Smash | Mortal Strike CD | Execute health windows, Tactician reset notification and Colossus Smash multi-target coverage. |
| Warrior · Fury (72) | 20 | Enrage, Juggernaut, Massacre | Bloodthirst CD, Raging Blow CD | Execute windows and Enrage/Rampage resource decision logic. |
| Warrior · Protection (73) | 22 | Shield Block, Ignore Pain | Shield Slam CD | Exact Ignore Pain absorb amount and Vengeance cost pairing. |
| Paladin · Holy (65) | 23 | Infusion of Light, Divine Purpose, Beacon of Virtue | Holy Shock CD, Light of Dawn CD | Beacon assignment/absence validation, mastery distance and exact absorbs. |
| Paladin · Protection (66) | 24 | Shield of the Righteous, Consecration | Avenger's Shield CD, Light of the Protector CD | Shield of the Righteous coverage gaps and Consecration position; exact absorbs. |
| Paladin · Retribution (70) | 22 | Divine Purpose, Crusade, Judgment | Blade of Justice CD, Wake of Ashes CD | Judgment target switching and Holy Power overflow advice. |
| Hunter · Beast Mastery (253) | 18 | Dire Frenzy, Beast Cleave | Kill Command CD, Dire Beast CD | Dire Beast guardian duration. Live confirmation of pet Frenzy stack timing. |
| Hunter · Marksmanship (254) | 22 | Marking Targets, Vulnerable, Lock and Load | Windburst CD, Sidewinders CD | Vulnerable remaining-cast budget and multi-target Marked Shot eligibility. |
| Hunter · Survival (255) | 23 | Mongoose Fury, Mok'Nathal Tactics | Mongoose Bite CD, Flanking Strike CD, Throwing Axes CD, Butchery CD | Mongoose charge/Fury decision window and pet-specific interactions. |
| Rogue · Assassination (259) | 27 | Garrote, Rupture, Toxic Blade | Garrote CD, Exsanguinate CD | Bleed snapshot comparison, pandemic refresh decision and multi-target planning. |
| Rogue · Outlaw (260) | 31 | True Bearing, Opportunity | Between the Eyes CD | Roll the Bones buffs are separate; combined reroll recommendation is not implemented. |
| Rogue · Subtlety (261) | 21 | Shadow Dance, Nightblade | Goremaw's Bite CD | Shadow Dance charge pooling and stealth replacement/rotation decisions. |
| Priest · Discipline (256) | 22 | Atonement, Power of the Dark Side | Penance CD | Atonement count/earliest expiry is not a per-player raid frame or healing prediction. |
| Priest · Holy (257) | 19 | Surge of Light, Prayer of Mending | Holy Word: Serenity CD, Holy Word: Sanctify CD | Holy Word cooldown reduction decisions and Prayer of Mending bounce history. |
| Priest · Shadow (258) | 21 | Voidform, Shadow Word: Pain, Vampiric Touch | Mind Blast CD, Shadow Word: Death CD | Voidform stacks are actual; projected drain/time-to-exit and Surrender risk are not calculated. |
| Death Knight · Blood (250) | 38 | Bone Shield, Crimson Scourge | Blood Boil CD, Death and Decay CD | Recent damage window for Death Strike and exact Blood Shield absorb. |
| Death Knight · Frost (251) | 30 | Killing Machine, Rime, Icy Talons | Horn of Winter CD, Glacial Advance CD | Inexorable Assault, Winter is Coming stack/stun distinction, Frozen Pulse state and exact absorbs. |
| Death Knight · Unholy (252) | 33 | Festering Wound, Virulent Plague, Sudden Doom | Death and Decay CD, Defile CD | Multi-target wounds, Dark Transformation/guardian durations and Apocalypse wound decisions. |
| Shaman · Elemental (262) | 21 | Lava Surge, Icefury, Flame Shock | Lava Burst CD, Elemental Blast CD | Elemental/totem durations and Icefury spending/overload prediction. |
| Shaman · Enhancement (263) | 20 | Stormbringer, Hot Hand, Flametongue | Stormstrike CD | Flametongue missing warning implemented; Frostbrand build-specific maintenance and proc consumption priority remain. |
| Shaman · Restoration (264) | 20 | Tidal Waves, Riptide | Healing Rain CD, Healing Stream Totem CD | Totem duration/placement, Cloudburst stored healing and per-player HoT details. |
| Mage · Arcane (62) | 21 | Arcane Missiles!, Presence of Mind | Rune of Power CD | Burn/conserve phases, mana projection and Arcane Missiles channel clipping. |
| Mage · Fire (63) | 19 | Heating Up, Hot Streak! | Fire Blast CD, Phoenix's Flames CD | Ignite spread strength, travel-time Heating Up conversion and combustion sequencing. |
| Mage · Frost (64) | 21 | Fingers of Frost, Brainfreeze | Ebonbolt CD, Ice Nova CD | Winter Chill projectile sequencing and Glacial Spike travel-time/snapshot logic. |
| Warlock · Affliction (265) | 32 | Agony, Unstable Affliction, Deadwind Harvester | Phantom Singularity CD | Multi-target DoTs, pandemic refresh and soul spending. |
| Warlock · Demonology (266) | 25 | Demonic Calling, Shadowy Inspiration, Doom | Call Dreadstalkers CD, Thal'kiel's Consumption CD | Active demon census, Demonic Empowerment coverage and summon/guardian expiry. |
| Warlock · Destruction (267) | 30 | immolate, Backdraft, Havoc active | Cataclysm, Shadowburn | Roaring Blaze effect representation, exact absorbs, Havoc observation limits and server replacement behavior. |
| Monk · Brewmaster (268) | 23 | Ironskin Brew, Blackout Combo | Keg Smash CD | Purify efficiency/recent-damage prediction and Gift of the Ox orb counts. |
| Monk · Windwalker (269) | 30 | Hit Combo, Blackout Kick!, Transfer the Power | Fists of Fury CD, Rising Sun Kick CD, Whirling Dragon Punch CD | Mark of the Crane multi-target count, Eye of the Tiger target DoT, Chi Orbit and guardian/channel acceptance. |
| Monk · Mistweaver (270) | 23 | Uplifting Trance, Teachings of the Monastery, Renewing Mist | Rising Sun Kick CD | Sheilun cloud counts, channel interaction and per-player Essence Font details. |
| Druid · Balance (102) | 20 | Solar Empowerment, Lunar Empowerment, Moonfire, Sunfire | New Moon CD | Empowerment spending, moon phase and multi-target DoT refresh advice. |
| Druid · Feral (103) | 21 | Rip, Rake, Bloodtalons | Brutal Slash CD | Bleed snapshot strength, pandemic refresh and Bloodtalons consumption planning. |
| Druid · Guardian (104) | 23 | Ironfur, Thrash, Galactic Guardian | Mangle CD | Ironfur overlap timelines, exact absorbs and Frenzied Regeneration prediction. |
| Druid · Restoration (105) | 22 | Lifebloom, Clearcasting, Soul of the Forest | Swiftmend CD | Per-player HoT matrix, Flourish extension decisions and Efflorescence position. |
| Demon Hunter · Havoc (577) | 15 | Metamorphosis, Momentum, Nemesis | Blade Dance CD, Eye Beam CD | Demonic/Metamorphosis extension decisions and movement-dependent Momentum planning. |
| Demon Hunter · Vengeance (581) | 20 | Soul Fragments, Demon Spikes, Immolation Aura | Soul Carver CD | Fragment distance/consumption prediction, exact Soul Barrier absorb and sigil activation delay. |

## Talent denetimi

JSON coverage alanı mechanic / mechanic-and-cooldown / cooldown-only / review-required ayrımını yapar.
unselectedAuraCandidates yerel kaynakta bulunan inceleme adaylarıdır; her biri eksik veya gerekli değildir.
Bütün paketlerde canlı kabul ve gear/set katmanı ayrıca pending olarak tutulur.

36 × 21 = **756 talent** envanteri JSON raporundadır. `tracked`, yalnız bağlanan
aura/CD var demektir; tüm etkiler tamamlandı demek değildir. `review-required`
talent için ayrı takip gereksinimi henüz kapanmamıştır. Pasif diye otomatik olarak
tamamlandı işaretlenmez. İlk üç paketin bağları ayrı testte gerçek manifestle denetlenir.
[Makine okunur kapsam](aura-coverage.json).

## Kabul sırası

Her spec: doğru grup → import/iptal → reload → talent değişimi → kaynak/proc tüketimi →
hedef değişimi/ölümü → başka oyuncunun aurasını ayırma → savunma/CD → spec geri dönüşü.
Healer: solo, party ve raid kendi HoT/absorb sayımı. Tank: kaynak, aktif savunma,
stack tüketimi ve Stagger. Özel mekanikler gerçek spell/aura olaylarıyla doğrulanmalı.
Kişisel gruplar korunur; yeni paket eskisini sessizce değiştirmez.
