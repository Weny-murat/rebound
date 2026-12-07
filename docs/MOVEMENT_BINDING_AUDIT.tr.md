# Hareket ve tuş uygunluğu — 7 Aralık 2026

Üretici: `dart run tools/audit_movement_bindings.dart`.
4536 senaryo: 36 spec × 21 tek-talent değişimi × 2 mouse × 3 hareket düzeni.
Varsayılan Q/E strafe, W/A/D ve E/S/F düzenleri; çakışma, boşta aksiyon ve
otomatik tuşun hareket uygunluğu doğrulanır. Bu tüm talent kombinasyonları veya
canlı el ergonomisi testi değildir. Aşağıdaki örnekler W/A/D, standart mouse,
varsayılan talent seçimidir; spell sırası rotasyon tavsiyesi değildir.

Orta parmak W/2/S/X; yüzük 1/Q/A/Z; işaret E/R/T/D/F/G/C/V/3/4/5 varsayılır.
S yalnız durağan cast için ayrılır. 2/X dahil diğer parmak çakışmaları yalnız
aynı katmandaki tercih sırasını etkiler; uygun normal tuş boşken modifier atlanmaz.
Normal → Shift → Alt → Ctrl sırası uygun tuşlar arasında korunur. Manuel/kilitli
atamalar korunur. Bilinmeyen spell/macro hareketli kabul edilir; ileri hareket
parmağı aynı katmanda daha az tercih edilir, fakat yasaklanmaz. Geçici instant proc/gear istisnaları canlı simüle edilmez.
S durağan kullanım önceliğini korur. Scorch, Penance, Fists of Fury, Demonwrath,
Tranquility (Legion artifact), proc odaklı Pyroblast/Flurry hareketli taraftadır.

| Spec | Kontrol | Durağan örnekler | Hareketli/belirsiz ilk örnekler |
| --- | ---: | --- | --- |
| Warlock · Destruction | 126 | Incinerate=S, Immolate=X, Chaos Bolt=2, Drain Life=3, Soulstone=SHIFT-Q | Conflagrate=E, Rain of Fire=F, Dimensional Rift=Q, Havoc=R, Unending Resolve=SHIFT-F |
| Warlock · Affliction | 126 | Unstable Affliction=S, Drain Soul=2, Seed of Corruption=X, Drain Life=1, Soulstone=SHIFT-Q | Reap Souls=R, Agony=E, Corruption=Q, Unending Resolve=SHIFT-F, Use Healthstone=SHIFT-E |
| Death Knight · Frost | 126 | — | Sindragosa's Fury=G, Empower Rune Weapon=Z, Obliterate=E, Frost Strike=Q, Howling Blast=R |
| Death Knight · Blood | 126 | — | Consumption=G, Heart Strike=Q, Marrowrend=R, Death Strike=E, Blood Boil=F |
| Warrior · Arms | 126 | — | Pummel=SHIFT-R, Heroic Leap=SHIFT-V, Mortal Strike=E, Colossus Smash=Q, Execute=R |
| Warrior · Fury | 126 | — | Pummel=SHIFT-R, Heroic Leap=SHIFT-V, Bloodthirst=E, Raging Blow=Q, Rampage=R |
| Warrior · Protection | 126 | — | Pummel=SHIFT-R, Heroic Leap=SHIFT-V, Taunt=4, Shield Slam=E, Revenge=Q |
| Paladin · Holy | 126 | Holy Light=S, Flash of Light=2, Tyr's Deliverance=X | Divine Shield=T, Lay on Hands=4, Divine Steed=SHIFT-V, Blessing of Freedom=C, Holy Shock=E |
| Paladin · Protection | 126 | — | Divine Shield=T, Lay on Hands=SHIFT-F, Divine Steed=SHIFT-V, Blessing of Freedom=X, Hand of Reckoning=3 |
| Paladin · Retribution | 126 | — | Divine Shield=T, Lay on Hands=SHIFT-F, Divine Steed=SHIFT-V, Blessing of Freedom=C, Crusader Strike=E |
| Hunter · Beast Mastery | 126 | — | Aspect of the Turtle=4, Exhilaration=3, Feign Death=SHIFT-F, Aspect of the Cheetah=T, Kill Command=E |
| Hunter · Marksmanship | 126 | Aimed Shot=S, Windburst=2 | Aspect of the Turtle=1, Exhilaration=F, Feign Death=SHIFT-F, Aspect of the Cheetah=3, Marked Shot=E |
| Hunter · Survival | 126 | — | Aspect of the Turtle=G, Exhilaration=T, Feign Death=SHIFT-F, Aspect of the Cheetah=Z, Mongoose Bite=E |
| Rogue · Assassination | 126 | — | Kick=SHIFT-R, Crimson Vial=G, Feint=SHIFT-F, Cloak of Shadows=T, Sprint=SHIFT-V |
| Rogue · Outlaw | 126 | — | Kick=SHIFT-R, Crimson Vial=Z, Feint=SHIFT-F, Cloak of Shadows=G, Sprint=SHIFT-V |
| Rogue · Subtlety | 126 | — | Kick=SHIFT-R, Crimson Vial=C, Feint=SHIFT-F, Cloak of Shadows=Z, Sprint=SHIFT-V |
| Priest · Discipline | 126 | Mass Dispel=T, Shadow Mend=S, Power Word: Radiance=2, Smite=X, Light's Wrath=1 | Fade=SHIFT-F, Dispel Magic=4, Penance=E, Power Word: Shield=Q, Plea=R |
| Priest · Holy | 126 | Mass Dispel=Z, Heal=S, Flash Heal=2, Prayer of Mending=X, Prayer of Healing=R, Smite=3, Divine Hymn=SHIFT-S | Fade=SHIFT-F, Dispel Magic=G, Holy Word: Serenity=E, Holy Word: Sanctify=Q, Renew=F |
| Priest · Shadow | 126 | Mass Dispel=3, Mind Blast=S, Mind Flay=2, Vampiric Touch=X, Void Eruption=R, Shadow Mend=C, Void Torrent=F | Fade=T, Dispel Magic=1, Shadow Word: Pain=E, Shadow Word: Death=Q, Dispersion=Z |
| Death Knight · Unholy | 126 | — | Mind Freeze=SHIFT-R, Anti-Magic Shell=SHIFT-F, Icebound Fortitude=4, Wraith Walk=SHIFT-V, Death Grip=G |
| Shaman · Elemental | 126 | Lightning Bolt=S, Lava Burst=2, Chain Lightning=X, Healing Surge=SHIFT-F, Stormkeeper=1 | Wind Shear=SHIFT-R, Astral Shift=T, Ghost Wolf=G, Purge=3, Flame Shock=E |
| Shaman · Enhancement | 126 | Healing Surge=SHIFT-F | Wind Shear=SHIFT-R, Astral Shift=Z, Ghost Wolf=C, Purge=T, Stormstrike=E |
| Shaman · Restoration | 126 | Healing Wave=S, Healing Surge=2, Chain Heal=X, Healing Rain=Q, Gift of the Queen=F | Wind Shear=SHIFT-R, Astral Shift=SHIFT-F, Ghost Wolf=4, Purge=1, Riptide=E |
| Mage · Arcane | 126 | Arcane Blast=S, Arcane Missiles=2, Evocation=T, Mark of Aluneth=X | Counterspell=SHIFT-R, Ice Block=SHIFT-F, Blink=SHIFT-V, Spellsteal=R, Arcane Barrage=E |
| Mage · Fire | 126 | Fireball=S, Flamestrike=2 | Counterspell=SHIFT-R, Ice Block=SHIFT-F, Blink=SHIFT-V, Spellsteal=1, Fire Blast=E |
| Mage · Frost | 126 | Frostbolt=S, Blizzard=2, Ebonbolt=X | Counterspell=SHIFT-R, Ice Block=1, Blink=SHIFT-V, Spellsteal=F, Ice Lance=E |
| Warlock · Demonology | 126 | Soulstone=SHIFT-Q, Shadow Bolt=S, Hand of Gul'dan=2, Call Dreadstalkers=X, Demonic Empowerment=E, Drain Life=3, Thal'kiel's Consumption=1 | Unending Resolve=SHIFT-F, Command Demon=4, Doom=Q, Demonwrath=R, Life Tap=F |
| Monk · Brewmaster | 126 | Zen Meditation=S, Effuse=2 | Roll=SHIFT-V, Transcendence=C, Transcendence: Transfer=V, Provoke=4, Keg Smash=E |
| Monk · Windwalker | 126 | Effuse=SHIFT-F | Roll=SHIFT-V, Transcendence=Z, Transcendence: Transfer=C, Tiger Palm=E, Blackout Kick=Q |
| Monk · Mistweaver | 126 | Enveloping Mist=S, Vivify=2, Effuse=X, Sheilun's Gift=3 | Roll=SHIFT-V, Transcendence=T, Transcendence: Transfer=G, Renewing Mist=E, Essence Font=Q |
| Druid · Balance | 126 | Solar Wrath=S, Lunar Strike=2, New Moon=X | Dash=SHIFT-V, Rebirth=SHIFT-Q, Starsurge=E, Moonfire=Q, Sunfire=R |
| Druid · Feral | 126 | — | Dash=SHIFT-V, Rebirth=SHIFT-Q, Shred=E, Rake=Q, Rip=R |
| Druid · Guardian | 126 | — | Dash=SHIFT-V, Rebirth=SHIFT-Q, Growl=4, Mangle=E, Thrash=Q |
| Druid · Restoration | 126 | Regrowth=S, Wild Growth=2, Healing Touch=X | Dash=SHIFT-V, Rebirth=SHIFT-Q, Rejuvenation=E, Lifebloom=Q, Swiftmend=R |
| Demon Hunter · Havoc | 126 | Eye Beam=S | Consume Magic=SHIFT-R, Demon's Bite=E, Chaos Strike=Q, Blade Dance=R, Blur=1 |
| Demon Hunter · Vengeance | 126 | — | Consume Magic=SHIFT-R, Shear=E, Soul Cleave=Q, Immolation Aura=R, Sigil of Flame=F |
