# Rebound durum raporu

17 Aralık 2026 · **Bridge 0.59.3 / lokal Flutter web** · Legion 7.3.5 build26972 · PvE.

Rebound profilinde grup çerçeveleri ortak bir düzen kullanır. Varsayılan opaklık
%90. ElvUI menzil solukluğu ve otomatik instance filtresi kapalıdır.
İki kaynak profille ve dört mantıksal ekran boyutuyla Lua testleri geçti.

Parti takibi Dark Pact ve Anti-Magic Shell dahil 94 büyü kimliğini kapsıyor.
SimC 735-02 ile 92 temel süre eşleşti. 119910 ve 171140 doğrulanamadı.
Gerçek parti ve raid içinde görünüm, talent değişimi ve sunucu süreleri henüz test edilmedi.

**Mounts / Utility** seçilen eylemi doğrudan Bar 6'daki seçili boş ve
tuşsuz düğmeye yerleştirir. Standart kompakt ElvUI
Rebound düzeninde Bar 1 en üst sıraya geçer. Canlı kontrol bekliyor.
Bu belge güncel durumu özetler; tarihli kanıtlar [deneme günlüğündedir](LOCAL_TRIAL.tr.md).
Kullanıcı yeni denemelerden geri bildirim verdikçe düzeltme yapılacak. Canlı testler
kendiliğinden başlatılmaz; yayınlama yapılmadı.

Hunter WA v13 için ilgili grubun yeniden aktarılması gerekir. Focus ve savaş
ikonları ile son savaş örneğinin canlı doğrulaması bekliyor.

## Boss mods

`/rb test` sesli HUD önizlemesini başlatır. Destruction sonuçları
`/rb test results` komutuna taşındı. Gerçek oyun içi ses ve yerleşim kontrolü bekliyor.

DBM olmadan otomatik gözlem, Il'gynoth için seçili ilk sayaçlar ve diğer boss
birimlerinde tutarlı cast aralıkları eklendi. İlk ekran kişisel gözlem kaydıdır.

DBM sayaç verisini okuyan modül, kişisel barlar, test görünümü, son 250 eşleşme
ve geri alınan süre düzeltmeleri eklendi. Il'gynoth özel eşleştirmeleri ve genel
cast desteği Lua testlerinden geçti. Gerçek hatalı mekanik ve süre henüz bilinmiyor.

## Grup araçları

`/rb move` ile boss sayaçları ve zindan önerileri taşınabilir.
Altı modülün boyutu ve görünürlüğü karakter ve spec başına kaydolur.
Parti ve raid CD/debuff ikonları çerçevelere bağlı kalır. Düzenleyicide
Player, Target, Party, Raid ve Raid 40 için konum, genişlik, yükseklik ve opaklık ayrı ayrı
ElvUI Rebound profiline kaydedilir. Hedef yokken örnek çerçeve kullanılır.
Pet yazıları çerçeve yüksekliği ve oyuncu yazı boyutuna göre ölçeklenir.

Boss mods ekranında ve `/rb test pt`, `/rb test raid`, `/rb test raid40`
komutlarında 5, 20 ve 40 kişilik temsili önizlemeler var.

Oyuncu ve hedef çerçevelerinde sınıf ikonu veya NPC seviyesi için iç alan
ayrıldı. Can rengine göre parlaklık azaltılır. Parti CD ikonları solda,
debuff'lar sağda. Standart parti konumu merkeze yaklaştı. Raid 40 dört
sütunda onar kişi gösterir.

Kompakt PvE görünümünde boss sayaçları merkezin sağında, cast kartları
karakterin üstünde. Standart aksiyon satırları, oyuncu ve hedef çerçeveleri
küçültüldü. Canlı yerleşim henüz doğrulanmadı.

Tüm zindan zorluklarında iki eşzamanlı özel uyarı, cast ve channel takibi, 267 MDT
NPC kimliği, 35 öncelikli cast, 4 konum uyarısı ve beceriye özgü kontrol geçmişi
eklendi. Tam zindan kapsamı ve canlı doğrulama bekliyor.

0.37.1 solo oyuncu ve hedef görünümünü de günceller. Group tools ekranında
gerçek grup olmadan örnek parti sayaçlarına bakılabilir.

Rebound ElvUI profilinde sınıf renkli can barları, rol bazlı debuff ve healing
göstergeleri, parti CD sütunları, raid özeti ve yerel dungeon raporu eklendi.
ExRT bağımsızdır. Uzaktaki karakterlerin süreleri tahminidir. Canlı grup,
raid ve M+ denemeleri bekliyor. [Kullanım ve semboller](USER_GUIDE.tr.md).

## Ana akış — 14 Aralık

Start fresh → Apply reset ile bar kısayollarını temizleyip eksikleri ekleyebilir,
Undo reset ile geri alabilirsin. Hareket tuşları ve mevcut düğme konumları korunur.
Düz 1–0, - ve = atamaları korunur, boş olanlar ana bara bağlanır.

`/rb`: Add missing → Apply additions → Bind on bars (gerçek ElvUI /kb).
Klavye artık canlı atamaların salt okunur görünümü; özel yakalama ana akışta yok.
Tuşsuz speller de barlarda ve snapshot'ta bulunur. Utility/meslek/mount yanlarda;
ana bar normal oyunda da görünür. Kapasite hataları uygulama öncesinde bildirilir.
Canlı etkileşim ve görsel kabul henüz yapılmadı. Ayrıntı: [kılavuz](USER_GUIDE.tr.md).

## Generate denetimi — 10 Aralık

Seçili aktif talentler ve eski kayıt dışlamaları 36 spec için ortak kuraldan
kontrol edildi. 1512 katalog senaryosu / 792 aktif talent eylemi kontrolü geçti.
Otomatik atamaların Save/Load sonrasında elle atanmış sayılması da düzeltildi.
Yeni bilinçli dışlamalar, kilitler ve Utility yerleşimleri korunur.
[Denetim kapsamı ve sınırları](GENERATION_AUDIT.tr.md). Canlı kabul bekliyor.

## Destruction canlı test sonucu — 8 Aralık

Artifact/relic envanteri ve fullgear stat eşleştirmesi, Lord of Flames600s ICD,
Dimension Ripper erkencharge ve CDF yarım splash kontrol edildi. Rain of Fire
6/5tick (referans8), Roaring Blaze ikinci artış ve Rift guardian +%15 farkları
açık; spec tam kabul almadı, Affliction'a geçilmedi. Proc oranları kısa örnekle
kesinleştirilmedi. Orijinal talent/pet durumu geri yüklendi ve kayıttan doğrulandı.
[Kanıtlar ve kalan koşullar](DESTRUCTION_COEFFICIENT_TRIAL_2026-12-08.tr.md).

## Uygulanan özellikler

| Alan | Mevcut durum | Sınır |
| --- | --- | --- |
| Oyun içi kontrol merkezi | `/rb`: Add missing → Apply additions, gerçek ElvUI /kb, Save layout, Coverage, WA/ExRT/Details/DBM erişimi; ortak talent slotları | Numara klavyesi ana menüden kaldırıldı. Canlı Destro kontrolü ve sınırları LOCAL_TRIAL içinde; diğer spec canlı geçişleri açık |
| Web editörü | İngilizce arayüz; TR/EN Q, drag/drop, menü ve hover capture; hareket tuşu düzenleme, kilit, hariç tuş, reset | Browser/OS kısayolları girişleri yakalayabilir |
| Öneriler | Tüm spec'lerde ortak Normal → Shift → Alt → Ctrl havuzu; talent/pet/macro/ortak rol kuralları | Ortak rol ve mouse tercihleri açık istisnadır; kişisel erişim ölçümü ve rotasyon simülasyonu yok |
| Profil | Spec/mod taslakları, JSON indir/yükle, kilitlerin Generate ile korunması | Bir spec/mod için tek tarayıcı taslağı; bulut ve history yok |
| Katalog | 12 sınıf / 36 spec, talent aksiyonları; Character spells ile ırk/meslek/mevcut pet ekleme | Derin mekanik/cast doğrulaması tamamlanmış değil; snapshot canlı senkronizasyon değil |
| Import ve makrolar | Import string, önizleme, makro oluşturma, native yerleşim, mouseover rez | Macro kapasitesi ve oyun kısıtları geçerli; preview cast kanıtı değil |
| Raid/M+ setleri | Aynı spec için en fazla10 ad; talent/macro/binding Apply ve önceki sete dönüş | Gear değiştirme yok; gerçek farklı-talent/spec geçiş kabulü açık |
| Geri yükleme | Son import/ilk native yedekleri, spec/binding-set izolasyonu ve retry | Oluşturulan makrolar silinmez; tam restart/restore canlı matrisi açık |
| Learning UI / ElvUI | Preview → Apply, Fixed/Compact, key label, F8, ayrı Bar6; party/raid solda, castbarlar unit frame'de | Güncel bütün geometrinin combat/canlı kabulü yok |
| Kaynak çakışması | Rebound WA class resource varsa ElvUI classbar gizlenir, yoksa geri gelir | Kişisel WA ve keyfi load koşulları otomatik tanınmaz |
| Utility | Oyun içi mount seçimi, Smart mount, özel macro/equipment şablonları, 12 düğmeli Bar 6, doğrudan yerleştirme ve V5 import | Çantadan item seçici ve ortak Utility profili yok; gerçek mount/Bar6 kabulü açık |
| Practice | Webde hız/doğruluk; addonda Destruction cast/stat/kaynak/pet/çokhedef kaydı, son5 sonuç ve anonim JSON export | Kukla reseti ayrıştırıldı; Havoc kopyası, mana iadesi, charge sınırları ve çokhedef kontrolleri yapıldı. Tam hasar/proc/trait doğrulaması açık. [Güncel kapsam](DESTRUCTION_COVERAGE.tr.md) |
| WeakAuras | 36 spec / 1021 takip tanımı, sabit yerleşim, mekanik ve CD ayrımı, native import | Her tanım aynı anda görünmez. Canlı kabul bekliyor. |
| Dağıtım | Lokal web ve addon ZIP; git üzerinden ortak çalışma | Public hosting, hesap, cloud sync ve CI yok |

## WeakAuras kapsamı

1021 tanımdan 153 etki ve CD çifti birleştirilerek 868 gösterge üretilir.
32px mekanik ikonları ve bağımsız 24px cooldownlar ayrı satırlarda. Hunter v13 savaşta
hazır ve bekleyen becerileri gösterir. Diğer paketlerde 45 saniye filtresi sürer.
Tüm paketlerde yerleşim için custom Lua, WW'de ayrıca başarılı saldırı
takibi vardır. 28spec'e35 native aura eklendi; pet/grup alıcısı hataları düzeltildi.

756 talent içinde **83 mekanik+CD, 78 mekanik, 154 yalnız CD, 441 inceleme bekliyor**.
441 eksik aura sayısı değildir; pasifler ve özel etkileşimler de bu kategoridedir.
[Spec bazlı açık mekanikler](WEAKAURAS_ALL_SPECS.tr.md) ve [makine raporu](aura-coverage.json)
günceldir. Kesin absorb, guardian census/süre, multi-target/snapshot, bazı stack
mekanikleri ve legendary/set katmanı açık. Kaynakta ID bulunması canlı kanıt değildir.
Mevcut kişisel gruplar otomatik güncellenmez; ilgili eski Rebound grubu kaldırılıp
Auras menüsünden yeniden import edilir.

## Doğrulama

- Son WA kontrolleri: 36spec/868tracker,756talent, unit/caster, talent gates,
  dolu/seyrek/boş layout ve gerçek kurulu WA import/grow kodu mock ortamda geçti.
- Önceki kapsamlı web denetiminde99 Flutter testi/analyze geçti. Son Generate değişikliğinde37 model/öneri testi,4536 hareket/talent/mouse senaryosu ve900 Lua–Dart eşleşmesi geçti. Bunlar tüm talent kombinasyonları veya DPS optimumu kanıtı değil.
- 0.26.4 web build başarılı; 0.26.5 addon/ZIP hash kontrolü ve Clear/input feedback içeren mock test zinciri geçti. Bu rapor incelemesinde testler yeniden çalıştırılmadı.
- Gerçek oyun: önceki Destruction import/restore ve Healthstone kullanımı gözlendi;
  4Aralık party/raid moverlarının öğrenme barlarından ayrıldığı doğrulandı.
  Yeni0.23.0 WA ve castbar/resource davranışları canlı kabul almış sayılmaz.

## Öncelikli kalanlar

1. Kullanıcı denemeleri: WA import/ölçek/okunabilirlik, talent geçişi, pet ve hedef
   değişimi; resource/castbar çakışması, doğru eksiklik bildirimi ve sessiz hazırlık.
2. Farklı talentli M+ → Raid → M+, spec A → B → A, restart/restore ve binding-set
   izolasyonu; combat F8, gerçek mouseover rez/pet/flyout/item/form/vehicle testleri.
3. Spec'e özel açık WA mekanikleri; guardian/absorbs/stack/gear için gerçek veri
   gelmeden tahmini sayaç veya otomatik rotasyon önerisi eklememe.
4. Şüpheli kaynak varyantları: Affliction232670, Assassination1752/196819,
   Discipline2061, Arcane66; gerçek kitap/replacement kanıtı bekler.
5. Sonraki ürün işleri: undo/history, kişisel ergonomi, kalıcı practice, PvP,
   opsiyonel hosting/cloud ve CI. Kullanıcının onayı olmadan yayınlama yok.

## 0.25.0 set ve Utility teslimi

Ayrı Raid/M+ taslakları, kayıtlı set Edit/Save/Save as, son applied Rebound kaydı
ve previous draft dönüşü var.12slot Utility spell/Mage menüsü editörü key'leri
ayırır, Generate atlaması ve Utility-only set desteklidir. Opaque macro metinleri
korunur; macro yazımı ve binek Utility 0.26 ile eklendi. Mock round-trip/migration/
UI kontrolleri PASS; bu akışların canlı kabulü açık.

## 0.26.0 binek/macro

Rebound Mounts sağ tık→rol→Utility slot; koşullu Smart mount; macro draft ve
belt/cloak/trinket şablonları. Named-set V5 Utility macro taşıması; eski sürümler
korunur. Kişisel macro çakışması durdurulur, tekrar seçim aynı macroya gider.
Mock Apply/native Bar6/repeat/restore PASS; gerçek mount kullanım kabulü açık.

7 Aralık güncel eksik listesi ve Destruction talent/legendary deney önerisi:
[Mekanik test modeli](MECHANIC_TEST_PLAN.tr.md). 0.27.0 ilk Backdraft gözlem paketi
ve Details segment bağlamı uygulandı. Replay/UI testleri mock ortamda geçti;
WA tracker kapsamı veya gözlem sonucu tam mekanik doğrulama olarak sunulmayacak.


## 0.28.0 — talent yuvaları ve görev bazlı ElvUI (10 Aralık)

- Ortak ActionSlots katmanı 36 spec kataloğundaki aktif talent alternatiflerinden
  koşullu makro üretir. Seçili talent değişince aynı tuş/bar düğmesi yeni beceriyi
  kullanır; pasif seçim cast yapmaz ve rezerve tuş başka beceriye dağıtılmaz.
- Bir talent birden fazla eylem veriyorsa yalnız tanımlı ana eylem paylaşılır;
  ek pet/yardımcı eylemler ayrı kalır. Belirsiz replacement ilişkileri birleştirilmez.
  Farklı tuşlara bilerek atanmış alternatifler korunur. Kişisel makrolar değiştirilmez.
- Yeni Plan export'u LAYOUT:ROLE ve gerekirse V5 CUSTOM taşır. Eski FIXED/COMPACT
  importları geçerlidir. Learning UI önizlemesi yeni görev düzenini uygular.
- Ana beceriler alt ortada36px, cooldown/destek32px; hazırlık ve utility köşede28px.
  Combat barları tam opak; hazırlık .85, utility .90 alpha. Hazırlık barı savaşta
  gizlenir. Karışık Utility'de yalnız tanınan mount/hazırlık düğmeleri gizlenir;
  sağlık taşı, combat rez, bilinmeyen ve kişisel makrolar görünür kalır.
- İlk uygulama Preview/Apply gerektirir; sonrasında talent makrosu için Generate
  gerekmez. Yeni Lua dosyası nedeniyle denemeden önce istemciyi yeniden başlat.
- test_action_slots.py:36spec koşullu macro/255byte, kilit devri, pasif rezervasyon,
  V5 export/load, gerçek native Setup koduyla tekrar Apply/slot sürekliliği,
  karışık Utility görünürlüğü, kişisel macro ve restore mock testleri PASS.
  Mount/utility, tema, mekanik test regresyonları da geçti. Bunlar canlı görsel
  kabul değildir; yeni görünümün oyundaki ölçek/okunabilirlik kabulü bekliyor.
