# Rebound — ortak ajan hafızası

Son güncelleme: **7 Aralık 2026, Europe/Istanbul**.
Güncel çalışma: **Bridge 0.24.5 / oyun içi Plan + korunan Flutter web**.
İş bilgisayarı teslim tabanı `57ad016`; 7 Aralık fetch kontrolü yapıldı.
Kullanıcı 0.24.5 görünümünü onayladı ve biriken değişikliklerin Git gönderimini istedi.
Bu teslim oyun içi planner, sade import/ElvUI akışı, tema ve WA Review düzeltmesini kapsar;
kişisel `.vscode/` dosyalarını commit etme. Kurulu WA burada 2.16.3/schema26;
evdeki schema86 kaydını bu makinenin canlı sonucu sanma.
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
- Güncel karar: planlama addon içine taşınıyor; **Flutter web** eksik özellikler tamamlanana kadar korunuyor. Arayüz **İngilizce**, iletişim Türkçe.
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


## Ev ortamı kurulumu — 5 Aralık 2026 (güncel)

- Kullanıcı çekme, güncelleme ve kurulum istedi. `main` fast-forward ile
  `c0b6477` → `f4b8c84` güncellendi. Önce tüm yerel yedi dosya
  `Home work preserved before 0.21.8 install 2026-12-05` stash'inde korundu;
  önceki stash'ler ve `windows/` yerel build artıkları da duruyor.
- Yerel Normal → Shift → Alt → Ctrl düzeltmesi ve regresyon kapsamı uzak sürümde
  mevcut. Yeni upstream macro lock devri, talent macro rolü ve fiziksel hareket
  tuşu koruması tutuldu; eski model bütün olarak geri uygulanmadı. Yerel
  `test/binding_editor_test.dart` açık Shift fixture/dinamik satır kontrolü taşındı.
  Önceki ev notları stash'te; güncel ortam/test/kurulum bilgisi bu bölümde.
- Ev yolları: repo `D:\Repositories\rebound`, Flutter `C:\sdk\flutter\bin`,
  oyun `C:\Tauri\legion`. Rebound **0.21.8**, 13 dosya hash eşleşti.
  Yedek: `build/addon-backups/before-0.21.8-20261205-151658/ReboundBridge`.
- Kurulu WA schema86 uyumsuzluğu çözüldü: kullanıcı eski sürüme geçişin kişisel
  aura uyumluluğu riskini öğrendikten sonra açıkça “Yedekle ve 2.16.3’ü kur” dedi.
  `C:/Users/Murat/Downloads/WeakAuras_BFA_to_legion.zip` önce build altında
  açılıp gerçek kaynak testlerinden geçirildi, sonra 5 addon klasörü kuruldu.
  Eski schema86'nın WeakAurasLegionCompat dahil 6 klasörü taşınarak yedeklendi.
  Yeni WA **2.16.3/schema26**, 541 kurulu dosya hash ile doğrulandı.
- WA yedeği: `build/addon-backups/wa-before-2.16.3-20261205-151737`.
  Bu dizindeki AddOns eski modülleri; WTF ise 9 SavedVariables dosyasının kopyası.
  Aktif SavedVariables dosyaları silinmedi/değiştirilmedi. Kişisel gruplar import,
  update veya merge edilmedi. Yerel yedekleri/verileri commit etme.
- Bu makinede **95 Flutter testi geçti**, analyze temiz, web build
  `--no-web-resources-cdn --no-wasm-dry-run` başarılı. Bridge, binding labels,
  loadouts (native/recovery dahil), spellbook, auras, aura catalog ve layout geçti.
  WA 2.16.3 gerçek kaynaklarıyla import/grow/power/rune testleri de geçti;
  bunlar mock/source-backed, canlı kabul değildir.
- Güncel web `build/web`; yerel sunucu `http://127.0.0.1:8085`. Oyun kontrolü
  veya canlı test yapılmadı; kurulum sırasında Wow/Wow-64 prosesi bulunmadı.
- Kalan: istemciyi tamamen açıp/yeniden başlatıp `/rb`; keybind/learning layout ve
  `/rb → Auras` canlı kabulü. Kişisel auraların downgrade sonrası görünmesi ve
  hata vermemesi henüz doğrulanmadı. Eski Rebound grupları otomatik güncellenmez;
  gerekiyorsa yalnız ilgili Rebound grubu yeniden import edilir.
- Git push/commit yapılmadı. Bu oturumdaki dosya değişiklikleri arayüz testi ve
  SHARED_MEMORY.md; addon kaynakları remote ile aynı.


## Evde genel UI ölçeği incelemesi — 5 Aralık 2026

Kullanıcı genel oyun arayüzü/ElvUI barlarını diğer PC'den büyük buldu. Diskteki
Config.wtf: uiScale=0.84, useUiScale=1; ElvUI SavedVariables içinde autoScale=false
ve uiScale=0.84 görüldü. Çalışan istemcinin anlık ölçeği/çözünürlüğü ve diğer
PC ölçeği ölçülmedi; farkın kesin oranı bilinmiyor. Rebound barları40 UI birimi,
profil kurulumu global ElvUI ölçeğini ayarlamıyor. Kurulu ElvUI autoScale açıkken
768/ekran yüksekliği hesabını minUiScale(0.64 varsayılan)–1.15 aralığına sınırlıyor.
Önerilen ilk canlı kontrol `/ec → General → Auto Scale`, ardından reload.
Bu global ElvUI ayarıdır; henüz değiştirilmedi, oyun girdisi verilmedi.
Kullanıcı Auto Scale sonrası görünümün düzeldiğini bildirdi; gerekirse ekran/aktif ölçekle
Rebound bar boyutlarını ayrıca değerlendirmek. Diğer PC ile birebir eşleşme
kanıtlanmadan düzeldi denmemeli.


## Kişisel WA geri dönüşü — 5 Aralık 2026 (tamamlandı)

Kullanıcı downgrade/Repair uyarısı sonrası önceki güncel WeakAuras'ını geri istedi.
İlk girişim WoW açık olduğu için hiçbir dosya değiştirmeden durdu. Kullanıcı
“kapattım” dedikten sonra yükseltilmiş süreç kontrolüyle oyun kapalı doğrulandı.
- Orijinal kaynak: `build/addon-backups/wa-before-2.16.3-20261205-151737`.
- Geri dönüşten hemen önceki durum ayrıca
  `build/addon-backups/wa-before-restore-20261205-153531` içine yedeklendi:
  kurulu 2.16.3 modülleri ve o andaki 9 WA kayıt dosyası korunuyor.
- Orijinal 6 addon modülü (WeakAurasLegionCompat dahil), **863 dosya** ve
  downgrade öncesi **9 kayıt dosyası** geri yüklendi; bütün hash'ler eşleşti.
  Kurulu WeakAuras tekrar **schema86**. Kişisel auralar eski kayıt noktasına döndü;
  downgrade sonrasındaki deneme değişiklikleri ayrı yedekte tutuluyor.
- Rebound 0.21.8 ve ElvUI dosya/ayarları bu geri dönüşte değiştirilmedi.
  Rebound Auras modülü schema86'yı kabul etmez; uyumluluk geliştirilene kadar
  Rebound WA importu kullanılmamalı. Kişisel WA öncelikli; tekrar downgrade önerme.
- Kullanıcı oyuna girince hata göstermediğini bildirdi. Bu, bütün kişisel
  sınıf auralarının mekanik/görsel kabulü değildir; ayrıntılı kontrol hâlâ açık.
  Oyun girdisi, commit/push yapılmadı. Yedekleri ve kişisel kayıtları commit etme.


## Schema86 uyumluluk denetimi — 5 Aralık 2026

Kullanıcı hatasız giriş sonrası Rebound auralarının mevcut WA ile uyumunu sordu.
Sonuç: **mevcut Rebound 0.21.8 aura entegrasyonu uyumlu değil**. Yalnız sürüm
kontrolünü kaldırmak yeterli değil. Kurulu gerçek Transmission.lua içindeki
WeakAuras.Import fonksiyonu Lua5.1 mock ortamda doğrudan çalıştırıldı:
- Mevcut ReboundAuraTemplates:Build payload'ında `v` yok. Schema86 Import
  `version < 2000` satırında nil/number karşılaştırmasıyla PreAdd/preview öncesi
  hata veriyor. Bu gerçek kaynak koduyla yeniden üretildi.
- Deneysel kopyada legacy transport `v=1421` verildiğinde import parent/child
  bağlantılarını hazırladı ve preview çağrısı **nil** döndü. Rebound mevcut kodu
  nil dönüşü hata sayıyor. Bu deney PreAdd ve preview mocklarıyla yapıldı;
  şema dönüşümünün doğrulandığı veya kuruluma hazır olduğu anlamına gelmez.
- GetDataByUID, LoadOptions, SetImporting bu portta WeakAuras public API'sinden
  Private alanına taşınmış; kurulu kaynakta public tanımları yok. regionTypes
  erişimi de Private. Eski boş-parent repair yolunun aynen taşınması güvenli değil.
- Modernize.lua schema26→86 dönüşümleri içeriyor: trigger türleri, load ve
  diğer alanlar değişiyor. Üretilen 36 paketin bu gerçek migration hattından
  geçişi, native trigger semantiği ve custom grow/WW event yönlendirmesi ayrı
  doğrulanmadan schema86 desteği ilan edilmeyecek.
Bu denetim oyun girdisi/SavedVariables yazımı içermedi. Sürüm engeli kaldırılmadı,
kurulu kaynak veya kişisel WA değiştirilmedi. Sonraki iş: schema86 için ayrı
import adapter + gerçek migration/trigger/grow regresyonları; legacy schema26
korunabilir. Kişisel WA downgrade edilmeyecek. Şimdilik `/rb → Auras` kullanma;
keybind/ElvUI özellikleri bu WA import bağımlılığından ayrıdır.


## Ekran üzerinden okunabilirlik — 5 Aralık 2026 / 0.21.9

Kullanıcı açık oyunun ekran görüntüsünü almaya açıkça izin verdi. Computer Use
ile 2560x1440 oyun penceresi görüntülendi: altta büyük aksiyon ikonları, küçük
kısayol yazıları ve oyuncu sağlık/kaynak yazısı görüldü. O anda çift buff göstergesi
aktif değildi; kaynağı doğrulanmadı. Oyun girdisi gönderilmedi.
Kod: Rebound 40 UI birimi ikonları ayarlarken Actionbar/Unitframe fontunu önceki
ElvUI profilinden miras alıyordu (kurulu varsayılan unitframe Homespun10).
- LearningGuide.lua Rebound profilinde ana/utility ikonları32, satır aralığı38;
  Actionbar ve Unitframe fontu Expressway14/OUTLINE. Global UI ölçeği, kişisel
  WeakAuras ve özgün ElvUI profili değiştirilmedi. Stance24 korundu.
- Native/loadouts/recovery ve fixed koordinat testleri geçti; font/orijinal
  profil korunumu assertions eklendi. ZIP yeniden üretildi; yerel web indirilebilir
  ZIP kopyası güncellendi. Flutter kaynak değişmedi, Flutter test/build tekrarlanmadı.
- Bridge0.21.9 kaynağı oyuna hash doğrulanarak kuruldu; önceki addon yedeği
  `build/addon-backups/before-0.21.9-20261205-154341/ReboundBridge`.
- Kalan: `/reload`, `/rb → Learning UI → Apply` ile profil ayarları uygulanıp
  görsel kabul yapılacak. Henüz yeni görünüm ekran görüntüsü alınmadı; uygulandı
  veya diğer PC ile eşleşti denmemeli. Çift buff aktifken tekrar görüntülenmeli;
  ElvUI Aura Bars veya kişisel WA kaynağı belirlenmeden hiçbirini kapatma/silme.
- Schema86 Rebound Auras uyumsuzluğu ayrı açık iş; 0.21.9 bunu çözmez.


## Unitframe düzeni — 5 Aralık 2026 / 0.21.10

Kullanıcı skillbarların düzeldiğini, karakter/hedef/party/raid UI'larının da
uyarlanmasını istedi. LearningGuide.lua Rebound profilinde ortak düzen ekledi:
player/target220x44, focus180x36, pet/targettarget140x26, party170x46,
raid/raid40 82x42. İsim üst sol, sağlık yüzde (raidlerde deficit) alt sağ;
power barı korunur, sayısal power etiketi çakışmayı azaltmak için boş. Castbar
çerçeve genişliğiyle aynı,18 yükseklik. Oyuncu/hedef x±250,y280; küçük çerçeveler
y242; focus x250,y410. Grup çerçeveleri sol16,y380, UP_RIGHT ve4 aralık;
mevcut visibility, aura filtreleri, healPrediction ve gösterge ayarları korunur.
Skillbar32 ve yazı14 ayarları değişmedi; kişisel WA/global ölçek değiştirilmedi.
Native/loadouts/recovery testleri geçti; orijinal profil ve heal/buff/visibility
korunumu ile boyut/yazı ayrımı test edildi (mock, canlı raid kabulü değil).
Addon0.21.10 kuruldu ve tüm kaynak dosyaları hash doğrulandı; yedek:
`build/addon-backups/before-0.21.10-20261205-155935/ReboundBridge`.
ZIP ve yerel web indirme ZIP'i güncellendi; Flutter kaynak değişmedi.
Kalan: kullanıcı `/reload → /rb → Learning UI → Apply` ile uygulayıp player/target
ve gerçek party/raid okunabilirliğini kontrol edecek. Yeni görüntü henüz alınmadı.
Schema86 aura uyumluluğu ve çift buff incelemesi hâlâ ayrı açık işler. Push yok.


## Aura/Talking Head sunumu — 5 Aralık 2026 / 0.21.11

Kullanıcı frame ayrımını beğendi, buff/talking head tutarlılığını istedi. Süreli
ikon sunumu seçildi: Rebound profilinde player/target/focus aurabar kapalı;
hedef/focus buff/debuff ikonları açık, filtre öncelikleri değişmedi. Oyuncu buff
ikonları global auraya bırakıldı (unitframe buff kapalı, debuff korunuyor).
Global ikon28, süre/stack yazısı12,10sütun; buff4satır ve debuff2satır;
minimap solunda x-240, buff y-20, debuff y-210. Unitframe ikonları castbar üstünde
ayrı offsetlerde (buff76/debuff42),8ikon1satır. Grup healer aura ayarlarına dokunulmadı.
TalkingHead ölçek0.6 ve TOP y-80. Global ölçek/kişisel WA değişmedi.
Native/loadouts/recovery mock testleri geçti; ikon/bar ayrımı, eski profil ve
filtre korunumu test edildi. 0.21.11 kuruldu, hash doğrulandı; ZIP/web ZIP güncel.
Yedek `build/addon-backups/before-0.21.11-20261205-160244/ReboundBridge`.
Kalan: reload+Learning UI Apply sonrası aktif buff/debuff ve Talking Head,
raid/dungeon canlı çakışma kontrolü. Kişisel WA ile olası tekrar bu değişiklikle
otomatik çözülmez; kaynağı belirlenmeden kişisel aura kapatma/silme yok.
Makro/mouseover aktarım testleri geçti ama tüm sınıf canlı kabulü tamam değil.
Rebound WA schema86 portu hâlâ tamamlanmadı; mevcut kişisel WA çalışmasını bozma.


## Hedef aura mesafesi — 0.21.12 / 5 Aralık

Kullanıcı hedef bufflarının çok uzak olduğunu bildirdi. 0.21.11'deki sabit76/42
boşluk hedef/focus için kaldırıldı: debuff FRAME+4, buff DEBUFFS+4 ile zincirli.
Hedef/focus castbarları çerçevenin altına6 boşlukla taşındı; targettarget y218
ile castbar altına alındı. Oyuncu/global aura alanı değişmedi.
Native/loadouts/recovery testleri geçti; yeni anchor/offset regresyonları eklendi.
0.21.12 yedekli kuruldu, hash doğrulandı; ZIP ve web indirme ZIP'i güncellendi.
Kalan: reload+Learning UI Apply sonrası aktif hedef auralarıyla canlı kontrol.


## Schema86 desteği — 0.22.0 / 5 Aralık 2026 (güncel)

Kullanıcının yeni WA sürümüne uyarlama isteği uygulandı. Önceki “schema86 importu
kullanma/uyumsuz” notları 0.21.x için tarihsel; **0.22.0 ayrı schema86 Legion
adaptörü içerir**. Kişisel WA sürümü ve SavedVariables değiştirilmedi.
- Auras.lua schema26+2.16.3 legacy yolunu korur; schema86 için IsLegion ve gerekli
  public API kontrolleri yapar. Private namespace kullanılmaz. UID araması modern
  portun WeakAurasSaved.displays indeksini yalnız okur; yeniden adlandırılmış UID
  ve çift UID çakışmalarını korur. OpenOptions/IsOptionsOpen public yolunu kullanır.
- Yeni transport v1421/m=d: gerçek WA Import parent/child graph'ını kurup kendi
  PreAdd/Modernize schema26→86 dönüşümünü çalıştırır. Eski veri doğrudan86 diye
  etiketlenmez. Yeni Import'un başarılı nil dönüşü kabul edilir; nil+error ve
  false hata dönüşleri reddedilir. Başarı metni yalnız preview isteğini belirtir.
- Modern paket işaretçisi compatibility86; önceki Rebound paketleri kullanıcı
  export yedeğinden sonra yalnız ilgili grup/çocuklarını kaldırıp yeniden import
  etmelidir. Kişisel grupların üzerine yazılmaz. Eski boş-parent otomatik repair
  modern portta kapalı (private API gerektiriyor); legacy yol korunur.
- WW custom olayında COMBAT_LOG_EVENT_UNFILTERED:SPELL_CAST_SUCCESS filtresi:
  yeni port filtresiz CLEU dinleyicisini devre dışı bırakıyor. Başarısız cast,
  damage ve pet olayları geçmiş saldırıyı değiştirmez. Native aura/CD tanımları
  ve class/spec/talent kapıları migration ile taşınır.
- LearningGuide kaynak çubuğu tespiti yeni UID adaptörünü de kullanır; WA kaynak
  göstergesi varsa ElvUI classbar gizleme/geri gelme testi geçer.
- Yeni `tools/test_auras_modern.py <WeakAuras yolu>` kurulu gerçek Modernize.lua,
  Transmission.Import, custom-grow wrapper ve filtered CLEU forwarding kodunu
  Lua5.1 mock ortamda çalıştırır. **36paket/1056grup+tracker** migration, class/spec/
  talent, unit/caster korunumu; preview/cancel/stale spec/isim-UID çakışması;
  full/sparse/empty geometri; WW başarılı/tekrar/pet/damage/reset geçti.
  PreAdd default validation, options pencere çizimi ve kullanıcı onayından
  sonraki modern install akışı bu testte mock; canlı kabul diye nitelenmez.
- Legacy test_auras, aura_catalog (36spec/1020tracker), bridge, loadouts/native/
  recovery testleri geçti. Ek modern-resource testiyle test_learning_guide geçti.
  Flutter kaynak değişmedi; tam Flutter test/build tekrarlanmadı.
- Bridge0.22.0 kaynak/kurulum hash eşleşti; kaynak ZIP ve build/web indirme ZIP'i
  güncellendi. Yedek: `build/addon-backups/before-0.22.0-20261205-191324/ReboundBridge`.
  README ve kullanıcı kılavuzuna iki desteklenen port bilgisi eklendi.
- Sıradaki canlı adım: `/reload → /rb → Auras → Open WA import`, preview'i
  kullanıcı inceleyip tamamlar/iptal eder. Kişisel grupları silme; eski Rebound
  varsa yalnız ilgili spec grubunu yenile. Gerçek combat/talent/pet/grup takibi
  ve görsel kabul hâlâ açık. Custom kod izin adımı kullanıcıya ait. Push yok.


## Web denemesi — 6 Aralık 2026

Kullanıcı isteğiyle mevcut build/web için 127.0.0.1:8085 yerel HTTP sunucusu
yeniden başlatıldı (PID18260); HTTP200 doğrulandı ve varsayılan tarayıcıda açıldı.
Kaynak/build değişikliği veya public yayın yok. Sonraki adım kullanıcı denemesi.


## Güncel UI/CD/Plater düzenlemesi — 6 Aralık 2026 / 0.22.1

Kullanıcı WA çakışması, geniş player/target, Plater profili ve kısa rotasyon
CD'lerinin kaldırılmasını istedi. Salt-okunur canlı ekran görüntüsü alındı:
Retri karakter kaynak çubuğu player/target iç kenarlarına dayanıyor. Cooldown
ikonları o anda aktif değildi; combat içi çakışma yeniden üretilmedi. Oyun girdisi
verilmedi; kişisel WA SavedVariables veya profilleri diskten değiştirilmedi.

- LearningGuide player/target 220→180×44; x±250 korunur. WA kaynak/channel
  çubukları 284→240; sayısal kaynak metni ve sıfır gölge offset'i. Dinamik grup
  BOTTOM anchor kullanıyor; kaynak incelemesi mevcut geometrinin bottom tabanlı
  olduğunu doğruladı, center varsayımıyla grow algoritması değiştirilmedi.
- Tüm36 spec template v8. CD/charge ikonları secondary lane ve combat-only;
  native cooldown zamanlayıcısına salt-okunur custom status gate eklendi.
  GetSpellBaseCooldown(ms), GetSpellCooldown/Charges(s) toplam sürelerinden
  herhangi biri >=45 ise CD adayı görünür; kalan süre kullanılmaz. Kısa CD/GCD
  gizli, uzun CD son saniyelerinde kalır, bilinmeyen süre kapalı. Spell candidate
  listesi1020 tracker olarak korunur, hepsi görünür CD değildir. Proc/DoT/rune/
  kaynaklar değişmez. Local metadata bazı spell sürelerinde tutarsız olduğundan
  tooltip metni veya tahmini statik süre listesi kullanılmadı.
- LearningGuide içinde ayrı ReboundPlater adapter: `/rb plater` yardım,
  `/rb plater apply`, `/rb plater restore`. Kurulu Legion Plater profile API ve
  plate_config alanları incelendi. Kaynak profil kopyalanıp korunur; sahiplenilmemiş
  aynı adlı profil engellenir. Düşman health120×12/cast120×14, isim12/cast11,
  stacking ve1.1 aralık; eski profil/CVarlar karakter başına yedeklenir. Combat
  engeli ve apply hatasında önceki profile/CVarlara dönüş var. Dost plate/script/
  aura filtreleri korunur; kişisel scriptlerin sonucu ayrıca etkileyebileceği açık.
- Testler: test_ui_policy (kısa/uzun/charge/bilinmeyen süre, profil create/reapply/
  restore/conflict/combat/failure), test_auras, test_aura_catalog, test_aura_layout,
  test_auras_modern gerçek schema86 migration/import/grow/CLEU, test_bridge,
  test_learning_guide ve test_loadouts/native/recovery geçti. Bunlar mock/kaynak
  destekli; canlı combat/dungeon/raid kabulü değil. Flutter kaynağı değişmedi.
- ZIP ve build/web indirme ZIP'i güncellendi; kurulu kaynak hashleri eşleşti.
  Yedek: build/addon-backups/before-0.22.1-20261206-130838/ReboundBridge.
  Yeni TOC dosyası yok: /reload yeterli. Git commit/push yapılmadı.

Kalan canlı adımlar: `/reload → /rb → Learning UI → Apply`; eski ilgili Rebound
WA grubunun export yedeği ardından yalnız o grup+çocuklarını kaldırıp Auras'tan
v8 yeniden import; `/rb plater apply`. Custom kod onayı kullanıcıda. Eski import
kendiliğinden güncellenmez. Aynı anda aktif kişisel WA grubunun üst üste binmesi
ayrı incelenmeli; hiçbir kişisel grup otomatik silinmedi. Yoğun fight, uzun CD'nin
son saniyeleri, Plater kalabalık hedef/cast ve eski profile restore canlı bekliyor.


## S ergonomisi — 6 Aralık 2026 (aşağıdaki genel hareket modeliyle genişletildi)

Kullanıcı Retri Crusader Strike'ın S'ye atanmasını yanlış buldu. İlk önerilen
S'yi sona taşıma çözümünü açıkça reddetti: S öncelikli kalmalı, fakat durarak
kullanılan spell'e gitmeli. Final kodda tuş sırası eski haline getirildi.
`lib/recommendation_rules.dart` muhafazakâr stationaryCastSpells sınıflaması;
`lib/model.dart` S ve modifier-S adaylarını spell kullanımına göre filtreler.
Replacement macro roleAbility üzerinden orijinal spell uygunluğunu devralır;
bilinmeyen/custom macro S'ye otomatik atanmaz. Hareketli channel'lar otomatik
olarak durağan sayılmaz. Geçici instant proc'lar tuşları oynatmaz.

Normal→Shift→Alt→Ctrl kuralı sürer; uygun durağan spell yoksa S bilerek boş
kalabilir. Manual/locked/preserve atamalar korunur. Kullanıcının eski CS=S
atamasını değiştirmek için kilitliyse kilidini kaldırıp Generate yapması gerekir;
talent/spec geçişi kayıtlı tuşları otomatik yeniden dizmez.

Test edilen W/A/D, S serbest Retri: Crusader Strike E, Blade of Justice Q,
Judgment R, Templar's Verdict F; opsiyonel Flash of Light dahil edilince S.
Destro Incinerate S önceliğini korur. 97 Flutter testi geçti, analyze temiz.
İlgili testler model_test/recommendation_test; kapsam ve istisna
`docs/RECOMMENDATION_AUDIT.tr.md` içinde. Web build başarılı; build/web güncellendi.
Addon kaynak/kurulum değişmedi; Git push/commit yok, oyuna girdi verilmedi.
Canlı oyuncu ergonomisi kabulü henüz yapılmadı.


## Genel hareket modeli + Plater/WA — 6 Aralık 2026 / 0.22.2 (güncel)

Kullanıcı S mantığının tüm tuşlara/sınıflara genişletilmesini, Plater isim/cast
çakışmasının ve Retri WA birkaç spell sonrası üst üste görünmesinin incelenmesini
istedi. Kullanıcı kararı: S öncelikli kalır, durağan spell için kullanılır.

- model.dart keyFinger/conflictsWithForward/suitableSuggestedKey/movementKeyCost:
  ileri hareketin parmağıyla çakışan tuşlar durağan cast için tercih edilir;
  hareketli/belirsiz aksiyonlar bunları atlar. W düzeninde2/S/X; E ileri hareket
  gibi remaplerde aynı mantık gerçek tuşa uygulanır. Strafe/turn parmak çakışması
  daha düşük tercihtir. Katman önceliği uygun tuşlar arasında Normal→Shift→Alt→Ctrl.
  Standart sol el oyun parmak varsayımı; bütün el boyutları/mouse hareket tarzları
  için optimum iddiası yok. Manuel/kilit/preserve korunur. Shared-role otomatik
  rezervasyonları da uygunluk filtresinden geçer. Replacement macro kaynak spell
  kullanımını devralır. Bilinmeyen macro/spell muhafazakâr hareketli gruptadır.
- recommendation_rules durağan cast listesi genişletildi; hareketli channel,
  proc odaklı Pyroblast/Flurry ve artifact ile yürüyen Tranquility gibi örnekler
  ayrı tutulur. Geçici buff, gear ve tüm talent etkileşimleri canlı simüle edilmez.
- tools/audit_movement_bindings.dart üretimi docs/MOVEMENT_BINDING_AUDIT.tr.md:
  36spec×21tek-talent×2mouse×3hareket=4536 senaryo geçti; her spec için örnek
  atama tablosu. Tümtalent kombinasyonları/canlı ergonomi kabulü değildir.
  98 Flutter testi geçti; analyze temiz; web build başarılı. Testler remap/W2SX,
  durağan/mobile ayrımı, eski kilit ve katman kuralları için güncellendi.
- Plater profil v2: order3 sağlık üst/cast alt; actorname side8/y3 (sağlık üstü),
  cast name side10/x2 ve süre side11/x-2; buff offset20 ile isim üstü alan.
  Önceki uygulama isim anchor'ını eski profilden alıyordu, side4 isimleri cast
  alanına indirebiliyordu. Original profil/restore ve kişisel scriptler korunur.
- Salt-okunur WoW screenshot: istemci karakter seçiminde, oyun girdisi yok.
  Kayıtlı WA incelendi: Retri grubu/çocukları HALA v7 ve eski284 kaynak genişliği;
  v8 kısa-CD düzeltmesi mevcut import'a uygulanmamış. Disk SavedVariables'a yazılmadı.
- AuraTemplates v9: iki metinli ikonlarda stack/count üst sağ, süre alt sol;
  küçük charge ikonları9pt; hedef adı ikon genişliğine kırpılır. Gerçek migration
  sonrası text-band testi eski center14+bottom10 örtüşmesini (Havoc dahil) yakaladı;
  düzeltme tüm paketlerde geçti. Önceki >=45s cooldown gate korunur.
- test_auras_modern artık kurulu dynamicgroup DoPositionChildren ve
  DoPositionChildrenPerFrame metotlarını da çalıştırıyor; Retri bütün üçlü
  kümeleri ardından iki/tek aktif geçişleri, gerçek BOTTOM anchor ve rectangle
  ayrımı geçti. Frame/metin ölçüleri mock; gerçek font rendering/combat kabulü değil.
  All36 schema migration/import/grow/CLEU, legacy auras, aura_catalog, ui_policy,
  bridge ve loadouts/native/recovery testleri geçti.
- Bridge0.22.2 kuruldu; tüm kaynak dosyaları hash eşleşti. ZIP ve build/web ZIP'i
  güncel. Yedek build/addon-backups/before-0.22.2-20261206-132424/ReboundBridge.
  Yeni addon dosyası yok; /reload yeterli. Git commit/push yapılmadı.

Kalan: web Ctrl+F5→Generate→oyuna aktar (kilitler eski atamayı korur).
Oyunda /reload→/rb plater apply. WA için yalnız ilgili Rebound spec grubu+çocukları
export yedeği sonrası kaldırılıp /rb→Auras'tan v9 import edilmeli; kişisel gruplar
korunur. Custom kod onayı kullanıcıda. Yeni import sonrası gerçek Retri combatta
ikonların üst üste binip binmediği ve Plater cast gösterimi hâlâ canlı kabul ister.


## Disc Flash Heal sorgusu — 6 Aralık 2026

Katalogda Discipline256 Flash Heal2061 yok; Shadow Mend186263 Core/priority11.
Holy257 Flash Heal içeriyor. Legion kaynakları Shadow Mend'in Disc'te Flash Heal'i
öğrenilince değiştirdiğini doğruluyor (Warcraft Wiki Shadow_Mend patch7.1 notu;
BlizzardWatch 18Temmuz2016 Legion Priest healing talents/specs). Bu nedenle
maksimum-seviye Disc tercihi kasıtlı; düşük seviyede Shadow Mend öncesi Flash Heal
fallback'i katalogda eksik. Kullanıcının mevcut Disc seviyesi/spellbook sonucu
bu soruda verilmedi; gerçek client teyidi olmadan ikisi aynı anda otomatik
öneriye eklenmedi. Kod değişmedi.


## Disc öğrenilmiş heal geçişi — 6 Aralık 2026 / 0.22.3

Kullanıcı macro'nun seviyesine göre değişmesini istedi. LearningGuide.lua sabit
level eşiği yerine learned/known kontrolü kullanır: Disc256 Shadow Mend186263
bilinmiyor ve Flash Heal2061 biliniyorsa üretilen RB_M186263/RB_S186263 gövdesi ve
ikon Flash Heal olur. Shadow Mend öğrenilince aynı macro adı/index ve tuş korunarak
ona döner. Mouseover help/nodead→friendly target→player koşulu korunur; mouseover
kapalıysa direct cast sürümü korunur. Shadow258 geçişinde macro Shadow Mend'e
normalleştirilir; Holy ve diğer spec'lerde refresh yazımı yok.

Yalnız tam tanınan Rebound gövdeleri otomatik güncellenir; ek satır/kişisel edit
korunur. SPELLS_CHANGED/LEARNED_SPELL/LEVEL_UP/world/spec/macro eventleri kontrol
eder; combat içi yazım yok, PLAYER_REGEN_ENABLED sonrası yenilenir. Recursion
guard var. Generated-spell tanıma, learned işareti, managed slot/binding sahipliği
ve snapshot pickup/karşılaştırma iki tanınan heal gövdesini aynı canonical spell
olarak kabul eder. Mouseover kapalı olsa da186263 native barda macro olarak kalır.

Web canonical aksiyonu Shadow Mend olarak kalır. İlk kurulumda unlearned reserve
kutusu açık olmalı; native Learning UI Apply makroyu oluşturur. Salt direct SPELL
binding kullanan, Learning UI kurmamış profil kendiliğinden adaptive macro olmaz.
Mevcut native Rebound makrosu varsa reload event'i onu yeniler. Seviye geçişinde
tekrar web export gerekmez. Kişisel macro veya SavedVariables diskten değişmedi.

Test_learning_guide yeni learned/unlearned, mouseover/direct, ikon, combat
bekletme, stableidentity, edited/offspec korunumu kontrolleri geçti; bridge ve
loadouts/native/recovery geçti (mock; gerçek level-up canlı kabul değil).
0.22.3 ZIP/build-web ZIP/kurulu kaynak eşleşti; yedek:
build/addon-backups/before-0.22.3-20261206-174826/ReboundBridge.
Flutter kaynak değişmedi, test/build tekrarlanmadı. Git commit/push ve oyun girdisi
yok. Kullanıcı /reload; gerekirse /rb→Learning UI→Apply, ardından mouseover heal
ve gerçek öğrenme geçişini denemeli.


## Pet bar yerleşimi — 7 Aralık 2026 / 0.22.4

Kullanıcı pet barın ana skillbarlara girdiğini bildirdi. LearningGuide daha önce
barPet/PetAB ayarlamıyor, kaynak ElvUI profilindeki konumu devralıyordu. Kurulu
ElvUI petBar.lua/Profile.lua ile alan/mover adları doğrulandı. Rebound profilinde
pet bar10×24px,3aralık,tek satır,scale multiplier1,backdrop kapalı; PetAB merkez
BOTTOM y230. Beş ana satır y28..180, en üst buton212+padding; petbar230..254+padding,
WA kaynakları280. Pet unitframe ile yatay alan da ayrıdır. Native pet/no vehicle/
no override/no possess görünürlük koşulu korunur. Ana bar F8 listesine eklenmedi;
pete özel keybind/action/macro değiştirilmedi. Önceki profil/actionbar/mover
snapshot restore yolu bu değişikliği zaten kapsar.

Native/loadouts/recovery ve ui_policy testleri geçti; beşsatır+framepadding,
petframe ve WA geometrisi, görünürlük ve özgün profil korunumu assertions eklendi.
Bunlar mock test; canlı pet summon/combat/vehicle görünümü henüz kabul edilmedi.
0.22.4 kaynakları yedekli kuruldu, dosya hashleri eşleşti; kaynak ZIP ve web indirme
ZIP'i güncel. Yedek build/addon-backups/before-0.22.4-* dizininde. Flutter kaynak
ve oyun SavedVariables değiştirilmedi. Git commit/push veya oyun girdisi yok.
Kullanıcı /reload ardından /rb→Learning UI→Apply uygulamalı; yalnız reload eski
profildeki PetAB konumunu değiştirmez.


## 2/X hard-filter düzeltmesi — 7 Aralık 2026 (güncel)

Kullanıcı Hunter'da2/X boşken Shift ataması gördü; önceki ileri-hareket parmağını
uygunsuz sayan hard-filter yanlış bulunup geri alındı. Kullanıcı açıkça S
kuralının kalmasını, diğer uygun normal tuşlar boşken modifier'a geçilmemesini istedi.
model.dart suitableSuggestedKey artık yalnız S/modifier-S için durağan sınırlaması
uygular. İleri parmak çakışması movementKeyCost içinde10puan tercih maliyetidir;
katman önce sıralandığından2/X normal tuşları Shift'ten önce kullanılabilir.
Kilit/preserve ve açık shared-role atamaları korunur. Önceki notlarda2/X boşluğunu
bilinçli sayan açıklamalar bu kullanıcı düzeltmesiyle geçersizdir.

Audit4536 senaryosu36spec×21tek-talent×2mouse×3hareket için yeniden geçti;
yalnız key eligibility değil, her otomatik modifier atamasında uygun alt katman
tuşlarının dolu olması da artık denetlenir (açık shared-role rezervasyonu hariç).
Hunter'ın üç spec'i için2/X doluluğu, modifier geçişi ve S korunumu regresyonu
model_test içine eklendi. recommendation_test altkatman kontrollerinde2/X istisnası
kaldırıldı; katman içi Shift-letter kontrolü forward-compatible harfleri kapsar.
Report docs/MOVEMENT_BINDING_AUDIT.tr.md yeniden üretildi; USER_GUIDE ve
RECOMMENDATION_AUDIT güncellendi. 99 Flutter testi geçti; flutter analyze temiz; web build başarılı. Bu kontroller otomatik testtir, canlı oyun kabulü değildir.
Addon0.22.4 değişmedi; kişisel profiller/oyun/gitrepo geçmişi değiştirilmedi.
Kullanıcı web Ctrl+F5→Generate→yeniden oyun importu yapmalı; eski kilitli atama
korunacağı için yeniden yerleşmesini istediği spellin kilidini önce kaldırmalı.

## Eksiksiz Hunter importu / hareket kontrolü — 7 Aralık 2026
Kullanıcının SPEC253 V4 payloadında altı hareket satırı eksiksiz; NONE geçerlidir.
Canlı hatanın kesin nedeni henüz doğrulanmadı. İncelemede Validate/Apply yollarının
payloadı EditBox'a yazıp tekrar okuduğu bulundu. ReboundBridge.lua artık API'den
verilen metni doğrudan parse eder, UI taslağını değiştirmez. Boş metne ayrı hata,
eksik hareket satırlarına isimli hata eklendi; manuel Preview korunur.
tools/test_import_payload.py kullanıcının tam bindings payloadı ile boş editor,
API validate/apply, eksik TURNLEFT ve manuel Preview regresyonlarını doğruladı.
test_bridge ve test_loadouts (native/recovery/workflows dahil) geçti. Bunlar Lua5.1
API mock testleridir; canlı istemci kabulü bekliyor. 0.22.5 TOC, kaynak ve web ZIP
güncellendi; kurulu iki dosya güncellendi, Lua hash eşleşti. Yedek:
build/addon-backups/before-0.22.5-20261207-004231/ReboundBridge.
Kişisel kayıtlar değiştirilmedi, push yapılmadı. Sonraki adım kullanıcı /reload ve
aynı seti tekrar Apply; sürerse yeni hata metniyle canlı neden ayrıştırılmalı.
## Git teslimi — 7 Aralık 2026
Kullanıcının açık push talebi üzerine origin fetch edildi; uzak dal ile HEAD
arasında ayrışma yoktu. Mevcut kaynak, test, doküman ve paket değişiklikleri birlikte
commit için hazırlandı. windows/ yerel üretilmiş dosyaları, build/ yedekleri,
kişisel SavedVariables ve profiller teslim dışındadır. git diff --check temiz.
Son doğrulamalar: 99 Flutter testi, 4536 öneri senaryosu, analyze ve web build;
0.22.5 import/bridge/loadouts Lua mock testleri başarılı. Canlı import hatasının
kesin nedeni ve /reload sonrası kullanıcı kabulü hâlâ bekliyor.

## 4 Aralık — girişte WeakAuras BuffTrigger.lua:900 hatası

Kullanıcı yeniden giriş sonrası table index is nil bildirdi (14:49:57).
Kurulu WeakAuras/BuffTrigger.lua:900, groupMembers[WeakAuras.myGUID] = WeakAuras.me.
GroupRosterUpdate, myGUID boşsa UnitGUID(player) alıyor fakat bunun da nil döndüğü
ilk giriş durumunu kontrol etmiyor. Fonksiyon gerçek kaynak dosyasından çıkarılıp
Lua5.1 mock ortamda, hiçbir Rebound/aura tanımı yüklenmeden çalıştırıldı: GUID nil
iken aynı table index is nil; geçerli GUID ile başarılı. Rebound kaynaklarında
myGUID/GroupRosterUpdate değişikliği yok. Bu, WA portunun erken giriş GUID guard
hatasıdır; belirli bir aura payload bozulması kanıtı değildir. Canlı olay sırası
ölçülmedi. Rebound veya üçüncü parti addon/SavedVariables değiştirilmedi. Kalıcı
çözüm WA fonksiyonunda GUID hazır değilken tabloya yazmayıp gecikmeli tekrar
kontrol etmektir. Kullanıcıya teşhis bildirildi; aura silme gerekmiyor.

## 4 Aralık — WW Flying Serpent Kick itirazının doğrulanması

Kullanıcı FSK'nın utility olduğu için son combo saldırısı olarak görünmemesi
olasılığını bildirdi. İlk yanıt çıkarılacağını ima etti; araştırma bu varsayımı
desteklemedi. Babylonius'un 26Temmuz2016 doğrudan test matrisi FSK/ToD/CJL dahil
13 saldırının combo filler olduğunu, Roll/Karma/SEF/Serenity vb. hariç olduğunu
belirtiyor: https://www.peakofserenity.com/2016/07/26/spotlight-hit-combo-and-mastery/
Runtime eligible listesi bu kaynakla eşleşiyor; FSK çıkarılmadı. Planner hareket
rolüyle mastery eligibility karıştırılmamalı. 13 kabul ve20 utility ret kontrolü,
TP→Roll→TP repeat / TP→FSK→TP nonrepeat regresyonu eklendi. Bunlar tarihsel liste
ve olay işleme testidir; Tauri canlı mekanik kanıtı değildir. Hit Combo stacki
zaten gerçek aura196741 üzerinden bağımsız okunuyor. Addon sürümü değiştirilmedi;
yeniden import/kurulum gerekmez. Test ve provenance dokümanı güncellendi.

## 7 Aralık — iş bilgisayarında Git güncelleme ve değerlendirme

Güncel HEAD/main ve origin/main:57ad016 (f4b8c84 üzerinden fast-forward).
Kaynak Bridge0.22.5; bu makinede kurulu addon hâlâ0.21.8 ve WA2.16.3/schema26.
Bu işlem oyun kurulumu/web build veya publish/push yapmadı; yalnız Git alındı.
Evdeki kurulum/test notları bu makinede kurulum yapıldığı anlamına gelmez.

Yerel FSK kanıtı/testleri ve BuffTrigger900 teşhisi korundu. Geçici stash
pre-pull local FSK audit 2026-12-07 yedek olarak tutuluyor; apply tamamlandı.
SHARED_MEMORY/LOCAL_TRIAL metin çakışmaları her iki içeriği koruyarak çözüldü;
kod çakışması yok. .vscode korunuyor. Commitlenmemiş değişiklikler bu yerel
inceleme notları/testleridir; upstream kaynaklar eski sürümle değiştirilmedi.

Bu makinede yeniden:99Flutter testi PASS, analyze temiz,4536 hareket/talent/mouse
senaryosu PASS. Python test_bridge/binding_labels/loadouts/spellbook/import_payload/
ui_policy/aura_catalog/aura_layout/auras PASS; mevcut WA26 kaynak destekli
import/grow testleri PASS. WA86 gerçek kaynak testi uygun kurulum olmadığı için
burada tekrarlanmadı. Hiçbiri canlı istemci kabulü değildir.

İnceleme: import Validate/Apply editor round-trip kaldırılmış; payload doğrudan
parse ediliyor. S durağan spell ayrımı kullanıcı ev tercihi;2/X soft-cost,
katman sırası korunuyor. WA >=45sCD filtresi charges dahil (önceki tüm charge
sürekli görünür yaklaşımını değiştirir); templatev9. ElvUI pet bar/unitframe,
Plater apply/restore ve Disc adaptive heal macro eklenmiş. İncelenen yollar ve
testlerde yeni bloklayıcı kod hatası saptanmadı; kapsamlı canlı doğruluk iddiası yok.
README ve STATUS hâlâ0.21.8 gösteriyor; genel rapor/feature metinleri son davranışla
senkronize edilmeli. MOVEMENT_BINDING_AUDIT generator metnindeki unknown→forward
finger verilmez cümlesi artık hard-filter olmayan2/X kuralıyla çelişiyor; kod/test
2/X'i uygun alt katmanda dolduruyor. Canlı Hunter import hatasının kesin nedeni,
modernWA, petbar ve adaptiveheal geçiş kabulü açık.

## Güncel teslim — 7 Aralık / 0.24.5 oyun içi Plan

`/rb` artık ReboundPlanner:Show açar; Import / settings eski import/recovery/WA
menüsüne, Saved sets mevcut set ekranına gider. Web kaldırılmadı. Yeni TOC dosyaları
nedeniyle TAM oyun restart gerekir. Oyun girdisi/canlı kabul/push yok.

Yeni PlannerData.lua Dart web modelinden tools/build_planner_data.dart ile üretilir.
Planner.lua saf Lua öneri + draft işlemleri; PlannerUI.lua klavye/spell/talent ekranı.
Normal/Shift/Alt/Ctrl, hareket, mouse, pet/Service, ortak rol tercihi, capture,
drag/drop, lock, physical exclude, reset, Generate ve mevcut tam reviewed Apply.
Generate doğrudan oyun binding/macro/talent yazmaz. Reset öncesi draft lastReset'te.
ReboundPlannerDB karakter/spec başına tek draft; Raid/M+ ayrı draft değildir.
Talent kaybolunca assignment park edilir, Generate o tuşu ayırır; dönüşte çakışmaz.
Aktif player spellbook + seçili talent grantleri + Use Healthstone listelenir;
pasif/pet book doğrudan spell olarak eklenmez. Bilinmeyen karakter spelleri optional.
Warlock pet/Service tercihi manuel seçilir. Öğrenilmemiş artifact otomatik listelenmez.

Eksikler: custom macro authoring, click-only editörü, mevcut seti/JSON profili
Plan taslağına yükleme, practice, geniş klavye/layout seçimi ve canlı UI kabulü.
Eski set/import yolları bu özellikleri uygulamaya devam eder. Web kaynakları korunur.

Doğrulama: 36 spec için 900 deterministik web-Lua exact assignment/priority
senaryosu PASS; planner_ui mock: locks/exclusions, parked talent, filtering,
export->Loadouts decode, no game writes, reset/spec isolation PASS.
Simple_flow, bridge/import_payload ve içerdikleri loadouts/native/recovery testleri
PASS (mock). Flutter web build PASS. ZIP web/source hash eşleşti.
Bu tur yeni WA template değişimi yok; önceki0.22.6 boş schema86-grup Review guardı
ve0.23.0 tek Apply akışı/kişisel ElvUI mover koruması korunuyor.

Kurulum: 16 addon dosyası hash ile eşleşti; önceki sürüm yedeği
`backups/before-0.24.0-02a47e2f`. README/STATUS/FEATURE_SET/USER_GUIDE güncellendi.
0.24.1 kullanıcı geri bildirimi: A'ya Strafe Left atamak bulunamıyordu. Doğrudan
tuş seçimi altında altı okunabilir hareket düğmesi var. AssignMovement aynı tuştaki
eski hareketi atomik değiştirir; spell/lock/blocked çakışması tüm hareketi koruyarak
reddedilir. Clear key hareketi de temizler. Klavye şaşırtmalı sıralar, geniş modifier
kapları, 29px ikon, cyan seçili/yeşil hareket çerçevesi ve seçili aksiyon başlığına
geçti; ekran boyutuna sığacak ölçek var. Tab/Caps/Space görsel bağlam (editör değil).
Mock A→Strafe Left, eski Turn Left kaldırma, Generate koruması, Clear ve kilitli
spell çakışması testi PASS; 900 parity PASS. Gerçek görünüm henüz doğrulanmadı.
0.24.1 kuruldu/hash kontrolü: backups/before-0.24.1-f8448045; web build PASS.
0.24.0 yüklüyse /reload yeterli; ilk 0.24 kurulumu için tam restart gerekir.

0.24.2 kullanıcı görsel referansı: tam klavye silueti + ayrı navigation/mouse,
full-key spell texture, sağ üst key label, movement glyph, ölçeklenen1400x760panel.
Bütün harf/rakamlar, F1-12 hariçF8, Tab/Space/Backspace/navigation/Mouse3/wheel
explicit allowed list'e eklendi; Generate havuzu aynı. F8 native visibility için
korunur. Noktalama/Enter/Esc/OS tuşları read-only bağlam; modifier cap katman seçer.
Önceki0.24.1 'Tab/Space yalnız görsel' notu artık geçerli değil.
Planner UI + import_payload mock ve900parity PASS; canlı görünüm kabulü yok.
Kurulum hash eşleşti, backup before-0.24.2-829cf5c6; web build PASS. /reload yeterli.

0.24.3 son referans: varsayılan /rb kompakt draft preview. Yalnız dolu spell/movement
ikonları,38px kare/1px çerçeve, yarı saydam zemin; boş satır kırpma, yatay konumları
ve modifierlar arası mouse sırasını koruma. Edit keys→ShowEditor tam editör;
kompakt ikonuna tıklamak ilgili tuş seçili editörü açar. Compact view geri döner.
Generate/Preview kompakt üst araçlarda. Bu secure combat action bar DEĞİL;
aktif oyun bindings yerine planlanan taslağı gösterir. Yeni taslak movement-only
olabilir. Show() varsayılan compact, ShowEditor() eski geniş editördür.
Mock: compact açılış, Shift'te boş S gizleme/Normal'de geri gelme, Edit keys,
önceki UI/import/native testleri PASS;900parityPASS. Canlı görünüm kabulü yok.
Yedekli/hash kontrollü kurulum: before-0.24.3-40aeb9dd; web build PASS.
/reload yeterli; push/oyun girdisi/SavedVariables müdahalesi yok.

0.24.4: ReboundUI ortak düz/ince çerçeveli button-panel stili bridge/planner/set
akışında. Kompakt ve geniş editörde Learning UI / ElvUI doğrudan girişi.
ReboundPanel:OpenLearning ayrı review akışı: ilgisiz advanced/daily controls gizli,
Apply Learning UI / Refresh preview / Back to planner görünür. Önce review;
Apply mevcut reviewed Setup çağırır. Native targeting tercih değişimi review'ı
geçersiz kılar. /rb ui ve Guide.OpenPreview aynı yola bağlandı. F8/restore açıklaması
ve özel frame konumlarının yeniden kurulacağı uyarısı görünür. Third-party skin yok.
Simple_flow özel review/no-write/apply/re-review, planner UI ve import_payload mock
PASS; canlı görünüm kabulü yok. Hash kontrollü kurulum before-0.24.4-70763a7c;
web build PASS. /reload yeterli; push/oyun girdisi yok.

0.24.5 özel tema: özgün64x64 uncompressed BGRA ThemeSurface.tga;
tools/build_ui_assets.py deterministik üretir. ReboundUI panel/button surface,
InputBox texture temizliği/koyu zemin, custom flat Close; planner keycap kalın
Tooltip-Border kaldırıldı, popup ve fontlar uyumlandı; Loadouts input/close aynı.
Üçüncü parti artwork veya addon skin değişikliği yok. Yeni texture için tam oyun
restart önerilir. Simple_flow/planner_ui (native/loadouts/recovery dahil) mock PASS;
canlı görünüm kabulü yok.17dosya hash kurulum backup before-0.24.5-67220596;
web build PASS. Push/oyun girdisi yok.

Sonraki adım: kullanıcı `/rb` ile görsel/atama/Preview denesin; canlı sonuçları
LOCAL_TRIAL'a yaz. Webi eşdeğer akış kanıtlanmadan silme.

## 7 Aralık Git teslimi / kullanıcı kabulü

Kullanıcı 0.24.5 görünümünü göz yormayan ve uygun buldu; bu görsel onaydır,
bütün spec/macro/restore canlı matrisinin kabulü değildir. Git gönderimi açıkça
istendi. Planner900parity, planner_ui, simple_flow, aura_review ve import_payload
kontrolleri PASS; native/loadouts/recovery mock testleri bu zincirde geçti.
ZIP kaynak dosyalarıyla birebir doğrulandı. Kişisel .vscode, SavedVariables,
profiller, build ve backups teslim dışında. Commit/push sonucu git log ve uzak
main ile doğrulanmalı; gelecekteki push için bu izin kalıcı sayılmaz.
