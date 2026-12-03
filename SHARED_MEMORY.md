# Rebound — ortak ajan hafızası

Son güncelleme: **3 Aralık 2026, Europe/Istanbul**.
Güncel çalışma: **Bridge 0.21.1 / Flutter web**. İlk WA teslimi `47af6c7` gönderildi;
inceleme düzeltmelerinin gerçek HEAD/gönderim durumunu Git ile kontrol et.
Bu dosya iş ve ev ortamındaki ajanlar için ortak başlangıç ve ilerleme kaydıdır.
Git üzerinden taşınır; ajanlar arasında kendiliğinden canlı senkronizasyon sağlamaz.

## Her oturumda oku ve doğrula

1. Bu dosyayı oku; `git status --short`, branch ve son commitleri kontrol et.
2. Kullanıcı uzak değişiklikleri çekmeni istediyse önce fetch et; yerel değişiklikleri
   koruyarak birleştir. Kirli çalışma ağacını reset/clean ile silme, force push yapma.
3. Aşağıdaki durumu kodla karşılaştır. Daha yeni kullanıcı talimatı ve doğrulanmış
   kod, eski hafıza notundan önceliklidir. Belirsiz bir işi tamamlanmış sayma.
4. Anlamlı ilerlemeden sonra bu dosyanın ilgili bölümünü güncelle. Değişiklik,
   gerekçe, test sonucu, canlı doğrulama sınırı ve sonraki adımı açık yaz.
5. Push açıkça istendiğinde kaynak, test, doküman ve bu dosyayı birlikte gönder.
   Önceki push iznini sonraki bütün oturumlar için sürekli izin sayma.

İki ajan aynı dosyaları değiştirdiyse iki tarafın değişikliklerini inceleyerek
birleştir. Tarihi daha yeni olan not otomatik olarak doğru değildir. Tamamlanmış
işi yeniden yapmadan önce commit/diff ve test kanıtını kontrol et.

## Ürün ve kullanıcı kararları

- Amaç: WoW **Legion 7.3.5 build 26972** için kişiselleştirilebilir PvE keybind
  planlama, oyun dışı hız/doğruluk pratiği ve companion addon ile aktarım.
- Uygulama **Flutter web**, arayüz **İngilizce**; kullanıcıyla iletişim Türkçe.
  Masaüstü istemci kaldırıldı. Lokal deneme; kullanıcı istemeden public yayın yok.
- TR Q ve EN Q; standart/iki yan tuşlu mouse. WASD sabit değil: S/backpedal dahil
  tüm hareket tuşları düzenlenebilir. Boşa çıkan hareket tuşları öneride kullanılabilir.
- Öncelik Normal → Shift → Alt → Ctrl; ergonomik harfler Shift+sayılardan önce.
  Nadir hazırlık spelleri kolay tuşları doldurmamalı; talent/pet/sacrifice bağlamı önemli.
- Kilitli atamalar ve dışlanan fiziksel tuşlar korunmalı. Talent değişimi tüm
  düzeni sıfırlamamalı. Reset açık bir kullanıcı işlemi.
- Tek oyun giriş komutu `/rb`. Eski aliaslar uyumluluk için kalabilir.
- İçe aktarma metni; named Raid/M+ setleri talent/macro/binding içerir. Gear değişimi yok.
- Mage Portal/Teleport tek tek 42 giriş yerine iki toplu native flyout; tracking
  aksiyonları otomatik öneriye geri eklenmemeli.
- 3 Aralık güncel karar: **36 Legion spec için WA paketleri** hazırlandı; hiçbir spec
  popülerliğe göre atlanmadı. Paket kapsamı özel mekaniklerin tamamlandığı anlamına
  gelmez. Canlı kabul bekliyor; CI ertelendi. Kullanıcı Git gönderimini ve ardından ayrıntılı incelemeyi istedi.
- Kullanıcı açık oyunda başka iş yapıyor: **oyunu öne getirme, klavye/fare girdisi
  gönderme; canlı kontroller beklesin**. Kullanıcı bunu değiştirmedikçe koru.

## Güncel uygulanmış durum

### Web, profil ve aktarım

- Tek çalışma alanı; klavye üzerinde sürükle-bırak, tuş menüsü ve hover tuş yakalama.
- Tarayıcıda spec/mod taslakları, JSON indir/yükle, kilitler, hariç tuşlar, reset.
- 36 spec için curated spell/talent katalogları; bu, bütün spec mekaniklerinin
  derinlemesine doğrulandığı anlamına gelmez.
- Custom macro, mouseover rez ve item/mount/equipment şablonları var.
- `/rb → Character spells` aktif oyuncu/genel/meslek kitabı ve mevcut pet girdilerini
  dışa verir. Web'de Review → Add optional; mevcut tuşlar/kilitler bozulmaz.
- Eklenen aksiyonlar varsayılan otomatik öneriye girmez. Oyuncu spelleri tuşa veya
  Bar 6'ya yerleşebilir; pet girdileri `RBPet...` cast makrosudur, key-only.
- Güncel export'ta bulunmayan eski karakter aksiyonları uyarıyla gösterilir;
  Remove yalnız seçileni temizler ve kilitliyse reddeder. Değiştirilmiş pet makroları
  korunur; aynı ad/farklı gövde üzerine yazılmaz. Metin değişince eski review iptal olur.

### Yerleşim sürekliliği — 0.17.0

- `Keyboard settings → Fixed ElvUI positions`: ana barlar 12 sütun ve sabit satır
  yüksekliği kullanır. Boş satır gizlidir ama yeri ayrılır. Compact eski davranıştır.
- Normal Bar 2, Shift Bar 3, Alt Bar 4, Ctrl Bar 5. Ana sütun sırası:
  `1 2 3 4 5 Q E R T F G S`. **S her ilgili satırda 12. düğmedir.**
- Bar 1 ek tuşlara ayrılır: aktif eşleşmeler korunur fakat kapasiteye göre
  yerleştirilir; kaldırıp ekleme sonrası mutlak koordinat garantisi yoktur.
- Bar 6 bağımsız click-only yardımcı bar; kullanıcı konumu korunur. F8 onu gizlemez.
- `Shared role keys across classes`: interrupt Shift+R/Mouse4, defansif
  Shift+F/Mouse5, hareket yeteneği Shift+V, Healthstone Shift+E, combat rez Shift+Q.
  Rol tercihleri Generate sırasında öncelikle denenir; kilit, mevcut korunmuş
  binding, hareket ve hariç tuşlar önceliklidir. Bir rolde çok spell varsa öneri
  önceliği belirleyicidir. Bu bir rotasyon öneri motoru değildir.
- İki tercih yeni profillerde açık; eski JSON'da alan yoksa kapalı yüklenir.
  Ayarı açmak tek başına mevcut bindingleri yeniden yazmaz.
- Yeni export **REBOUND_SET:4:70305** ve `LAYOUT:FIXED|COMPACT` içerir;
  **Bridge 0.17.0 gerekir**. Addon eski V1–V3 setleri de okur. Binding payloadları
  V1–V5 ayrı protokoldür; bu sürüm numaralarını karıştırma.

## Son doğrulama ve sınırları

- 2 Aralık 2026 tarihinde 0.17.0 kaynak için **89 Flutter testi geçti**, `flutter analyze` temiz;
  `flutter build web --no-web-resources-cdn --no-wasm-dry-run` başarılı.
- `test_bridge.py`, `test_binding_labels.py`, `test_loadouts.py`, `test_spellbook.py`
  geçti. Loadout paketi native/recovery testlerini de çalıştırır.
- Yeni Lua testi: V4 fixed/compact, boş satır aralığı, 12 sütun ve önceki sete
  dönünce sabit koordinatların geri gelmesi. Bunlar **mock** testlerdir.
- 1 Aralık canlı Destruction kontrolü: F8 dışarıda gizle/göster ve Bar 6 açık kalması;
  Create Healthstone, F Life Tap, Shift+E Healthstone kullanımı; MDung yeniden apply
  ve **aynı** sete restore gözlendi. Farklı talentli set geçişi kanıtlanmadı.
- 2 Aralık yeni özellikler için canlı oyun girdisi verilmedi. Kullanıcının oyunu
  yeniden başlatmış olması, yeni özelliğin başarıyla çalıştığının kanıtı değildir.
- Yerel log/build/backuplar Git'te yoktur; ev ortamında bunların bulunduğunu varsayma.

## Sıradaki işler

1. Kullanıcı oyunu kontrol etmeye izin verdiğinde 0.17.0 ile native sabit/compact
   yerleşim, boş satırlar, S/Shift+S, başka spec'te aynı konum ve geri dönüşü dene.
2. Farklı talentli M+ → Raid → M+, spec A → B → A, hesap/karakter binding-set
   izolasyonu, restart/restore, combat sırasında F8 kuyruğu ve hata sonrası toparlanma.
3. Gerçek mouseover Soulstone/Raise Ally, pet/sacrifice/service, Mage flyout,
   mount/potion/equipment ve fiziksel TR Q/mouse kontrolleri. Uygun karakter/koşul gerekir.
4. Character spells gerçek-client round trip: racial, profession, current pet;
   kaybolan aksiyon ve farklı karakterde eski export davranışı.
5. Katalogdaki belirsiz replacement adayları: Affliction Shadow Bolt 232670;
   Assassination Sinister Strike 1752 / Eviscerate 196819; Discipline Flash Heal
   2061; Arcane Invisibility 66. Gerçek spec kitabı doğrulanmadan otomatik ekleme yapma.
6. WA 0.21.0: 36 paketin canlı import/iptal/reload ve görsel kabulü; healer group
   sayımı, tank kaynakları, talent/spec geçişi. `docs/WEAKAURAS_ALL_SPECS.tr.md`
   spec bazlı özel mekanik eksiklerini listeler. Genel otomatik update/merge yok.

### WeakAuras için kayıtlı beklenti

Sadece cooldown ikonları değil, spec mekaniklerini takip eden paketler isteniyor.
Örnek WW Monk: Hit Combo seçiliyse gerçek buff stack/süresi; combo sistemine dahil
son başarılı saldırı; aynı saldırıyı tekrarlama uyarısı. Tuşa basılması cast başarısı
sayılmaz. Başarısız cast, channel, pet/auto attack, talent/spec değişimi ve reset
kuralları Legion'da doğrulanmalı. “Son spell'i tekrarlama” ile “sırada şu spell'i
kullan” rotasyon önerisi ayrı kapsamlardır. 36 paketin temel kaynak/proc/aura/CD seçimi ve 756 talent envanteri var;
bütün özel mekaniklerin derin incelemesi/canlı kabulü tamamlanmadı.
Yerel WA hedefi önceki incelemede 2.16.3; ev ortamında sürümü yeniden doğrula.
Mevcut kişisel WA gruplarının üzerine yazma. Ayrıntı: `docs/WEAKAURAS_PLAN.tr.md`.

## Dosya haritası ve çalışma ortamı

| Alan | Dosyalar |
| --- | --- |
| Model/öneri/profil/export | `lib/model.dart`, `lib/recommendation_rules.dart` |
| Web arayüz | `lib/main.dart`, `lib/binding_editor.dart`, `lib/elvui_bar_editor.dart` |
| Karakter aksiyonları | `lib/character_spells.dart`, `lib/character_spell_panel.dart`, `addon/ReboundBridge/Spellbook.lua` |
| Import/menü | `addon/ReboundBridge/ReboundBridge.lua` |
| Native slot/restore/F8 | `addon/ReboundBridge/LearningGuide.lua` |
| Named set/talent/backup | `addon/ReboundBridge/Loadouts.lua` |
| Testler | `test/`, `tools/test_*.py` |
| Güncel kapsam/kılavuz | `docs/FEATURE_SET.md`, `docs/USER_GUIDE.tr.md`, `docs/ROADMAP.md` |
| Güncel durum / doküman dizini | `docs/STATUS.md`, `docs/README.md` |
| Tarihsel gözlem / kabul kontrolü | `docs/LOCAL_TRIAL.tr.md` / `docs/client-verification.md` |

Bu makinedeki repo `C:\Repositories\rebound`, Flutter `C:\sdk\flutter\bin`,
oyun `C:\Repositories\Tauri\Legion`. **Ev makinesinde yolları keşfet; varsayma.**
Kurulu addon burada 0.21.1 ile eşitlendi; önceki dosya yedeği
`backups/before-0.21.1-5d83876b/ReboundBridge`. 0.18.0 zaten yüklenmişse /reload
yeterli; ilk 0.17→0.18 geçişi yeni dosyalar nedeniyle tam restart ister.
Tarayıcı profilini, oyun SavedVariables dosyalarını, hesap/karakter özel verilerini,
referans addon arşivlerini ve `.vscode/` kişisel ayarlarını commit etme.

Doğrulama komutları (kurulu araç yollarını ortama uyarla):

```text
flutter analyze
flutter test --reporter expanded
python tools/test_bridge.py
python tools/test_binding_labels.py
python tools/test_loadouts.py
python tools/test_spellbook.py
python tools/test_auras.py
python tools/test_aura_catalog.py
python tools/build_auras.py --check
python tools/package_addon.py
flutter build web --no-web-resources-cdn --no-wasm-dry-run
```

Python test bağımlılıkları `tools/requirements-test.txt`; kurulu değilse README'deki
`build/test_deps` kurulumunu kullan. Addon kaynağı değiştiğinde indirilebilir
`assets/downloads/ReboundBridge.zip` yeniden üretilmeli; web build de güncellenmeli.
Yalnız paket hazırlamak public yayın değildir. Oyun kurulumunu güncellemeden önce
yerel yedek al; yeni dosya/TOC için tam istemci yeniden başlatması gerekebilir.

## Güncel WA devam noktası — 0.21.1

İlk WA teslimi `47af6c7` ile origin/main'e gönderildi. Kullanıcı ardından detaylı
inceleme istedi; hataları karakter karakter kendisinin bulmasını beklememek gerekir.
Bu tur 0.21.1 düzeltmeleri ve denetim raporu hazırlandı. Gerçek HEAD/gönderim için
`git log` ve remote karşılaştırmasını kullan; commit kimliğini tahmin etme.

- `AuraDefinitions.lua`: ilk Destruction(v3), WW(v2), Frost DK(v2) manifestleri
  korunur; 33 ek spec generated bölümde; Blood/Unholy v2, diğerleri v1. `tools/aura_rules.py` seçilmiş aura ID,
  talent alias, resource ve açık mekanik listeleri; `tools/build_auras.py` offline
  üretici. `tools/data/legion_aura_evidence.json` yerel WA template kaynak hash/line
  ve spell facts snapshot'ı. Kaynak executable kodu depoya kopyalanmadı.
- 36 spec / 985 tracker / 756 talent envanteri. Mevcut bütün emitted talent kapıları
  katalogla test edildi. `tracked` sadece native aura/CD bağının varlığıdır;
  `review-required` mekanik tamamlanmış sayılmaz. Snapshot/guardian süreleri,
  exact absorbs, gear/legendary/set ve rotasyon kararları açıkça listelenir.
- Healer group aura: `unit=group`, ownOnly, unitCount, showLowest, >0 group count;
  kendi aurası bulunan kişi sayısı/ilk expiry, raid frame veya heal prediction değil.
  Brew Stagger native Power99, Blood/Unholy altı rune, Voidform/Festering Wound/
  Bone Shield/Roll the Bones gibi temel proc/stack takipleri var.
- Yeni paketlerde CD yalnız gerçek cooldown sırasında (GCD hariç), native learned
  kontrolüyle; hazır spell listesi/rotasyon tavsiyesi değil. Sabit 8 sütunlu grid,
  kısaltılmış iki satır caption; talent/proc kaybolunca diğer ikonların yeri değişmez.
- WW tek custom TSU: kendi GUID + SPELL_CAST_SUCCESS whitelist; pet/tick/failed/
  utility sayılmaz. Reload/world/death/spec reset; combat bitişinde reset yok.
  ToD/FSK/channel eligibility sunucuda henüz doğrulanmadı. Hit Combo gerçek buff
  stacki ayrıca okunur. Diğer paketler native trigger kullanır.
- Import transport parent controlledChildren boş, çocuk parent alanı yok; gerçek
  WA import çocukları oluşturup bağlar (eski childData nil hatasını tekrar üretme).
  Tam kurulum korunur; yalnız doğrulanmış boş-parent hata kurtarması desteklenir.
  Tek-seferlik güncelleme düğmesi eklenmez. Yenilemede kullanıcı yalnız ilgili
  Rebound grubunu/çocuklarını silip yeniden import eder, gerekirse önce export alır.

Doğrulama: `test_aura_catalog`, `test_auras` (yerel WA kaynak yolu ile), bridge,
loadouts/native/recovery, binding labels, spellbook geçti. 36 grup gerçek yerel
Transmission coroutine kodu kullanılarak birlikte mock ortamda kuruldu; UID/ad
çakışması yok. Native Power/Stagger/Rune, solo-party-raid unit iteration ve custom
CLEU forwarding kodu mock client ile yürütüldü. Bunlar canlı kabul değildir.
Flutter kaynak değişmedi; web build geçti. ZIP, built web ZIP ve kurulu 13 addon
dosyası kaynakla eşleşti. Kurulum yedeği `backups/before-0.21.1-5d83876b/ReboundBridge`.
Oyun odağı/girdisi, SavedVariables ve kişisel auralar değiştirilmedi.

Sonraki adım: kullanıcı `/reload`, istediği spec'te `/rb → Auras → Open WA import`.
WW özel kod inceleme/izin adımı kullanıcıya ait. Canlı görsel ve özel mekanik
kabulünden önce bütün class'ları eksiksiz/canlı onaylı diye niteleme.
Ayrıntı: `docs/WEAKAURAS_ALL_SPECS.tr.md`, `docs/aura-coverage.json`,
`docs/WEAKAURAS_SPEC_AUDIT.tr.md`, `docs/WEAKAURAS_DESTRUCTION.tr.md`.

## Handoff kayıt kuralı

Bu dosyayı sonraki ajan güncellediğinde üstteki tarih/checkpoint'i ve etkilenen
bölümleri değiştir. “Çalışıyor” yerine hangi testin hangi ortamda geçtiğini yaz.
Yeni bir engel varsa sebebini ve kullanıcıdan gereken somut adımı belirt. Uzun
konuşma dökümü, gizli veri ve varsayımsal başarı ekleme. Commit kimliğini aynı
commitin içine tahmin ederek yazma; güncel teslimi `git log` ile bul.

## 0.21.1 son inceleme

`docs/WEAKAURAS_REVIEW.tr.md` 36 spec satırı ve test/kapsam ayrımını kaydeder.
306 talentte aura/CD bağı var; 450 review-required. Bu, 450 eksik aura veya
306 tamamlanmış mekanik demek değildir. Aktif takip/special-case kapsamı kapanmadı.

Düzeltmeler: bütün DK spell CD'lerine native use_matchedRune=true (Ignore Rune CD);
Destro/WW/Frost ikon grid'i kompakt8sütun, channel üstte, kaynak/rune yerleri korunur;
Auras UI expectedSpec saklar, spec değişirse Import çağrılmadan yeniden review ister.
Manifest sürümleri arttı, UID'ler korundu. Kullanıcı yalnız ilgili eski Rebound
grubunu silip yeniden import eder; tek-seferlik update düğmesi yok.

Yeni testler: native WA cache seçicisi/prototype ile rune açlığı eski hatası;
36 paketin etiket payıyla768yüksekliğe sığması; stale-spec import çağrısının olmaması.
Gerçek WA known helper, Shadowburn learned=true/known=false verisini kabul ediyor.
SubText offset alanları actual modify'da kontrol edildi ve doğru oldukları için
değiştirilmedi. Yeni kontroller mock/source-backed; canlı kabul yapılmadı.

0.21.1: aura/catalog, bridge, loadouts/native/recovery, labels, spellbook ve web build geçti.
Kaynak/ZIP/build ZIP/kurulu13dosya eşleşti; yedek `backups/before-0.21.1-5d83876b/ReboundBridge`.
