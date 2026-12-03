# Rebound durum raporu

Son inceleme: **3 Aralık 2026**. Kaynak temeli: `4d50f98`;
**Bridge 0.17.0 / Flutter web**, Legion **7.3.5 build 26972**, PvE.
Bu rapor dokümantasyon temizliği sırasında güncellendi; bugün yeni oyun kabulü yapılmadı.

## Mevcut durum

| Alan | Durum ve sınır |
| --- | --- |
| Web editörü | Tek çalışma alanı; TR/EN Q, sürükle-bırak, menü/hover capture, değiştirilebilir hareket tuşları, kilitler ve hariç tuşlar |
| Öneriler | Normal → Shift → Alt → Ctrl, talent/pet kuralları ve ortak rol tuşları; kişisel erişim ölçümü veya rotasyon motoru değil |
| ElvUI sürekliliği | Fixed modunda 12 sabit ana sütun ve ayrılmış satır aralıkları; S ilgili satırın 12. düğmesi. Ek tuşlar kapasiteye bağlı; Compact seçeneği var |
| Katalog | 12 sınıf / 36 spec; tüm sınıfların mekanikleri veya her spell oyunda derinlemesine doğrulanmış değil |
| Karakter aksiyonları | `/rb → Character spells` ile oyuncu/meslek/mevcut pet kitabı; web'de inceleyerek isteğe bağlı ekleme ve tek tek kaldırma. Canlı senkronizasyon yok |
| Profil | Tarayıcıda spec/mod başına tek taslak; JSON indir/yükle yalnız aktif taslağı taşır. Bulut yok |
| Aktarım | Import string, önizleme, makro ve native yerleşim; Bridge 0.17.0 isteyen V4 named-set çıktısı |
| Raid/M+ | Aynı spec'te en fazla 10 adlandırılmış talent/makro/tuş seti; gear değişimi yok |
| Geri yükleme | Son import ve ilk native düzen yedekleri; spec/binding-set ayrımı ve başarısız kurtarmada tekrar denenebilir yedek. Oluşturulan makrolar silinmez |
| Yardımcı bar | Bağımsız click-only Bar 6; spell ve Mage toplu Portal/Teleport. Arbitrary item/custom macro yerleşimi desteklenmez |
| Yardımcı makrolar | Mount, tüketilebilir ve ekipman şablonları; Healthstone kullanımı ayrı aksiyon. Sahiplik ve gerçek kullanım testleri sınırlı |
| Practice | Hız/doğruluk egzersizi; kalıcı ilerleme ve rotasyon eğitimi yok |
| WeakAuras / CI | Ertelenmiş; Rebound aura üreticisi ve CI iş akışı henüz yok |
| Dağıtım | Lokal web; public yayın, otomatik addon kurulumu veya hesap sistemi yok |

Yeni profillerde Fixed ElvUI positions ve Shared role keys açıktır; bu alanları
olmayan eski JSON profilleri kapalı yüklenir. Tercihi değiştirmek mevcut tuşları
tek başına yeniden oluşturmaz; Generate ve kilit kuralları geçerlidir.

## Doğrulama kanıtı

- **2 Aralık otomatik sonuçları:** 89 Flutter testi, temiz analiz, başarılı web build;
  bridge, binding labels, loadouts ve spellbook Lua testleri geçti. Lua oyun API'leri
  mock kullanır; gerçek WoW kabulü değildir. Bugünkü doküman değişikliğinde yeniden çalıştırılmadı.
- **30 Kasım tarayıcı:** kilitli Incinerate R ve Bar 6 Gateway, Generate/yenileme sonrası korundu.
- **30 Kasım–1 Aralık gerçek Destruction:** MDung import/native restore ve yeniden Apply;
  40px görünüm, eski slot/ikincil tuş temizliği; savaş dışında F8 ve Bar 6 ayrımı;
  Life Tap F ve Healthstone Shift+E kullanımı, taş hakkı 3 → 2 gözlendi.
- Aynı MDung setine geri dönüş, farklı talentli set veya spec değişimi testi değildir.
  **0.17.0 sabit yerleşimi ve karakter aksiyonu aktarımı canlı kabul bekliyor.**

Ayrıntı ve test koşulları: [deneme günlüğü](LOCAL_TRIAL.tr.md).

## Öncelikli kalanlar

1. İzin verilen canlı oturumda Fixed/Compact, boş satırlar, S/modifier konumu ve
   spec değişimi sonrası süreklilik; farklı talentli M+ → Raid → M+, spec A → B → A,
   binding-set izolasyonu, yeniden başlatma/restore ve combat F8 kuyruğu.
2. Character spells gerçek aktarımı: ırk, meslek, mevcut pet, farklı karakter/eski
   export; mouseover rez, pet/sacrifice/service, Mage menüsü, mount/potion/ekipman,
   fiziksel TR Q/mouse ve form/vehicle/ElvUI profil davranışları.
3. Beş şüpheli kaynak varyantı: Affliction 232670, Assassination 1752/196819,
   Discipline 2061, Arcane 66. Gerçek kitap/replacement kanıtı olmadan otomatik ekleme yok.
4. Kullanıcı sonraki aşamayı başlatınca spec mekaniklerini izleyen WeakAuras tasarımı.
   WW Hit Combo stack ve son başarılı combo saldırısı gibi ihtiyaçlar kayıtlı;
   bütün classlar için bu derinlikte inceleme henüz yapılmadı.

Canlı kontroller kullanıcının **oyunu arka planda bırak, canlı testleri beklet**
tercihi nedeniyle bekliyor. WA/CI bu doküman temizliğinin kapsamına alınmadı.
Undo/history, kişisel erişim tercihleri, practice ilerlemesi, PvP ve bulut
[sonraki ürün işleri](ROADMAP.md); mevcut kabul testlerinin yerine geçmez.

## Bu temizlikte değişenler

Eski tarihli durum raporu ve tamamlanmış inceleme listeleri kaldırıldı. İki ayrı
deneme kaydı tek günlüğe birleştirildi; eski kurulum/protokol yönlendirmeleri
kabul listesinde güncellendi. Doküman dizini eklendi. Kaynak audit verisi ve
özgün istemci kanıtı korundu. Uygulama/addon kodu, kişisel ayarlar ve oyun dosyaları değişmedi.
