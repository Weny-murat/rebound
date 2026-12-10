# Destruction genişletilmiş canlı deneme — 8 Aralık 2026

VM arka planda kullanıldı. Talent değişimleri ayrı test yedeğiyle yapıldı;
başlangıçtaki yedi seçim son kayıtta doğrulandı, yedek temizlendi, pet yok ve
HP tam. Gear/bind/profil ayarları değiştirilmedi. Affliction'a geçilmedi.
Bu rapor **tüm Destruction mekanikleri geçti** anlamına gelmez.

## Sayısal sonuçlar

| Mekanik | Gözlem | Sınır |
|---|---|---|
| Channel Demonfire | Immolate yokken failed; ayrı temiz kayıtta3kanal/45bolt. Planlanan kanal×haste yaklaşık3s | Gerçek bitiş eventleri gecikmeli; cleave ve erken cancel açık |
| Backdraft | İkiConflagrate sonrası4stack | SimC117828 max4; tüm cancel/refresh sınırları değil |
| Eradication | Seçim196412 doğrulandı;7sdebuff, sonraki kayıtta5uygulama | %15 hasar eşdeğerliği açık |
| Soul Conduit |5başarılıCB/10shard harcama;215942 iki iade, raw+10fragment her biri |2/10, Destruction için %15olasılık kanıtı değildir; cap/çoklu iade açık |
| Reverse Entropy |Maxmana1100000; CB SPELL_ENERGIZE385000=%35 |Nominal log miktarı; mana cap/gerçek net dönüş ve %10hasar ayrı ölçülmeli |
| Soul Harvest |BirImmolate hedefiyle16saura |SimC12s+hedef başına4s; çok hedef/cap/%20hasar açık |
| Dark Pact, petsiz |MaxHP2427121; maliyet485424; absorb1994306;20saura |485424×4×1.0270947361=1994305.74 ile uyumlu; petli ve incoming damage açık |
| Demon Skin |Yaklaşık1s arayla24271absorb artışı; cap485424 |%1maxHP/s ve%20cap ile uyumlu; incoming damage altında tekrar gerekli |
| Mortal Coil |108396heal485424, overheal354439 |%20maxHP; net130985. Kontrol etkisi/DR bu kuklada doğrulanmadı |
| Shadowburn |İkiisabet, raw30->35->40 |Her biri5fragment; öldürme bonusu ve charge sınırları açık |
| Circle |48018summon+900saura;48020teleport başarılıcast |Aynı noktadan teleport; menzil ve root/snare temizliği açık |
| Wreak Havoc |Seçiliyken25s, restore sonrası45scooldown; hedefaura10s |SimC196410 -20scooldown; ikinci hedef kopyası açık |
| Burning Rush |6self-damage tick; manuel iptal; Drain Life kullanıldı |HPregen/mitigation ayrı; hız ve düşükHP otomatik kapanma açık |
| Grimoire of Sacrifice |Imp688summon,108503fedası,196099buff3600s;8Incinerate/8ekhasar |Referans20RPPM×haste;~4s aralıklı castlerde8/8 tekbaşına bug değil; uzun RPPM/cleave açık |
| Grimoire of Service |111859Imp summon,11Firebolt |Dispel/diğerpet/süre doğrulanmadı |
| Grimoire of Supremacy |157757Doomguard summon,9DoomBolt |Infernal ve özel yetenekler açık |
| Dimensional Rift |196639Shadowy Tear ve187370guardian sahipliği/hasarı görüldü; kaynak+3fragment |Tüm varyantlar, trait/relic katsayıları ve charge sınırları açık |
| Unending Resolve |8saura |Hasar azaltma ve interrupt immunity için saldıran hedef gerekli |
| Fear/Sephuz |Fear SPELL_MISSED=IMMUNE,208052gelmedi |Kukla aktifSephuz testine uygun değil; buff yokluğu bug kanıtı değil |

Roaring Blaze seçilerek Immolate/Conflagrate örnekleri alındı; yalnız cast
görülmesini hasar bonusu doğrulaması saymıyoruz. Hasar dağılımı ve refresh reset
kontrollü, daha sık örneklemle incelenmeli. Life Tap, mastery/crit ve tam DPS
karşılaştırmaları da önceki raporlardaki belirsizliklerini koruyor.

## Yakalanan kayıt sorunları

1. Kayıtçı Backdraft seçimini zorunlu tutuyordu; genel Destruction kaydı açıldı.
2. Channel başlangıç/update/stop kaydı yoktu. Eklendi; channel stop başarı
   varsayılmaz, süre ve hit sayısıyla incelenir.
3. Her UNIT_PET kaydı deneyi kesiyordu. Şimdi gerçek GUID değişimi kontrol edilir.
   Kasıtlı pet deneyinde geçiş işaretlenir; sabit koşullu karşılaştırma sayılmaz.
4. Sahipliği doğrulanan guardian hasarı dışarıda kalıyordu. SPELL_SUMMON zinciri
   ve player pet GUID'si ile ayrıştırılır; başka oyuncunun peti dahil edilmez.
5. Energize kaynak türü eski alan konumundan okunuyordu. Yeni suffix ham olarak
   saklanır; eski kayıtlarda doğrulanmamış powerType analyzer'da unknown kalır.
   [Combat log suffix referansı](https://warcraft.wiki.gg/wiki/COMBAT_LOG_EVENT).

Ek canlı bulgu: Rift'te aynı anda rawShard30->33 olmasına rağmen log
SPELL_ENERGIZE amount0 / powerType7 bildirdi. Kaynak gerçekten artıyor;
logdaki miktardan gameplay resource bug'ı çıkarılmaz. Analyzer hem log miktarı
hem ham kaynak artışını gösterir; yakın zamanlı eşleşmeyi nedensellik kanıtı
saymaz. Kesirli shard miktarı/log gösterimi ayrı bir sınırlamadır.

## Kapsam ve tekrar üretim

Tam21talent kontrol listesi: [Destruction kapsamı](DESTRUCTION_COVERAGE.tr.md).
Çok hedef ve yer hedefleme denemeleri sonradan yapıldı:
[AoE raporu](DESTRUCTION_AOE_TRIAL_2026-12-08.tr.md). Yan kuklalarda erken aura
silinmesi süre karşılaştırmalarını sınırlıyor. Ölüm/rez/dispel/interrupt
ve gerçek savunma testleri için uygun kontrollü senaryo gerekir. Sahip olunmayan
legendary/set ve henüz çıkarılmayan artifact trait rankları doğrulanmış değildir.

Yerel kaynak SimC735-02/build25901, oyunbuild26972. Mevcut simc_gui.simc örnek
T19 profilidir; tam canlı karakter/DPS eşdeğerliği sanılmamalı. SimC spell query
ile durum/süre/nominal katsayı referansı alındı, bunlar tek başına damage testidir
diye sunulmadı. Özellikle Reverse Entropy'nin eski cast-time açıklaması ve
Wreak Havoc'un eski duration açıklaması bu referansa uygulanmadı.

Raw kayıtlar ignored build/vm-access'te deney adlarıyla saklı;
latest mechanic-saved.lua sonraki deneylerde değişir. Detaylı süre/event sayıları
LOCAL_TRIAL'da. Synthetic channel/ownership/pet/talentrestore/power/HP/cooldown
regresyonları ve analyzer testleri geçti; canlı kabul yerine sayılmadı.
Addon modülleri VM'ye yedekli kuruldu, reload yapıldı; release ZIP/push yapılmadı.
