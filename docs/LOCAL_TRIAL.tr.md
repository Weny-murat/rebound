# Yerel deneme günlüğü

Bu dosya gözlem kaydıdır; güncel kurulum için [kullanım kılavuzu](USER_GUIDE.tr.md),
tekrarlanacak kontroller için [kabul listesi](client-verification.md), son durum
için [durum raporu](STATUS.md) kullanılmalıdır. Tarihsel bir başarı yeni sürümün
aynı senaryoda denendiği anlamına gelmez. Yerel log/backuplar Git'e dahil değildir.

## 27–28 Kasım 2026 — kaynak ve istemci raporları

- Destruction kaynak/talent incelemesi öneri kurallarını ve item/pet ayrımını besledi.
  Tooltip placeholder değerleri simülasyon verisi değildir; source flag tek başına
  oyuncunun kullanabileceği spell kanıtı sayılmaz.
- Drain Life öğrenilmiş, Drain Soul öğrenilmemiş raporlandı. Shadowburn seçilince
  learned=true/known=false görüldü; Conflagrate replacement davranışı kanıtlanmadı.
- Demonic Circle 48018 öğrenilmiş, 48020 öğrenilmemiş görüldü; teleport denenmedi.
- Sacrifice sonrası pet yokken Command Demon learned=true/usable=false gözlendi;
  bu kurulumda otomatik öneriyi bastırmayı destekler, bütün pet durumlarını kanıtlamaz.
- Artifact sonradan takıldığında Rift learned/known/usable=true raporlandı;
  gerçek cast ayrı kontrol olarak kaldı. Ham bulgular: [istemci kanıtı](client-report-26972-destruction.md).

## 30 Kasım 2026 — web ve native bar denemeleri

### Otomatik kontroller

Flutter analiz ve ilk 76 test, utility eklerinden sonra 80 test geçti.
Bridge, binding-label ve loadout testleri; web build ve yerel HTTP yanıtı başarılıydı.
Recovery düzeltmeleri önceki 0.12/0.13 mock testlerinde son import slot/ayar dönüşü,
profil hatası rollback, spec/binding-set yedeği, ek tuş kapasitesi, F8 kuyruğu ve
makro önizlemesini kapsıyordu. Bunlar gerçek spec/combat kabulü değildir.

### Tarayıcı

Brave, ayrı `http://localhost:8085` origin'i kullanıldı; `127.0.0.1` taslakları korunmuştu.
Destruction Incinerate R kilidi, Gateway Bar 6 yerleşimi, Generate ve sayfa yenileme
sonrası korundu. Eski artifact toggle açıklaması düzeltildi.
JSON dosyası indir/yükle, Raid/M+ ve Mage menüsü manuel turu tamamlanmış sayılmadı.

### Gerçek oyun — Destruction / MDung / ElvUI

- Uzun import altında Preview tıklanamaması tekrar üretildi. Footer katmanı
  düzeltildikten sonra Preview, Saved sets ekranını açtı (0.15.3).
- 0.15.4'te MDung Channel Demonfire kaydı kullanıcının onayıyla geçersiz S1'den S'ye
  düzeltildi. Restore native layout ve Apply MDung başarılı; altı utility yerleşimi,
  Demonfire S ve Healthstone Shift+E görüldü. Bu aşamada çantada taş yoktu, cast denenmedi.
- 40px ikon ve boş modifier satırının kaldırılması yeniden girişten sonra görüldü.
  Eski ek slotlar ve Gateway'in ikincil 6 tuşu temizlendi; Gateway Z kaldı.
  F8 savaş dışında gizle/göster çalıştı.
- WeakAuras 2.16.3'te kişisel/raid grupları bulundu. Outline 1 Warlock/Affliction
  koşullu olduğu için Destruction'da yüklenmiyordu. Ayrı Rebound/Destruction paketi
  görülmedi; kişisel aura ayarları değiştirilmedi, raid trigger çalışması test edilmedi.
- Masaüstü akışı kaldırıldı; import string ve geri yükleme korundu.
  Tarihsel masaüstü kaynak ve ayrıntılı eski incelemeler Git geçmişindedir.

## 1 Aralık 2026 — Bridge 0.15.5 canlı kontrol

Kurulu addon yerel yedek sonrası kaynakla eşitlendi; eski DesktopImport.lua kaldırıldı.
ZIP ve web derlemesi yenilendi. Bridge, loadout ve binding-label testleri geçti.

- `/rb` açıldı; Load desktop düğmesi yoktu.
- F8 öğrenme barlarını gizledi, click-only Bar 6 açık kaldı; ikinci F8 geri açtı.
  Bu savaş dışı testtir.
- Bar 6 Create Healthstone cast'i tamamlandı. F Life Tap canı düşürdü;
  Shift+E taşı kullandı, can doldu, kullanım 3 → 2 oldu ve cooldown göründü.
- Apply MDung ve talent onayı sonrası Restore previous set, Active set: MDung'a
  döndü. **Aynı set kontrolüdür; farklı talentli Raid/M+ veya spec yedeğini kanıtlamaz.**
- Kitap raporunda katalog dışı adaylar 686 Shadow Bolt, 5019 Shoot, 6603 Auto Attack,
  26297 Berserking ve 195710 Honorable Medallion idi; pet yoktu. Otomatik eklenmedi.
- Yeni rapor kodu çalışsa da `/reload` sonrası metadata 0.15.4 kalmıştı; diskte
  TOC 0.15.5 idi. Dosya listesi/TOC değişikliğinde tam yeniden başlatma gerekir.

## 2 Aralık 2026 — 0.16.0 ve karakter kütüphanesi

Kullanıcının isteğiyle oyuna odak/girdi gönderilmedi; bu bölüm canlı kabul değildir.
Character spells export ve web Review/Add optional, oyuncu/meslek/pet ayrımı,
mevcut binding/kilit koruması ve key-only pet macro desteği eklendi.
İlk kontrol: 84 Flutter testi, analiz, dört Lua test scripti ve web build başarılı.

Sonraki düzeltmeler: güncel export'ta bulunmayan aksiyon uyarısı, kilitli aksiyonu
reddeden tekli Remove, değiştirilmiş pet makrosunu koruma, ad/gövde çakışmasını
reddetme ve metin değişince review iptali. 86 Flutter testi ve analiz geçti;
web build yenilendi. Karakter/pet/profession round trip canlı denenmedi.

## 2 Aralık 2026 — Bridge 0.17.0 yerleşim sürekliliği

Fixed/Compact yerleşim, sabit ana sütun/satır aralığı ve ortak rol tuşları eklendi.
Yeni profiller açık; alanı olmayan eski JSON kapalı. Named-set V4 LAYOUT metadata
kullanır; V1–V3 uyumluluğu korunur. Ayrıntı: [feature set](FEATURE_SET.md).

- **89 Flutter testi geçti; flutter analyze temiz, web build başarılı.**
- `test_bridge.py`, `test_binding_labels.py`, `test_loadouts.py`, `test_spellbook.py`
  geçti. Loadout testleri native/recovery kapsamını içerir. Yeni V4 mock senaryoları
  fixed/compact, 12 sütun, boş satır aralığı ve previous-set koordinat dönüşünü kapsar.
- ZIP/kaynak eşleşmesi doğrulandı. Yerel oyun klasörü yedekten sonra güncellendi.
  Oyun odak/girdisi yok; kullanıcının yeniden başlatması test başarısı sayılmaz.
- Kaynak ve ortak hafıza `4d50f98` ile Git'e gönderildi. WA ve CI ertelendi.

## 3 Aralık 2026 — dokümantasyon temizliği

İki deneme dosyası burada birleştirildi; geçersiz kurulum sürümleri ve tamamlanmış
inceleme listeleri güncel yönergelerden çıkarıldı. Güncel durum, kullanım, kabul
listesi ve tarihsel kanıt ayrıldı. Uygulama/addon kodu ve oyun kurulumu değişmedi;
otomatik ürün testleri veya canlı kontroller yeniden çalıştırılmadı.

Doküman doğrulaması: yerel Markdown bağlantıları ve `git diff --check` başarılı; eski kaldırılmış dosyalara referans kalmadı.

## 3 Aralık 2026 — WeakAuras tasarım incelemesi

Kullanıcı WA aşamasını başlattı. Ortak manifest/şablon/adapter sözleşmesi ve
Destruction mekanik/talent matrisi çıkarıldı. Kurulu WA 2.16.3 kaynakları salt
okunur incelendi; Transmission hash'i önceki kayıtla aynı. Immolate aura/cast
ayrımı, shard raw /10 ve yanlış Eradication talent index'i kaynakta görüldü.
Tauri sayfaları web aracından erişilemedi; mevcut snapshot ve yerel WA kullanıldı.
Kod, kurulu addon, kişisel auralar ve oyun değiştirilmedi. Bu kaynak incelemesidir,
canlı kabul değil. Doküman linkleri, 21 talent ID kapsamı ve diff biçimi kontrol
edildi; otomatik ürün testleri yeniden çalıştırılmadı.

## 3 Aralık 2026 — Bridge 0.18.0 Destruction P0 prototipi

Kullanıcı addon güncellemesi ve deneme istedi. Manifest, yerleşik WA şablonları,
`/rb → Auras` review ve Open WA import eklendi. Shard, kendi Immolate ve Conflagrate
izlenir; runtime/API ve kullanıcı gruplarına çakışma kapıları var. Mevcut grubu
korumak için yeniden import no-op; otomatik update/merge bu sürümde yok.

`test_auras.py`, bridge, labels, loadouts (native/recovery dahil), spellbook geçti.
Yerel WA kaynak kodunun power dönüşümü 0/1.7/5 ve charge init akışı da mock API'lerle
çalıştırıldı. Lua string yazım hatası testte bulunup paketlemeden önce düzeltildi.
Bunlar canlı kabul değildir. Yeni Flutter testi koşulmadı; Flutter kaynakları değişmedi.

Oyun klasörü yedeği `backups/before-0.18.0-3c1e4f16/ReboundBridge`; kurulu 13 dosya
son kaynakla hash eşleşti. ZIP yenilendi. Oyun odak/girdisi ve kişisel aura değişikliği
yok. Yeni TOC dosyaları için tam WoW yeniden başlatması, ardından kullanıcı WA import
onayı gerekiyor. İlk gerçek tracker davranışları halen bekliyor.

Web release build başarılı; web içindeki addon ZIP'i, indirilebilir ZIP ve kaynak 13 dosyada eşleşti. Doküman bağlantıları ve diff biçimi kontrol edildi.

## 3 Aralık 2026 — canlı WA import hatası ve 0.18.1

Kullanıcı 16:00:56 kayıtlı `WeakAurasOptions.lua:3018 childData nil` stack'ini
paylaştı. 0.18.0 importu başarılı sayılmaz; parent kurulup çocuklar oluşmadan
Options erişimi hata veriyor. Üretici artık installed graph yerine transport
formatı verir: parent controlledChildren boş, child parent alanı yok; WA bağlar.

Gerçek yerel Transmission install/import coroutine'i mock UI/storage ile çalıştırıldı:
eski payload hatası yeniden üretildi; düzeltilmiş fresh import ve boş-parent update
üç çocuğu kurup bağladı. Bu test canlı render/cast kabulü değildir. Sınırlı 0/3
grup kurtarması onay ve yedekle eklendi; parent-link tamamlığı da kontrol edilir.
Aura testleri geçti, ZIP ve web build yenilendi. 0.18.1 oyun klasörüne kuruldu;
13 dosya kaynakla eşleşti. Yedek: backups/before-0.18.1-7b844e04/ReboundBridge.
Kişisel WA verisine harici yazma yok. Kullanıcı /reload sonrası yeniden deneyecek.

## 3 Aralık 2026 — 0.18.2 görsel shard sınırları

Kullanıcı tam shard sayısını sayıya bakmadan okumak istedi. Kaynak barına dört
ayırıcıyla beş eşit bölüm, yukarı taşınmış sayı etiketi ve mevcut aura için
Update shard view eklendi. Native Power korunur; yeni tracker/child eklenmez.
Tek aura yedeği, konum/trigger/diğer metin koruması, tekrar güncellemede ayırıcı
çoğalmaması ve combat engeli mock testte geçti. Yerel WA import regresyonu geçti.
Web build başarılı, ZIP/web/kaynak eşleşti; kurulu 13 dosya hash ile doğrulandı.
Yedek: backups/before-0.18.2-efe58299/ReboundBridge. Canlı görsel kontrol bekliyor.

## 3 Aralık 2026 — 0.18.3 arayüz sadeleştirme

Kullanıcı tek seferlik shard görünümü için ayrı düğme istemedi. Update shard view,
canlı aura güncelleme ve yeni auraVisualBackups yazımı kaldırıldı. Beş bölüm yeni
importta korunur; güncelleme yolu yalnız Rebound grubunu silip yeniden importtir.
Eski kişisel yedekler silinmedi. Aura regresyonları ve web build geçti; kurulu 13
dosya kaynakla eşleşti. Dosya yedeği before-0.18.3-fd7ad575. Canlı kontrol yapılmadı.

## 3 Aralık 2026 — 0.19.0 Life Tap ve Destruction kapsamı

Kullanıcı eski auralara bağımlı olmayan kapsam istedi. 34 talent/context bağlı
tracker üretildi; Life Tap buff ve düşük mana ayrı. Yerel WA'nın buffed koşulu,
talent-index kontrolü ve import coroutine kodları mock API ile test edildi;
mevcut dört Lua test paketi geçti. Web build ve kaynak/ZIP doğrulaması başarılı.
0.19.0 kuruldu; 13 dosya hash eşleşti. Yedek before-0.19.0-b8bad942.
Canlı oyun denemesi yapılmadı; aura/gear kapsamının kalan açıkları matriste yazılı.

## 3 Aralık 2026 — 0.20.0 WW/Frost paketleri (arka plan)

Aktif-spec registry ve bağımsız gruplar; 42 talent denetimi; Frost eski WA indeksleri
katalogla düzeltildi. WW son başarılı cast hatırlatıcısı (1 custom TSU), Hit Combo
native buff; Frost altı ayrı rune/proc/CD. Ayrıntı: [spec audit](WEAKAURAS_SPEC_AUDIT.tr.md).

Aura, bridge, loadouts/native/recovery, labels, spellbook mock testleri geçti.
Rune prototype, CLEU forwarding, üç spec gerçek Transmission coroutine testleri
kurulu WA kaynak kodunu mock client/UI ile yürüttü; oyun içi kabul değildir.
Web build ve source/ZIP/build-ZIP/kurulu13dosya eşleşmesi geçti.
Kurulum yedeği `backups/before-0.20.0-bcb0a1ad/ReboundBridge`. Yeni dosya/TOC sırası
üzerinden değişiklik yok; `/reload` içerikleri yükler. Oyun öne getirilmedi,
SavedVariables değişmedi. Commit/push yok. Eligibility, aura ID ve görsel yerleşim
canlı kontrolleri kullanıcıya bırakıldı; bütün spec kapsamı iddia edilmedi.

## 3 Aralık 2026 — 0.21.0 / tüm 36 spec (arka plan)

Kullanıcı tüm class/spec paketlerini istedi; hiçbir spec popülerliğe göre atlanmadı.
33 paket offline üretici/rule/evidence snapshot'ıyla eklendi; ilk üç özel paket ve
UID'leri korundu. 985 tracker, 756 talent envanteri. Bütün özel mekanikler bitmiş
sayılmadı; per-spec açık işler ve review-required talentler raporda.
Healer ownOnly/group count/earliest expiry; native Stagger99; ek DK rune paketleri;
sabit grid ve iki satırlı kısa etiketler. Menü aktif spec'in paketini seçiyor.

`test_aura_catalog.py`, `test_auras.py <yerel WA yolu>`, bridge, loadouts/native/
recovery, labels ve spellbook geçti. Gerçek kurulu WA Transmission koduyla 36 grup
aynı mock store'da birlikte kuruldu; ad/UID çakışması yok. Gerçek Power/Stagger/Rune,
solo-party-raid iteration ve CLEU forwarding kaynak kodu mock ortamda test edildi.
Bu tur hiçbir canlı oyun testi yapılmadı. Web build geçti. Kaynak/ZIP/builtZIP ve
kurulu13dosya doğrulandı. Kurulum yedeği `backups/before-0.21.0-8370b8ba/ReboundBridge`.
Yeni TOC dosyası yok; mevcut0.20kurulumda /reload yeterli. Oyun odağı/girdisi,
SavedVariables, kişisel WA veya .vscode değiştirilmedi. Commit/push yapılmadı.

## 3 Aralık 2026 — Git gönderimi ve 0.21.1 ayrıntılı inceleme

İlk paketler origin/main'e `47af6c7` ile gönderildi; .vscode/yedekler hariç.
Ardından 36 paketin source/manifest/WA adapter kontrolleri yapıldı. Üç doğrulanmış
kusur düzeltildi: DK rune açlığını spell CD sanma; ilk3paketin768yükseklikte taşması;
review sırasında spec değişince yanlış açıklamayla paket açılması. Regresyonlar
native WA source-backed ve mock client testleriyle geçti. Ayrıntı ve 36satırlı
kapsam `WEAKAURAS_REVIEW.tr.md`. 306 bağlı / 450 review-required talent; hiçbir
sayı canlı veya mekanik eksiksizlik kabulü değildir.

Aura/catalog, bridge, loadouts/native/recovery, labels, spellbook testleri ve web
build geçti. Kaynak/ZIP/buildZIP/kurulu13dosya eşleşti. Addon0.21.1 yedekli kuruldu:
`backups/before-0.21.1-5d83876b/ReboundBridge`. Oyun odağı/SavedVariables değişmedi.
Düzeltmeler ayrı commit ile aynı origin/main'e gönderim için hazırlandı.
