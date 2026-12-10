# Mekanik test modeli ve mevcut eksikler

8 Aralık 2026 · Bridge 0.27.0 + geliştirme · **Canlı temel ölçüm ve schema2 stat bağlamı var; kapsamın tamamı doğrulanmış değil.**

## 0.27.0 uygulama sınırı

`/rb → Practice`: tek Start/Stop, son beş kayıt ve Copy report. Yeni
MechanicTests.lua sınırlı olay kaydı (4000 olay / 5 dakika), gear/talent/haste
bağlamı, cast iptali, buff ve kaynak olayları, yarım kayıt kurtarma içerir.
Details v7.3.5.5572/core130 yerel kaynağındaki API ve veri alanları incelendi;
başlangıç/bitiş segment/spell özeti okunur. **Tam test aralığıyla eşleşen Details
hasar toplamı değildir**, bunun otomatik karşılaştırması henüz yapılmaz.

Backdraft tetiklenme/tüketim korelasyonu ve gözlenen cast aralıkları raporlanır.
En az üç tetik/tüketim ve üçer bufflı/buffsız başarılı cast sonrası yalnız
"Trigger and consumption observed" durumu verilir. Üç örnek, yüzde etkisi veya
proc oranı için istatistiksel kabul eşiği değildir. Kaynakta %0 placeholder
bulunduğundan sayısal indirim doğrulanmış sayılmaz. Aura117828 gerçek istemci combat logunda doğrulandı; olay eksikliği otomatik server bug sonucu üretmez.

Artifact trait ayrıntıları ve eşleştirilmiş A/B istatistikleri henüz yok. Schema2
dinamik player buff/target debuff ve stat durumlarını, cast/damage olaylarına
bağlayan sınırlı kayıt ekler. ELT temel buff ve hasar kaydı var; %10 istatistiksel
doğrulaması, Eradication/Soul Conduit ve tam legendary matrisi açık.
JSON export GUID'leri anonimleştirir; oyuncu/realm adı kaydedilmez. Sayısal tablo
anahtarları JSON nesne anahtarlarıdır; format REBOUND_TEST/schema2; eski schema1 kayıtları okunmaya devam eder. Export bir
import veya çalıştırılabilir Lua metni değildir.

Replay, sınır/reload, sahiplik, cast iptali/haste, Details salt-okuma ve UI açılış
testleri mock ortamda geçti. İki canlı VM denemesi yapıldı; Backdraft temel cast/tüketim ve bazı stat etkileri
gözlendi. Genel sunucu doğruluğu kabulü verilmez.

## Mevcut durum ve öncelik

| Öncelik | Eksik | Kanıt / tamamlanma ölçütü |
| --- | --- | --- |
| P0 | Güncel akışların canlı kabulü | Utility macro oluşturma/Bar6, set/spec geçişi, restart/restore, combat F8 ve input feedback mock testli; gerçek istemci matrisi tamamlanmadı. Kullanıcının oyunu öne getirmeme kısıtı sürüyor. |
| P0 | Belgelerde eski durum | STATUS/ROADMAP kayıtlı set editörü ve Utility macro yazımını hâlâ eksik sayıyordu; 0.25–0.26 kaynakta uygulanmış. Canlı kabul ile uygulama kapsamı ayrı tutulmalı. |
| P1 | Oyun içi practice ve ölçüm kaydı | 0.27.0 Backdraft recorder eklendi. Tuş hız/doğruluk alıştırması hâlâ yalnız webde. Klavyenin yanması başarılı cast kanıtı değil. |
| P1 | Mekanik doğrulama | İlk gözlem paketi var; hasar/kaynak yüzdesi ve legendary/set bonusu deneyleri henüz yok. |
| P1 | Taşınabilir tam plan profili | Named-set import var; tüm kilit/hariç/tercih verisini başka makineye taşıyan addon profil akışı eksik. SavedVariables veya web JSON ile aynı şey değil. |
| P2 | Addon editörünün web farkları | TR/EN fiziksel etiket seçimi, native Fixed/Compact seçimi ve tam bar-slot önizlemesi; key-bound/replacement macro yazımı; çantadan item seçimi ve ortak Utility profili açık. |
| P2 | Karakter bağlamı | Pet tercihi manuel. CharacterSync login/logout snapshot'ı test sırasında gear/stat/aura değişimlerini kaydetmiyor; ölçüm için yetersiz. |
| P2 | Eski Clear dışlamaları | Eski included=false, açık kullanıcı dışlamasından ayırt edilemiyor; otomatik toplu açma yapılmadı. Yeni Clear düzeltildi. |

Bu bir kod/kapsam incelemesidir; bütün kod tabanının hatasızlığı veya yeni canlı test sonucu değildir.

## Amaç

Oyuncu gerçek spelleri kullanırken üç ayrı şeyi karşılaştırmak:

1. İstemcinin söylediği: tooltip, spell/item ID ve seçili talent/gear.
2. Sürümü belirtilmiş beklenen davranış: 7.3.5 referansı ve belgelenmiş sunucu değişikliği.
3. Gözlenen: zaman damgalı cast, aura, damage, resource, cooldown ve charge olayları.

Tooltip tek başına sunucu uygulamasının doğruluğunu kanıtlamaz. Kaynaklar çelişiyorsa
beklenen yüzdeyi tahmin etmek yerine kural `reference-unverified` kalır. Tauri site
sayfaları bu incelemede web aracıyla açılamadı; yerel katalog bir başlangıçtır,
sunucunun doğru çalıştığının kanıtı değildir.

## Details'ın rolü

[Details API](https://github.com/Tercioo/Details-Damage-Meter/blob/master/API.txt)
combat segmentleri, aktörler ve spell bazlı özetlere erişim sağlar. Rebound ölçüm
oturumunu yönetir ve kendi ham olay izini tutar; Details isteğe bağlı karşılaştırma
kaynağıdır. İkisi aynı istemci combat log'una dayanır; aynı toplamı vermeleri
bağımsız sunucu doğrulaması değildir. Toplam DPS bir talent/legendary testinin
tek kabul ölçütü olamaz.

Kullanıcı Details'ı kurdu; yerel paket **v7.3.5.5572/core130, Interface70300**.
API kaynakta incelendi, canlı adapter sürüm okuması doğrulandı; oturum toplamı eşleştirmesi hâlâ gerekli;
güncel retail API belgesi 7.3.5 uyumluluk garantisi değildir. Oturum eşleştirme
oyuncu GUID, başlangıç/bitiş zamanı ve hedefler üzerinden yapılmalı; Details'ın
"son segment" indeksi tek başına kimlik değildir. Kişisel Details segmentleri
resetlenmeyecek, test sonucu mevcut verileri silmeyecek.

## Ortak kayıt altyapısı

- 7.3.5 event şekillerini gözleyerek bir adaptör: combat log, UNIT_SPELLCAST,
  UNIT_AURA, UNIT_POWER_FREQUENT, cooldown/charge sorguları. Retail event imzaları
  doğrudan kopyalanmayacak. Cast GUID varsa olaylarla ilişkilendirilecek.
- Metadata: build, realm etiketi, spec, level, talentler, item link/bonus IDs,
  artifact/trait bilgisi erişilebildiği kadar, set bonusları, pet, statlar, bufflar,
  hedef GUID/tür/level, latency ve addon sürümleri. Eksik alan açıkça bilinmiyor.
- Her oturumda yalnız ilgili oyuncu/pet ve hedeflerin olayları. Zaman/olay sayısı
  sınırı, taşma/dropped-event sayacı; eksik kayıtta olumlu sonuç üretmeme.
- Raw ve normalize shard değerlerini birlikte saklama; fragment birimini istemci
  API'sinde kalibre etme. Kaynak tavanında gizlenen kazanç ve aynı anda başka
  üretici/tüketici varsa attribution belirsizliği belirtme.
- Cast başlangıcı, başarı, iptal/interrupt ve hasar isabeti ayrı olaylar. Buff
  uygulandı sonucu, bonus hasarın doğru olduğu sonucu ile birleştirilmeyecek.
- Test sırasında gear/talent/stat/hedef değişirse örneği kirlenmiş işaretleme;
  seçili teste göre durdurma veya ayrı alt oturum. Reload/reconnect yarım oturumu
  tamamlanmış saymama. SavedVariables ve kopyalanabilir dışa aktarım; otomatik upload yok.

## Destruction başlangıç paketi

Sayısal beklentiler istemci/referans doğrulaması sonrası kurala eklenecek.

| Sıra | Deney | Ölçülecek | Önemli kontrol |
| --- | --- | --- | --- |
| 1 | Temel kalibrasyon | Incinerate/Conflagrate/Chaos Bolt cast, hasar ve shard değişimi; Immolate tick'leri | Tek hedef; pet/diğer proc etkileri kayıtlı; cap, crit, mastery ve uçuş süresi ayrı |
| 2 | Backdraft | Conflagrate sonrası buff/stack; uygun cast ile tüketim; cast süresi | Haste sabit; iptal edilen cast ve başarı ayrı; yalnız buff varlığını PASS sayma |
| 3 | Empowered Life Tap | Life Tap sonrası buff, süre ve aynı spell için bonus dağılımı | Buff açık/kapalı eşleşmiş bloklar; diğer buff ve hedef değişmesin |
| 4 | Eradication | Chaos Bolt isabetinden sonra kendi hedefinde debuff ve etkisi | Cast success ile isabet anını karıştırma; ikinci hedef kontrolü |
| 5 | Soul Conduit | Uygun shard harcamaları ve geri ödemeler | Cap/diğer kaynak proc'ları ayrılabiliyorsa oran testi; aksi halde yetersiz veri |
| 6 | Feretory of Souls | Uygun tetikleyiciler ve ek kaynak olayları | Item sahipliği/tooltip/kural doğrulansın; Soul Conduit ve normal shard üretimi ayrıştırılsın |
| 7 | Lessons of Space-Time | Rift etkin penceresi, buff ve hasar ilişkisi | Artifact/Rift yoksa test uygun değil; guardian olaylarından süre uydurma |
| Sonra | Havoc, Roaring Blaze, Channel Demonfire, kalan talent/legendary/set etkileşimleri | Çok hedef, tick, refresh/snapshot ve kombinasyon deneyleri | İlk pakette toplu "Destro doğrulandı" sonucu verilmez |

Legendary adları ve genel mekanikler için
[Legion legendary envanteri](https://www.wowhead.com/guide/a-guide-to-legion-legendaries-4149)
başlangıç kaynağıdır; bu sayfanın oranlarını sunucuya doğrudan sabitlemeyiz.
Feretory için tarihsel sayfalarda farklı oranlar vardır; sürüm eşleştirmesi gerekir.

## Deney ve karar modeli

Destruction iyi başlangıçtır, fakat hasar deneyleri otomatik olarak kolay değildir:
[Legion Chaotic Energies](https://www.wowhead.com/forever/news/all-the-class-and-artifact-trait-changes-in-patch-7-2-5-263129)
değişken hasar içerir. Tek vuruş veya iki kısa DPS denemesiyle yüzde farkı çıkarılmaz.

Önce aura/tetiklenme, sonra kaynak/tüketim, en son hasar/olasılık testleri.
Sabit hedef, aynı spell ve sabit statlarla A/B blokları tekrarlanır. Eşya çıkarıp
takmak statları da değiştirdiğinden ham hasar farkı doğrudan legendary etkisi
sayılamaz. Crit/noncrit, mastery dağılımı, pet, trinket, artifact ve hedef
debuffları ayrı kontrol edilir. Kontrol edilemeyen etki sonuçta listelenir.

Proc testinde payda "uygun fırsatlar", pay "güvenilir biçimde gözlenen proc"dur.
Bernoulli kuralı uygunsa Wilson aralığı; RPPM/ICD varsa ona uygun model gerekir.
Sabit 20/100 cast her deney için yeterli değildir. Gerekli tolerans ve örnek sayısı
deneyden önce belirlenir; istatistiksel PASS için referansın seçilen eşdeğerlik
sınırları içinde kanıt gerekir, yalnız anlamlı fark bulunmaması yeterli değildir.
Çoklu deneyler ve tekrarlar raporlanır; güzel görünen tek deneme seçilmez.

Sonuçlar: **Uyumlu (ölçülen koşullarda)** / **Şüpheli sapma** /
**Yetersiz veri** / **Uygun değil**. Bug adayı için tekrarlanabilir protokol ve
kanıt gerekir; sonuç, sebebin kesinlikle server bug'ı olduğunu varsaymaz.
Rapor: beklenen, gözlenen, geçerli/geçersiz örnek sayısı, belirsizlik, koşullar,
ham olay referansları ve Details karşılaştırması. Export oyuncu/realm isimlerini
isteğe bağlı anonimleştirir; doğrudan sunucuya rapor göndermez.

## Sade kullanıcı akışı ve uygulama sırası

Tek Practice alanında **Key practice / Mechanic test** seçimi. Test seçilince
mevcut talent/gear otomatik okunur, eksik koşul açıklanır. Tek Start/Stop kontrolü;
ekran sadece yapılacak sıradaki adımı, ilerlemeyi ve sonucu gösterir. Her talent
ve legendary için ana menüye ayrı buton eklenmez. Kullanıcı spelleri kendisi
kullanır; otomatik rotation/cast veya talent/gear değişimi yapılmaz.

1. Kayıt/metadata/oturum formatı ve kayıtlı olaylardan yeniden analiz testleri.
2. Backdraft, Empowered Life Tap, Eradication için yönlendirilmiş ilk deneyler.
3. Soul Conduit ve kullanıcının sahip olduğu bir legendary; sürüme uygun Details adaptörü.
4. Paylaşılabilir rapor, kalıcı geçmiş, sonra kalan Destruction ve başka spec'ler.

İlk kayıt altyapısı ve Backdraft gözlem paketi uygulandı; diğer adımlar açık.
Details hostta kullanıcı, VM’de ajan tarafından kuruldu. Kullanıcının açık yetkisiyle ajan VM’ye arka plan tuş girdileri göndererek iki canlı kayıt aldı; addon kendisi otomatik cast yapmaz.


## 8 Aralık uygulama ve kanıt matrisi

Ayrıntılı güncel sonuçlar: [stat/cast canlı raporu](DESTRUCTION_STAT_TRIAL_2026-12-08.tr.md).

| Test | Durum | Sonraki kanıt |
|---|---|---|
| Backdraft, Incinerate iki stack | Canlı gözlendi | Daha fazla tekrar, cancel/refresh sınırları |
| Backdraft, Chaos Bolt iki stack | Canlı gözlendi | Kaynak/GCD/refresh karşılaştırması |
| Planlanan cast süresi / haste | İstemci %30 ile uyumlu | Sunucu başarı zamanları ve gecikme modeli |
| Nightwell Arcanum | +3000 rating ve geri dönüş gözlendi | Kaynak item eşlemesi, RPPM/ICD uzun kayıt |
| Chrono Shard Acceleration | Tam item linkinden ilvl860; SimC6573,85 / canlı6574 rating uyumlu | Proc oranı, ICD, set hareket bonusu |
| Sephuz pasif haste | Stat dönüşümü %2 çarpanla uyumlu | Kontrollü çıkar/tak ve aktif tetik/ICD |
| Empowered Life Tap | Ek22 isabet; koşul eşleştirmeli A/B analizi | Küçük eşleşmiş örnekler yetersiz; mastery/crit kontrollü daha uzun A/B |
| Immolate | İki18s uygulama; 17tick/19fragment; erken refresh23,4s SimC ile uyumlu | Geç refresh, kısmi tick oranı, kritik fragment olasılığı ve haste aralığı |
| Eradication / Soul Conduit | Geçici seçimle7sdebuff ve10shard harcamada2iade görüldü | Hasar A/B ve yeterli proc örneği |
| Artifact / set / diğer legendary | Eksik bağlam veya item yok | Trait export, sahiplik/bonus eşleme |
| Tam DPS eşdeğerliği | Henüz karşılaştırılabilir değil | Tam karakter, APL, buff/target/süre eşleme |

Yerel SimC: C:\Simulationcraft(x64)\735-02, build25901. İstemci build26972.
Kayıtlı simc_gui.simc T19 örnek profili; kullanıcının son kullandığı profil olduğu
varsayılmaz. Onun sonucundan canlı karakter için bug çıkarımı yapılmaz.
