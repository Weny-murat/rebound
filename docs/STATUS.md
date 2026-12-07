# Rebound durum raporu

7 Aralık 2026 · **Bridge 0.24.5 / lokal Flutter web** · Legion 7.3.5 build26972 · PvE.
Bu belge güncel durumu özetler; tarihli kanıtlar [deneme günlüğündedir](LOCAL_TRIAL.tr.md).
Kullanıcı yeni denemelerden geri bildirim verdikçe düzeltme yapılacak. Canlı testler
kendiliğinden başlatılmaz; yayınlama yapılmadı.

## Uygulanan özellikler

| Alan | Mevcut durum | Sınır |
| --- | --- | --- |
| Oyun içi Plan | `/rb`: spellbook/talent, klavye, capture, kilit/hariç, Generate, reviewed Apply; 36 spec için 900 web parity senaryosu | Deneysel; canlı UI kabulü, özel macro/click-only editörü, kayıtlı seti taslağa alma ve practice açık |
| Web editörü | İngilizce arayüz; TR/EN Q, drag/drop, menü ve hover capture; hareket tuşu düzenleme, kilit, hariç tuş, reset | Browser/OS kısayolları girişleri yakalayabilir |
| Öneriler | Tüm spec'lerde ortak Normal → Shift → Alt → Ctrl havuzu; talent/pet/macro/ortak rol kuralları | Ortak rol ve mouse tercihleri açık istisnadır; kişisel erişim ölçümü ve rotasyon simülasyonu yok |
| Profil | Spec/mod taslakları, JSON indir/yükle, kilitlerin Generate ile korunması | Bir spec/mod için tek tarayıcı taslağı; bulut ve history yok |
| Katalog | 12 sınıf / 36 spec, talent aksiyonları; Character spells ile ırk/meslek/mevcut pet ekleme | Derin mekanik/cast doğrulaması tamamlanmış değil; snapshot canlı senkronizasyon değil |
| Import ve makrolar | Import string, önizleme, makro oluşturma, native yerleşim, mouseover rez | Macro kapasitesi ve oyun kısıtları geçerli; preview cast kanıtı değil |
| Raid/M+ setleri | Aynı spec için en fazla10 ad; talent/macro/binding Apply ve önceki sete dönüş | Gear değiştirme yok; gerçek farklı-talent/spec geçiş kabulü açık |
| Geri yükleme | Son import/ilk native yedekleri, spec/binding-set izolasyonu ve retry | Oluşturulan makrolar silinmez; tam restart/restore canlı matrisi açık |
| Learning UI / ElvUI | Preview → Apply, Fixed/Compact, key label, F8, ayrı Bar6; party/raid solda, castbarlar unit frame'de | Güncel bütün geometrinin combat/canlı kabulü yok |
| Kaynak çakışması | Rebound WA class resource varsa ElvUI classbar gizlenir, yoksa geri gelir | Kişisel WA ve keyfi load koşulları otomatik tanınmaz |
| Utility | Mount/item/equipment macro şablonları, ayrı Healthstone use, Mage Portal/Teleport menüleri | Bar6 arbitrary item/custom macro almaz; gerçek kullanım testleri kısmi |
| Practice | Hız/doğruluk egzersizi | Kalıcı gelişim kaydı ve rotasyon eğitimi yok |
| WeakAuras | 36 spec /1020 tracker tanımı; dinamik kompakt yerleşim, mekanik/CD ayrımı, native import | Her tanım aynı anda görünmez; bütün mekanikler veya canlı kabul tamamlandı demek değil |
| Dağıtım | Lokal web ve addon ZIP; git üzerinden ortak çalışma | Public hosting, hesap, cloud sync ve CI yok |

## WeakAuras kapsamı

32px mekanik ikonları ve24px cooldownlar ayrı satırlarda; gizlenen ikonlar boşluk
bırakmaz. Cooldown ve charge ikonları yalnız savaşta, toplam cooldown/recharge süresi en az
45 saniyeyken yeniden dolum sırasında görünür. Bütün paketlerde yerleşim ve CD filtresi için custom Lua, WW'de ayrıca başarılı saldırı
takibi vardır. 28spec'e35 native aura eklendi; pet/grup alıcısı hataları düzeltildi.

756 talent: **82 mekanik+CD, 78 mekanik, 155 yalnızCD, 441 inceleme bekliyor**.
441 eksik aura sayısı değildir; pasifler ve özel etkileşimler de bu kategoridedir.
[Spec bazlı açık mekanikler](WEAKAURAS_ALL_SPECS.tr.md) ve [makine raporu](aura-coverage.json)
günceldir. Kesin absorb, guardian census/süre, multi-target/snapshot, bazı stack
mekanikleri ve legendary/set katmanı açık. Kaynakta ID bulunması canlı kanıt değildir.
Mevcut kişisel gruplar otomatik güncellenmez; ilgili eski Rebound grubu kaldırılıp
Auras menüsünden yeniden import edilir.

## Doğrulama

- Son WA kontrolleri: 36spec/1020tracker,756talent, unit/caster, talent gates,
  dolu/seyrek/boş layout ve gerçek kurulu WA import/grow kodu mock ortamda geçti.
- Son web/model denetimi:99 Flutter testi ve 4536 hareket/talent/mouse senaryosu geçti;
  analyze temiz. Bunlar tüm talent kombinasyonları veya DPS optimumu kanıtı değil.
- 0.23.0 lokal web build/ZIP başarılı; kurulu addon dosyaları hash ile eşleşti.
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
