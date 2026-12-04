# Rebound — ortak ajan hafızası

Son güncelleme: **4 Aralık 2026, Europe/Istanbul**.
Güncel çalışma: **Bridge 0.21.5 / Flutter web**. İlk WA teslimi `47af6c7` gönderildi;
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
- Arka planda çalışma tercihi varsayılan olarak korunur. 4 Aralık'ta kullanıcı
  Learning UI / eksik kısayol etiketleri için açık istemcide denemeye açıkça izin
  verdi; bu dar kapsamda oyun öne getirildi ve menü kullanıldı.
- Bu canlı kontrolde Learning UI önizlemesi ardından ikinci tıklamayla düzen
  uygulandı; ElvUI butonlarında Q/E/R/F/G/S ve Shift kısayolları görüldü.
  Etiket kutusu zaten açıktı. 0.21.4 ile önizleme sonrası düğme Apply adını alır;
  uygulama/hata/menü değişimi/kapatma sonrası Learning UI adına döner.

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

## 4 Aralık — bütün spec'ler için ortak sade görünüm

Kullanıcının kalıcı tercihi: yalnız WW değil bütün aura tasarımında spell isimleri
ikon altında yazılmayacak. 36 spec ortak builder'da48x48kompaktgrid kullanır;
spell/rune isim etiketleri kaldırılır. Stack/süre/charge/grup sayımı ve gerekli
uyarılar korunur; WW son saldırı uyarısı ikon içinde. Channel barında spell adı
tekrarlanmaz, süre kalır. Kaynak türü ve hedef kimliği gibi anlamlı metin korunur.
Yeni paketler de aynı politikayı miras alır; WW'ye özel hideSpellLabels dalı yok.

Bütün manifestler v4, addon0.21.3. UID/adlar değişmedi; WA düzenleme listesindeki
isimler kalır, oyun üstü etiketler kalkar. Kullanıcı /reload sonrası yalnız kullandığı
eski Rebound grubunu çocuklarıyla silip /rb → Auras ile yeniden import eder.
Tek-seferlik güncelleme düğmesi veya kişisel auralara arka plan müdahalesi yok.

Kullanıcının import hatası sandığı metin custom Lua uyarısıydı; kendisi doğruladı.
Custom WW TSU korunur; yeni bir import crash doğrulanmış sayılmayacak.
Aura/catalog ve gerçek yerel WA kaynaklı mock kontrolleri ile web build geçti;
kaynak/ZIP/build ZIP ve kurulu13dosya eşleşti. Yedek:
`backups/before-0.21.3-7b5fd90e/ReboundBridge`. Yeni görünüm canlı kabul edilmedi.
Yeni değişiklikler commit/push edilmedi; önceki gönderilen HEAD c0b6477.

Lokal web http://127.0.0.1:8085 gizli Start-Process Python sunucusuyla çalıştırıldı,
HTTP200 önceki adımda doğrulandı. PID29064 yalnız oturum bilgisi; tekrar keşfet.
Loglar build/local-web.*.log. Oyun odağı/SavedVariables/kişisel ayarlar değişmedi.

## 0.21.4 — Learning UI onayı ve çerçeve yerleşimi

ReboundBridge.lua native review durumuyla Learning UI / Apply etiketini birlikte
sıfırlar. LearningGuide.lua party/raid/raid40 moverlarını solda bottom330'a,
player/target300 ve pet/targettarget270'e taşır; beş öğrenme satırının üstünde
alan bırakır. Mevcut mover yedeği restore/rollback için korunur. Her Learning UI
uygulaması bu konumları uygular; manuel konumlandırma sonrasında yapılabilir.
Bridge etiket yaşam döngüsü ve loadouts/native/recovery mock testleri geçti;
web build ve ZIP üretildi. Kurulu addon kaynakla hash eşleşti; yedek
`backups/before-0.21.4-ed64a3a5`. Yeni yerleşim canlı party/raid testinden geçmedi;
/reload ve /rb → Learning UI → Apply ile yüklenir. Git gönderimi yapılmadı.

## 4 Aralık — ortak öneri motorunda katman önceliği

lib/model.dart suggest: combat utility için doğrudan Shift'e geçen ayrı havuz
kaldırıldı. Otomatik combat aksiyonları priority sırasıyla Normal → Shift → Alt →
Ctrl havuzunu doldurur; sadece rotasyon için normal tuş ayırma yok. Açık shared-role
tercihleri ve mouse rolleri önceden ayrılmaya devam eder; manuel kilitler korunur.
Opsiyonel olarak dahil edilen aksiyonlar da AYNI havuzu kullanır; Alt/Ctrl'ye
atlama istisnası kaldırıldı. Priority yalnız yerleşme sırasını belirler. Talent değişikliği ve
profil yüklemesi mevcut düzeni yeniden dağıtmaz; yeni sıralama Generate ile alınır.
Bu WW özel düzeltmesi değildir; 36 spec ortak motoru kullanır. Bütün spec'lerde
ortak rol dışındaki otomatik modifier ataması varsa normal havuzun dolu olması,
WW 2/3/4 örneği, kilit ve excluded kontrolleri eklendi. Eski utility=Shift bekleyen
üç test yeni sözleşmeye uyarlandı. Flutter analyze ve lokal web build başarılı.

Sonuç: opsiyonel aksiyonlar dahil 36 spec / excluded / preserve senaryolarıyla
92 Flutter testi geçti. Oyun girdisi veya Git gönderimi yapılmadı.

## 4 Aralık — uçtan uca öneri denetimi

`docs/RECOMMENDATION_AUDIT.tr.md` güncel kuralları, istisnaları ve sınırları kaydeder.
Ek düzeltmeler: ortak rol hareketin fiziksel tuşunu atlamaz; replacement macro
spell/talent rolünü mouse atamalarında da kullanır; kilit macroya ve kaldırılınca
orijinal spelle geri taşınır. Yeni spec draft'ı sharedRoleKeys/fixedBarPositions
tercihlerini devralır. Rol önceliği ayar açıklamasında açıkça yazıyor.
95 Flutter testi geçti; 1512 talent/mouse senaryosu, determinism ve JSON round-trip
kontrol edildi; tüm talent kombinasyonları veya canlı rotasyon optimumu kanıtı değil.
Analyze temiz. Kullanıcı Generate ile yeni sıralamayı alır; kayıtlı atamalar
kendiliğinden taşınmadı. Git gönderimi/oyun girdisi yok.

## 4 Aralık — 0.21.4 yerleşimin canlı uygulanması

Kullanıcı hâlâ party/raid çakışmasını bildirdi. Açık istemcide /moveui ile Party
Frames'ın Shift barı üzerinde, Raid/Raid40 alanlarının da alt merkezde olduğu
görüldü. Diskte LearningGuide kaynak/kurulum hashleri aynıydı. /reload ardından
/rb ui → Apply uygulandı. Yeniden /moveui: Party, Raid, Raid40 mover alanları
solda (ekran x17–561/y605–781), öğrenme barları altta (x704–1217/y997–1084);
çakışmıyor. Move UI kilitlenip kapatıldı. Bu gerçek mover konumu doğrulamasıdır;
40 oyunculu raid/combat kabul testi değildir. Yeni kod değişikliği yapılmadı.

## 0.21.5 — castbar ve WA class resource paylaşımı

LearningGuide: player/target/focus castbarları kendi unit frame'lerine bağlanır;
player classbar fallback için28px boşluk, pet castbar pet altında. Eski merkez
mover koordinatları devralınmaz. Classbar detach kapalı; aktif spec'in Rebound
WA class-resource trackerları (chi/shard/holy power/combo/arcane/rune) mevcutsa
ElvUI classbar gizlenir. Yok/eksik/use_never ise eski enable ayarı geri döner.
2sn kontrol ve event güncellemesi combat dışında çalışır. Bu algılama kişisel
WA paketlerini veya keyfi custom load koşullarını tanımaz. Mana/energy barları
unitframe'den kaldırılmaz. Eski classbar ayarı capture/restore ve legacy backup
fallback ile korunur. Mock native/loadout/recovery/bridge kontrolleri geçti.
Kurulum yedeği before-0.21.5-c8c17296. Oyun görünümü incelendi fakat senaryo
ilerlediğinden reload/apply yapılmadı; yeni castbar geometrisi canlı doğrulanmadı.
Kullanıcı savaş dışında /reload → /rb ui → Apply yapmalı. Git gönderimi yok.

## 0.21.6 — tüm spec'lerde kompakt dinamik WA yerleşimi

36 paketin templateVersion değeri 5; group yerine dynamicgroup. Ortak customGrow
sunum Lua kodu görünür öğeleri toplar: altta 284px kaynak/channel barları, sonra
rune satırı, üstte 32px ikonlar / 4px boşluk / en fazla 8 sütun. Son satır ortalanır.
Ekran BOTTOM anchor y=280 UIpx, scale=1 bütün spec'lerde aynı. Gizlenen ikonların
sabit yuvaları artık boşluk bırakmaz; kaynaklar ikon görünürlüğüyle yer değiştirmez.
Dış spell isimleri yok; shard sayısı bar içinde, hedef kimliği ikon içinde.
AuraTemplates/Auras, v5 manifestler ve üretici güncellendi; kullanılmayan üretilmiş
sabit grid koordinatları kaldırıldı. README/kılavuz/all-spec kapsam notları güncel.
Tüm paketlerin import'u artık sunum amaçlı custom Lua içerir (WW mechanic trigger
ayrıca custom). Kullanıcı grupları otomatik değiştirilmez; güncellemek için ilgili
eski Rebound grubunu çocuklarıyla kaldırıp /rb → Auras üzerinden tekrar import eder.

Doğrulama: 36 spec / 985 tracker katalog, actual installed WA dynamicgroup grow
adapter ile dolu/seyrek/boş kümeler, çakışma ve 768px baseline sınırları geçti.
WA import coroutine, loadouts ve bridge testleri geçti. Bunlar kaynak destekli
mock testlerdir; yeni yerleşim canlı istemcide henüz kabul edilmedi. ZIP ve lokal
web build yenilendi. Kurulu addonun bütün dosyaları hash ile doğrulandı; yedek
backups/before-0.21.6-67fee21d. Oyuna girdi verilmedi; /reload ve eski ilgili WA
grubunu kaldırıp yeniden import etme kullanıcıda. Git gönderimi yapılmadı.

## 4 Aralık — Git teslimi ve iki spec kapsam değerlendirmesi

Kullanıcı mevcut değişikliklerin Git’e gönderilmesini istedi. 0.21.6 ortak WA
yerleşimi, önceki öneri motoru ve Learning UI düzeltmeleri birlikte teslim edilir.
Kişisel .vscode ayarları, profiller ve backups kapsam dışıdır. Destruction/Frost
tanımları koddan yeniden okundu: temel kaynak/proc/CD takibi var; Roaring Blaze,
Inexorable Assault/Winter is Coming, kesin absorb, gear/set katmanı ve canlı
kabul eksikleri sürüyor. Frost import açıklamasındaki eski no-custom-Lua iddiası
ortak sunum Lua koduna uygun düzeltildi. Bu değerlendirme yeni mekanik eklemez.

## 0.21.7 — 36 spec ortak görünürlük ve mekanik denetimi

Kullanıcı kapsamı bütün class/spec'ler olarak netleştirdi. Ortak şablonda mekanik
ikonları 32px/8 sütun, cooldown/item/service 24px/10 sütun ayrı üst satır; kaynaklar
ve rune sabit alt bölgededir. Tüm sıradan cooldownlar combat + showOnCooldown;
charge göstergeleri hazırken de görünür. Elle hazırlanmış paketlerin showAlways
CD istisnası kaldırıldı. Hiçbir aktif mekanik ekran kapasitesi uğruna kesilmez.
Generator: 21 kaynak-doğrulanmış aura ID için combat-only eksiklik bildirimi
(DoT/bleed, Flametongue, Bone Shield, Empowered Life Tap) eklendi. Talent ve
own-caster/yaşayan düşman hedef koşulları korunur; healer group aura eksiklik
alarmına çevrilmez. Missing bir refresh/rotasyon emri değildir.

756 talent coverage alanı artık mechanic-and-cooldown=68, mechanic=69,
cooldown-only=169, review-required=450 olarak ayrılır. Son kategori otomatik
olarak eksik demek değildir: pasifler/özel etkileşimler değerlendirme bekler.
36 paketin tümünde ayrı gaps/liveAcceptance/gearSetCoverage bilgisi vardır.
768 unselectedAuraCandidates kaynağa dayalı inceleme adaylarıdır, otomatik
kurulacak eksikler değildir. Winter is Coming için kaynak iki farklı ID
(207171/211794) içeriyor; stack/stun ayrımı canlı kanıt olmadan uydurulmadı.
Inexorable Assault/Roaring Blaze için güvenilir ayrı aura kanıtı bulunmadı.
Kesin absorb, guardian sayımı, gear/set ve spec'e özel açık mekanikler bitmedi.

Değişenler: AuraTemplates, v6 definitions/generator/aura_rules, coverage JSON,
ortak katalog/layout/import testleri ve kullanıcı dokümanı. 36 spec/985 tracker
katalog + dolu/seyrek/boş geometry + mechanic-before-CD + visibility/maintenance
regresyonları geçti. Kurulu WA grow/import kaynakları mock ortamda geçti;
LearningGuide testleri geçti. Canlı oyun kabulü değil. Önceki Git teslimi
main e49664e; bu yeni çalışma için push yapılmadı.

0.21.7 ZIP ve lokal web build tamamlandı; kurulu addon bütün dosyalarda hash ile
doğrulandı. Kurulum yedeği backups/before-0.21.7-125d73d4. Oyun girdisi yok.
Kullanıcı /reload ardından yalnız ilgili eski Rebound grubunu çocuklarıyla
kaldırıp /rb → Auras ile yeniden import etmeli; kişisel gruplar korunur.

## 0.21.8 — tüm paketlerde aura alıcısı denetimi ve 35 ek mekanik

Kapsam yine bütün36spec. Yerel WA template dosyasının SHA256 değeri snapshot ile
birebir doğrulandı; her kaynak satırının spellId eşleşmesi kontrol edilerek unit
alanı tools/data/legion_aura_evidence.json içine eklendi. Generator artık bu unit'i
taşır. Beast Cleave (118455) pet üzerinde ve ownOnly=false: petin cast ettiği buff
oyuncu-caster filtresiyle elenmez. Diğerleri ownOnly=true. Spellwarding204018,
Ancestral Vigor207400, Essence of G'Hanir208253 dost group takibine düzeltildi;
yeni Clarity of Will152118 ve Cenarion Ward102351 de group olarak eklendi.

28spec'e35 native aura takibi eklendi (ADDITIONAL_MECHANICS); talent aliasları
katalogla doğrulanır. Erosion/Focused Rage/Bombardment stacks; Elemental Flame
Shock combat/own-target missing. Diğer eklenenler yalnız aktif etkiyi gösterir.
Kaynakta mevcut olmak canlı doğrulama değildir; guardian zamanı, snapshot veya
kesin absorb hesapları eklenmedi. 756talent: mechanic-and-cooldown82, mechanic78,
cooldown-only155, review-required441. Son kategori eksik aura sayısı değildir.

Yeni testler her üretilmiş aura'nın unit/ownOnly değerini kaynakla karşılaştırır;
pet/group ve yeni mekanik regresyonları içerir. 36spec/1020tracker katalog testi,
WA kaynak destekli import ve layout testleri geçti (mock, canlı kabul değil).
Template v7, Bridge0.21.8. README/kılavuz/coverage güncellendi. Yeni Git push yok.

0.21.8 ZIP/lokal web build tamamlandı. Legion addon kopyası bütün dosyalarda
hash ile doğrulandı; yedek backups/before-0.21.8-da88a1f1. Oyun girdisi yok.
Mevcut WA grupları otomatik değiştirilmedi; reload + ilgili eski Rebound grubu
ve çocuklarını kaldırıp yeniden import kullanıcıda.

## 4 Aralık — teslim ve genel durum raporu

Kullanıcı0.21.8 değişikliklerinin Git’e gönderilmesini istedi; sonraki düzeltmeleri
kendi denemelerine göre isteyecek. STATUS/ROADMAP/FEATURE_SET/client-verification
eski prototip bilgileri güncellendi. .vscode, kişisel profiller ve backups kapsam
dışında. Sonraki ajanın başlangıç noktası docs/STATUS.md ve bu dosyanın son durumudur.
