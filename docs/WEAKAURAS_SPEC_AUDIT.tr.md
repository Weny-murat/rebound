# Spec mekanik denetimi — Windwalker ve Frost DK

3 Aralık 2026 · Bridge 0.20.0 · Legion 7.3.5 build 26972.
Bu dosya eksiksizlik iddiası değil, uygulanan ve açık kalan takiplerin denetimidir.
Hiçbir kişisel eski WA paketi önkoşul değildir. Bütün sınıflar henüz incelenmedi.

## Ortak yöntem ve kanıt seviyesi

Her spec için baseline → 21 talent → artifact → gear/set → olay/kenar durumları
sırasıyla denetim yapılır. Her takipte cast ID, aura ID, kaynak oyuncu, hedef,
talent kapısı ve görünme/kaybolma koşulu kaydedilir. Bilinmeyen ID uydurulmaz.
Bir talent yalnız CD ile kısmen karşılanıyorsa bu, bütün mekanizmanın tamamlandığı anlamına gelmez.

Kaynaklar: [Monk snapshot](../assets/data/monk_source.json),
[DK snapshot](../assets/data/death_knight_source.json),
[talent kataloğu](../assets/data/talents.json), kurulu WeakAuras 2.16.3
`TriggerTemplatesData.lua`, `Prototypes.lua`, `GenericTrigger.lua`, `BuffTrigger2.lua`.
WA şablonları aday aura ID kaynağıdır; canlı cast/aura kanıtı değildir.
Frost'un eski WA şablonundaki Glacial Advance=21, Hungering=8 ve White Walker=15
bilgileri kullanılmadı: katalogda Glacial=8, Hungering=21, Inexorable Assault=15.
Tooltip içindeki çözümlenmemiş yüzdeler/süreler hesaplamaya alınmaz.

## Windwalker davranışı

Energy ve Chi native kaynak verisi; Blackout Kick! proc; Hit Combo gerçek buff stacki;
Transfer the Power; Fists of Fury channel; RSK/FoF, SEF charges/aktif, Serenity,
Windlord, Touch of Death ve savunma/talent cooldownları ayrı izlenir.

Son saldırı, tek **custom Lua TSU** ile kendi GUID'inin `SPELL_CAST_SUCCESS` olayından
okunur. Pet/clone, damage/periodic tick, failed cast ve Roll gibi utility olayları
geçmişi değiştirmez. Aynı saldırının ikinci başarılı cast'i tekrar bildirimi verir.
Tuşa basma veya başarısız deneme bu geçmişi değiştirmez. Son saldırı ikonunun altındaki
`Last attack - avoid repeat` metni bir rotasyon emri değildir.

Legion dönemindeki test matrisiyle eşleştirilen saldırı listesi: Tiger Palm100780, Blackout Kick100784, RSK107428,
FoF113656, SCK101546, CJL117952, Chi Burst123986, Chi Wave115098, RJW116847,
WDP152175, Windlord205320, Touch of Death115080, Flying Serpent Kick101545.
[Babylonius'un 26 Temmuz 2016 testi](https://www.peakofserenity.com/2016/07/26/spotlight-hit-combo-and-mastery/)
FSK ve ToD'yi combo filler olarak doğrular; Roll, interrupt, Karma, SEF ve
Serenity bu geçmişi değiştirmez. Planner Movement/Utility rolü mastery uygunluğu
anlamına gelmez. FSK'yı yalnız hareket spell'i diye çıkarmak doğru değildir.
Bu listenin Tauri sunucusundaki Combo Strikes etkisi, özellikle ToD/FSK ve
channel başlangıcı, **canlı kabul bekliyor**; tam mastery simülatörü değildir.
Hit Combo stacki bu listeden hesaplanmaz: doğrudan aura196741 okunur.
Reload, world girişi, ölüm ve oyuncunun spec değişimi belirsiz geçmişi temizler.
Combat bitişinde temizlenmez; pull arası Hit Combo devam edebilir.

Eksikler: Mark of the Crane çoklu hedef sayımı; Eye of the Tiger hedef aura ayrımı;
Chi Orbit orb sayısı; guardian süreleri; channel kesilme/son vuruş kabulü;
legendary/set etkileri. Artifact Transfer the Power var; diğer trait'ler tam audit edilmedi.

## Windwalker — 21 talent

Üretilen display tanımı: 37; koşullar nedeniyle hepsi aynı anda görünmez.

| Index | Talent / ID | Uygulama ve açık nokta |
| --- | --- | --- |
| 1 | Chi Burst / 123986 | Chi Burst CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 2 | Eye of the Tiger / 196607 | Eye of the Tiger. Buff var; hedef DoT ayrımı canlı ID doğrulaması bekliyor. |
| 3 | Chi Wave / 115098 | Chi Wave CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 4 | Chi Torpedo / 115008 | Chi Torpedo CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 5 | Tiger's Lust / 116841 | Tiger's Lust CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 6 | Celerity / 115173 | Pasif; hareket spellinin charges göstergesi ayrıca genişletilecek. |
| 7 | Energizing Elixir / 115288 | Energizing Elixir CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 8 | Ascension / 115396 | Pasif; maksimum Chi değeri native Power tarafından okunur. |
| 9 | Power Strikes / 121817 | Power Strikes. Proc var; sunucudaki aura görünürlüğü doğrulanacak. |
| 10 | Ring of Peace / 116844 | Ring of Peace CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 11 | Summon Black Ox Statue / 115315 | Black Ox Statue CD. CD var; statue varlığı/süresi takibi henüz yok. |
| 12 | Leg Sweep / 119381 | Leg Sweep CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 13 | Healing Elixir / 122281 | Healing Elixir CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 14 | Diffuse Magic / 122783 | Diffuse Magic CD / Diffuse Magic active. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 15 | Dampen Harm / 122278 | Dampen Harm CD / Dampen Harm active. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 16 | Rushing Jade Wind / 116847 | Rushing Jade Wind CD / Rushing Jade Wind active. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 17 | Invoke Xuen, the White Tiger / 123904 | Xuen CD. CD var; guardian aktif süresi henüz yok. |
| 18 | Hit Combo / 196740 | Hit Combo. Gerçek buff stack/süresi; son saldırı göstergesinden bağımsız. |
| 19 | Chi Orbit / 196743 | Eksik: orb sayısı/temas olayı güvenilir veri bekliyor. |
| 20 | Whirling Dragon Punch / 152175 | Whirling Dragon Punch CD. CD var; FoF+RSK koşulunu birleştiren kullanılabilirlik tavsiyesi yok. |
| 21 | Serenity / 152173 | Serenity active / Serenity CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |

## Frost DK — 21 talent

Üretilen display tanımı: 37; koşullar nedeniyle hepsi aynı anda görünmez.

| Index | Talent / ID | Uygulama ve açık nokta |
| --- | --- | --- |
| 1 | Shattering Strikes / 207057 | Razorice gerçek stackleri var; tüketim sonrası canlı kontrol bekliyor. |
| 2 | Icy Talons / 194878 | Icy Talons. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 3 | Runic Attenuation / 207104 | Pasif; Runic Power kaynağında görülür, ayrı proc üretilmez. |
| 4 | Freezing Fog / 207060 | Pasif hasar değişimi; ayrı aura gerekmez. |
| 5 | Murderous Efficiency / 207061 | Rune iadesi kaynakta görülür; bağımsız sahte proc üretilmez. |
| 6 | Horn of Winter / 57330 | Horn of Winter CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 7 | Icecap / 207126 | Pillar gerçek CD verisi azalmasını izler; süre tahmin edilmez. |
| 8 | Glacial Advance / 194913 | Glacial Advance CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 9 | Avalanche / 207142 | Pasif; Pillar aktif penceresi izlenir, ayrı proc yok. |
| 10 | Abomination's Might / 207161 | Eksik: stun/Daze hedef ayrımı canlı doğrulama bekliyor. |
| 11 | Blinding Sleet / 207167 | Blinding Sleet CD. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 12 | Winter is Coming / 207170 | Eksik: Winter stun stack/hedef aura ayrımı bekliyor. |
| 13 | Volatile Shielding / 207188 | AMS süresi var; kesin absorb miktarı henüz yok. |
| 14 | Permafrost / 207200 | Permafrost. Buff var; kesin absorb miktarı henüz yok. |
| 15 | Inexorable Assault / 253593 | Eksik: Inexorable Assault aura/stack ID doğrulanmalı. |
| 16 | Frostscythe / 207230 | Killing Machine ve rune görünür; Frostscythe için otomatik cast tavsiyesi yok. |
| 17 | Frozen Pulse / 194909 | Rune durumu görünür; ayrı Frozen Pulse aktif eşiği henüz yok. |
| 18 | Gathering Storm / 194912 | Gathering Storm. Buff stack/süre var; gerçek Winter uzaması native süre üzerinden izlenir. |
| 19 | Obliteration / 207256 | Obliteration CD / Obliteration active. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 20 | Breath of Sindragosa / 152279 | Breath of Sindragosa CD / Breath active. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |
| 21 | Hungering Rune Weapon / 207127 | Hungering Rune Weapon CD / Hungering active. Seçili talent kapısı var; canlı buff/cast kabulü bekliyor. |

## Frost DK davranışı ve açık kalanlar

Altı rune ayrı ikon: yenilenirken gri ve süreli, hazırken normal renk.
Runic Power, Killing Machine, Rime, kendi hedefinin Frost Fever'ı ve Razorice,
Pillar/Winter aktif süreleri ile CD'leri ayrıdır. Breath aktifliği buff'tan okunur;
kalan süre Runic Power / sabit tüketim ile tahmin edilmez. Obliteration ve Hungering
Rune Weapon yalnız seçiliyken yüklenir. Sindragosa's Fury artifact CD'si native
öğrenilmiş spell kontrolüne bağlıdır; sahte öğrenilmiş kabulü yapılmaz.

Inexorable Assault, Winter is Coming stun stackleri, kesin absorbs, Frozen Pulse
özel aktiflik uyarısı ve tüm legendary/set katmanı açık. Kaynak/stack/buff temel
altyapısı bulunması bu özel mekaniklerin tamamlandığı anlamına gelmez.

## Kabul senaryoları

- Her spec'te `/rb → Auras`: doğru grup, diğer spec/personal gruplara dokunmama.
- Import iptali, yeniden import denemesi, export/reload; parent/child bağları.
- Her talenti değiştir: ilgili takip kapanmalı/açılmalı; eski talent uyarısı kalmamalı.
- WW: TP → başarısız TP → Roll → BK → FoF; clone/tick geçmişi değiştirmemeli.
  TP → TP tekrar uyarısı; Hit Combo gerçek stackiyle karşılaştır.
  Channel başlangıcı/kesilmesi ve ToD/FSK dahil her adayın eligibility'sini doğrula.
- Frost: 0–6 rune, yenilenme/hazır rengi, Rime/KM tüketimi, hedef değişimi/ölümü,
  ikinci DK'nin Frost Fever'ı, Breath aç/kapat/RP tükenmesi, Obliteration/HRW değişimi.
- Test edilen simülasyonlar `tools/test_auras.py` içinde; gerçek WA import coroutine,
  Rune prototype ve CLEU forwarding kodu mock client/UI ile yürütülür. Canlı kabul değildir.

Kurulum: güncel addon dosyaları → `/reload` → ilgili spec'te `/rb → Auras` →
**Open WA import**. WW paketi bir custom trigger içerir; WA'nın kod inceleme/izin
adımını kullanıcı değerlendirir. Tek seferlik güncelleme düğmesi yoktur.
Mevcut aynı spec paketini yenilemek için gerekirse export al, yalnız ilgili Rebound
grubu ve çocuklarını `/wa` üzerinden sil, yeniden import et. Diğer grupları silme.
