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
