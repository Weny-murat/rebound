# Spec tabanlı WeakAuras üretimi

Durum: araştırma ve öneri; aura üreticisi henüz uygulanmadı. Hedef WoW 7.3.5
build 26972 ve yerelde kurulu WeakAuras 2.16.3. Retail uyumluluğu varsayılmaz.

## Mevcut durum

Oyunda Legion Raid Core ve WR1440 destek grupları yüklendi. `Outline 1` grubu
Warlock/Affliction koşullu; Destruction'da yüklenmemesi doğru. Bu kişisel gruplar
Rebound paketine kopyalanmayacak. Hazır bir Rebound Destruction paketi yok.

## Önerilen yapı

Ortak bir üretici, her spec için ayrı bir grup oluşturur. Tüm karakterler aynı
görsel dili kullanır; yalnız aktif class/spec ve uygun talent koşulları yüklenir.
İlk kapsam Destruction, Affliction, Frost DK ve Blood DK; sonra 36 spec'e genişleme.

Üç veri katmanı gerekir:

1. Ortak görünüm: ikon boyutu, dizilim, font, cooldown ve süre gösterimi.
2. Spec tanımları: kaynak, cooldown/charge, proc, kendi buff'ı, hedef debuff'ı,
   talent/öğrenilme/ekipman koşulları ve görünme kuralları.
3. Kullanıcı tercihleri: hangi takipler açık, konum, ölçek, savaş dışında gösterim.

Mevcut spell kataloğu yalnız başlangıç kaynağıdır. Cast spell ID ile uygulanan
buff/debuff ID aynı olmayabilir. Her takip için aura ID, unit (`player`/`target`),
kendi cast'i filtresi, stack ve süre davranışı ayrıca doğrulanır. Her keybind'i
otomatik olarak auraya çevirmek ekranı gereksiz yere doldurur.

| Spec | İlk doğrulanacak takipler |
| --- | --- |
| Destruction | Soul Shard miktarı/parçaları, hedefte kendi Immolate'ı, Conflagrate charge, Havoc süresi, seçili Channel Demonfire cooldown'u |
| Affliction | Soul Shard, hedefte kendi Agony/Corruption/Unstable Affliction takibi; UA çoklu uygulama davranışı ayrıca incelenir |
| Frost DK | Runic Power, rune yenilenmesi, Killing Machine/Rime proc'ları, Pillar of Frost |
| Blood DK | Runic Power/rune, Bone Shield stack/süre, Blood Boil charge, Vampiric Blood |

Bu tablo bir test kapsamıdır; spell/aura ID doğrulaması tamamlanmış bir katalog
değildir. Rotasyon tavsiyesi, raid uyarıları ve combat rez grup sayacı ilk pakete
dahil edilmez. Raid mekanikleri mevcut kişisel paketlerle ayrı tutulur.

## Aktarım seçenekleri

| Yol | Avantaj | Ek iş / sınır |
| --- | --- | --- |
| Rebound Bridge → WeakAuras import önizlemesi | Kurulu addonun kendi inceleme ve güncelleme ekranı kullanılır; webde codec gerekmez | Bridge ve sürüme özel şablonlar gerekir |
| Web → WeakAuras import string | Kullanıcı doğrudan `/wa → Import` yapabilir | Eski sürüm serializer/compression/encoding uyumu ve round-trip testleri gerekir |
| Tek custom-script aura motoru | Tek pakette dinamik davranış | Kod inceleme, performans, sürüm farkları ve hata ayıklama yükü daha yüksek |

Öneri: ilk yol ile prototip. `/rb` içinde ayrı **Auras → Preview** işlemi olsun.
Normal keybind Apply sessizce aura kurmasın. Üretici `{d=group, c=children}`
tablosunu doğrulayıp kurulu `WeakAuras.Import` önizlemesini açsın; kullanıcı WA
ekranından kurulumu tamamlasın. İlk şablonlar yerleşik trigger'larla hazırlansın;
custom Lua yalnız yerleşik trigger'ın yetersiz kaldığı doğrulanmış durumda düşünülsün.

Web import string çıktısı ikinci adım olabilir. Önce aynı şablonun oyun içinde
WA export/import turu doğrulanmalı; ardından encoder bu çıktıyla karşılaştırılmalı.

## Yerel sürümden teknik bulgular

Kurulu `WeakAuras/Transmission.lua` incelendi (SHA-256:
`F8CE4984317395C519BF19395C0918A01D4039EC8685B8BB318494113532C572`).

- `WeakAuras.Import(inData, target)` tablo veya metin kabul ediyor; önizleme açıyor.
  Fonksiyonun dönmesi kurulumun tamamlandığı anlamına gelmiyor. Bu sürümde modern
  örneklerdeki completion callback parametresi yok.
- `DisplayToString` grup ve çocuklarını dışarı aktarabiliyor.
- Bu yerel export yolu AceSerializer + LibDeflate kullanıp `!` öneki üretiyor;
  decode tarafı ayrıca `!WA:n!` sürümlerini ayırıyor. Güncel retail formatı
  doğrudan hedef alınmamalı.
- `Prototypes.lua` içinde Power ve Cooldown Progress (Spell) yerleşik trigger'ları
  mevcut. Aura/charge/rune koşulları gerçek istemcide tek tek denenmeli.

Upstream karşılaştırma kaynağı:
[WeakAuras Transmission.lua](https://github.com/WeakAuras/WeakAuras2/blob/main/WeakAuras/Transmission.lua).
Güncel upstream kodu yerel Legion sürümü için uyumluluk kanıtı değildir.

## Güncelleme ve veri sahipliği

- Üretilen gruplar `Rebound / <class> / <spec>` ad alanını kullanır.
- Grup ve çocuklar sabit mantıksal anahtar/UID ile eşleşir; tekrar kurulum kopya
  üretmemeli. Mevcut kişisel auralar adına bakılarak üzerine yazılmaz.
- Şablon sürümü ve kurulu veri özeti saklanır. Kullanıcının değiştirdiği içerik
  tespit edilirse otomatik üzerine yazmak yerine ayrı kopya/güncelleme seçimi sunulur.
- Güncellemeden önce WA export yedeği alınır. WeakAuras geri dönüşü, keybind
  Restore işleminden ayrı tutulur.
- Talent değişimi için mümkün olduğunca WA load koşulları kullanılır; her talent
  değişiminde bütün grup silinip kurulmaz. Eksik artifact veya pet de göz önüne alınır.

## İlk denemenin kabul ölçütleri

1. Destruction için küçük bir grup: kaynak + Immolate + Conflagrate.
2. WA kapalı/uyumsuzken anlaşılır mesaj; keybind ve barlara etkisi yok.
3. Kurulumdan vazgeçme, iki kez import, export/import ve reload testleri.
4. Hedef değişimi, kendi/başkasının debuff'ı, charge yenilenmesi, talent/spec
   değişimi ve savaş dışında görünüm testleri.
5. Kullanıcı konumu/ölçeği değiştirdiğinde güncellemenin davranışını doğrulama.
6. İlk üç takip doğrulandıktan sonra dört spec ve ortak şablon kütüphanesine genişleme.
