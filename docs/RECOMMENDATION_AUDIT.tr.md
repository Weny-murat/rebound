# Öneri motoru denetimi — 7 Aralık 2026

## Kapsam

`Profile.suggest`, inclusion/priority kuralları, rol ve mouse atamaları, kilitler,
hareket/excluded filtreleri, talent/pet/PvE değişimi, macro replacement, JSON yükleme,
web spec/draft geçişi ve export hata kontrolleri incelendi.

## Düzeltilenler

| Bulgu | Sonuç |
| --- | --- |
| Combat utility normal tuşları atlayarak Shift'e gidiyordu | Önceki düzeltme: bütün dahil aksiyonlar ortak Normal → Shift → Alt → Ctrl havuzunda |
| Opsiyonel aksiyonlar boş Shift varken Alt'a gidiyordu | Önceki düzeltme: inclusion yalnız katılımı, priority yalnız yerleşme sırasını belirler |
| Ortak rol ataması hareketin fiziksel tuş filtresini atlıyordu | Genel havuzla aynı hareket filtresi; rol tuşu uygun değilse ortak havuza dönüş |
| Replacement macro orijinal spellin kilidini kaybediyordu | Kilit spell → macro → spell geçişinde aktarılır |
| Macro mouse rolü orijinal spell yerine Macro etiketinden okunuyordu | Rol orijinal spell veya seçili talent grant üzerinden çözülür |
| Yeni spec ortak rol ve fixed-layout tercihini varsayılana döndürüyordu | Yeni draft bu tercihleri mevcut profilden devralır; kayıtlı draft kendi ayarını korur |
| Açıklamalar combat utility için zorunlu Shift izlenimi veriyordu | Katmandan bağımsız açıklama ve açık rol önceliği metni |

## Hareket ve spell kullanım biçimi

Freed movement keys, including S, accept every spell type. Movement-finger
conflicts are preference costs, not eligibility restrictions. Nearby letters
are preferred over farther keys; stationary casts retain a soft preference for
the forward-finger area. Actual movement assignments, exclusions and locks remain
protected. Normal -> Shift -> Alt -> Ctrl remains the primary ordering, with
explicit shared-role and locked bindings preserved. Temporary proc and
artifact/gear istisnaları canlı simüle edilmez. Ayrıntılı 36spec tablosu ve4536
senaryo sonucu [hareket denetimi](MOVEMENT_BINDING_AUDIT.tr.md) içindedir.

## Kalan bilinçli davranışlar

- Generate kilitli atamaları korur; diğerlerini öncelik sırasıyla yeniden üretir.
- Talent/pet/mode değişikliği `preserveBindings` kullanır. Geçerli eski atamalar
  boşluk olsa bile taşınmaz; bu süreklilik isteğidir. Genel sıralama için Generate.
- Shared role keys açıksa rol tuşları önceden ayrılır; dolu/hareket/excluded tuşlarda
  ortak havuza dönülür. Ayar kapalıyken klavye rol rezervasyonu yapılmaz.
- İki yan tuşlu mouse seçimi interrupt/defensive için Mouse4/5 tercihidir.
- Bar 6 aksiyonları klavye önerisine girmez. Mage travel menüleri click-only'dir.
- Havuz tükenince key uydurulmaz: unassigned/export hatası gösterilir.
- Manuel çakışmalar ve desteklenmeyen tuşlar export doğrulamasında gösterilir;
  preserve işlemi kullanıcı atamalarını sessizce düzeltmez.
- Pet/talent/spec kuralları spell katılımını ve önceliğini etkiler; farklı tuş
  katmanlarına doğrudan yönlendirme yapmaz.

## Kanıt ve sınır

99 Flutter testi geçti; Retri ve remap parmak grubu davranışı doğrulandı. `recommendation_test.dart` 36 spec için
opsiyonel seçimler, excluded ve preserve yollarında alt katman boşluklarını denetler.
`recommendation_audit_test.dart` 36 × 21 × 2 = 1512 talent/mouse senaryosunda
çakışmasız üretim, deterministik Generate ve JSON round-trip kontrol eder.
Bu tüm 3^7 talent kombinasyonlarının exhaustive testi değildir. Mevcut continuity,
macro, character spell, utility ve widget testleri de çalıştırıldı.

Bu denetim yerleştirme mantığı ve durum geçişlerini doğrular; bütün spell
priority değerlerinin gerçek savaş için optimal olduğuna dair canlı oyun kanıtı
değildir. Rotasyon simülasyonu değildir. Kişisel tarayıcı profili değiştirilmedi.
