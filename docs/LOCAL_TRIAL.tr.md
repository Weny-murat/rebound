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

## 4 Aralık 2026 — WW etiket sadeleştirme / web

WW spell isimleri ikon altından kaldırıldı, süre/stack korunup son saldırı uyarısı
ikon içine taşındı; grid48x48, WW manifest3, addon0.21.2. Kullanıcı import metninin
Lua hatası değil custom-code uyarısı olduğunu açıkladı. Aura/catalog testleri ve
web build geçti; kurulu13dosya hash eşleşti; yedek before-0.21.2-18ffd303.
Lokal8085 sunucusu gizli arka plan sürecinde HTTP200 döndürdü. Oyun odağı/girdi yok.
Git commit/push yapılmadı; yeni görünüm canlı kabul edilmedi.

## 4 Aralık 2026 — 0.21.3 ortak etiket politikası

Kullanıcı WW özel yaklaşımı yerine tüm spec'lerde isim etiketsiz görünüm istedi.
Builder bütün36spec'e48x48grid ve dış isim etiketsiz ikon uygular; süre/stack/uyarı
korunur. Channel ismi kaldırıldı; kaynak/hedef anlamı korunur. Manifestler v4.
Aura/catalog testleri, yerel WA source-backed mock kontrolleri ve web build geçti;
kurulu13dosya ve ZIP'ler kaynakla eşleşti. Yedek before-0.21.3-7b5fd90e.
Oyun odağı/SavedVariables değişmedi; canlı görsel kabul ve Git gönderimi yapılmadı.

## 4 Aralık 2026 — Learning UI canlı kısayol kontrolü

Kullanıcının açık izniyle çalışan Monk istemcisi öne getirildi. `/rb` menüsünde
Show bindings kutusu zaten işaretliydi. Learning UI ilk tıklamada değişiklik
yapmadan native yerleşim önizlemesini açtı; ikinci tıklamada başarılı uygulama
mesajı geldi. Panel kapatıldıktan sonra alttaki ElvUI butonlarında normal
Q/E/R/F/G/S ve Shift etiketleri görsel olarak doğrulandı. Uygulama Rebound ElvUI
profiline geçti ve önizlemedeki mevcut atamaları yerleştirdi. Spell kullanımı,
combat veya spec geçişi denenmedi; WA kabul testi değildir. Addon kaynak kodu
değişmedi. İki aşamalı aynı düğme akışı kullanıcı açısından belirsiz kalıyor.

## 4 Aralık 2026 — 0.21.4 uygulanabilir önizleme ve çerçeveler

Learning UI → Apply etiket geçişi eklendi. Party/raid solda, player/target ve
pet/targettarget bar alanının üstüne taşındı. Bridge lifecycle ve native/loadouts/
recovery mock testleri, paketleme ve web build geçti. Kurulum yedekli yapıldı,
kaynak dosyalarının hashleri eşleşti (before-0.21.4-ed64a3a5). Bu sürümde canlı
party/raid görünümü doğrulanmadı; önceki 0.21.3 kısayol gözlemiyle karıştırılmamalı.

## 4 Aralık — genel öneri sıralaması regresyonu

WW örneği üzerinden ortak suggest motorunda utility aksiyonlarının normal havuzu
atladığı bulundu. Tüm spec'ler için düzeltildi; shared role/mouse/kilit ve optional
hazırlık istisnaları korundu. 36 spec katman kontrolü, WW 2/3/4 kilit/excluded
regresyonları dahil 91 Flutter testi geçti. Analyze temiz, lokal web build başarılı.
Tarayıcıdaki kişisel profil yeniden yazılmadı; kullanıcı Generate ile günceller.
Canlı oyun testi veya push yapılmadı.

## 4 Aralık — opsiyonel aksiyon katman istisnasının kaldırılması

Kullanıcının eklediği opsiyonel aksiyonların boş Shift tuşlarını atlayıp Alt'a
geçmesine yol açan ayrı havuz da kaldırıldı. Bütün dahil aksiyonlar aynı aday
listesini kullanır; priority, inclusion ve tuş uygunluğu ayrı sorumluluklardır.
36 spec üzerinde opsiyonel seçimler, exclusions ve preserve true/false ile
alt katmanda boş uygun tuş kalmaması kontrol edildi. 92 Flutter testi geçti.
Kişisel kayıtlı profil otomatik yeniden dağıtılmadı; Generate ile güncellenir.

## 4 Aralık — öneri denetimi

Ortak rol hareket filtresi, macro rol/kilit aktarımı ve yeni spec tercih devralma
hataları düzeltildi. 95 Flutter testi ve analyze geçti; rapor
RECOMMENDATION_AUDIT.tr.md. Denetim client kabulü değildir; oyun kontrol edilmedi.

## 4 Aralık — party/raid çakışması canlı tekrar kontrol

Açık Monk istemcisinde /moveui Party Frames'ın Shift barını örttüğünü gösterdi.
Kurulu LearningGuide güncel kaynakla hash eşleşiyordu; mevcut yerleşim eskiydi.
/reload, /rb ui önizlemesi, Apply sonrası Party solda göründü. /moveui ile Party,
Raid ve Raid40 sınırlarının sol alana taşındığı ve barlarla kesişmediği doğrulandı.
1922×1112 pencere: grup alanları x17–561/y605–781; barlar x704–1217/y997–1084.
Move UI tekrar kilitlendi. Gerçek raid katılımcıları/combat denenmedi. Kod değişmedi.

## 4 Aralık — 0.21.5 classbar/castbar düzeltmesi

Native/loadout/recovery ve bridge mock testleri geçti. Yeni test: WA chi varken
ElvUI classbar kapalı, tracker yok/Never load olduğunda fallback, combat erteleme,
castbar anchor ve classbar detach ayarları. Yedek before-0.21.5-c8c17296.
Açık istemcide eski çift chi görüldü; karakterin senaryosu ilerlediği için reload
ve Apply yapılmadı. Yeni görünüm canlı doğrulanmış sayılmamalı.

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


### 6 Aralık 2026 — Retri WA/Plater ve hareket önerileri

Salt-okunur SavedVariables incelemesinde Retri grup+30çocuk v7; 284px Holy Power
ve kısa Crusader Strike/Judgment CD adayları bulunuyordu. Son v8 paketi kullanıcının
eski importuna otomatik uygulanmamış. İstemci karakter seçimindeydi; oyuna girdi
verilmedi. Modern WA placement kodunda BOTTOM anchor doğrulandı; gerçek placement
metotlarıyla bütün Retri üçlü→ikili→tekli altkümeler mock frame ortamında çakışmasız.
Metin bandı regresyonu Havoc gibi center+bottom iki etiket çakışmasını yeniden
üretti; v9 üst/alt etiket ayrımı bunu giderdi. Canlı font/combat görüntüsü bekliyor.

Plater kurulu kaynak side4=sağlık altı, side8=sağlık üstü. Kaynak profilden
side4 devralmak cast alt alanında isim çakışmasına yol açabiliyor. Rebound profilv2
side8/y3 isim ve order3 cast altı alanını açıkça seçiyor. Canlı kalabalık hedef
kabulü yapılmadı. Kişisel kayıtlar/profiller diskten değiştirilmedi.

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

## 7 Aralık — iş bilgisayarı addon kurulumu / 0.22.6

Kullanıcı addon güncelleme ve bulunan düzeltmeleri istedi. Schema86 boş-grup
Review hatası düzeltildi: desteklenmeyen Complete WA import düğmesi yerine
false + manuel export/remove/reimport açıklaması döner; legacy26 onarımı korunur.
Yeni test_aura_review.py her iki şemayı, import çağrılmamasını ve kişisel verinin
korunumunu mock ile doğrular. Templatev9 değişmedi; mevcut v9 tekrar import istemez.
Import açıklamaları custom Lua CD filtresini de belirtir. README/STATUS/FEATURE/
WEB_PLAN/ROADMAP ve kullanıcı/kabul kılavuzu sürüm ve WA port bilgileri güncellendi.
Hareket audit üreticisi ve çıktısındaki ileri parmak hard-filter iddiası düzeltildi.

Review/auras (kurulu26kaynaklarıyla)/catalog/import_payload/ui_policy/loadouts
mock kontrolleri geçti. Flutter kaynakları önceki turdaki99test/analyze/4536audit
sonrasında değiştirilmedi. Addon13dosya hash kontrolüyle kuruldu; eski0.21.8 yedeği
backups/before-0.22.6-c8ec5cc2. ZIP yeniden üretildi. Oyun girdisi, SavedVariables,
kişisel WA veya üçüncü parti addon değişikliği/push yok. Önceki BuffTrigger900
üçüncü parti GUID hatası bu Rebound düzeltmesinin kapsamına alınmadı.

Lokal Flutter web build başarılı; build/web indirme ZIP’i kaynak ZIP ile hash
eşleşti. Deneme: /reload → /rb Learning UI → Apply; eski WA paketini v9 için
ilgili grup bazında yeniden import. Web Ctrl+F5 → Generate → import.

## 7 Aralık — 0.23.0 sade günlük import akışı

Ana /rb ekranında Import text + Settings & recovery + Sets; eski tanılama,
macro/Auras, tercih ve restore araçları gelişmiş görünümde. Draft korunur.
Preview, raw ve named payloadı Loadouts tam review ekranına taşır. Review/Save
çift tıklaması kaldırıldı: inceleme açılışta hazırlanır; Apply Save+Apply yapar.
İsim/native tercih değişiminde inceleme yenilenir; stale review, geçersiz payload,
combat/spec/kapasite ve rollback kuralları korunur. importNativeBars tercihi
hatırlanır; click-only native ister. Hata halinde onaylanan set kaydedilmiş
kalabilir, başarı mesajı yerine mevcut hata gösterilir. WA/Plater otomatik import
veya overwrite edilmez; bu sürüm ilk sadeleştirme adımıdır.

Günlük native importta unitframe/general/auras/pet ve ElvAB dışı moverlar korunur;
ana barlar yeni binding/fixed-compact düzenini izler. Açık Learning UI Apply
bilinçli yeniden kurulumdur, görünümü sıfırlar. Loadouts Recovery altındaki
restore/capture araçları varsayılan gizlidir. Templatev9 değişmedi.

Yeni test_simple_flow: advanced görünürlük, preview sırasında işlem olmaması,
tek Apply kaydet/geçiş, hatırlanan tercih, bozuk payload ve kişisel mover korunumu
PASS. Native/recovery/workflows/loadouts/import/UIreview testleri PASS (mock).
Addon0.23.0 yedekli kuruldu: backups/before-0.23.0-233f8eb7; dosya hashleri eşleşti.
Web build başarılı. Canlı görünüm/kullanım kabulü yok; oyun girdisi/push yok.
Kullanıcı /reload → /rb → paste → Preview → Apply ile deneyebilir.


## 7 Aralık — iş bilgisayarı addon kurulumu / 0.22.6

Kullanıcı addon güncelleme ve bulunan düzeltmeleri istedi. Schema86 boş-grup
Review hatası düzeltildi: desteklenmeyen Complete WA import düğmesi yerine
false + manuel export/remove/reimport açıklaması döner; legacy26 onarımı korunur.
Yeni test_aura_review.py her iki şemayı, import çağrılmamasını ve kişisel verinin
korunumunu mock ile doğrular. Templatev9 değişmedi; mevcut v9 tekrar import istemez.
Import açıklamaları custom Lua CD filtresini de belirtir. README/STATUS/FEATURE/
WEB_PLAN/ROADMAP ve kullanıcı/kabul kılavuzu sürüm ve WA port bilgileri güncellendi.
Hareket audit üreticisi ve çıktısındaki ileri parmak hard-filter iddiası düzeltildi.

Review/auras (kurulu26kaynaklarıyla)/catalog/import_payload/ui_policy/loadouts
mock kontrolleri geçti. Flutter kaynakları önceki turdaki99test/analyze/4536audit
sonrasında değiştirilmedi. Addon13dosya hash kontrolüyle kuruldu; eski0.21.8 yedeği
backups/before-0.22.6-c8ec5cc2. ZIP yeniden üretildi. Oyun girdisi, SavedVariables,
kişisel WA veya üçüncü parti addon değişikliği/push yok. Önceki BuffTrigger900
üçüncü parti GUID hatası bu Rebound düzeltmesinin kapsamına alınmadı.

Lokal Flutter web build başarılı; build/web indirme ZIP’i kaynak ZIP ile hash
eşleşti. Deneme: /reload → /rb Learning UI → Apply; eski WA paketini v9 için
ilgili grup bazında yeniden import. Web Ctrl+F5 → Generate → import.

## 7 Aralık — 0.23.0 sade günlük import akışı

Ana /rb ekranında Import text + Settings & recovery + Sets; eski tanılama,
macro/Auras, tercih ve restore araçları gelişmiş görünümde. Draft korunur.
Preview, raw ve named payloadı Loadouts tam review ekranına taşır. Review/Save
çift tıklaması kaldırıldı: inceleme açılışta hazırlanır; Apply Save+Apply yapar.
İsim/native tercih değişiminde inceleme yenilenir; stale review, geçersiz payload,
combat/spec/kapasite ve rollback kuralları korunur. importNativeBars tercihi
hatırlanır; click-only native ister. Hata halinde onaylanan set kaydedilmiş
kalabilir, başarı mesajı yerine mevcut hata gösterilir. WA/Plater otomatik import
veya overwrite edilmez; bu sürüm ilk sadeleştirme adımıdır.

Günlük native importta unitframe/general/auras/pet ve ElvAB dışı moverlar korunur;
ana barlar yeni binding/fixed-compact düzenini izler. Açık Learning UI Apply
bilinçli yeniden kurulumdur, görünümü sıfırlar. Loadouts Recovery altındaki
restore/capture araçları varsayılan gizlidir. Templatev9 değişmedi.

Yeni test_simple_flow: advanced görünürlük, preview sırasında işlem olmaması,
tek Apply kaydet/geçiş, hatırlanan tercih, bozuk payload ve kişisel mover korunumu
PASS. Native/recovery/workflows/loadouts/import/UIreview testleri PASS (mock).
Addon0.23.0 yedekli kuruldu: backups/before-0.23.0-233f8eb7; dosya hashleri eşleşti.
Web build başarılı. Canlı görünüm/kullanım kabulü yok; oyun girdisi/push yok.
Kullanıcı /reload → /rb → paste → Preview → Apply ile deneyebilir.

## 7 Aralık 2026 — 0.24.0 addon Plan (mock doğrulama)

Kullanıcı tek yerden kontrol için geliştirmeyi onayladı. Web korunarak Plan
addona taşındı; üç yeni Lua dosyası ve per-character PlannerDB TOC kaydı eklendi.
36 spec/900 senaryoda Dart-Lua exact priority/assignment parity geçti; bunlar
varsayılan ve tek talent varyantları, bütün talent kombinasyonlarının kanıtı değil.
Planner UI mock testleri gerçek oyun yazımı olmadığını, lock/exclude/parked talent,
spell filtreleme, set decode, reset/spec izolasyonunu doğruladı. Simple flow ve
import/native/loadouts/recovery mock kontrolleri geçti. Canlı UI testi yapılmadı.

16dosya hash eşleştirilerek kuruldu; yedek backups/before-0.24.0-02a47e2f.
Flutter web build ve ZIP hash eşleşmesi başarılı. Tam oyun restart gerekir.
Custom macro/click-only/practice/var olan seti taslağa yükleme henüz taşınmadı.
Git push, SavedVariables değişikliği veya oyun girdisi yapılmadı.

## 7 Aralık — 0.24.1 doğrudan hareket ataması ve klavye

Kullanıcı A→Strafe Left akışını bulamadı, klavye görünümünü yetersiz buldu.
Altı hareket aksiyonu seçili tuşun hemen altında; aynı tuştaki eski hareket atomik
olarak değiştirilir, spell çakışması açık hata verir. Clear key hareketi de kaldırır.
Şaşırtmalı sıralar, modifier kapları, büyük ikon/renkli seçili key ve aksiyon başlığı.
Mock kullanıcı akışı/çakışma testleri ve 900 parity senaryosu geçti. Canlı görsel
kabul yapılmadı. 16dosya hash doğrulamasıyla kuruldu; yedek before-0.24.1-f8448045.
Web build ve paket yenilendi. Push/oyun girdisi/SavedVariables müdahalesi yok.

## 7 Aralık — 0.24.2 referans klavye görünümü

Kullanıcı gönderdiği ekran görüntüsündeki tam klavye/tuşu dolduran ikon yaklaşımını
istedi. PlannerUI tam Q silueti, F/navigation/mouse alanı, full-key texture, köşe
label ve hareket glyph'lerine geçti. Geniş manuel key whitelist; F8 reserved.
Generate havuzu değişmedi. Noktalama/sistem tuşlarının bir kısmı read-only bağlam.
Planner UI/import_payload (native/recovery/loadouts dahil) mock PASS;900parityPASS.
Canlı görsel kontrol yok. Hash doğrulanarak kuruldu; backup before-0.24.2-829cf5c6.
Web build başarılı, push/oyun girdisi yok. /reload ile denenebilir.

## 7 Aralık — 0.24.3 kompakt taslak görünümü

Kullanıcı gereksiz klavye alanları kesilmiş yeni referans gönderdi. /rb artık
kompakt preview; dolu spell/movement ikonları,38px/1px çerçeve, ince toolbar ve
yarı saydam zemin. Edit keys tam editör; ikon tıklamak seçili tuşla açar.
Boş satırlar kırpılır; yatay geometri ve modifier mouse sırası korunur.
Compact view draft'tır, secure combat bar/aktif binding overlay değildir.
Mock görünürlük/layer/edit ve önceki UI/native regressions PASS;900parityPASS.
Canlı görsel kabul yok. Backup before-0.24.3-40aeb9dd; dosya hashleri ve web build
başarılı. /reload ile denenebilir. Push veya oyun girdisi yok.

## 7 Aralık — 0.24.4 menü stili ve Learning UI erişimi

Eski panel/planner/set düğmelerine ortak düz koyu stil. Kompakt panel ve geniş
editörde doğrudan Learning UI / ElvUI girişi; temiz review ekranında Apply Learning
UI, Refresh preview, Back to planner. /rb ui aynı yol. Mock readonly review,
explicit Apply, re-review ve import/planner regresyonları PASS; canlı kabul yok.
Yedek before-0.24.4-70763a7c;16dosya hash eşleşti; web build PASS. Push/oyun girdisi yok.

## 7 Aralık — 0.24.5 özgün tema yüzeyi

Kullanıcı standart addon yerine asset/ElvUI benzeri tasarım istedi. Özgün64x64
ThemeSurface.tga ve üretici eklendi; panel/button/input/close/keycap teması
planlayıcı, bridge ve loadouts'ta tutarlı hale getirildi. Third-party artwork yok.
Mock simple_flow/planner_ui PASS, canlı görünüm henüz denenmedi.17dosya hash
kurulumu, backup before-0.24.5-67220596, web build PASS. Yeni texture için tam
restart önerildi. Push/oyun girdisi yok.

## 7 Aralık — kullanıcı görünüm onayı ve Git teslimi

Kullanıcı 0.24.5 görünümünü onaylayıp Git'e gönderilmesini istedi. Bu onay yalnız
arayüz görünümü içindir. Biriken planner/import/tema/WA Review kaynakları ve
üreticiler/testler/paket/dokümanlar teslim ediliyor. Planner900parity, planner_ui,
simple_flow, aura_review, import_payload zinciri PASS; addon ZIP birebir kaynak
kontrolü PASS. Kişisel .vscode ve yerel veriler commit dışında.
