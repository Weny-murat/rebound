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

## 7 Aralık — 0.25.0 ilk iki öncelik

Separate Raid/M+ migration/drafts, saved-set Edit/Save/Save as, last applied record
edit, previous draft restore;12slot Utility spell/Mage flyout editor ve utility-only
set. Imported macro bodies opaque korunur; item/mount/macro authoring sonraya.
Yeni planner_sets testleri roundtrip/opaque preservation/atomik hata/UI/preferences
PASS;900parity, simple_flow/import_payload zinciri PASS. Hepsi mock; canlı kabul yok.
17dosya hash kurulumu, backup before-0.25.0-0abf1b11; web build PASS, üç paket
kaynak eşleşmesi doğrulandı. Oyun girdisi/push yapılmadı; /reload ile denenebilir.

## 7 Aralık — 0.26.0 mount picker ve macro Utility

Rebound mount listesinden rightclick roles→Utility; Smart mount koşulları;
custom macro draft/equipment templates; named-setV5 typedUtility macro taşıması.
Mock test_mount_utility actual addon Apply→macro→Bar6→repeat→restore ve mevcut
planner/import/simpleflow regressions PASS. Gerçek binme/uçuş denenmedi.
17dosya hashkurulum backup before-0.26.0-338e9669;webbuildPASS;push/oyun girdisi yok.

## 7 Aralık — 0.26.1 kullanıcı tema gerilemesi bildirimi

Yeni ekranlarda eski görünüm bildirildi. Plain Button factory, template region
stripping ve tek seferlik input stripping düzeltildi. test_theme + UI/native
mock regressions PASS; canlı görsel onay yok. Kurulum yedeği
before-0.26.1-86a092b3;hash/webbuildPASS. /reload;push/oyun girdisi yok.


### 7 Aralık — 0.26.2 Utility akışı ve canlı test sınırı
WoW ana ekranı görüldü; menüler açılmadan kullanıcı girdisi algılandı. Kullanıcı
oyunu öne getirmemeyi istedi; başka oyun girdisi verilmedi. Utility/Mount/Macro
canlı görünümü doğrulanamadı. Kodda mount seçimi sonrası zorunlu ikinci slot adımı
kaldırıldı; ilk boş slota eklenir, compact draft Utility ikonlarını gösterir.
MountUtility ve theme mock testleri PASS; gerçek istemcide macro oluşumu/Bar6 ve
üç pencerenin görsel kabulü hâlâ bekliyor.


### 7 December — 0.27.0 Backdraft observation prototype
Installed Details source v7.3.5.5572/core130 was read; optional segment snapshots
use its current-combat/actor APIs without mutation. Mechanic replay/UI, RB
planner/set/Utility/native/recovery/theme mock checks passed. All Lua files parse
under Lua5.1. 19 addon files installed and hash-checked; package matches source.
Backup before-0.27.0-9fa559da. No game input or live-server acceptance. User must
restart the client for new files and run the guided Backdraft sequence; Copy
report is anonymous JSON for analysis, not a WoW import string. Numeric talent
reduction remains unverified because the local reference has a placeholder.


## 2026-12-07 — VMware arka plan girdi denemesi

Kullanıcı guest Windows kilidini manuel açtı. vmrun captureScreen ile masaüstü,
runProgramInGuest ile açılan boş Not Defteri doğrulandı; host odağı değiştirilmedi.
typeKeystrokesInGuest denemesi "Insufficient permissions in the host operating
system" hatası verdi. Sonraki ekran görüntüsünde Not Defteri hâlâ 0 karakterdi.
Ekran okuma ve guest uygulama başlatma başarılı; klavye/fare ve canlı WoW testi
başarılı sayılmıyor. Güvenlik ayarı veya yetki değişikliği yapılmadı.

RunAs komutunu kullanıcı çalıştırdı; sonuç dosyası 17:17:14 itibarıyla aynı host izin hatasını içeriyor. Yeni görüntüde Not Defteri boş. Yönetici başlatma önerisi çözüm olmadı; alt sürecin token bilgisi kaydedilmedi. VMAuthdService Running. Alternatif vmcli MKS query şifreli VM için stdin parola okuma hatası verdi; deneysel kod kaldırıldı. Canlı oyun testi yapılmadı.


### VMware MKS çözümü — arka plan klavye girdisi doğrulandı

vmrun guest credentials olmadan da izin hatası verdi. vmcli MKS query,
pywinpty 3.1.2 ile görünmez konsol oturumunda kayıtlı DPAPI parolasıyla başarılı
(exit 0). Aynı yoldan sendKeySequence a çalıştı; yeni captureScreen görüntüsünde
Not Defteri bir a ve 1 character gösterdi. Host odağı değiştirilmedi, Windows
admin yetkisi yükseltilmedi. tools/vmware-mks-probe.py yalnız query/test-key kabul
eder, 20 saniye sınırı vardır, ham konsol ve parola çıktısı basmaz. Paket yalnız
ignored build/vm-access/python-deps içinde. Bu gerçek guest klavye denemesidir;
oyun, fare, modifier kombinasyonları veya addon canlı kabul testi değildir.


## 2026-12-08 — VM WoW girdi ve addon kurulumu

Destruction karakteri görüldü. sendKeySequence enter adı harf olarak yazılıyor;
HID 40 denemesi sohbet açmadı. Literal CR sohbeti açtı, /rb yazımı görüntüyle
kontrol edilip CR ile çalıştırıldı. Oyun komutu tanımadı; guest süreç/dosya
incelemesi Rebound ve Details'in eksik olduğunu doğruladı. Oyun yolu
C:\Games\Tauri\Legion. Rebound 0.27.0 ve hostta mevcut Legion Details ailesi
kuruldu. 408/408 SHA256 eşleşti, ekstra dosya yok. Kurulum mevcut addonun üstüne
yazmayı reddeder; profiller/SavedVariables korunur. Türkçe regex case folding
nedeniyle ilk arşiv doğrulaması başarısız oldu; case-sensitive kontrolle düzeldi.
Host odağı değiştirilmedi. Yeni addon keşfi için guest oyunun tam yeniden
açılması ve kullanıcının manuel giriş yapması bekleniyor. /rb menüsü ve Practice
henüz canlı kabul almadı. Fare ve combat denemesi yapılmadı.


### Yeniden giriş sonrası canlı açılış

/rb komutu CR + literal metin ile gönderildi, kompakt koyu planner açıldı.
DRAFT: yalnız varsayılan hareket tuşları, Practice/Utility düğmeleri görünür.
Details Damage Done penceresi görünüyor. Generate/Apply yapılmadı. Practice
butonuna kullanıcıdan tek tıklama istendi; arka plan fare kontrolü hâlâ yok.
Mechanic replay ve zincir UI/native mock testleri tekrar geçti. Bu testler canlı
Backdraft kabulü değil; gerçek kayıt henüz alınmadı.

Practice kullanıcı tarafından açıldı: koyu panel, Start test / Previous result /
Copy report / Back görünür, No test recorded yet. Görünür hata penceresi yok.
Seçili Rebellious Felguard eğitim kuklası olarak doğrulanmadı; saldırı yapılmadı.
Görünür Conflagrate tooltip: sonraki iki Incinerate/Chaos Bolt, %30 cast süresi
azaltma, 10 saniye. Yalnız istemci açıklaması kanıtıdır; server davranışı ve
sayısal doğruluk henüz test edilmedi.


Ajan kontrollü Backdraft canlı denemesi tamamlandı: 185.542s, 640 olay, 3 Conflagrate/9 Incinerate. Kullanıcı hedefin kukla olduğunu doğruladı. Ayrıntı: BACKDRAFT_VM_TRIAL_2026-12-08.tr.md. Trigger ve ilk stack tüketimi gözlendi; kalan stackler transport gecikmesi nedeniyle süre sonunda kayboldu. Sunucu bugı doğrulanmadı. Kayıt durum etiketi düzeltildi; mock zinciri geçti; VM kod güncellemesi yedekli kuruldu.


İkinci canlı deneme ve schema2 stat genişlemesi tamamlandı: 155.221s / 802 olay / 44 durum, temiz duruş. Backdraft Incinerate ve CB iki-stack tüketimi gözlendi. Proc stat deltalari +3000/+6574; SimC sabit-rating fixture dönüşümü Sephuz pasif %2 ile uyumlu. Ayrıntı DESTRUCTION_STAT_TRIAL_2026-12-08.tr.md. Sayısal tüm item/talent veya DPS eşdeğerliği hâlâ tamamlanmadı. Mock chain ve yeni sınır testleri geçti; VM modülü yedekli kuruldu.

## 2026-12-08 — üçüncü ölçüm: Chrono ilvl / Life Tap ayrıştırma
Tam link itemlevel ve race tokeni capture eklendi. VM module backup+reload yapıldı.
53.122s/518event/16state, temiz stop; 8 Incinerate, bir Life Tap. Tam link Chrono
ilvl860; local SimC item fixture6573.85 rating vs canlı6574, miktar tutarlı.
Proc oranı/ICD ve ELT yüzde10 hasar eşdeğerliği henüz doğrulanmadı. ELT4noncrit,
baseline2noncrit+2crit; farklı proc/aura koşullarını birleştirmiyoruz.
Analyzer koşullara göre grup ve örnek stddev ekledi; tek örnekte stddev unknown.
Synthetic ownership/crit/aura/schema1/unsafeLua ve mekanik/UI testleri geçti.
Son raw mechanic-saved.lua; önceki stat-second-trial.lua; hepsi ignored build.
Detay: DESTRUCTION_STAT_TRIAL_2026-12-08.tr.md. No commit/push.

## 2026-12-08 — Life Tap ek örnekleri / Immolate
Üç yeni canlı kayıt temiz stop+reload: 122.613s/1269events;94.116s/297;
52.262s/265. LifeTap ek22hit, eş koşullu örnekler hâlâ %10 için yetersiz.
Immolate iki18s uygulama17tick/19fragment; erkenrefresh aura18->23.4s,
localSimC23.4s ile uyumlu. Geçrefresh/kısmitick/%50critfragment açık.
Cast parser tüm spellleri doğru event slotundan kaydediyor; Immolate canlıda
başarılı. Powerdupe filtresi mock geçti ve kuruldu, canlı tekrarı henüz yok.
Analyzer floatnoise/koşuleşleştirme, kaynakveImmolatetimeline eklendi.
Tests passed; no commit/push. Ayrıntı: DESTRUCTION_FOLLOWUP_2026-12-08.tr.md.


## 2026-12-08 — genişletilmiş Destruction ve dört hedef
Canlı VM arka planda; gear/bindings/profil değişmedi, Affliction'a geçilmedi.
Geçici talent seçimleri ayrı yedekle yapıldı ve sonunda yedi orijinal seçim
metadata ile doğrulandı (row4=196408); talentBackup yok, pet yok. Son kontrol
4.859s/1event/1state, stopped, issues boş. İlk restore sonrası hedef olmadığından
yeni kayıt başlamadı; eski run metadata'sı başarı diye kullanılmadı, hedef seçilip
yeni kayıt alındı. Ham son dosya restoration-twentyfifth-trial.lua.

7–20. kayıtlar: channel/pet/guardian/HP/absorb/cooldown/energize kapsamı genişledi.
CDF3kanal45hit; Eradication7s; SoulConduit10shard harcamada2iade; SoulHarvest
tekImmolate16s; DarkPact485424maliyet/1994306absorb; DemonSkin24271/s ve485424cap;
Shadowburn5fragment; MortalCoil nominal485424heal; Circle summon/teleport;
ServiceImp11Firebolt; SupremacyDoomguard9DoomBolt; WreakCD25vs45s. Bunlar tam
katsayı/proc olasılığı kabulü değildir. Rift log0/raw+3fragment tekrarlı görüldü.
Detay ve sınırlar DESTRUCTION_EXTENDED_TRIAL_2026-12-08.tr.md içinde.

21–24. kayıtlar: dörtImp'te3'erFaBIncinerate; Cataclysm4hit/4Immolate;
RainOfFire5hit/hedef; Shadowfury4IMMUNE; HavocConflag2hedef. Yan hedeflerde
Immolate3.90–4.92s ve Havoc6.747/3.948s erken silindi; CB sonra ulaştı. Kukla
reset şüphesi açık; kopyalama bug'ı veya tam AoE başarı hükmü verilmedi.
Detay DESTRUCTION_AOE_TRIAL_2026-12-08.tr.md; kapsam21talent matrisinde güncel.

Recorder planned multi/pet modes, hidden-panel ground mode, guardian ownership,
modern energize suffix, explicit talentbackup restore, current target state;
analyzer anonymous targetDamage/targetTypes/targetAuras eklendi. VM'ye modüller
yedekli aktarıldı; releaseZIP yenilenmedi. test_mechanic_tests.py (UI/planner
zinciri dahil) ve test_mechanic_analysis.py geçti: synthetic, canlı kabul değil.
No commit/push. .vscode ve kullanıcı kayıtları korunuyor.


## 2026-12-08 — reset kontrolü ve kukla kapsamı devamı
Kullanıcı normal düşmana taşımayı erteledi; yalnız kukla testleri istiyor.
26:50.395s/183event/21state, targetTransition. Yan hedefte combat kapanması,
Immolate silinmesi ve tamHP'ye dönüş birlikte görüldü.27:40.503s/129/13,
planlıpet+hedef değişimi; Imp tutarken Havoc10.061s, petpassive sonrasıreset.
28:44.811s/184/35, RoaringBlaze2Conflag+refresh, katsayı kabulü yok.
29:38.018s/129/14, focusHavoc+pet ile tekCB2hedef kopyası doğrulandı.
30:59.992s/461/46, ikiImmolateSoulHarvest20s; CDF4hedefte15'erhit.
31:56.741s/492/37, petDarkPact242712maliyet/997153absorb, playerHP korunuyor.
32:45.622s/360/46, Shadowburn2charge/3.castfail;Rift3charge/4.castfail.
33:51.420s/931/105, ReverseEntropy gerçekmana64988->449988, tam385000.
34:201.750s/2758/126,41Incinerate(7crit),issuesboş. Enbüyük eş hücre
9baseline/16ELT oran1.05551; yerel10% ile karşılaştırma araştırma adayı.
35:49.056s/620/25, SupremacyInfernal+LordFlames3extras; ownedmelee+AoE var.
İlk tersAB girişimi DrainLife sonrasıcombat nedeniyle Start reddetti; ekranda
hata görüldü ve komutdizisiCtrlC ile durduruldu. Bu atışlar test sonucu değil.
Can toparlandı,reload,Recording ekrandan doğrulandı; düzeltilmiş36 devam ediyor.

Sampler target/focus/nameplate/pet can-combat-aura250ms/dedup; mana gerçek
kaynak olayları, guardianSWING_DAMAGE eklendi. Analyzer anonim hedefreset
sinyalleri verir. Export guardianGUID tabloanahtarları da anonimleştirildi.
Synthetic sampler/privacy/foreignguardianmelee/reset testleri ve mechanic/UI
zinciri geçti. Bunlar canlıkabul yerine sayılmaz. Sonlocal descriptions/export
düzeltmeleri mevcutkayıt bitince VM'ye kurulacak. No commit/push.
Ayrıntı DESTRUCTION_RESET_TRIAL_2026-12-08.tr.md ve kapsam matrisinde.

36 tamamlandı:253.6s/3044event/121state,41Incinerate8crit,issuesboş.
Ters sırada enbüyük eşhücre10/10örnek,oran1.11930;34'teki1.05551tekrarlanmadı.
ELT%5bug iddiası yok; iki farklıbuff koşulunu körlemesine havuzlama yok.
Orijinal7talent,backupfalse,petyok metadata doğrulandı. Soncleanupcan toparlama,
descriptions/export kurulumu ve37metadata kontrolü devam ediyor.

37 sonkontrol:6.202s/5event/1state stopped,issuesboş,original7talent,
backupfalse,petyok,HP2427121/2427121,absorb0. Sonmodule yedekli kuruldu ve reload.
Client235156/235157açıklaması10%. VMidle,aktifkayıtyok. Gitdiffcheck geçti.
ReleaseZIP/commit/push yok. Destro niceliksel açıklar kapsam matrisinde;
Affliction'a geçilmedi. Güncelhandoff SHARED_MEMORY'de tekduruma getirildi.


## 8 Aralık 2026 — Destruction katsayı/proc/artifact devamı (38–52)

VM arka planda; host focus/mouse değiştirilmedi. Artifact897/35puan/3relic ve
fullgear statlar yerel735-02 ile eşleştirildi. SimC JSON'daki eksik görünen
weapon intellect debug toplamıyla çözüldü, server stat bug'ı değildir.
Rain haste20.64%6tick /38.74%5tick, model8; pet-maintained primary reset yok.
Roaring ikinciConflag birikimi28/51'de referanstan ayrıldı. Rift üçvaryant
katsayısı yaklaşık+%15; Imp kontrolü eşleşiyor. LordFlames600s expiry ve iç/dış
summon dalları gözlendi. DimensionRipper2erkencharge/85uyguncast; oran kabulü yok.
52CDF15+45hit/splashyarım, Harvest16s, DrainLife6xbrütheal doğrulandı.
Ayrıntılar: [katsayı raporu](DESTRUCTION_COEFFICIENT_TRIAL_2026-12-08.tr.md).
Analyzer/charge/coefficient synthetic testleri ve mechanic/UI zinciri geçti;
canlı tam kabul değildir. Affliction'a geçilmedi, commit/push/ZIP yenileme yok.

Temizlik53: orijinal7talent metadata eşleşti, backupPending=false, pet=false,
HP2427121/2427121;5.24s hasarsız kayıt. Geçici test düzeni bırakılmadı.


## 8 Aralık — Rain of Fire paylaşım paketi

[İngilizce hata raporu](RAIN_OF_FIRE_BUG_REPORT.en.md) hazırlandı. Ignored
build/bug-reports/rain-of-fire-report.zip içinde gerçek42/45olaylarının anonim
seçimi, ikiSimCprofil/çıktısı, hashler ve24sMP4var. Video oyun ekran kaydı değil,
gerçeklog zamanlarının açıkça etiketlenmiş animasyonu; referans yalnız8tick
sayısıdır. MP4decode288frame/24s doğrulandı. Oyun kontrolü/yayın/push yapılmadı.


## 8 Aralık — gerçek oyun videosuna geçiş, bekleyen imleç adımı

Kullanıcı loganimasyonunu reddetti; gerçekVMekran kaydı hazırlandı. WTF ve
ikiaddon dosyası yedeklendi; diğeraddonlar kapatılıp karakter/pet-sahip adları
gizlendi. Geçici observer gerçekCLEU42223olaylarını ekranda gösterir. VMconsole
interactive oturumunda gdigrab1360x940video doğrulandı; hostfocus alınmadı.
İki @cursor denemesi cast oluşturmadı, yeni hasar kanıtı değildir. Kullanıcıdan
imleci kukla zeminine bırakması istendi. Petpassive/follow; çekim görünümü aktif,
restoration bekliyor. Devam/geri yükleme ayrıntıları SHARED_MEMORY içinde.


## 8 Aralık — gerçek oyun videosu tamamlandı

İki36s gerçek VM çekimi: baseline20.6431%cast haste/6hit, Berserking38.7396%/5hit.
Cast sonrası hasteproc var; sabithaste deneyi olarak sunulmadı. İkinci seçili
kukla aynı alanda dolucanlı hedef; zemindeki alan sabit. Ekrandaki11vuruşun
hepsi nativeWoWCombatLog ile eşleşti. İsim/sohbet gizli, diğeraddonlar kapalı;
logpaneli gerçekCLEU42223filtresi, nativechatsekmesi değil.72s video, iki kaynak,
anonimlog/JSON, SimCdosyaları ve rapor build/bug-reports/rain-of-fire-gameplay-report.zip
paketinde. Eski animasyon hariç. Decode ve başlangıç/orta/son kareler doğrulandı.
Addon/CVar/logging durumu ve orijinalmodül/Toc geri yüklendi;15AddOns.txt hash
birebir eşleşti. Petbuff kaldırıldı, talent/gear değişmedi. UI dönüşü görüldü.
Sonrasında guestinteractive oturum erişilemez oldu; kalan dosya kontrolü arka
planda tamamlandı. Yayın/push yok. SavedVariables captureState inactive/restored.


## 8 Aralık — paylaşım videosunun kırpılması

Kullanıcı isteğiyle üst Class Hall şeridi ve sağdaki Windows etkinleştirme yazısı
kırpıldı. İki36s çekim1000x912; birleşikvideo72s ve vuruş zamanları değişmedi.
Combat-log paneli ve kuklalar korundu. Clean-report ZIP, rapor ve hashler yenilendi;
full decode ve örnek kare kontrolü geçti. Oyuna müdahale edilmedi.


## 9 Aralık — native Combat Log çekimi hazırlığı (bekliyor)

Kullanıcı özel CLEUpanelini reddetti; logdaki/portraitteki isim serbest, başüstü
isim kapalı. GünlükayrıWTF/modül yedeği alındı. NativeChatFrame2 My actions
penceresi büyütüldü; satırlar yenidenformatlanmıyor/üretilmiyor. Petsiz;
Grimoire ekhasarı için DemonicPower kaldırıldı. BirConflagrate ile nativeolay
satırları görünür doğrulandı. İlkRaincast gerçekleşmedi, kanıt değildir.
VMimlecini kuklazeminine koyması kullanıcıdan istendi; cevapbekleniyor.
Geçicigörünüm aktif, geriyükleme çekimsonunda; ayrıntılar SHARED_MEMORY içinde.


## 9 Aralık — native kayıt eşleştirmesi ve görüş hattı engeli

08:39 native trial54: tek Rain of Fire, dört hedefte altışar hasar olayı.
Ana hedefte etki bitmeden reset görülmedi; yan hedeflerde aura değişimleri var.
Başlangıç SP37105/haste%19.212219; statik SimC735-02 karşılığı8tick.
08:45 temiz görüntünün dosya logu reload sonrası durmuştu; aynı denemenin ham
kanıtı olarak eşleştirilmedi. LoggingCombat(true) açıkça yeniden etkinleştirildi.
08:50:48.986 denemesi ham logda Target not in line of sight ile başarısız;
video bug kanıtı değildir. Kullanıcıdan geçerli zemine tekrar imleç bekleniyor.
Geçici nativeUI ve dosyalog aktif; geri yükleme henüz yapılmadı. Önceki paket
parçaları final kayıtla eşleşmiyor, teslim edilmemeli. Git gönderimi yok.


## 9 Aralık — native video ve ham kanıt paketi tamamlandı

Önceki eksik-log teşhisi düzeltildi: 08:45:04.028 castinin satırları sonraki
okumada dosyada bulundu; diske yazma gecikmesi varmış. Temiz native videodaki
ilk8 ve son16 hasar sayısı bu castin24 orijinal satırıyla eşleşti. Sonraki
08:50 görüş hattı başarısızlığı ve yeniden deneme bu videonun sonucu değildir.
Dört hedefe6tick; seçili C54B6 hedefinde erken aura kaybı yok, diğerlerinde
ara aura yenilenmeleri var. SimC statik başlangıç referansı8tick; tamDPS veya
sabit-procsuzhaste kanıtı değil. İngilizce rapor sınırları açıkça belirtiyor.
36sn1000x912 native kayıt, ham seçili satırlar, türetilmişJSON, gerçekSimCçıktıları
veSHA256 ile build/bug-reports/rain-of-fire-native-report.zip oluşturuldu.
Tümvideo decode geçti; hasar ve sonkareler görüldü. Geçenbinekli başkaoyuncu
kırpılmadı, raporda belirtildi. Testkarakterininpeti yok.
Addonlar/CVars/font/logging veSacrifice geri yüklendi; modülhash/15Addonconfig
kontrolü geçti. ChatFrame2 docku ayrıca onarıldı; geçicikod kaldırılıpreload,
General+ElvUI son ekranı temiz. Hostfocus alınmadı, gitpush yapılmadı.


## 9 Aralık — bağımsız kaynak ve videonun okunması

Blizzard26Eylül2016 hotfixi (BlueTracker arşivi) PvE/PvP hedeflerinde RoF8tick
vermemesini hata olarak tanımlar. BrusalkLegionguide8tick ve haste ile casttoplam
hasarının değişmemesini destekliyor. FirestormShadowlands notunda aynı semptom
var; farklıgenişleme olduğu özellikle belirtildi, Legionkanıtı sayılmadı.
Native rapora herpulse4satır,6grup24olay/beklenen8grup32olay ve logscroll
anlatımı eklendi. Crit büyükhasar=ekstratick değildir. Ensağlamkontrol erkenaura
kaybı olmayan seçilihedefte6/8. Mid-casthasteproc neden-sonucu doğrulanmış değil.
Video/hamlog değiştirilmedi, rapor+hash+ZIP yenilendi.


## 9 Aralık — kaynaklı açıklamalı paylaşım sürümü

KullanıcıisteğiyleFirestormçıkarıldı; Blizzard26Eylül2016 veBrusalkLegion7.1.5
kısaalıntı+linkeklendi. 88snvideoda20–56sn native36sçekim; diğerbölümler açıkça
editoryalaçıklamakartı. Özelpanelvideogerieklenmedi. Orijinal8Aralık17:30:36.136
castlogundabeşhit bulundu,observerbeşdeğeriyletam eşleşti; hedefaurası36.385–42.055
arasındakesintisiz. Petvardı/sonraprocvardı sınırı belirtildi. 5ticktazecanlıçekim
olaraksunulmuyor,ayrıhamlogkartı. Oyuna girilmedi. 17dosyalık reviewedZIPte
videolar,ISSUE,rapor,ikiSimCreferans,ikiözgünlog,özetler,SRTkaynaklinkleri/hashvar.
FFmpeg88sn1320karedecodePASS; kaynak/5tick/gameplaykarelerigörüldü. Pushyayın yok.


## 9 Aralık — yeni petsiz native5tick çekimi, açıklamasız kısa video

09:23:48.530 RoF, castaudit%37.0942haste/Berserkingtrue/petfalse/SP37105.
Nativeekranilk4+son16değer orijinaldiskloglaeşleşti;4hedef5erhit,20olay.
SeçiliC54B6 aura48.812–54.484 arakesilmeyok. Diskloglogoutsonrasıflusholdu;
aynıkarakteregeri girildi. Sonraproclar/buffexpiryvar, sabithasteiddiasıyok.
İlk6tickvideo2.5–13sn; yeni5tickvideo7–17sn; birleşim~20.33s, kart/counteryok.
Kaynakcast/tickaralığıkesilmedi/hızdeğişmedi. Eski88s açıklamalıvideo yerine
rain-of-fire-short-report.zip paylaşımteslimi. Blizzard/Brusalkrapordakaldı.
SimCyeniBerserkinginput1cast8tickdoğrulandı. İlkinputslashhatasınedeniyleRoF
üretmedi; düzeltildi,yanlışçıktılarpaketlenmedi. TümvideodecodePASS305kare.
Fresh-highyedektenmodüller/config15/15geriyüklendi;ElvUI/nativechatnormal.
Sacrificeilk0shardnedeniyletutmadı;relogsonrasıConflag/Imp/Sacile60mbuffgeri.
Oyunarka planda kaldı. Push/yayın yok.


## 9 Aralık — video akıcılığı reddi ve VM ölçümü

Kullanıcı sağbuffların kırpıldığını ve düzenli donmayı belirtti. HamkaynakPTS
0.267–0.333s boşluklar gösteriyor, birleşimkurgusundan öncevar. DDA30fps ve
threadqueue512/threads2 denemeleri de~.3sboşlukverdi. Kayıt yokkenVMStopwatch
uykuölçümü~.3sgecikmeveriyor. Guestyüksekperformansdenemesi çözmedi,geriyüklendi.
HostCPU15%,guest17%,yeterliboşbellek; kaynakdarboğazı kanıtlanmadı. VMULM/HyperV
logda mevcut ama sebepilanedilmedi, hostgüvenlikayarlarına dokunulmadı.
Fullwidth1360x912buffgörünürdraftoluşturuldu;akıcıfinaldeğil. Önceki decodePASS
akıcılıkkabulüyerinegeçmez. VMrestartiçinkullanıcıyanıtıbekleniyor;yenisavaştestiyok.


## 9 Aralık — onaylı VM restartı, Windows giriş engeli

Kullanıcı VMrestartını onayladı. Oyundan /quit ile normalçıkış; yalnızguest
Windowsreboot edildi. Autologon kullanıcıadı/parolayanlış ekranındakaldı.
Authpenceresine müdahaleedilmedi; kullanıcıdanVMoturumunuelleaçması istendi.
Akıcılık henüzyenidenölçülemedi. Yerelcheck-recording-timing.py hazırlandı;
karePTSboşlukları/tekrarlıframearalıklarınıokur, görüntüyü değiştirmez.


## 9 December 2026 — recording fluidity investigation history

9Dec CURRENT QUALITY BLOCKER: userrejects croppedbuffs andstop/go footage.
Shortvideo decodePASS wasnotfluidityacceptance. Diagnosedoriginalhighsource
PTSgaps0.267–0.333s every~2.7s. GDI15fps379frames/28s; DDA30fps215frames/8s
andqueuedDDA222frames/8s still~.3s gaps. VMno-recorderStopwatchprobe also
.339/.293sgaps; guesthighperformanceplanprobe .345/.384/.342sgaps. Guestplan
restoredautomatically. Host16logicalCPU15%load/~6.7GiBfree,guest4CPU17%/~4GiBfree;
notproofnorappearanceofresourceexhaustion. VMware.logHyper-Vdetected/MonitorULM,
NOTprovenrootcause. No security/hypervisor/hostpowerchangesmade.
Buffvisibilitycorrectedin localdraft build/bug-reports/rain-of-fire-buffs-visible:
1360x912fullwidthnativebuffsretained, sourceclipunchangedtiming; draftnotapproved
forfluidity, STATUS.tr.txt warns. Originalclipcropping1000hidBerserkingicon.
No newcombatcast thisturn; onlyshortdesktopcapture/perftests. Useraskedviaasync
whetherVMrestartmayproceed (closesguestgame,not host); awaitinganswer.
Next: restartonlyafteranswer,measureagainbeforererecording. DoNOTclaimVMrootcause
fullyknownorfixstutterwithinterpolation/speedup/cuttinggaps. Preservegameconfigs.


9Dec restart authorized explicitly by user. /quit issuednormally, thenonlyguest
shutdown /r /t5. VMrebootcomplete. Windowsautologonfailed: screenshotshows
WoWTest username/passwordincorrect. No authUIinteraction attempted. Asyncuser
question asks manuallyopenVMWindowssession andsayready; no passwordinchat.
CURRENT BLOCK: guestWindowslogin, notgame. No recordingqualityacceptanceyet.
New local build/vm-access/check-recording-timing.py validatesrawPTSgaps and
identicalframe runs, doesnotmodifyvideo. Pre-restarttiming.json generated.
Do not retryloginwithUI, changeautologon/securitysettings, or labelstutterfixed.
Afteruserreturns: run timerprobe + DDAqueuedprobe beforelaunchingrecording;
fixifstillstutters, thencapturebothbaseline/highhastefullbuffarea. Preservehostfocus.


9Dec ACTIVE afteruserWindows+Warlocklogin: restartdidnotfix. PostrebootDDA
rawgaps.3667s every~2.7s. AddedtemporaryNativeCaptureSmooth.lua+ /rbperf observer
via fresh ReboundCaptureBackup-20261209-smooth. ActualWoWOnUpdate15s baseline
cap60 max.342s 5periodicgaps; cap30 max.234s 5periodicgaps. OriginalCVars saved
ReboundSettings.perfOriginal (60,30,0). CurrentmaxFPS30; MUST /rbperf restore
beforeremovingmodule. No captureUIpreparecalled, normaladdonsstillactive.
Capturecode passive only; fullbuffsnewvideoNOTdoneyet. RunningVMsuspendsoft then
resum nogui via vm-state-transition.ps1 torefreshVMprocess beyondguestWindows
restart. UserauthorizedVMrestart+fix; hostfocus untouched. Ifinterrupted finish
resume theninspect beforeinput. Needrestoreoriginalmodule/Toc with -smooth
helpers afterperfrestore/reload. Stillnoqualityacceptance.


## 9 December — periodic capture observer isolated
DX11 alone:219 frames/8s, three .333-.367s gaps. vmware.log screenshot requests every~2.7s matched host command_bridge.py polling. Stopped verified pythonw PID16296 only. DDA now239 frames/8s, max.066667s; no>150ms gaps. Corrected timer probe empty-array serialization; fresh no-bridge timer [] (no>80ms). Game launched for animated validation. No new combat footage yet. Observer remains stopped, renderer test overrides remain; no host security changes.


## 9 December — superseded capture investigation state
9Dec CURRENT RECORDING BLOCKER: fresh baseline/high-haste videos are NOT finished.
Prior short video is rejected: right crop hid buffs; raw footage has periodic
0.27–0.4s pauses. Full-width draft retains buffs but still stutters. DecodePASS
is not fluidity acceptance. No interpolation or cuts to conceal pauses.
Guest reboot and full VM suspend/resume did not fix. Actual WoW OnUpdate probe:
60fps cap max .342s; 30fps cap max .234s, five periodic gaps in 15s each.
A DX11 renderer experiment initially failed suspend resume due to incompatible
saved Vulkan GPU features. Reverted only the three renderer keys, resumed
successfully, then normal soft shutdown and clean boot with DX11 succeeded.
vmware.log confirms DX11Renderer, PID21888. Current renderer overrides:
mks.enableVulkanRenderer=FALSE, mks.enableDX12Renderer=FALSE,
mks.enableDX11Renderer=TRUE. Original VMX backup is local ignored
build/vm-access/renderer-original-vmx.txt. If reverting, restore ONLY these keys
from original backup while VM normally powered off, preserve other VMX fields.
No security/hypervisor/host power settings changed; host focus untouched.
9Dec FOLLOWUP: Windows unlocked by user. DX11 alone still produced 3 periodic
.333-.367s gaps in 8s (219 frames). vmware.log revealed screenshot requests every
~2.7s. Host pythonw PID16296 ran Documents/Codex/2026-10-20/7/bot/command_bridge.py,
whose sample() invokes observer.capture then sleeps2s. Stopped only that verified
observer process. Same DDA test now239frames/8s maxgap.066667s, no>150ms gaps.
Timer probe fixed to write [] explicitly (old empty pipeline left stale file);
new dx11-no-bridge-timer-v2.json is empty: no>80ms pauses during ~13s probe.
Periodic screenshot observer must remain stopped during captures; do not restart
it silently. DX11 remains a test override, NOT proven necessary for improvement.
Game launched in guest; login-animation capture validation underway, followed by
manual Warlock login and actual gameplay tests before final recordings.
Temporary NativeCaptureSmooth.lua appended to guest MechanicTests.lua remains.
Backup ReboundCaptureBackup-20261209-smooth; use -smooth restore helpers only.
WoW maxFPS temporarily30; ReboundSettings.perfOriginal holds60/30/0. MUST run
/rbperf restore before unloading helper. Native capture prepare NOT called;
normal addons still active. Restore module/Toc and personal config after tests.
No new combat casts, new accepted footage, publish or push. Details historical
in LOCAL_TRIAL. Background helpers only; preserve all personal backups.


## 9 December — fresh capture delivery
9Dec CURRENT DELIVERY: fresh Rain of Fire footage completed after isolating
periodic screenshot observer. DX11 alone did NOT fix stutter. Host pythonw
command_bridge.py (Documents/Codex/2026-10-20/7/bot, PID16296) polled VM screenshot
every~2.7s; stopping only it removed .33-.37s pauses. Remains stopped intentionally;
do not silently restart it during captures. Timer probe now writes [] correctly.
New full raw videos build/vm-access/rain-smooth-baseline.mp4 and rain-smooth-haste.mp4
have max gaps .100/.0667s, no>150ms gaps/repeated runs. No interpolation or retiming.
Deliverable build/bug-reports/rain-of-fire-smooth/comparison.mp4 ~19.3s,1360x912;
first8.8s baseline then Berserking. Full native buff area retained, native combat
log, no pet or Demonic Power, no cards/counters. Cropped desktop/ClassHall top
and trimmed only idle edges. ZIP includes logs, GUID counts, SimC and report.
10:06:35.915 cast:haste19.2122%,24hits=6each4targets. 10:07:37.310 cast:
haste37.0941%,Berserkingtrue,20hits=5each4targets. Bothpetfalse,SP37105.
Fresh logs have aura resets/reapplications; explicitly disclose, do NOT claim
reset-free controls. Earlier09:23 uninterrupted C54B6 evidence included separately.
Docs/RAIN_OF_FIRE_NATIVE_REPORT.en.md updated with fresh evidence/limits.
Final575frames~19.3s full decode and frame timing PASS; cropped buff frame and
full raw contact sheets visually inspected. User visual acceptance still pending.
Restoration complete: /rbperf restore then /rbnative restore; originalmodule/Toc
from ReboundCaptureBackup-20261209-smooth restored, addonconfigs15/15match after
removing only extra enabled-default lines. NormalElvUI and60minDemonicPower
verified; temporary observer module removed; ElvUI tutorial Hide clicked.
VM still running DX11 override (VulkanFALSE,DX12FALSE,DX11TRUE), original backup
build/vm-access/renderer-original-vmx.txt. Override is NOT necessary/proven fix;
revert only three keys at a later normal shutdown, not suspend resume (GPUstate
incompatibility). Hostfocus preserved; no security/hypervisor changes or push.


## 9 December — post-tick observation window
User requested visible time for missing ticks. Extended original source excerpts to baseline3–15s and haste3.4–18s. Approximately4–5s live footage after last hit in each; no frame holds/interpolation. Final26.6s,794frames,maxgap.1s,no>150ms gaps/repeated runs. Tail source frames visually checked; reports, ZIP and hashes updated. No game interaction.


## 10 Aralık 2026 — yerel durum denetimi

Kaynak sürümü0.27.0, main HEAD c56bc10; uzak fetch/push yapılmadı. Çalışma ağacında
çok sayıda teslim edilmemiş değişiklik var. Kaynak/ZIP byte karşılaştırmasında
MechanicTests.lua, MechanicTestUI.lua ve ReboundBridge.lua farklı; ZIP güncel değil.
Bu rapor isteğinde ZIP veya ürün kodu değiştirilmedi.
Yeniden çalıştırılan test_mount_utility.py (bağımlı planner/set/import/restore zinciri),
test_mechanic_tests.py ve test_theme.py geçti. Bunlar mocked/synthetic kontroller;
yeni oyun içi kabul veya bütün-spec testi değil. Canlı oyun kontrol edilmedi.
En büyük açıklar: dağıtım eşitleme; set/spec/restart/restore/combat canlı matrisi;
addon portable editör profili, key-bound/replacement macro authoring, bag item
picker, ortak Utility, TR/EN native planner parity; all-spec WA özel mekanikleri;
oyun içi speed/accuracy practice. Server-test altyapısı kayıt+export ve Backdraft
odaklı ilk deneydir; bütün talent/legendaryler için otomatik karar/sim karşılaştırma
ürünü değildir. Destruction açık bulguları sürüyor, Affliction testine geçilmedi.
Roadmap başlığı0.26.0 ve bazı tarihi kabul notları güncel kaynak0.27.0 gerisinde.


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
# 10 Aralık 2026 — Learning UI Apply / 0.28.1

Kullanıcı screenshot'ında uzun native preview geçerliydi, Apply etkin görünüyordu
ama tıklanmıyordu. ReboundBridge.lua içindeki eski import footer helper'ı,
Legion multiline editbox tıklama alanının scroll viewport dışına taşmasına karşı
frame level yükseltiyordu; yeni Learning UI kontrolleri bu helper'ı kullanmıyordu.
Apply/Back/Refresh aynı korumayı aldı. Ayrı preview/apply akışı ve Learning
ekranında başka menü kontrollerinin gizlenip çıkışta geri yüklenmesi eklendi.

Mock kontroller: test_learning_panel.py (400 satır preview, katman sırası,
gerçek button callback, tek apply, hata ve görünürlük restore), test_action_slots.py,
test_theme.py geçti; git diff --check temiz. Bu testler gerçek istemci hit testing
ve görsel kabul değildir. Host addon iki dosya yedeğiyle güncellendi, hashler
doğrulandı; ZIP 0.28.1. VM ve kişisel SavedVariables değişmedi. Canlı `/reload`
sonrası Apply tıklaması kullanıcıda doğrulanmayı bekliyor.

## 10 Aralık — 0.29.0 ortak Apply ve fiziksel sütun regresyonu

Kullanıcı ayrı Learning UI Apply ile plan Utility'sinin uygulanmamasını bildirdi.
Ayrı native preview kaldırıldı; Planner PreviewPlan tüm güncel draft'ı BuildSet ile
ortak Loadouts review'a verir. Kaydedilmiş set review'ı sourceSet'in Utility/talent
metadata'sını da kopyalar. Ana Save menüsü birleştirildi; set listesi Preview açar.
Yeni kullanıcı geri bildirimi Normal 3 / Shift-3 rol gruplamasıyla dağılmasıydı.
ROLE yerleşimi fiziksel sütunlara geçirildi; aynı boyutta Normal/Shift/Alt/Ctrl
satırları, köşede Utility. Eski role slot kayıtları artık dağıtımı yönlendirmez.
Testler Lua mock: unified review snapshot ve tek Apply; gerçek addon Apply callback
üzerinden macro oluşturma/Bar6 yerleştirme; 1/2/3 aynı bar ve Shift-3 aynı sütun;
bridge/simple_flow/theme/action_slots testleri geçti. Canlı kabul yapılmadı.

## 10 Aralık — 0.30.0 tamlık ve canlı kayıt

Eksik aktif eylem/talent uyarısı planner ve ortak review'a eklendi. Boş primary
pozisyonlar key-safe reserve ile grid/kısayol gösterir; key backup/restore dahil.
Save menüsü gerçek oyun eylemlerini toplar; mevcut taslağa dokunmaz, desteklenmeyen
veya unbound ana bar aksiyonunu açık hata ile reddeder. UI mover geometrisi bu
setin parçası değildir. Menü ikonları oyun asset path'leriyle eklendi.
Test_plan_completeness.py seçili talent/excluded/Utility kapsama, actual Collect
kaynağı, draft koruma, unsupported slot refusal ve boş-key reserve/restore testini
geçti. Action slots, learning panel, mount utility, theme, bridge regresyonları
geçti. Bunlar Lua mock; oyun içi görsel kabul veya tüm mekanik doğrulaması değildir.

## 10 Aralık — 0.30.1 UI örtüşme düzeltmesi

Kullanıcı ekranında Utility ile mounts frame'leri aynı strata üzerinde ve aynı
anda görünürdü. Opak, bağımsız dialog; hide/suspend/restore akışı eklendi. Nested
mount role seçimi açılırken grandparent geri gösterilmez. Compact'ta Utility başlığı
altındaki Unassigned ikinci satırı ilk ikonlarla çakışıyordu; ayrı summary/hint/footer
alanları ve ekrana göre yükseklik ölçeği eklendi. 32px düğmeler, 20px ikon ve metin
sınırları; macro scroll child; Save alt ekranları aynı ilkeleri kullanır.
Event-aware Lua mock test_dialog_layout.py geri dönüş ve geometrik sınır/overlap
kontrollerini geçti. Build/ui-previews gerçek Lua konumlarından mock render;
compact-12-utility, utility ve mounts görüntüleri incelendi. Oyun art/font/ikonlarının
canlı kabulü yapılmadı; oyun öne getirilmedi. Host kurulumu ve ZIP 0.30.1.

## 10 Aralık — 0.31.0 Generate güvenliği

Q-klavye komşuluğu ve aynı fiziksel tuş/modifier yakınlığı, sık/reaktif eylem ile
uzun cooldown arasında yeni risk maliyetidir. Riski azaltmak ergonomi/katman
sırasından önce gelir; eşit riskte eski Normal/Shift/Alt/Ctrl sırası korunur.
Manuel Assign metadata'sı, kilitler, Clear ve talent slot transferi ele alındı.
Sezgisel kuraldır; client cooldown API yoksa katalog rol fallback'i kullanır.
36 katalog deterministik/çakışma/blocked kontrolleri, özel kapasite ve manuel
risk kabul testi geçti. Menü ikonları genelleştirildi ve tekrar çağrı texture
çoğaltmıyor. Testler Lua mock; canlı oyun kabulü yok, web motoru değişmedi.

## 10 Aralık — 0.31.1 native bar sütunları

Screenshot Alt-E etiketi boş bound button, etiketsiz sütunlar 12-column grid
artığıydı. Kurulu ElvUI LibActionButton UpdateHotkeys aktif key varsa boş butonda
HotKey:Show çağırıyor; custom empty overlay gereksiz çift yazı üretiyordu, kaldırıldı.
KeyColumns/CompactKeyColumns tüm etkin modifier barlarının ortak kullanılan sütun
listesini görsel olarak sıkıştırır. Native slotlar/bindings aynı; inactive hücreler
alpha0 ve mouse kapalı, gerçek boş bound slot görünür. Slot/binding ve ElvUI
layout güncellemelerine hook, combat deferral, restore cleanup var.
Test_key_columns.py ve action_slots zinciri Lua mock olarak geçti. Canlı oyun
kontrol edilmedi. Host+ZIP 0.31.1, kullanıcı /reload ile deneyebilir.

## 10 Aralık — 0.31.2 Elixir ve boş hotkey

115288 katalogdaki cooldown priority40'a rağmen karakter disk taslağında
included=false idi. Seçili aktif grant'ler eski dışlamadan kurtarılır; yeni
explicitExcluded metadata'sı bilinçli tercihi korur. UI ve Generate aynı
ShouldRecommend kuralında. Utility tekrarlanmaz, passive filtrelenir.
Native empty HotKey alanı gerçek binding'den yenilenir; ek FontString yok.
Test_generate_safety ve test_key_columns geçti; Elixir ve 36 katalog grant
kuralları mock'ta denendi, canlı client kabulü yok. Host+ZIP 0.31.2.


## 10 Aralık 2026 — 0.32.0 Generate kapsam denetimi

36 spec, iki mod ve satır başına her seçim: 1512 Actions→Generate senaryosu,
792 aktif grant kontrolü geçti. Eski false kayıtlarından normal öneriler de
toparlanıyor; açık dışlama ayrı tutuluyor. Save/Load otomatik atama kökeni düzeltildi.
30 Python betiği ve 99 Flutter testi geçti. Schema86 dış kaynak fixture yok;
modern WA testi bu makinede çalıştırılmadı. Canlı oyun kontrolü yapılmadı.
Ayrıntılar: [Generate denetimi](GENERATION_AUDIT.tr.md).


## 11 Aralık 2026 — tek atama modu / 0.33.0

Tek panel klavye sahibi; hover target, modifier, mouse/wheel, Delete/Escape,
yazı odağı, kilitli/movement çakışmasında atomiklik, compact ve Utility ayrımı
`test_bind_mode.py` ile kontrol edildi. Toplam 31 Python test betiği geçti.
Schema86 harici WA fixture yok; canlı oyun veya görsel kabul testi yapılmadı.


## 11 Aralık 2026 — 0.34.0 bar-first / gerçek ElvUI ataması

NativeWorkspace ana giriş oldu. Aktif ve tuşsuz eylem yerleşimi, ayrı Utility,
mevcut tuşların eylemi takip etmesi (SHIFT-6 / CTRL-SHIFT-6 dahil), gerçek ElvUI
ActivateBindMode delegasyonu, stale preview reddi, tam snapshot restore,
kapasite hatasında mutasyonsuzluk, tekrar yerleştirmede dedup ve hata rollback'i
mock Lua testinde geçti. Araç main barı Utility için kullanılmıyor; taşma Bar5.
32 Python betiği başarılı; schema86 harici WA fixture yok, çalıştırılmadı.
Canlı oyun ve görsel kabul yapılmadı. NativeWorkspace.lua yeni dosya; client restart.


## 11 Aralık — 0.34.1 önizleme hata düzeltmesi

Boş ElvUI action slotuna bağlı Q ile `Refresh` içinde nil kind concatenate hatası
önce testte üretildi, sonra düzeltildi. EditBox yerine readonly metin, kontrollerin
üst frame seviyesi, tam hata paneli ve olay birleştirme regresyonları geçti.
Canlı ekran alınamadı: arka plan window capture örtüşen tarayıcıyı gösterdi;
oyuna giriş/input/ön plana alma yapılmadı. Kesin canlı kök neden iddiası yok.


## 11 Aralık — 0.34.2 rol ve görünürlük kapsamı

Eski Bar6/draft kaydının combat rolünü ezmesi giderildi. 36 spec / 758 combat
katalog eylemi eski Utility ipucuna rağmen merkezde sınıflanıyor. Profession
marker ve duplicate tarama testi geçti. Coverage eksik slot, gizli buton/bar,
alpha0, yanlış action page, API yokluğu ve tuşsuz/görünür durumlarını ayrı test eder.
Sıralama role/kullanım önceliğine göre. Oyuna girdi gönderilmedi; canlı kabul yok.


## 11 Aralık 2026 — 0.34.3 host Destro bar ve menü kontrolü

Kullanıcı açıkça foreground kontrolüne izin verdi. Computer Use ile mevcut
karakterde /rb açıldı, hiçbir spell cast edilmeden başlangıç kapsamı okundu.
İlk rapor 32 eylemde Auto Attack, Honorable Medallion ve RBM_23161 eksik;
Create Healthstone bar3'te yanlış yerdeydi. Create Soulwell bar6'da doğru
hazırlık konumundaydı ama rol tablosunda eksik olduğu için yanlış raporlanıyordu.
Incinerate görünür fakat unbound idi; ona key tahmin edilmedi.

0.34.3 kurulum/reload ardından Place actions önizlemesi incelendi ve uygulandı.
Önce 32/32, ek flyout denetiminden sonra Summon Demon eksik bulundu ve tekrar
uygulandı: son Coverage 33 eylem, missing/hidden/misplaced/unknown hepsi 0,
unbound 18. Ana barlar ortada, 6 Utility eylemi sağda görünüyordu. Preview'da
R7 Channel Demonfire, R5 Burning Rush/Dark Pact, R3 Demonic Circle/Mortal Coil/
Shadowfury koşullu talent makroları görüldü. Bu tur talent değiştirilmedi.

Kontrol merkezi numaralı klavye olmadan canlı açıldı. Preview üstüne çıkan tool
butonları düzeltilip yeniden oyunda doğrulandı. ExRT disabled mesajı gösterildi
(yerel AddOns kaydı ve sürüm3910 ile teyit). Details erişim testinde Legion'un
SlashCmdList proxy davranışı saptandı; doğrudan handler lookup ve mock testi
ile düzeltildi. Diğer spec/client/combat durumları canlı kabul sayılmadı.

Son reload sonrası /rb → Details, Details Options panelini; /rb → DBM,
Deadly Boss Mods 7.3.30 panelini açtı. İkisi canlı görüldü ve ayarları
değiştirilmeden kapatıldı. Kaynak/host dosya hashleri eşleşti.


## 11 Aralık 2026 — additive yerleşim testleri

## 0.35.0 — yalnız eksikleri ekle

`/rb → Add missing → Apply additions`. Mevcut dolu slot, key, kişisel macro,
tekrar yerleştirilmiş spell ve bar konumu korunur. Tuş bağlı boş buton da
oyuncuya ayrılmıştır. Yeni eylem uygun bölümdeki tuşsuz boş slota girer; yer
kalmazsa yazmadan durur. Gizli/yanlış yerdeki mevcut eylem otomatik taşınmaz.

Talent spelleri gerekirse aynı slotta koşullu RB_T makrosuna dönüşür. Aktif
seçeneği bulunan tier'lar pasif seçimde bile ayrılır; seçim değişince slot/key
aynı kalır. Kişisel makrolar değiştirilmez. Tüm 36 spec aynı yolu kullanır.
Trinket1/2: /use 13 ve /use 14 combat bölümünde. Item değişimi makroyu bozmaz;
pasif trinket için kullanım etkisi yoktur. Belt6/Cloak15 şablonları Utility
menüsünde. Trinket burst şablonu iki slotu sırayla dener; shared cooldown ikinci
kullanımı engelleyebilir. İsteğe bağlı /cast burst spell satırını oyuncu ekler.

Bu sürümün koruma davranışı mock testlerle doğrulandı; canlı Apply henüz yapılmadı.
Önceki sürümün yeniden sıralama açıklamaları güncel davranış değildir.

32 Python test dosyası geçti; 195 talent tier/36 spec mock denetimi dahil.


## 11 Aralık ev kurulumu — 0.35.0-local1
Git7cc4beb alındı; eski local1 migration korundu. Altı hedefli Python test betiği
bağımlı native/loadout/actionslot kontrolleriyle geçti. Kurulumdan önce
build/addon-backups/before-0.35.0-20261211-223726 içinde0.32.0-local1 ve26kayıt
yedeklendi; sonra21dosya kuruldu/hash doğrulandı. Kaynak/webZIP güncel. Oyun girdisi
ve canlı kabul yok; NativeWorkspace yeni olduğundan tamrestart gerekir.


## 12 Aralık 2026 — referans görsele göre Compact HUD

LearningGuide.lua ve NativeWorkspace.lua içinde ayrı Rebound Compact profili,
Compact HUD ve Undo HUD eklendi. İlk seçim mevcut ElvUI profilini kopyalar.
Üç ana bar 12 sütun, iki yan destek barı veya araç düzeni, ayrı utility,
pet ve stance konumları. Oyuncu ve hedef 182×35. Ortada gerçek ElvUI slotlarını
okuyan 7×2 tıklamasız ikon grubu GCD, süre ve yükleri gösterir. WeakAuras yüklüyse
üst sınır 274, Rebound WA bölgesi 280'den başlar. Kişisel WA, Details ve Plater
ayarları değiştirilmedi. Add missing mevcut konumları korur. Tekrar Compact HUD
seçimi bu profilin geometrisini yeniden uygular. Eski profil olduğu gibi saklanır.

tools/test_compact_hud.py eklendi. Dokuz test betiği geçti, log build/compact-hud-tests.log.
Otomatik Lua kontrolleridir. Canlı ölçek, araç ve grup ekranı kabulü bekliyor.
Önceki addon ve 49 kayıt dosyası build/addon-backups/before-compact-hud-20261212-112918
altında yedeklendi. 21 kurulu dosya hash eşleşti. ZIP üretildi ve doğrulandı.
Oyun girdisi, otomatik profil seçimi ve push yapılmadı.

## 12 Aralık — Compact HUD sıra değişimi

0.35.0-local3 kuruldu. LearningGuide.lua içinde üç ana barın alt kenardan
yükseklikleri sırasıyla 71, 37, 3 oldu. Normal sıra üstte, Shift ortada.
Aksiyon sayfaları, tuşlar ve merkez ikon sırası değişmedi. test_compact_hud.py
iki bar düzeni için geçti (mock). ZIP ve web kopyası yenilendi. Kurulan iki dosya
hash ile doğrulandı. Yedek build/addon-backups/before-row-flip-20261212-120158.
Kayıtlı konumları güncellemek için /reload ardından /rb → Compact HUD gerekir.
Canlı görünüm henüz kontrol edilmedi.
## 12 Aralık — Compact HUD buff ikonları

Kayıtlı Compact profildeki iki 25px boyutuna karşılık kurulu ElvUI XML içinde
25 şablonu yok. LearningGuide.lua artık buff ve debuff için mevcut 24px şablonunu
kullanıyor. Açılışta yalnız Rebound Compact işaretli eski 25 değerleri düzeltilir.
Diğer profiller ve özel ölçüler korunur. test_compact_hud ve test_ui_policy mock
testleri ve kurulu XML doğrulaması geçti. Kaynak/web ZIP güncellendi. Kurulu iki
dosyanın hashleri eşleşti. Yedek build/addon-backups/before-buff-fix-20261212-140729.
Oyunda /reload sonrası sağ üst ikonlar henüz canlı doğrulanmadı.

## 15–16 Aralık 2026 ev kurulumu

Evde main/origin/main 9444af5, kaynak 0.53.0-local3. Oyunda 0.53.0-local3 ve WA schema86 kurulu.
16 Aralık, parti titremesi Range Check kapatılınca sürdü. GroupTools.lua artık
parti rangeCheck ve threatStyle tercihini değiştirmiyor, parti can dokularına
alpha yazmıyor. CD simgelerinin tekrar gizlenip açılması, sabit konumların tekrar
atanması ve üyelik olaylarında stil yenilemesi kaldırıldı. TOC local3. Yedi mock
betiği geçti (group_tools, compact_hud, learning_guide, native_workspace,
dialog_layout, boss_mods, ui_policy). test_group_tools içinde sekiz güncellemede
ikon, alpha ve profil yenileme kontrol edildi. İki ZIP ve 31 kurulu dosya eşleşti.
Yedek build/addon-backups/before-party-redraw-20261216-195649. Canlı neden kesin
değil. /reload sonrası partide gözlem bekleniyor. Kişisel kayıtlara dokunulmadı.
15 Aralık çekiminde 7cc4beb → 9444af5 fast-forward yapıldı. Yerel değişiklikler
0b347c4 stash yedeğinden birleştirildi. Yedi çakışma giderildi. LearningGuide ve
NativeWorkspace içinde PvE HUD ile Undo HUD üst başlığa taşındı, Utility ve Undo
reset korundu. Hunter WA v11 ve 24px cooldown düzeni, diğer 33 spec için evdeki
v10 düzeni korundu. Aura tanımları ve kaynak ZIP yeniden üretildi.
15 test betiği geçti (Lua mock, schema86 kaynakları, grup, boss, Utility, diyalog,
HUD ve geçiş dahil). build_auras --check ve git diff --check geçti. 15 Aralık ev kurulumu tamamlandı.
C:/Tauri/legion/Interface/AddOns/ReboundBridge içinde 31 dosya kaynak ve ZIP ile
eşleşti. TOC girdileri mevcut, DesktopImport.lua korunuyor. Önceki addon ve
51 kayıt dosyasının doğrulanmış yedeği build/addon-backups/before-053-20261215-192659.
Canlı test, WA import ve push yapılmadı. Sonraki tam açılışta /rb paneli,
PvE HUD, Utility, Group tools ve Boss mods oyun içinde kontrol edilecek.
15 Aralık 0.53.0-local2 kuruldu. GroupTools.lua, LearningGuide.lua ve TOC değişti.
İşaretli Rebound Compact PvE profili artık grup takibine dahil. Portre yuvası
opak sınıf ikonu, NPC hedefi kafatası. /reload sonrası /rb → PvE HUD seçilince
170×34 ana çerçeveler, dıştaki küçük pet/hedef kutuları ve aşağıdaki cast barı
uygulanır. Parti CD ikonlarına solda yer ayrıldı. WA kayıtlarına dokunulmadı.
test_group_tools ve test_compact_hud güncellendi. Bu ikisi, native_workspace,
learning_guide, dialog_layout, ui_policy, boss_mods, mount_utility mock testleri
ve git diff --check geçti. Kaynak, iki ZIP ve 31 kurulu dosya aynı. Yedek
build/addon-backups/before-class-icons-20261215-221456. Gerçek parti, sınıf
ikonları, hedef değişimi ve Warlock uyarılarıyla konum kontrolü bekliyor.

## 11 Aralık ev — tekrar çek ve güncelle / 0.35.0-local1
7ce95e9→7cc4beb fast-forward. Yerel dosyalar önce stash75d154a90856bba4a45ec9450ac1d9c422601fca
(pre-update local migration 2026-12-11) içine alındı; windows/ korunuyor.
Planner.lua compatibility diff'i yeni kaynak üzerine temiz uygulandı;
test_local025_migration geri alındı, TOC0.35.0-local1. Eski0.25 modes/macros
kayıtları korunarak yeni modele aktarılır; macro atamaları kilitli olur.

Bu tur test_local025_migration, test_native_workspace, test_bind_mode,
test_spellbook, test_planner, test_talent_generation PASS. Sonuncu1512case/792grant;
loadouts/native/recovery/actionslot kontrolleri zincirde çalıştı. Log:
build/update035-tests.log. Bunlar mock; canlı bar/UI kabulü değil. Dart değişmedi,
Flutter test/build bu tur tekrarlanmadı. git diff --check temiz.

Kurulum ÖNCESİ yedek tamamlandı ve TOC0.32.0-local1 doğrulandı:
build/addon-backups/before-0.35.0-20261211-223726/ReboundBridge.
Aynı yedekte WTF altında26Rebound kayıt/.bak dosyası kopyalandı. Kişisel kayıtlar
ve WA düzenlenmedi; oyun belleği okunmadı. Ardından21kaynak dosyası kuruldu,
SHA256eşitliği doğrulandı. ZIP yeniden üretildi; kaynak21dosya ve web indirmeZIP'i
byteeşleşiyor. Oyun girdisi, profilApply ve push yok.
Yeni sürüm eksik aksiyon eklerken bar layoutunu koruyan NativeWorkspace, bind mode
ve spellbook düzeltmelerini içerir. Kullanıcı tam restart→/rb ile denemeli.


## 14 Aralık 2026 — PvE HUD ve WA v10

LearningGuide.lua ve NativeWorkspace.lua içinde PvE HUD mevcut Rebound Compact
profilini açık seçimle günceller. Önceki Compact konumlarını yeniden düzenler.
Oyuncu ve hedef 208×42, dışta 2D portre, altta güç şeridi, hedef ve focus üstünde
cast, ortada oyuncu cast. Kesilemeyen düşman cast'i kırmızı. Oyuncu buffları
minimap yanında 24px. Normal, Shift ve diğer tuş sırası korunur. PvE seçildiğinde
7×2 tekrar ikonları kapanır. Eski Compact profilinde seçim öncesi görünüm korunur.

AuraTemplates.lua, AuraDefinitions.lua ve tools/build_auras.py tüm 36 spec için
v10 üretir. 280 tabanından yukarı kaynak, 7 sütun mekanik ve 8 sütun 28px uzun CD
ikonları. Eski grup varsa /wa ile dışa aktar ve sadece ilgili Rebound spec grubunu
çocuklarıyla kaldırdıktan sonra /rb → WeakAuras → Open WA import. Otomatik değişim yok.

test_compact_hud, test_auras, test_aura_layout ve test_aura_catalog güncellendi.
Bunlarla birlikte test_auras_modern, test_ui_policy, test_aura_review,
test_learning_panel, test_local025_migration, test_learning_guide ve
test_native_workspace geçti. Kurulu schema 86 kaynaklarıyla Lua mock testleri,
build_auras --check ve git diff --check geçti. TOC local5, 21 kurulu dosya,
kaynak ve iki ZIP eşleşti. Önceki addon ve 51 kayıt dosyası
build/addon-backups/before-pve-hud-20261214-232216 altında. DesktopImport ve
kişisel kayıtlar değiştirilmedi. Canlı oyun, profil seçimi, WA import ve push
yapılmadı. Sırada oyun içi cast, buff, grup, pet ve gerçek ölçekte çakışma kontrolü var.

## 17 Aralık — önceki yerel kurulum ve profil kontrolü

17 Aralık, 9444af5 üzerinden fast-forward yapıldı. 0dde066 stash yedeği
korundu, 12 çakışma çözüldü. 0.59.3 sabit WA konumları ve grup düzeltmeleri
alındı. GroupTools.lua ve LearningGuide.lua yerel Compact PvE konumlarını ve
ikonları koruyor. Yeni grup stilinde rangeCheck kapalı, threatStyle HEALTHBORDER.
AuraTemplates.lua içinde Dire Frenzy ve Storm Earth Fire süre/yük çakışması
düzeltildi. test_group_tools ve test_aura_layout birleştirildi.
38 test betiği geçti (Lua mock, kurulu ElvUI ve WA schema86 kaynakları dahil).
build_auras --check, git diff --check, TOC kontrolü, kaynak, iki ZIP ve kurulu
31 dosya eşleşmesi doğrulandı. 9 dosya güncellendi. DesktopImport ve WTF korundu.
Yedek build/addon-backups/pre-9530297-20261217-190520. Push yapılmadı.
Canlı parti titremesi, boss sayaçları ve dungeon önerileri henüz denenmedi.
Açık oyunda /reload. Kişisel WA grupları otomatik güncellenmedi.
15 Aralık ev WA düzeltmesi uygulandı. Çıkışta Destruction karakterinde Rebound
Compact seçiliydi. Kişisel Minimal göstergeleri yalnız eski profili kontrol
ediyordu. 10 spec 267 göstergesi Rebound ve Rebound Compact ile de çalışacak
şekilde ayarlandı, 4 eski Destro göstergesi bu iki profilde tekrarı önlemek için
gizlendi. Action içinde Life Tap ve Immolate uyarıları ve yazı açıldı. Talent
kontrolü, Eradication eksik uyarısı güncellendi. 614 diğer kayıt aynı kaldı.
Lua mock ve dosya hash kontrolü geçti. Çıkış sonrası yedek yerelde
build/addon-backups/warlock-minimal-20261215-01/final/WeakAuras.original.lua.
Kişisel dosya repoya eklenmedi. Canlı hedef, buff, pet ve ikon kontrolü bekliyor.

## 17 Aralık — Destruction v19

Kurulum öncesi yerel yedek build/addon-backups/pre-voice19-20261217-225123.
11 kısa ses Microsoft Zira ile üretildi. MP3 dosyaları 0,38–0,85 saniye.
Schema86 koşul derleyicisi ve simüle edilmiş ses çıkışıyla test edildi.
Oyun içi dinleme ve onay bekleniyor. Kişisel kayıtlar pakete dahil edilmedi.

## 24 Aralık 2026 — Bridge 0.65.0 ekran görüntüsü

Kullanıcının 1923 × 1080 görüntüsünde Rebound Player ve Target ortadayken
sol üstte varsayılan Blizzard portreleri de görünüyordu. Alttaki eski taş
zemin, kartallar ve XP göstergesi son aksiyon satırının üzerine geliyordu.
Sol yan alan sohbetle çakışıyordu. 0.65.1 eşleşen birim çerçevelerini
varsayılan olarak gizler, alt menüyü yeniden konumlandırır ve yan alanın
varsayılanını sağa alır. Yerel dosyalar doğrulandı. Sonraki görüntüde eski portreler ve taş zemin görünmüyor.
0.62.0 ve 0.65.0 yedekleri sırasıyla
`backups/ReboundBridge-0.62.0-before-0.65.0-20261224-154157/ReboundBridge`
ve `backups/ReboundBridge-0.65.0-before-0.65.1-20261224-155111/ReboundBridge`
altındadır.

## 24 Aralık 2026 — 0.65.1 hedef seçimi ve 0.65.2 düzeltmesi

Kullanıcı TARGETSELF sonrasında Target_Spellbar_AdjustPosition içinde
sayı ile nil karşılaştırması bildirdi. [Legion FrameXML](https://github.com/Gethe/wow-ui-source/blob/7.3.5/FrameXML/TargetFrame.lua#L1046-L1069)
auraRows değerini büyü çubuğunun üst çerçevesinde arıyor. 0.65.1 bu çubuğu
genel bir gizli çerçeveye bağlıyordu. 0.65.2 üst çerçeveyi korur. Yalnız
alt öğe değiştirildiyse saydamlık ve fare etkileşimi gerektiğinde geri alınır.

Beast Mastery görselinde mini harita ve görev listesiyle çakışan Timed buffs
ve Internal CDs için sağdan boşluk bırakıldı. Raid cooldown listesi açıksa
partideki Group cooldowns ile aynı sol üst konumu kullanıyor. Player cast
kaynak çubuğunun, Target cast hedefin hedefinin altına taşındı. Dungeon advice
kartı ve taşıyıcısı kaldırıldı. İsim plakaları ve mevcut sesler korunuyor.

Lua 5.1 sahte istemcide 1920×1080 BM düzeni eski iki cast konumunda 14,
yeni varsayılanlarda 0 çakışma verdi. Mini harita, görev listesi ve kilit
koruması sınandı. 1280×720, 1366×768 ve 1600×900'de Separate sonrası sıfır.
41 betik ve üretim kontrolü geçti. Schema86 kaynağı gerektiren modern
test çalıştırılmadı. Yerel 0.65.1 yedeği doğrulandı. 0.65.2 kaynak, kurulum
ve iki paket 49 dosyada eşleşti. Oyun içinde hedef ve focus değiştirerek
canlı doğrulama bekleniyor.

0.65.1 yedeği `backups/ReboundBridge-0.65.1-before-0.65.2-20261224-160444/ReboundBridge`.

## 24 Aralık 2026 — 0.65.3 aksiyon sayfaları, Focus ve pet

Kullanıcı bir düğmeden çıkarılan büyünün diğer barlardan da kaybolduğunu
bildirdi. [7.3.5 ActionButton.lua](https://github.com/Gethe/wow-ui-source/blob/7.3.5/FrameXML/ActionButton.lua#L249-L315)
düğmenin üst çerçevesinden actionpage bilgisini alır. 0.65.2'de ortak
taşıyıcıya aktarılan MultiBar düğmelerinde bu değer yoktu. Yeni düzende
sıralar 1, 5, 6, 4, 3, 2 sayfalarını kullanır. Ana sıranın form ve araç
yönetimi Blizzard'da kalır. Önceden boşaltılan slotlar değiştirilmedi.

Yerel Beast Mastery grubunda Focus P2530000002 doğrulandı. Rebound eşleşen
WA çubuğunu çalışma anında maskeler. Oyuncu şeridi de aynı kaynaksa gizlenir.
Pet komutlarının ayrı taşıyıcısı vardır. Lua 5.1 sahte istemcide 72 slot,
sayfa değişimi, WA yeniden çizimi, kapatıp geri açma, pet komutları ve
1280×720, 1366×768, 1600×900, 1920×1080 boyutları sınandı. 41 betik
ve üretim kontrolü geçti. Schema86 kaynağı eksik olduğundan modern test
çalıştırılmadı. 0.65.2 yedeği
`backups/ReboundBridge-0.65.2-before-0.65.3-20261224-162002/ReboundBridge`
altında doğrulandı. 0.65.3 kurulum ve ZIP kontrolleri 49 dosyada eşleşti.
Canlı istemcide doğrulama bekleniyor.

## 24 Aralık 2026 — 0.65.4 Warlock ve BigWigs

Warlock ekranında BigWigs normal sayaçları ortada kaynak ve cast alanını,
hasar ölçer sağ alttaki barı kapatıyordu. Kurulu BigWigs Bars eklentisinin
normal ankrajı başlangıçta merkeze göre (0, −120). Kayıtlı konum varsa
korunur. Varsayılan konum Rebound birim çerçeveleri veya oyuncu cast barı
açıkken sol üst tarafa alınır. BigWigs ayar dosyası değiştirilmedi.
Çakışma kontrolü her iki sayaç kümesi için altışar satır, görünür taşma
ve görünen Details/Skada pencerelerini hesaba katar. Her eklentiye yönelik
genel bir algılama yoktur.

Lua 5.1 denemesinde 1920×1080 Destruction şablonunda 17 çakışma gözlendi.
Compact PvE'nin varsayılan simge yerleşimi sonrasında 36 spec'in tamamı
aynı boyutta BigWigs ve örnek hasar ölçerle çakışmasızdı. Menü kısayolları,
yeni spec'te kaydetmeden çıkış, ICD için 1×6 ve 2×3, buff için 10×2 dizilim,
yön değiştirme, kilit ve geri alma sınandı. 41 test ve üretim kontrolü geçti.
Modern schema86 kaynağı eksik olduğundan ilgili test çalıştırılmadı.
0.65.3 yedeği `backups/ReboundBridge-0.65.3-before-0.65.4-20261224-164532/ReboundBridge`
altında doğrulandı. 0.65.4 yerel kurulum ve ZIP kontrolleri 49 dosyada eşleşti.
Canlı deneme bekleniyor.

## 24 Aralık 2026 — 0.65.5

`/rb → Unlock UI` dar araç çubuğunu açıyor. Sağ tıkla Scale, Columns,
Buttons veya 12 buttons / 4 columns seçilip Lock & save ile saklanıyor.
Lua 5.1 denemesinde ana bar %105 ölçekte 4×3 olarak tekrar açıldı. Gizli
düğmenin alpha değişikliği, geri alma, iptal ve varsayılan 24 düğmeye
dönüş sınandı. BigWigs normal ve vurgulu konumları ayrı ayrı sürüklenip
kaydedildi, iptal ve tek grubu sıfırlama kontrol edildi. Kişisel BigWigs
konumları profil dosyasına yazılmadan çalışma anında uygulanıyor.

Rebound WA simgelerinde eşit boy, ortak satır, pet sırası, aralık ve WA
ayarları açıldığında geri dönüş sınandı. Yeni Compact PvE taslağı 36 spec
için 1920×1080, 1600×900, 1366×768 ve 1280×720 boyutlarında iki örnek
BigWigs alanıyla çakışmasızdı. Bunlar simülasyon sonuçları. Oyun içi
doğrulama, farklı kişisel profiller ve çok sayıda eşzamanlı sayaç bekliyor.

41 betik ve üretim kontrolü geçti. Gerçek schema86 kaynağı bulunmadığı
için test_auras_modern.py çalıştırılmadı. 0.65.4 yedeği
`backups/ReboundBridge-0.65.4-before-0.65.5-20261224-170410/ReboundBridge`
altında 49 dosya için hash ile doğrulandı. Yerel 0.65.5 ve iki ZIP
kaynakla eşleşti. WeakAuras 2.16.3 beş modül eşleşti. WTF değişmedi.

## 24 Aralık 2026 — 0.65.6

Cast güncellemeleri 50 ms sınırına takılıyordu. Yeni Lua testinde 8 ms
adımlarda cast ve kanal ters yönlerde ilerledi. Kanal durdurulunca gösterge
kapandı. Hedefin eski çerçevesi sadece sağlık ve güç çiziyordu. Yeni test
savaşta oyuncu ve pet etkilerinin dokuz başka etkinin önüne gelmesini,
sekiz simge sınırını, süre, yük ve hedef değişiminde temizliği sınadı.
Çakışma hesabında hedefin üstündeki 20 piksel de ayrılıyor.

İki eski karakterin disk kayıtları yalnızca salt okunur simülasyon girdisi
olarak kullanıldı. Destruction kaydında simgeler farklı koordinatlarda,
BM kaydında şablon simgeleri konumsuz kilitliydi. İkisinde de eski hizalama
işareti yoktu. 1920×1080 Lua denemesinde Destruction 28 ve BM 17 simge
eşit 30 piksel boyutta tek sıraya girdi. Soul Shards, Demonfire kanalı ve
Focus kopyaları gizlendi. Etkin tetikleyici sayısı oyunda farklı olacaktır.
Örnek BigWigs ve Details ölçüleriyle eski konumlarda Destruction ICD ve
normal sayaç, BM buff ve sayaçlar, yan barlar ve Details, ICD ve görev alanı
kesişebiliyor. Bunlar canlı gözlem değil. Elle yerleştirilen araçlara ve
kişisel WA grubuna müdahale edilmedi.

0.65.5 yedeği `backups/ReboundBridge-0.65.5-before-0.65.6-20261224-172228/ReboundBridge`
altında 49 dosyada doğrulandı. Yerel kurulum, iki ZIP ve WA 2.16.3 beş
modülü eşleşti. 41 betik ve üretim denetimi geçti. Gerçek schema86 girdisi
olmayan test_auras_modern.py çalışmadı. Canlı istemci kabulü bekleniyor.

## 24 Aralık 2026 — 0.65.7

Kullanıcının ekran görüntüsünde iki kaynak çubuğu, farklı boyda simgeler
ve üst üste yazılar vardı. 0.65.6, WA açıkken grup düzenini bırakıyor ve
kaynak gizlemeyi kaldırıyordu. Artık bağımsız sürümde önizleme de aynı
düzeni kullanıyor. WA grubun yerleşim işlevini yeniden kurduğunda Rebound
önizleme sırasında 250 ms aralıkla kontrol ediyor. Eski uyarı metinleri
yalnız standart Rebound simgelerinde geçici olarak gizleniyor.

Lua 5.1 simülasyonunda seçenekler açıkken Destruction v14 için 28 simge,
BM v16 için 17 simge tek sırada 30 piksel ölçüyle doğrulandı. İkinci
Soul Shards, Demonfire kanalı ve Focus gizlendi. No pet, Mana, Empty
metinleri gizlendi. Kayıtlar salt okunur kullanıldı. 41 betik ve üretim
kontrolü geçti. Schema86 girdisi olmadığından modern test atlandı.
0.65.6 yedeği `backups/ReboundBridge-0.65.6-before-0.65.7-20261224-172956/ReboundBridge`
altında 49 dosyada doğrulandı. 0.65.7 yerel kurulum, iki ZIP ve beş WA
modülü eşleşti. Canlı istemcide ekran görünümü henüz kontrol edilmedi.

## 24 Aralık 2026 — 0.66.0

Yerel başlangıç ve origin/main e91f963 idi. Kabul edilen liste güncel
kararlarla karşılaştırıldı. Ayarlar sekmeleri, süreli önizleme, sohbet,
temalar, grup seçenekleri ve görünüm aktarımı eklendi. Profil metni
yalnızca tanımlı alanlara yazılır. İçe aktarma düzenleme taslağında açılır.
Kişisel tuşlar, makrolar ve WA tetikleyicileri paylaşılmaz. Duruş
düğmelerinin Blizzard sahibi korunur. Gizli barlar için slotlar boşaltılmaz.

Lua denemelerinde ilk girişte CVar yazılmaması, süre dolması, savaşta
önizleme iptali, sohbet kanalı açma, tema geri alma, bölüm yükleme,
hatalı girdiyi reddetme, 36 uzmanlıkta aktarım, bar gizleme ve duruş
düğmeleri kontrol edildi. BigWigs yakın bitişte tekrarı önledi, farklı süre
ve elle seçilen sayaç korundu. 41 test betiği geçti. Schema86 Modernize.lua
sağlanmadığı için ayrı modern uyumluluk betiği çalıştırılmadı.
Üretim 36 paket, 756 yetenek girdisiyle eşleşti.

0.65.7 yedeği `backups/ReboundBridge-0.65.7-before-0.66.0-20261224-174823/ReboundBridge`
altında 49 dosyada doğrulandı. 0.66.0 kaynakları, yerel kurulum ve iki ZIP
52 dosyada eşleşti. WeakAuras 2.16.3 beş modül eşleşti. İstemci
kontrol edilmedi. Tam yeniden başlatma ve canlı oyun kabulü bekleniyor.
