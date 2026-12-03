# Rebound — ortak ajan hafızası

Son güncelleme: **3 Aralık 2026, Europe/Istanbul**.
Güncel teslim: **Bridge 0.17.0 / Flutter web**.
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
- Son karar: **önce arayüz/yerleşim sürekliliği, sonra WeakAuras**. WA henüz yapılmadı.
  CI da önceki kararla ertelendi. Bunları sessizce kapsam içine alma.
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
6. **Kullanıcı bir sonraki aşamayı başlattığında** WA'ya geç. Aşağıdaki gereksinim
   kayıtlıdır; şu an geliştirilmiş/kurulmuş gibi sunma.

### WeakAuras için kayıtlı beklenti

Sadece cooldown ikonları değil, spec mekaniklerini takip eden paketler isteniyor.
Örnek WW Monk: Hit Combo seçiliyse gerçek buff stack/süresi; combo sistemine dahil
son başarılı saldırı; aynı saldırıyı tekrarlama uyarısı. Tuşa basılması cast başarısı
sayılmaz. Başarısız cast, channel, pet/auto attack, talent/spec değişimi ve reset
kuralları Legion'da doğrulanmalı. “Son spell'i tekrarlama” ile “sırada şu spell'i
kullan” rotasyon önerisi ayrı kapsamlardır. 36 spec için bu derinlikte inceleme yok.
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
Kurulu addon burada 0.17.0 ile eşitlendi; `backups/before-0.17.0` yerel yedeği var.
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
python tools/package_addon.py
flutter build web --no-web-resources-cdn --no-wasm-dry-run
```

Python test bağımlılıkları `tools/requirements-test.txt`; kurulu değilse README'deki
`build/test_deps` kurulumunu kullan. Addon kaynağı değiştiğinde indirilebilir
`assets/downloads/ReboundBridge.zip` yeniden üretilmeli; web build de güncellenmeli.
Yalnız paket hazırlamak public yayın değildir. Oyun kurulumunu güncellemeden önce
yerel yedek al; yeni dosya/TOC için tam istemci yeniden başlatması gerekebilir.

## Son çalışma — 3 Aralık 2026

Dokümantasyon temizlendi: eski tarihli durum/inceleme dosyaları kaldırıldı, iki
deneme kaydı `docs/LOCAL_TRIAL.tr.md` içinde birleştirildi. Güncel `docs/STATUS.md`
ve doküman dizini eklendi; README, roadmap ve kabul kontrolü 0.17.0/V4 ile
tutarlı hale getirildi. Özgün istemci raporu ve katalog audit verisi korundu.
Ürün kodu ve oyun kurulumu değişmedi; yeni ürün testi/canlı kabul yapılmadı.
Kullanıcı bu turda doküman değişikliklerinin Git’e gönderilmesini istedi.

Doküman doğrulaması: yerel Markdown bağlantıları ve `git diff --check` başarılı; eski kaldırılmış dosyalara referans kalmadı.

## Handoff kayıt kuralı

Bu dosyayı sonraki ajan güncellediğinde üstteki tarih/checkpoint'i ve etkilenen
bölümleri değiştir. “Çalışıyor” yerine hangi testin hangi ortamda geçtiğini yaz.
Yeni bir engel varsa sebebini ve kullanıcıdan gereken somut adımı belirt. Uzun
konuşma dökümü, gizli veri ve varsayımsal başarı ekleme. Commit kimliğini aynı
commitin içine tahmin ederek yazma; güncel teslimi `git log` ile bul.
