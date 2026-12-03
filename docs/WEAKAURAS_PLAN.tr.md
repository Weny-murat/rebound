# WeakAuras ortak altyapısı

**Güncel uygulama: Bridge 0.21.0; [36 spec kapsamı](WEAKAURAS_ALL_SPECS.tr.md).**
Aşağıdaki P0/P1 tarihsel tasarım aşamaları canlı kabul kanıtı değildir.
33 ek paket `tools/aura_rules.py` + offline `build_auras.py` ile üretilir.
Native ortak kaynak/aura/CD ve grup sayımı kullanılır; WW tek custom TSU istisnasıdır.

3 Aralık 2026 — **tasarım aşaması başladı**. Kullanıcı önce ortak altyapı ve spec
mekaniklerinin çıkarılmasını, Destruction ile başlanmasını istedi. Bu belge tasarım
sözleşmesidir. **Bridge 0.18.0 ile P0 prototipi eklendi:** `/rb → Auras`
üç yerleşik tracker üretip WA import önizlemesini açar. Canlı kabul henüz yok.
Hedef Legion 7.3.5 build 26972, yerelde incelenen WeakAuras 2.16.3 portudur.
Canlı testler bekliyor; oyun odak/girdisi ve kişisel aura değişikliği yapılmadı.

## Kapsam ve görsel dil

Amaç mekanik durumunu göstermek: kaynak, kendi DoT'u, charge, tüketilen proc,
aktif hasar penceresi ve hazırlık eksikleri. Her keybind bir aura olmayacak.
"Hazır", "eksik", "süre azalıyor" birer durumdur; "sırada bunu kullan" rotasyon
kararı ayrı ve kapsam dışıdır. Cast, talent, hedef veya tuş otomatik uygulanmaz.

Ortak yerleşim: ortada kaynak; altında hedef bakımı; yanında proc/pencere;
isteğe bağlı küçük yardımcı bölüm. İlk görünüm ses vermeyen sade bir tasarım olsun.
Aktif combat uyarısı ile savaş dışı hazırlık uyarısı ayrı tutulur. Renk yanında
ikon/sayı/metin kullanılır. Her bölüm kapatılabilir, taşınabilir ve ölçeklenebilir.
İlk pakette sabit grup/ankorlar tercih edilir; talent değişince ikonlar sürekli yer
atlamaz. Genel ikon ölçüsü 40px başlangıç tercihidir, kullanıcı değiştirebilir.

WA grubu ElvUI tuş slotunun sahibi değildir. S'nin sabit konumunu mevcut native
bar sistemi korur; WA mekanik yerleşimi ondan bağımsızdır. İlk prototip key label
tekrarlamaz. Sonraki isteğe bağlı etiketler web taslağından değil, uygulanmış oyun
bindinginden okunur; custom macro için belirsiz eşleşme varsa etiket gösterilmez.

## Katmanlar ve sorumluluklar

| Katman | Sorumluluk | Sınır |
| --- | --- | --- |
| Spec manifesti | Sabit tracker anahtarı, spell/aura ID, talent kapısı, gözlem kaynağı ve kanıt durumu | UI metni veya tooltip yüzdesi mekanik doğrulama yerine geçmez |
| Ortak şablonlar | resource, own-aura, charges/cooldown, channel, availability, ileride successful-cast history | Önce WA yerleşik trigger; tek büyük custom Lua motoru yok |
| Legion adapter | İncelenen WA portuna uygun load/trigger/condition tabloları ve UID eşlemesi | Retail formatı veya yalnız sürüm numarası uyumluluk kanıtı değildir |
| Üretici | Seçilen izleyicilerden fresh group/children tabloları; sınıf/spec/talent kapıları | Kullanıcı metninden Lua üretmez, hazır whitelist şablonları kullanır |
| Bridge akışı | Uygunluk, değişiklik özeti, yedek yönlendirmesi, WA import önizlemesi | Binding Apply'dan bağımsız; doğrudan SavedVariables yazmaz |
| WA runtime | Oyun eventlerinden gerçek kaynak/aura/charge durumu ve çizim | Web önerisi, keypress veya eski export gerçek cast kanıtı değildir |

**İlk aktarım tercihi:** `/rb → Auras → Destruction → Review → Open WA import`.
0.18.0 prototipinde ayrı spec seçimi yok; Destruction review doğrudan açılır ve
Open WA import kullanılır. Web şimdilik seçim/açıklama tarafı olabilir; standart
WA import string encoder ikinci aşamadır. Rebound named-set V4 içine WA Lua/payload
sıkıştırılmaz; WA şablon sürümü, manifest sürümü ve set protokolü birbirinden ayrıdır.

0.18.0 uygulama dosyaları:
`addon/ReboundBridge/AuraDefinitions.lua` (manifest), `AuraTemplates.lua` (şablon),
`Auras.lua` (adapter/preview), `tools/test_auras.py` (Lua mock sözleşme testleri).
İlk paket Bridge ile yerel üretilebilir; Flutter'a codec eklemek gerekmiyor.

## Manifest sözleşmesi

| Alan | İçerik |
| --- | --- |
| `schemaVersion`, `templateVersion` | Veri şekli ve görünüm/trigger değişikliği ayrı sürümler |
| `key` | Örn. `warlock.destruction.immolate`; isim çevirisinden bağımsız kimlik |
| `class`, `specId` | WARLOCK / 267; load kapısı runtime'da değerlendirilir |
| `kind`, `unit`, `caster` | own-aura / target / player gibi açık takip kapsamı |
| `castSpellIds`, `auraSpellIds` | Ayrı listeler; bilinmeyen aura ID boş ve blocked olabilir |
| `requires` | Talent spell ID, öğrenilme, pet, ekipman/trait koşulları; runtime doğrulaması |
| `display` | Bölüm, sıra, görünürlük, sayaç/süre ve uyarı politikası |
| `evidence` | Kaynak dosya/hash, candidate/source-reviewed/client-verified durumu, test tarihi |
| `acceptance` | Tracker'a özgü geçmesi gereken senaryolar |

Örnek (taslak veri; doğrudan WA import değildir):

```json
{
  "schemaVersion": 1,
  "key": "warlock.destruction.immolate",
  "class": "WARLOCK",
  "specId": 267,
  "kind": "own-aura",
  "unit": "target",
  "caster": "player",
  "castSpellIds": [348],
  "auraSpellIds": [157736],
  "evidence": {"status": "source-reviewed", "liveVerified": false},
  "display": {"section": "target", "order": 1, "refreshAlert": false}
}
```

Talent seçimi manifestte spell ID ile tutulur; adapter class/spec kataloğundan
row/column ve WA index üretir. Eski şablondaki index körlemesine alınmaz.
`(row - 1) * 3 + column` eşlemesi, mevcut klient talent ekranıyla da doğrulanır.
Eksik/yanlış eşleşme sessiz yanlış yüklenme yerine tracker'ı engeller.

## Ortak runtime kuralları

- **Bilinmiyor ≠ yok.** Öğrenilmemiş/uyumsuz API/veri erişimi yoksa unknown veya
  unavailable; gerçek sorguda bulunmayan aura absent. Yanlış kırmızı "eksik" uyarısı verme.
- Player buff ve target debuff ayrı; kendi DoT'u caster GUID ile filtrelenir.
  Hedef değişince eski GUID state'i temizlenir. Target yok/ölü/dostken DoT eksik alarmı yok.
- Kaynak raw/max/display birimi ayrı tutulur. Charge sayısı, max ve recharge süresi
  API'den okunur; GCD tek başına spell cooldown'u veya hazır olamama sayılmaz.
- Süre/stack/duration gerçek aura sonucundan gelir; tooltip placeholder veya
  sabit 20/30 saniye varsayımı runtime kaynağı değildir. Refresh/pandemic uyarısı
  kanıtlanmadan açılmaz; uzatılmış duration'dan körlemesine yüzde hesaplanmaz.
- Başarılı cast geçmişinde yalnız oyuncu kaynaklı, whitelist içindeki başarılı
  eventler kullanılır. Failed/interrupted, auto attack, pet ve proc damage dışlanır.
  Channel start/completion için tracker'a özel açık kural gerekir.
- Multi-target modülü GUID tabanlı ve sınırlı cache kullanır; ölüm, aura remove,
  timeout, dünya/spec değişimi ve reload'da temizlenir. Görüşten çıkmış hedeften
  kesin var/yok sonucu çıkarılmaz. Combat log şeması Legion adapter'da doğrulanır.
- Talent/spec değişimi yükleme koşullarını yeniler, paketi silip kurmaz. Ölüm/rez,
  pet değişimi, reload/world entry sonrası mevcut durum yeniden sorgulanır.
- Yerleşik event tetikleyicileri tercih edilir; her frame bütün auraları tarama yok.
  Custom kod gerekirse gerekçe, kaynak ve test ayrı tutulur; script izni gizlenmez.

## Spec modülleri

Bu tablo genişleme taslağıdır; Destruction dışındakiler henüz derinlemesine incelenmedi.

| Spec | Ortak parça | Spec'e özgü doğrulama |
| --- | --- | --- |
| Destruction | Shard, own DoT, charge, player buff, cooldown | Backdraft tüketimi, Eradication, Empowered Life Tap, Havoc hedefi, Roaring Blaze |
| Affliction | Shard, own DoT, stack, artifact buff | Agony stack, Corruption, çoklu UA uygulaması/süreleri, Reap/Tormented Souls, talent replacement |
| Frost DK | Runic Power, rune, proc, cooldown | Killing Machine/Rime tüketimi, Pillar, Breath aktifken kaynak ve channel davranışı |
| Blood DK | Runic Power, rune, aura stack, charge | Bone Shield, Blood Boil, Death Strike sonrası kaynak/iyileşme bağlamı, savunma pencereleri |
| Windwalker (sonraki genişleme) | Energy/Chi, successful-cast history, stack | Mastery: Combo Strikes ile talent Hit Combo ayrımı; gerçek stack, son başarılı uygun saldırı ve tekrar uyarısı |

WW'de "son saldırı şu, tekrar etme" ile otomatik bir sonraki spell önerisi aynı iş
değildir. Stack buff'ının ID'si, hangi saldırıların dahil olduğu, channel/başarısız
cast/reset davranışı ve talent kapısı ayrı incelenecek. Retail kuralları taşınmaz.

## Yerel kaynak doğrulaması — 3 Aralık

Kurulu TOC: WeakAuras **2.16.3**, Interface **70300**, port açıklamalı.
Yalnız addon kaynakları okundu; kişisel SavedVariables kullanılmadı/kopyalanmadı.
Kaynaklar yerel olduğundan ev ajanı kendi sürümünü yeniden karşılaştırmalıdır.

| Yerel dosya | SHA-256 |
| --- | --- |
| WeakAuras/Transmission.lua | F8CE4984317395C519BF19395C0918A01D4039EC8685B8BB318494113532C572 |
| WeakAuras/Prototypes.lua | 711AC9D2F1FC3934F670BE284D76DABD6E62302A20FC86F268BF0AA68C307BD8 |
| WeakAuras/BuffTrigger2.lua | 2E3205BC7CFEC4AD6A5B72205366BE739A606C5D77A2CFB5E35FBEEFD9617C98 |
| WeakAurasTemplates/TriggerTemplatesData.lua | 4840A4E3A18D77637378A71D128CD73A8BBDEFCAC6CEB0D467438E6248CD1FB8 |

- Transmission:1720 `WeakAuras.Import(inData, target)` `{d=group,c=children}` veya
  string alır; PreAdd sonrası import önizlemesini açar. Dönüş kurulum onayı değildir.
- Aynı fonksiyondaki `type(target) ~= nil` kontrolü nil target'ta da girer; hedef
  bulunamazsa false/uyarı dönüp yine önizleme açabilir. Adapter bunu "import edildi"
  veya kesin "önizleme açılmadı" diye yorumlamamalı. Yerel WA kaynağı değiştirilmez.
- `DisplayToString` export'u mevcut; codec AceSerializer/LibDeflate yoludur.
  Web codec'i için önce bu portla golden export/import örneği gerekir.
- Prototypes:684–699 soul shard powerType 7 için raw üçüncü argüman ve /10
  görüntü birimi kullanır. Power trigger bu yolu kullanır; parçaları ikinci kez bölme.
- BuffTrigger2 ownOnly desteği var. TriggerTemplatesData'da Immolate aura 157736,
  Backdraft 117828, Eradication 196414, Empowered Life Tap 235156 adayları var.
- **Şablon kusuru:** Eradication `talent=10`; mevcut katalogda row 2 / col 2,
  yani index 5. Index 10 Cataclysm'e gider. Şablon ayrıca başka spec girdileri içerir;
  tüm Destruction tablosunu kopyalamak güvenilir yöntem değildir.

Ek kanıt: [katalog talent verisi](../assets/data/talents.json),
[Warlock kaynak snapshot](../assets/data/warlock_source.json),
[önceki istemci raporu](client-report-26972-destruction.md).
Tauri spell sayfalarına bu turdaki web erişimi başarısız oldu; önbellekteki kaynak
metinleri ve yerel WA kodu kullanıldı. Bunlar canlı cast/aura eşleşmesi kanıtı değildir.

## Import, güncelleme ve veri sahipliği

0.18.1 sınırı: aşağıdaki genel güncelleme akışı sonraki aşamadır.
İstisna: 0.18.0 import hatasından kalan doğrulanmış boş parent, kullanıcı onayı ve
yedekle eksik üç çocuğu ekleyen WA update önizlemesine açılabilir. İlk prototip mevcut
UID/marker eşleşmesini bulursa no-op yapar; kullanıcı trigger/konumunu değiştirmiş
olsa da yazmaz. Eksik kurulum veya ad/UID çakışmasında durur. Otomatik yedek veya
merge yoktur; kullanıcı export yedeğiyle yalnız ilgili grubu kaldırıp tekrar kurabilir.

1. Sürüm/özellik kontrolü, spec ve tracker özeti; combat'ta import açmayı ertele.
   WA eksik/uyumsuzsa keybindler etkilenmeden anlaşılır mesaj ver.
2. `Rebound / Warlock / Destruction` ad alanı; her mantıksal tracker sabit UID.
   Display adı tek başına sahiplik kanıtı değildir. UID/şablon sürümü ve üretilmiş
   içeriğin özeti karşılaştırılır; beklenmedik UID/ad çakışması üzerine yazılmaz.
3. İlk import ve güncellemede WA'nın önizlemesi kullanıcıya gösterilir. İptal,
   kurulum, kopya veya güncelleme sonucu sonradan gerçek kurulu veriyle doğrulanır.
4. Değişiklik yoksa no-op; kullanıcı konum/ölçek/enable tercihleri korunur.
   Kullanıcı trigger/body değiştirmişse ayrı kopya veya açık update seçimi gerekir.
5. Güncelleme öncesi WA export yedeği; geri dönüş ayrı `/wa` import işlemidir.
   Rebound keybind Restore'ın auraları geri yüklediği iddia edilmez.
6. Affliction/raid kişisel grupları otomatik silinmez, taşınmaz veya load koşulu değişmez.

## Uygulama sırası ve kabul kapıları

1. **Şimdi tamamlanan tasarım:** bu sözleşme ve [Destruction matrisi](WEAKAURAS_DESTRUCTION.tr.md).
2. **Kodlandı, canlı kabul bekliyor:** manifest/şablon/adapter ve yalnız Soul Shards + Immolate +
   Conflagrate önizleme üretimi. Her biri ayrı kapatılabilir; no custom script hedefi.
3. **Otomatik doğrulama:** şema/UID benzersizliği, spec/talent kapıları, exact aura/caster,
   bilinmeyen veri, export/import fixture, sürüm hatası, iptal/güncelleme çatışması,
   keybind/save-set'e yazılmaması. Gerçek WA fixture yoksa mock sonucu diye etiketle.
4. **İzinli canlı kabul:** WA preview iptal/iki kez import/export/reload; shard parçası,
   iki Warlock Immolate ayrımı, hedef değişimi/ölümü, Conflagrate charge yenilenmesi,
   spec değişimi; kişisel grup ve yerleşimin korunması. Bunlar şu an bekliyor.
5. Sonra Backdraft/Eradication/Empowered Life Tap ve Havoc; ardından Demonfire,
   artifact/pet/hazırlık; diğer spec'lere kabul edilen ortak parçalarla geçiş.

## 0.20.0 spec genişlemesi

[WW/Frost mekanik ve 42 talent denetimi](WEAKAURAS_SPEC_AUDIT.tr.md): uygulanan takipler,
custom WW başarılı-cast geçmişi, kaynak uyumsuzlukları ve canlı kabul listesi.
Destruction korunur; aktif spec kendi paketini seçer. Tam sınıf kapsamı iddiası yok.
