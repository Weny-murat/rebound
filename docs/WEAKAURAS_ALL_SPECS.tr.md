# WeakAuras — 36 spec kapsamı

Bridge 0.23.0 · Legion 7.3.5 build 26972. Hiçbir spec popülerliğe göre atlanmadı.
Bu dosya `python tools/build_auras.py` ile üretilir; test/mock sonucu canlı kabul değildir.

**36 paketin bulunması, bütün mekaniklerin eksiksiz olduğu anlamına gelmez.**
Kaynaklar ve talent kapıları katalogla eşleştirilir. Native proc, buff, DoT, kaynak ve CD
takipleri vardır; özel karar/snapshot/guardian/gear mekanikleri aşağıda açıkça bekler.
İlk üç elle hazırlanmış paketin ayrıntıları [Destruction](WEAKAURAS_DESTRUCTION.tr.md)
ve [WW/Frost](WEAKAURAS_SPEC_AUDIT.tr.md) denetimlerindedir.

Healer grup auraları yalnız oyuncunun uyguladıklarını sayar: etkilenen kişi sayısı ve
ilk sona erecek eşleşme gösterilir. Bu, raid frame veya heal önerisi değildir.
Hunter v13 savaşta hazır ve bekleyen becerileri gösterir. Diğer paketlerde kısa CD filtresi sürer.
Brewmaster Stagger, native WA Power99 ile UnitStagger / maksimum can değerini okur.
Her göstergenin sabit yeri vardır. Hedef veya proc değişince diğer ikonlar kaymaz.

Aynı becerinin aktif etkisi ve bekleme süresi tek ikonda sırayla görünür.
Tablodaki sayılar birleştirmeden önceki tanımlardır. Bağımsız CD ikonları 24px boyutundadır.
Hunter paketlerinde kullanım hakları ve sonraki hak süresi ayrı gösterilir.
Custom Lua görünür ikonları yerleştirir ve aktif etkiye öncelik verir.

## Paketler

| Spec | Tanım | Açık mekanikler |
| --- | --- | --- |
| Warrior · Arms (71) | 26 | Execute health windows, Tactician reset notification and Colossus Smash multi-target coverage. |
| Warrior · Fury (72) | 23 | Execute/Juggernaut expiry urgency and Enrage/Rampage resource decision logic. |
| Warrior · Protection (73) | 27 | Exact Ignore Pain absorb amount and Vengeance cost pairing. |
| Paladin · Holy (65) | 31 | Beacon assignment/absence validation, mastery distance and exact absorbs. |
| Paladin · Protection (66) | 31 | Shield of the Righteous coverage gaps and Consecration position; exact absorbs. |
| Paladin · Retribution (70) | 30 | Judgment target switching and Holy Power overflow advice. |
| Hunter · Beast Mastery (253) | 23 | Dire Beast guardian duration. Live confirmation of pet Frenzy stack timing. |
| Hunter · Marksmanship (254) | 25 | Vulnerable remaining-cast budget and multi-target Marked Shot eligibility. |
| Hunter · Survival (255) | 28 | Mongoose charge/Fury decision window and pet-specific interactions. |
| Rogue · Assassination (259) | 34 | Bleed snapshot comparison, pandemic refresh decision and multi-target planning. |
| Rogue · Outlaw (260) | 36 | Roll the Bones buffs are separate; combined reroll recommendation is not implemented. |
| Rogue · Subtlety (261) | 27 | Shadow Dance charge pooling and stealth replacement/rotation decisions. |
| Priest · Discipline (256) | 28 | Atonement count/earliest expiry is not a per-player raid frame or healing prediction. |
| Priest · Holy (257) | 23 | Holy Word cooldown reduction decisions and Prayer of Mending bounce history. |
| Priest · Shadow (258) | 25 | Voidform stacks are actual; projected drain/time-to-exit and Surrender risk are not calculated. |
| Death Knight · Blood (250) | 45 | Recent damage window for Death Strike, exact Blood Shield absorb and Bone Shield urgency. |
| Death Knight · Frost (251) | Özel paket | Inexorable Assault, Winter is Coming stack/stun distinction, Frozen Pulse state and exact absorbs. |
| Death Knight · Unholy (252) | 37 | Multi-target wounds, Dark Transformation/guardian durations and Apocalypse wound decisions. |
| Shaman · Elemental (262) | 25 | Elemental/totem durations and Icefury spending/overload prediction. |
| Shaman · Enhancement (263) | 26 | Flametongue missing warning implemented; Frostbrand build-specific maintenance and proc consumption priority remain. |
| Shaman · Restoration (264) | 25 | Totem duration/placement, Cloudburst stored healing and per-player HoT details. |
| Mage · Arcane (62) | 24 | Burn/conserve phases, mana projection and Arcane Missiles channel clipping. |
| Mage · Fire (63) | 21 | Ignite spread strength, travel-time Heating Up conversion and combustion sequencing. |
| Mage · Frost (64) | 23 | Winter Chill projectile sequencing and Glacial Spike travel-time/snapshot logic. |
| Warlock · Affliction (265) | 37 | All concurrent Unstable Affliction variants, multi-target DoTs, pandemic refresh and soul spending. |
| Warlock · Demonology (266) | 29 | Active demon census, Demonic Empowerment coverage and summon/guardian expiry. |
| Warlock · Destruction (267) | Özel paket | Roaring Blaze effect representation, exact absorbs, Havoc observation limits and server replacement behavior. |
| Monk · Brewmaster (268) | 27 | Purify efficiency/recent-damage prediction and Gift of the Ox orb counts. |
| Monk · Windwalker (269) | Özel paket | Mark of the Crane multi-target count, Eye of the Tiger target DoT, Chi Orbit and guardian/channel acceptance. |
| Monk · Mistweaver (270) | 28 | Sheilun cloud counts, channel interaction and per-player Essence Font details. |
| Druid · Balance (102) | 24 | Empowerment spending, moon phase and multi-target DoT refresh advice. |
| Druid · Feral (103) | 26 | Bleed snapshot strength, pandemic refresh and Bloodtalons consumption planning. |
| Druid · Guardian (104) | 26 | Ironfur overlap timelines, exact absorbs and Frenzied Regeneration prediction. |
| Druid · Restoration (105) | 26 | Per-player HoT matrix, Flourish extension decisions and Efflorescence position. |
| Demon Hunter · Havoc (577) | 21 | Demonic/Metamorphosis extension decisions and movement-dependent Momentum planning. |
| Demon Hunter · Vengeance (581) | 26 | Fragment distance/consumption prediction, exact Soul Barrier absorb and sigil activation delay. |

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
