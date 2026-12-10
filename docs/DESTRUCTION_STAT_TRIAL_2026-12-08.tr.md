# Destruction stat ve cast denemesi — 8 Aralık 2026

İkinci canlı VM kaydı: 155.221 saniye, 802 olay, 44 farklı ölçüm durumu;
normal durdurma, context/overflow hata bayrağı yok. Kullanıcı eğitim kuklasını
ve ajan girdilerini yetkilendirdi. Talent/gear/bind değiştirilmedi.

## Doğrudan ölçülenler

| Durum | Haste rating | Toplam spell haste |
|---|---:|---:|
| Bu iki proc yok | 6854 | %20.6429 |
| Nightwell Arcanum (224147) | 9854 | %28.8029 |
| Nightwell + Acceleration (214128) | 16428 | %46.6842 |

Nightwell +3000, Acceleration +6574 rating farkı verdi; proc bitişlerinde geri
dönüş gözlendi. Bu tabloda yalnız temporal ilişki var; sim ile item ölçeklemesi
sertifikalanmış değil. Intellect ve fire spell power bu durumlarda 36654 kaldı.

SimC 735-02/build25901 yerel binary ile üç ayrı sabit-rating aktörü çalıştırıldı:
6854 -> %18.28, 9854 -> %26.28, 16428 -> %43.81 (yuvarlanmış). Kullanıcının
taktığı Sephuz için aynı binary'nin spell208051 sorgusu pasif %2 haste gösterir.
Canlı değerler bu dönüşüme çarpan olarak %2 eklendiğinde uyumlu. Bu test sadece
rating dönüşümüdür; 5 saniye/1 iteration fixture DPS kıyası için kullanılmaz.

Backdraft iki Incinerate ve iki Chaos Bolt için ayrı 2->1->0 tüketildi.
UnitCastingInfo'nun planladığı cast süreleri, o anki haste'e göre normalize
edildiğinde Incinerate %30.056, Chaos Bolt %30.023 kısalma gösterir. Milisaniye
çözünürlüğü ve küçük örnek sayısı nedeniyle bunlar yaklaşık %30 istemci uyumudur;
sunucunun bütün damage/GCD hesaplarının doğruluğu anlamına gelmez.

8 Incinerate isabeti (2 crit), 3 Chaos Bolt isabeti (3 crit), 2 Conflagrate,
1 Immolate direkt isabeti ve 8 tick kaydedildi. Life Tap'in kendi oyuncusuna
verdiği hasar hedef hasarı/DPS örneklerinden ayrıldı.

Empowered Life Tap235156 aktifken spell power/intellect değişmedi. SimC'nin
spell sorgusunda bu etki +%10 damage multiplier'dır, intellect/stat bonusu değildir.
Statın değişmemesi bu nedenle bug kanıtı değildir. Az sayıdaki damage örneğiyle
mastery RNG ve crit etkisi ayrılmadan %10 çarpan için hüküm verilmez.

## Kayıt altyapısı değişikliği

Schema2: player statları (intellect, spell power, crit, haste, mastery ve mevcut
rating API değerleri), 40'a kadar player buff/target debuff, deduplicate edilmiş
512 durum sınırı, cast/damage olaylarında durum indeksi. Cast event aralığının
yanında planlanan UnitCastingInfo süresi, delayed işareti; absorb/resist/overkill
alanları. Item stat tablosu mevcutsa metadata'da tutulur. API erişilemezse bilinmiyor.

tools/analyze_mechanic_recording.py yerel kaydı sınırlı, boş Lua ortamında okuyup
kimliksiz analiz JSON'u üretir. Kendine/diğer hedefe hasarı ayırır. Tam sim veya
server bug kararı vermez. Stat/buff event sıralaması gecikebileceği için tek bir
anlık fotoğraf otomatik nedensellik kanıtı değildir.

## Açık olanlar

- Chrono Shard proc oranı ve ICD; ilvl860 miktar karşılaştırması aşağıda tamamlandı.
- Sephuz aktif tetikleyici, pasif çıkar/tak testi ve etkileşimleri.
- ELT hasar çarpanı A/B; Immolate tick/refresh/shard uç durumları.
- Artifact trait/rank ve tam karakter exportu; diğer talent profilleri.
- Eşlenmiş SimC karakteri, APL, hedef seviyesi, consumable ve süre senaryosu.

Mevcut simc_gui.simc T19 örnek karakteridir; +3 hedef, Bloodlust ve tüketilebilir
buff varsayımları içerir. Mevcut canlı karakter/110 hedefle doğrudan kıyaslanmaz.
Bu incelemede doğrulanmış bir server bug'ı henüz bulunmadı; bütün talent/itemler
geçti denmiyor. Ham kişisel kayıtlar ignored build/vm-access altında tutuluyor.

## Üçüncü canlı kayıt ve item ölçeklemesi

8 Aralık ek ölçüm: 53,122 saniye, 518 olay, 16 durum, `issues={}`.
Tam item bağlantısıyla GetDetailedItemLevelInfo Chrono Shard için 860 döndürdü.
Yerel SimC 735-02, Local item DB, `id=137419,ilevel=860` ile debug çıktısı:
`stat=Haste amount=6573.85 duration=10 rppm=1`.
Canlı +6574 ile yuvarlama düzeyinde uyumlu. Bu sadece proc miktarı kontrolüdür;
15 saniye/1 iteration sim fixture bir DPS veya RPPM doğrulaması değildir.
Neck slotunda mevcut Strand of the Stars da fixture'a eklendi. Ham fixture/log
build/vm-access/simc-reference/chrono-860.* altında git dışındadır.

Life Tap öncesi 4 ve sonrası 4 Incinerate isabeti kaydedildi. Öncesindeki iki
kritik, değişen haste procları ve farklı aura koşulları ayrı tutuldu. Sonrasındaki
4 noncrit ortalama185451 hasar verdi; öncesindeki noncrit örnekleri168280 ve160630
farklı aura gruplarında. Bunlardan yüzde10 etkisi doğrulanmış sonucu çıkarılmaz.
Yeni analyzer damageConditions ile kritik/normal, aura stackleri, target debuff,
stat, absorb/direnç/block ve overkill koşullarını ayırır. Bu hit anı koşuludur;
cast anı snapshot varsayımı yapmaz. Çok daha fazla eş koşullu örnek gerekir.

Item seviyesi API yoksa bilinmiyor olarak kalır. Irk tokeni de kayda eklendi.
Module VM'ye yedekli kuruldu, reload ile yüklenip bu canlı kayıtta doğrulandı.
Test sonunda kayıt durduruldu ve reload ile diske yazıldı. Host odağı değişmedi.
Synthetic mekanik/UI zinciri ve yeni analyzer regresyon testleri geçti;
bunlar canlı oyun kabul testlerinin yerine geçmez. Git'e gönderilmedi.
