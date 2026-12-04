# WeakAuras — 36 spec kapsamı

Bridge 0.21.6 · Legion 7.3.5 build 26972. Hiçbir spec popülerliğe göre atlanmadı.
Bu dosya `python tools/build_auras.py` ile üretilir; test/mock sonucu canlı kabul değildir.

**36 paketin bulunması, bütün mekaniklerin eksiksiz olduğu anlamına gelmez.**
Kaynaklar ve talent kapıları katalogla eşleştirilir. Native proc, buff, DoT, kaynak ve CD
takipleri vardır; özel karar/snapshot/guardian/gear mekanikleri aşağıda açıkça bekler.
İlk üç elle hazırlanmış paketin ayrıntıları [Destruction](WEAKAURAS_DESTRUCTION.tr.md)
ve [WW/Frost](WEAKAURAS_SPEC_AUDIT.tr.md) denetimlerindedir.

Healer grup auraları yalnız oyuncunun uyguladıklarını sayar: etkilenen kişi sayısı ve
ilk sona erecek eşleşme gösterilir. Bu, raid frame veya heal önerisi değildir.
CD ikonları GCD hariç gerçek cooldown sırasında görünür; hazır spellerle ekran doldurulmaz.
Brewmaster Stagger, native WA Power99 ile UnitStagger / maksimum can değerini okur.
Tüm gruplar ortak dinamik yerleşim kullanır: 32px ikon, 4px aralık, en fazla 8 sütun.

Kaynaklar altta, görünür ikonlar üstte toplanır; gizlenen ikonlar boşluk bırakmaz.
Yerleşim bütün paketlerde yalnız sunum amaçlı custom Lua kullanır.

## Paketler

| Spec | Tanım | Açık mekanikler |
| --- | --- | --- |
| Warrior · Arms (71) | 25 | Execute health windows, Tactician reset notification and Colossus Smash multi-target coverage. |
| Warrior · Fury (72) | 21 | Execute/Juggernaut expiry urgency and Enrage/Rampage resource decision logic. |
| Warrior · Protection (73) | 26 | Exact Ignore Pain absorb amount and Vengeance cost pairing. |
| Paladin · Holy (65) | 30 | Beacon assignment/absence validation, mastery distance and exact absorbs. |
| Paladin · Protection (66) | 30 | Shield of the Righteous coverage gaps and Consecration position; exact absorbs. |
| Paladin · Retribution (70) | 29 | Judgment target switching and Holy Power overflow advice. |
| Hunter · Beast Mastery (253) | 22 | Dire Beast/Dire Frenzy guardian duration and pet-specific Frenzy stacks. |
| Hunter · Marksmanship (254) | 24 | Vulnerable remaining-cast budget and multi-target Marked Shot eligibility. |
| Hunter · Survival (255) | 27 | Mongoose charge/Fury decision window and pet-specific interactions. |
| Rogue · Assassination (259) | 32 | Bleed snapshot comparison, pandemic refresh decision and multi-target planning. |
| Rogue · Outlaw (260) | 35 | Roll the Bones buffs are separate; combined reroll recommendation is not implemented. |
| Rogue · Subtlety (261) | 27 | Shadow Dance charge pooling and stealth replacement/rotation decisions. |
| Priest · Discipline (256) | 27 | Atonement count/earliest expiry is not a per-player raid frame or healing prediction. |
| Priest · Holy (257) | 23 | Holy Word cooldown reduction decisions and Prayer of Mending bounce history. |
| Priest · Shadow (258) | 24 | Voidform stacks are actual; projected drain/time-to-exit and Surrender risk are not calculated. |
| Death Knight · Blood (250) | 44 | Recent damage window for Death Strike, exact Blood Shield absorb and Bone Shield urgency. |
| Death Knight · Frost (251) | Özel paket | Özel denetim dosyasına bakınız. |
| Death Knight · Unholy (252) | 36 | Multi-target wounds, Dark Transformation/guardian durations and Apocalypse wound decisions. |
| Shaman · Elemental (262) | 23 | Elemental/totem durations and Icefury spending/overload prediction. |
| Shaman · Enhancement (263) | 25 | Weapon imbue missing warnings and proc consumption priority. |
| Shaman · Restoration (264) | 24 | Totem duration/placement, Cloudburst stored healing and per-player HoT details. |
| Mage · Arcane (62) | 22 | Burn/conserve phases, mana projection and Arcane Missiles channel clipping. |
| Mage · Fire (63) | 19 | Ignite spread strength, travel-time Heating Up conversion and combustion sequencing. |
| Mage · Frost (64) | 22 | Winter Chill projectile sequencing and Glacial Spike travel-time/snapshot logic. |
| Warlock · Affliction (265) | 36 | All concurrent Unstable Affliction variants, multi-target DoTs, pandemic refresh and soul spending. |
| Warlock · Demonology (266) | 29 | Active demon census, Demonic Empowerment coverage and summon/guardian expiry. |
| Warlock · Destruction (267) | Özel paket | Özel denetim dosyasına bakınız. |
| Monk · Brewmaster (268) | 26 | Purify efficiency/recent-damage prediction and Gift of the Ox orb counts. |
| Monk · Windwalker (269) | Özel paket | Özel denetim dosyasına bakınız. |
| Monk · Mistweaver (270) | 28 | Sheilun cloud counts, channel interaction and per-player Essence Font details. |
| Druid · Balance (102) | 22 | Empowerment spending, moon phase and multi-target DoT refresh advice. |
| Druid · Feral (103) | 25 | Bleed snapshot strength, pandemic refresh and Bloodtalons consumption planning. |
| Druid · Guardian (104) | 24 | Ironfur overlap timelines, exact absorbs and Frenzied Regeneration prediction. |
| Druid · Restoration (105) | 25 | Per-player HoT matrix, Flourish extension decisions and Efflorescence position. |
| Demon Hunter · Havoc (577) | 20 | Demonic/Metamorphosis extension decisions and movement-dependent Momentum planning. |
| Demon Hunter · Vengeance (581) | 25 | Fragment distance/consumption prediction, exact Soul Barrier absorb and sigil activation delay. |

## Talent denetimi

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
