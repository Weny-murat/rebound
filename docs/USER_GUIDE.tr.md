## 0.66.10 — görev ve bölge düğmeleri

Rebound barları açıkken **Quest** ve **Zone** geçici eylemleri ana çubukların
sağında ayrı yerler kullanır. Savaş dışında `/rb quest` yaz. Sadece bölge
yeteneği açıksa **Zone**, diğer durumlarda **Quest** seçilir. `/rb zone`
doğrudan **Zone** düzenleyicisini açar. Görev yokken de yer tutucuyu
sürükleyebilir, tekerlekle boyutunu ayarlayıp **Lock & save** ile bu
uzmanlığa kaydedebilirsin. İki düğmenin ne zaman görüneceğini oyun belirler.
**Restore bars** ile Blizzard yerleşimine dönülür.

## 0.66.9 — sohbet grupları

`/rb chat` → **Main chat** → **Compact left** seç. **Group tabs** açıkken
önizle ve **Keep changes** ile kaydet. Kompakt görünüm zaten açıksa
`/reload` yeterli. Blizzard'ın ana sohbetine gelen mesajlar iki satırlı
kontrol alanının üst sırasından okunur.

| Sekme | İçerik |
|---|---|
| All | Blizzard'ın ana sohbeti |
| Group | Party, raid, raid uyarıları ve instance |
| Guild | Lonca, officer ve lonca başarıları |
| Whisper | Gelen ve gönderilen fısıltılar, Battle.net dahil |
| Loot | Ganimet, para ve para birimleri |
| World | General, Trade, World gibi numaralı kanallar |

Alt sıradaki harfler yazı kutusunu açar. Grup seçmek mesajın gönderileceği
kanalı değiştirmez. Başka bir grubu okurken gelen mesajlar sarı noktayla
belirtilir. **Copy**, **Links** ve **Latest** okunan gruba uygulanır.
Her grup en fazla 150 satır tutar. Mesajlar diske yazılmaz. Ana sekmeye
gelmeyen kanallar veya ayrı pencereye yönlendirilmiş fısıltılar eklenmez.

## 0.66.5 — mat çerçeve renkleri

Rebound can, güç ve sınıf kaynağı çubuklarında mat palet varsayılan olarak
açıktır. Eski renkleri denemek için `/rb settings` → **Display** →
**Matte frame colours** seçeneğini kapatıp **Preview for 15 s** düğmesine bas.
**Keep changes** seçimi kaydeder. **Cancel** mevcut renklere döner.
Blizzard sınıf renkleri ve kişisel WeakAuras ayarları değişmez.

## 0.66.3 — birleşik çanta ve kompakt sohbet

0.66.x yüklüyse savaştan çıkıp `/reload` yap. `/rb compact` ile 15 saniyelik
önizlemeyi aç. Ayar penceresi kapanır, üstte küçük bir onay çubuğu kalır.
**B** ile çantayı kontrol et. **Keep changes** veya `/rb keep` görünümü bu
karakter ve uzmanlık için kaydeder. **Cancel**, `/rb cancel`, ana menüyü
yeniden açmak veya süre sonu eski ayarlara döner.
**Inventory** sağda 0–4 numaralı çantaların kendi düğmelerini kullanır.
Bankada standart görünüm geçerlidir. Savaş sırasında yeni yerleşim uygulanmaz.
ElvUI çanta modülü veya başka bir çanta yöneticisi açıksa önce onu devre dışı bırak.
Çanta için `/rb skins` → **One inventory window**, sohbet için `/rb chat` →
**Main chat** üzerinden ayrı seçim yapabilirsin. **Compact left** sohbeti sol
alta alır, **Styled** yerini korur. Yazarken kanal düğmeleri gizlenir.

Çantayı başlıktan sürükle. **Search** alanı ad, tür veya eşya seviyesiyle
eşleşen ikonların altını çizer. **All → Gear → Junk** düğmesi filtreyi değiştirir.
Renkli kenarlar kaliteyi, ekipmandaki sayı eşya seviyesini gösterir.
**J** satılabilir gri eşyalardır. Alttaki **Junk** toplam satış değeridir.
Otomatik satış yoktur. **Sort** bütün çantalarda istemcinin sıralamasını
çalıştırır. Önizlemede ve savaşta çalışmaz. Sohbette **Latest** aşağı
kaydırır. Savaş dışında eşya, büyü, başarı ve para birimi bağlantılarının
üzerine gelerek açıklamayı görebilirsin.

## 0.66.0 ile ilk deneme

1. 0.66.0 üç yeni Lua dosyası kullanır. Kurulumdan sonra oyunu tamamen kapatıp aç.
   Karakter seçiminde ReboundBridge ve WeakAuras'ı etkinleştir. Bu düzeni
   denerken ElvUI ve NDui kapalı olsun. Başka bir arayüz eklentisi aynı
   Blizzard düğmelerini yönetirse barlar yer değiştirebilir.
2. `/rb` → **Enable bars** mevcut tuş ve slotlarını kullanır. **Restore bars**
   Blizzard düğmelerini önceki yerlerine döndürür. Bu işlem bir tuş veya
   büyü yerleşimi yedeğini geri yüklemez. Ana alan 8 × 3, ek alan 12 × 2,
   yan alan 3 × 4 ve Utility 4 × 3'tür. `/rb` → **Unlock UI** ile kilidi aç.
   Çubuğu sürükleyerek taşı. Sağ tıkla **Scale**, **Columns** ve **Buttons**
   ayarlarını aç. **12 buttons / 4 columns** seçeneği 4 sütun ve 3 satır
   oluşturur. Görünmeyen düğmelerin büyüleri ve tuşları korunur. **Reset grid**
   varsayılan sayıyı ve ölçeği geri getirir. **Gap** ile düğme aralığını,
   **Hide bar** ile görünürlüğü değiştir. Gizli çubuk düzenleme sırasında
   tekrar görünür. Duruşları olan sınıflarda **Stances** ayrı taşınır.
   **Lock & save** ile kaydet.
3. **Actions & tools → Add missing** ile eksikleri önce incele. **Apply additions** yalnızca
   önizlediğin işlemleri uygular ve barları açar. Mevcut tuşlarını korumak
   istiyorsan **Start fresh** kullanma. `/rb bind` veya **Bind on bars** ile
   imleci düğmenin üstüne getirip tuşa bas. Dolu bir tuş için ikinci kez
   basarak değişikliği onayla. Sağ tık seçilen düğmenin atamalarını temizler.
   **Save** geçerli karakter veya hesap tuş setine yazar. Esc veya **Cancel**
   taslağı siler. Savaş başladığında kaydedilmemiş tuş değişiklikleri atılır.
4. `/rb edit` → **Compact PvE** ile çerçeve, kaynak, dört cast bar, buff ve
   iç bekleme süresi alanlarını hazırla. **Unlock UI** → **Separate** ile
   çakışmaları incele. **Blizzard: replace** varsayılandır. Etkin Rebound
   çerçevelerine karşılık gelen Blizzard çerçeveleri gizlenir. İkisini birlikte
   görmek için **Blizzard: keep** seç. 0.65.0 kayıtlarında açıkça seçilmiş
   keep ile eski varsayılan ayırt edilemediğinden ilk güncellemede replace kullanılır.
   Aksiyon barları açıkken eski taş zemin ve kartallar gizlenir. Çantalar ve
   menü sağ altta, deneyim göstergesi ana sıranın altında kalır. **Restore bars**
   bu değişiklikleri geri alır. El ile taşınmış yan barın konumu korunur.
   **Apply & close** ile kaydet. Birlikte kullanılan diğer UI eklentilerinin
   konum ve profil ayarları değiştirilmez.

Ana sayfada altı aksiyon sırası toplam 72 ayrı slot kullanır. Ana sırayı
2–6. sayfalardan birine geçirince o sayfanın diğer görünümü gizlenir.
Normal sayfaya dönünce tekrar görünür. Güncelleme önceden boşaltılan
slotları doldurmaz. Farklı slotlara elle yerleştirdiğin aynı büyüyü silmez.

**/rb → Unlock UI** veya `/rb petbar` ile pet komutlarını taşı,
tekerlekle boyutlandır. Komutlar pet can çerçevesinden ve pet cast
çubuğundan bağımsızdır. **Restore bars** ile Blizzard konumlarına döner.

Ortadaki **Resource** açıkken eşleşen Rebound WA çubuğu ve Player'ın aynı
kaynağı gösteren ince şeridi gizlenir. Örneğin Hunter Focus tek yerde kalır.
Farklı bir kaynağı gösteren şerit ve pet'in kendi kaynağı korunur.
Merkezdeki çubuk kapanınca Player şeridi aynı kaynağı gösteriyorsa
WA kopyası gizli kalır. İkisini de kapatırsan WA göstergesi geri gelir.
Player cast açıkken eşleşen kanal takibi de tek yerde görünür. Kişisel
WA grupları değişmez. `/wa` önizlemesinde de standart Rebound grubunun
tek sıra düzeni korunur. Rebound zaten gösteriyorsa ikinci kaynak ve kanal
göstergeleri gizlenir. Eski Destruction simgelerindeki **No pet**, **Mana**
ve **Empty** yazıları gizlenir. Uyarı simgeleri, süreler ve yükler korunur.
Önizlemedeki örnek sayaçlar gerçek bekleme süresi değildir.

Hedef çerçevesinin üstünde genişliğe göre en fazla sekiz debuff görünür.
Önce senin ve petinin etkileri, ardından diğer etkiler gelir. Sağ üst sayı
yükü, alttaki sayı kalan süreyi gösterir. Hedef değişince eski sıra temizlenir.
Oyuncu, hedef, focus ve pet cast çubukları her karede ilerler. Kanal
çubukları geri sayar.

### Ayarlar ve geri alma

Savaş dışında **/rb → Settings** aç. Görsel modüller varsayılan olarak kapalıdır.
Seçimlerini birden fazla sekmede hazırlayabilirsin. **Preview for 15 s**
ile dene. **Keep changes** kaydeder. **Cancel** veya sürenin dolması önceki
görünümü geri getirir. Savaş başlarsa korumalı ayarlar savaş çıkışında
geri alınır. Ayarlar penceresini üst kenarından sürükleyebilirsin.

| Sayfa | Kullanım |
|---|---|
| **Display** | UI ölçeği ve tam ekran parlaması istemci genelindedir. Ölçek yalnızca elle değişince kaydedilir. Gamma, kamera ve combat text aynı kalır. |
| **Chat** · `/rb chat` | **Main chat** ile ana sohbetin zeminini, metin boyutunu, konum kilidini ve sınıf renklerini dene. Zemin %45, fareyle üzerine gelince en az %70. Kanal adına karşılık gelen düğmeyle açıp kapat, − ve + ile sırala. |
| **Skins** · `/rb skins` | Tooltip, mini harita, çantalar, oyun menüleri ve desteklenen eklenti pencereleri için ayrı mat kenarlıklar. BigWigs çubuklarının tam stili için `/rb matte`. |
| **Combat** · `/rb plates` | Plater, NDui veya ElvUI etkinse ikinci plaka çizilmez. Diğer durumlarda hedef altın, tehdit kırmızı, kesilebilir büyü turkuazdır. Ölçüler vurgunun boyutudur. Grup göstergelerinin sırasını, boyutunu ve görünürlüğünü ayarla. **Sample role** ve **Sample group** ile 5, 20 veya 40 kişilik önizleme seç. |
| **Profiles** · `/rb profiles` | **Save shared** ile geçerli düzeni hesaba kopyala. Başka karakterde **Preview shared** aç. **Preview previous** son kayıttan önceki düzene döndürür. Önce **Section to load** ile yalnız istediğin bölümü seçebilirsin. |

Sohbet düğmeleri yalnızca yazı kutusunu açar. **Copy** son 150 satırı düz
metin olarak, **Links** bağlantı bilgisiyle açar. Ctrl+A ve Ctrl+C ile kopyala.
Sohbet kanalları ve sekmeleri yeniden kurulmaz.

Görsel ayarlarda alttaki düğme bu karakterin uzmanlığı ile hesap varsayılanı
arasında seçim yapar. Hesap varsayılanını yeniden devralmak için **Display →
Use account settings** kullan. Bir sekmedeki **Restore previous** son değişikliğini
önizlemeye alır. **Profiles** içindeki **Export** ve **Import** yalnızca
`RB1/` ile başlayan yerleşim metnini taşır. Tuş, makro, beceri ve WA
tetikleyicilerini içermez. Farklı uzmanlığa geçerken WA simgeleri o uzmanlığa
ait kalır. Son kontrolü **Unlock UI** içinde yap ve **Lock & save** ile kaydet.

Desteklenen sabit vuruşlu kanallarda ince bölmeler görünür. Değişken
kanallarda vuruş sayısı tahmin edilmez. BigWigs'te aynı büyü ve yaklaşık
aynı bitiş zamanı varsa Rebound otomatik tahmini tekrarlamaz. Elle eklenen
sayaçlar korunur.

### Yeni karakterde hızlı düzen

**/rb → Compact PvE** ile yeni bir düzeni önizle. **Unlock UI** veya
`/rb move` ile sonradan düzenle. **Items** ayrıntılı listeyi açar.
`/rb bars` doğrudan ana çubuğun ayarlarını açar. Yedekler, eksik beceriler
ve aktarım için **Actions & tools** veya `/rb tools` kullan.

Standart Rebound WA simgeleri oyunda otomatik olarak tek sıraya hizalanır.
Eski düzensiz yerleşimlerde kilitsiz simgeler ve konumsuz şablon kilitleri
yeni sıraya katılır. Konumu kilitlenmiş simgeler ve önceden kaydedilmiş
hizalı düzen korunur. **Cancel** editör taslağını atar. **Lock & save**
kaydeder. **Align WA** hizalamayı tekrarlar.
Sırayı sürükle veya bir simgeye sağ tıklayarak **Icon size** ve **Spacing**
ayarlarını değiştir. Kişisel gruplar etkilenmez. Standart Rebound grubu
zaten kuruluysa tekrar içe aktarman gerekmez.

**/rb → Unlock UI** içinde **BigWigs** ve **BigWigs emphasized** alanlarını
ayrı ayrı sürükle. `/rb bw` normal sayaçları seçerek açar. **Reset position**
seçili grubun Rebound konumunu kaldırır. **Lock & save** ile karakter ve
uzmanlık için kaydet. BigWigs profilini değiştirmez. Vurgulu sayaçların
ayrı görünmesi için BigWigs'te ayrı konumlandırmanın açık olması gerekir.

**Timed buffs** ve **Internal CDs** mini haritanın solunda başlar.
Kilit açıkken sağ tıkla veya `/rb buffs` ve `/rb icd` kullan. **Start** ile dört
köşeden birini seç. **Grow** ile önce satır veya sütun doldurmayı seç.
Sağ üstten sola dizmek için **Top right** ve **Left**, önce aşağı dizmek
için **Top right** ve **Down** kullan. Buff alanı 10 × 2, ICD alanı
dikeyde 1 × 6 ve yatayda 2 × 3'tür. Yatay ICD daha geniş yer kaplar.
Süresi en önce bitecek etki ilk sıradadır. Yönler ayrı kaydedilir.
Kilit açık olmalıdır.

BigWigs'in normal sayaçları varsayılan konumdaysa, Rebound çerçeveleri veya
oyuncu cast çubuğu açıkken merkezin sol üstüne alınır. BigWigs profili
değişmez. Editörde iki BigWigs alanı için altışar satır ve varsa daha fazla
aktif satır hesaba katılır. Görünen Details ve Skada pencereleri sabittir.
Elle yerleştirilmemiş yan barlar bu pencerelerle kesişirse yer olduğu sürece
yukarı alınır. Pencereleri sonradan değiştirdiysen **Unlock UI → Items** içinde
**Overlaps** ve **Separate** ile düzeni yeniden kontrol et.

**Player cast** kaynak çubuğunun, **Target cast** ise hedefin hedefinin
altındadır. Elle kaydedilen konumlar korunur. `/rb move` → **Separate**
varsayılan mini harita ve görev listesi için sağ üstte yer ayırır.
Bu alanlar Blizzard'ın varsayılan yerleşimine göre hesaplanır.
**Dungeon advice** kartı kaldırıldı. İsim plakası işaretleri ve kritik
uyarı sesleri devam eder.

| Komut | İşlev |
|---|---|
| `/rb raidcd` | Raid cooldown listesi varsayılan olarak kapalıdır. **Enable in game** ile açıp ayrı taşı. Raid çerçevesine bağlanmaz. |
| `/rb cast` | Player, Target, Focus ve Pet cast alanları. Kanal süresi geriye akar. Kesilemeyen büyüler mat kahverengi gösterilir. |
| `/rb buffs` | Süresi en fazla 180 saniye olan 20 oyuncu buff'ını bitiş sırasıyla gösterir. |
| `/rb icd` | Tetiklenmesi gözlenen etkilerin iç bekleme sürelerini en fazla altı ayrı satırda gösterir. |
| `/rb icd 208052 30` | Karaktere gelen 208052 etkisinin tahmini iç bekleme süresini 30 saniye yapar. Sıfır kapatır, `reset` varsayılana döner. |
| `/rb matte` | BigWigs seçeneklerini açar. **Bars → Style → Rebound Matte** seç. Geri dönmek için önceki stili seç. Ses ayarı değişmez. |

ICD için başlangıç tahminleri 240447 için 20 sn, 207472 ve 208052 için
30 sn. Bu süreler yerel NDui 2.16.0 yapılandırmasındaki referans değerlerdir.
Sunucuda ölçülmedi. Oyuncuya gelen aura uygulaması veya yenilenmesi sayacı
başlatır. Aktif sayaç bitmeden yeniden başlamaz. WeakAuras spec kurallarını
çalıştırmaya devam eder. Aynı etki iki yerde görünürse **Timed buffs** alanını
bağımsız kapatabilirsin. Yeni takipçiler ek ses çalmaz.

## İki bilgisayarda sürüm kontrolü

Git yalnızca proje dosyalarını taşır. Her bilgisayarda oyun klasöründeki
ReboundBridge kopyasını ayrıca güncelle. Yeni ses dosyaları veya TOC
değişikliği geldiyse oyunu tamamen kapatıp aç. `/rb` başlığında Bridge
sürümünü kontrol et. `/rb → WeakAuras` panelinde **Installed** karakterdeki
grubu, **Template** eklentiyle gelen paketi, **Schema** ise WeakAuras'ın
veri biçimini gösterir.

**Yeni kurulum** için [Rebound-Legion.zip](../assets/downloads/Rebound-Legion.zip)
içindeki altı klasörü oyun kapalıyken doğrudan `Interface/AddOns` içine çıkar.
WeakAuras Legion 2.16.3 (schema26), dört yardımcı modül ve Bridge birlikte gelir.
Oyunu açıp karakter seçiminden eklentileri kontrol et. Spec grubunu aşağıdaki
adımlarla karakterinde etkinleştir.

**Mevcut kurulum** için [ReboundBridge.zip](../assets/downloads/ReboundBridge.zip)
yalnız Bridge'i günceller. Özellikle schema86 kullanıyorsan bu paketi seç.
Yeni biçimdeki kayıtları eski WeakAuras sürümüyle açma. Aynı eklenti dosyaları
iki PC arasında kayıtlı aura, ayar veya konumları otomatik taşımaz.

İki PC'de de proje kökünden
`python tools/check_addon_install.py "C:\Repositories\Tauri\Legion\Interface\AddOns"`
çalıştır. Gerekirse yolu değiştir. Araç Bridge kaynaklarını ZIP ve kurulumla,
beş WA modülünü iş PC'sindeki 2.16.3 referansıyla karşılaştırır.
Farklı sonuç tek başına uyumsuzluk demek değildir. Eski sürümü yeni WA kayıtlarının
üzerine kurma. Araç WTF'ye bakmaz ve karakterin grubunu değiştirmez.

0.66.0 paketinde Destruction v23, diğer bütün spec'ler v16.
Öncelikli etkiler son 3 saniyede renk değiştirir. Kaynak çubuklarında mana
%20 ve altında, Stagger %40 ve üzerinde, diğer kaynaklar %90 ve üzerinde
kehribar olur. Bunlar görsel eşiklerdir. [Spec tablosu](WEAKAURAS_ALL_SPECS.tr.md)
seçilen mekanikleri ve bekleyen kontrolleri listeler.
Efektle birleşik ikon aktif süre dolunca kısa cooldown'ı da gösterir.
Vengeance Soul Fragments 4/5'te kehribar, 5/5'te kırmızı olur.
Schema26'da eski grubun varsa önce /wa ile dışa aktararak yedekle.
Yalnız ilgili Rebound spec grubunu çocuklarıyla kaldırıp Open WA import ile yeniden al.
Schema86 için aşağıdaki yerinde güncelleme adımlarını kullan.

0.60.1 ile WeakAuras 2.16.3 üzerinde mevcut Destruction v14 grubunun
Soul Shards yazısı gizlenir. 11 sesli hatırlatma var olan göstergelerin
tetiklenmesine bağlıdır. Oyun sesi açık olmalıdır. Bu iki özellik için grubu
silmen gerekmez. Diğer v19 değişiklikleri eski tetikleyicilere aktarılmaz.

## Destruction v21

Bridge 0.61.15 ile savaşta kendi Immolate etkinken Channel Demonfire hazır olmadan 3 sn önce
ikon ve ses gelir. Sacrifice son iki dakikada geri sayar. Yeni ses dosyasını henüz yüklemediysen oyunu yeniden başlat.
Destruction aktifken `/rb → WeakAuras → Update WA package`
ile güncel paketi onayla (schema86).

## 0.61.6 PvE HUD (eski ElvUI düzeni)

Destruction savaşta Immolate, Empowered Life Tap ve Eradication bitmeden 5 saniye önce uyarır. Sesler için [ayrıntılı tabloya](WEAKAURAS_DESTRUCTION.tr.md#destruction-v21-sesleri) bak.

Player ve Target merkezleri Destruction ana ikon sırasıyla aynı yüksekliktedir.
Pet ve hedefin hedefi de bu hizayı izler. Varsayılan konumlar savaş dışında
`/reload` ile güncellenir. Elle taşınan çerçeveler korunur. WA aktarımı gerekmez.

Player ve Target 208×44 boyutunda. Önceki 170×34 varsayılan çerçeveler
oyuna girişte veya savaş dışında `/reload` sonrasında güncellenir. Elle
taşınmış ya da yeniden boyutlandırılmış çerçeveler korunur. Beş bölmeli
Soul Shard barı 10 birim yüksekliğindedir. 0.61.6 ile ilk ses 3,5 shard seviyesinde gelir.


Destruction için karakterin altında, soldan sağa düşük mana, Conflagrate,
Backdraft veya Shadowburn, Life Tap veya Eradication, Immolate, Havoc, Rift
ve Conflagration bulunur. Yalnız etkin göstergeler görünür. İkonlar yer
değiştirmez. Shard barı hemen altta, uzun bekleme süreleri cast barının üstünde,
savunmalar oyuncu çerçevesinin altındadır. Varsayılan v21 grubuyla yeniden
aktarım gerekmez. `/wa` düzenleyicisini kapattıktan sonra iki saniye bekle.

Oyuncu ve grup can çubuklarında Warlock açık lavanta, Demon Hunter fuşyadır.
Destruction v21 eksiklerinde altın çerçeve görünür.
`/rb → WeakAuras → Test voice` ile 12 sesi sırayla dinle. Her tıklamada bir sonraki kelime çalar ve sohbette adı görünür. **Last cue** bu oturumdaki
son otomatik ses isteğini gösterir. Oyundaki Master ses düzeyi geçerlidir.


### Eski ElvUI profilinin davranışı

Aşağıdaki PvE HUD ve ElvUI seçenekleri eski profillere aittir.
Güncel sürümde ana menüden **Compact PvE** kullan.
Bu işlem mevcut Compact profilindeki yerleşimi yeniden düzenler. Tuşlar ve
bar içerikleri korunur. **Undo HUD** önceki ElvUI profiline döner.

Merkezde iki ElvUI barı yan yana durur. Her yarıda 4 sütun ve 3 satır,
toplam 24 düğme vardır. İlk bar solda, ikinci bar sağda kendi tuş sırasını
korur. Üçüncü barın içeriği silinmez. **Spare bar** ile solda açıp
kapatabilirsin. **Add missing** gizli bara yeni beceri yerleştirmez.

- **Learning mode** ana barları tam parlaklıkta tutar. Kapalıyken savaşta
  %72, savaş dışında %90, fare üstündeyken %100 görünürler. 0.61.1 ile en sağdaki **Bar 6** savaşta
  tam görünür ve tıklanabilir kalır. Paraşüt gibi acil eşyaları bu bara koy.
  Pet savaşında gizlenir. Bar 5 mevcut görünürlük ayarını korur.
- **Class icons** oyuncu ve hedefin sınıf simgelerini açar veya kapatır.
- Ana beceriler, kaynaklar ve cooldown'lar ortada, kişisel savunmalar
  oyuncunun altında, hedef etkileri hedefin altında gruplanır. Uyumlu
  Rebound WA grubunun varsayılan konumu ve büyüme fonksiyonu gerekir.
  Kişisel gruplar değişmez. `/wa` düzenleyicisi açıkken asıl konumlar görünür.
  Kapatınca PvE yerleşiminin dönmesi iki saniye sürebilir.
- Player ve Target can miktarını ve yüzdeyi birlikte gösterir. Target'ın
  sağında 10 saniyeden uzun sayaçlar alt, yaklaşanlar üst sırada durur.
  Hedefi bırakınca sayaçlar çalışmaya devam eder. Alan yetmezse veya
  sayaçları elle taşıdıysan bağımsız sayaç alanı kullanılır.
- Parti satırlarında kesme ve savunma becerileri, healer için ayrıca dispel
  gösterilir. Kendi görünür WA savunma ikonun tekrarlanmaz. Sol üstteki
  **Group cooldowns** parti savunmalarını, başkasına atılan korumaları,
  savaş diriltme haklarını ve kişisel Bloodlust kilidini gösterir.
  `/rb move` ile taşı, ölçekle veya kapat. Raid listesi ayrı kalır.
- Savaş dışında `/rb test pt` ile örnek parti ve sayaçları gör.
- Sağ alt alan Details için ayrılmıştır. Mevcut Details pencereleri otomatik taşınmaz.

## Güncel WeakAuras kurulumu ve güncellemesi

Monk v14 süreyi ikon üzerindeki dolumla gösterir. Kaynaklar, birikimler,
yükler ve etkilenen grup üyesi sayısı görünür kalır. Windwalker son saldırıyı
ikonla gösterir. Aynı saldırı tekrarlanırsa ikon kırmızıya döner.
Windwalker v9 güncellemesinde **Remove Obsolete Auras** seçili kalsın.
Efektlerle birleşen yedi eski cooldown ikonu böylece ikinci kez görünmez.

Savaş dışında istediğin spec'e geç ve `/rb → WeakAuras` aç.

1. İlk kurulumda **Open WA import** ile önizlemeyi aç ve **Import** seç.
2. Schema86 üzerinde uyumlu eski grubun varsa **Update WA package** seç.
   WeakAuras penceresinde **Update** ile onayla. **Conditions**, **Display**,
   **Trigger** ve **Load Conditions** seçili kalsın. Konumunu korumak için
   **Size & Position** kapalı kalsın. Seçilen alanlardaki özel değişikliklerin
   üzerine yazılabilir. İptal edersen eski grup korunur.
3. Çakışma veya eksik grup uyarısı alırsan `/wa` içinde grubu dışa aktararak
   yedekle ve bağlantıları incele. Schema26 yerinde güncellemeyi desteklemez.

Destruction v21 sesleri için ReboundBridge ve oyun sesi açık olmalı.
[Sesler, tekrar aralıkları ve koşullar](WEAKAURAS_DESTRUCTION.tr.md#destruction-v21-sesleri).

## Önceki sürümlerin notları

Aşağıdaki silip yeniden kurma adımları eski sürümlere aittir.
Güncel panelde **Update WA package** görünüyorsa yukarıdaki akışı kullan.

## 0.58.1 — ElvUI buff ve debuff çubukları

Güncellemeden sonra `/reload` yaz. Rebound profili ElvUI'ın kendi Auras
modülünü açar ve Blizzard'ın ikinci listesini gizler. Başka profile geçince
karakterin önceki ayarları geri gelir. ElvUI yeniden yükleme isterse onayla.
Bu çubuklar için WeakAuras aktarımı gerekmez.

Destruction ve Affliction Empowered Life Tap, Blood Bone Shield ve Enhancement
Flametongue takibi v14 ile savaş dışında ve hedefsiz de çalışır. Bu dört
spec'ten kullandıkların için eski Rebound grubunu yedekle, alt göstergeleriyle
kaldır ve `/rb → Auras` üzerinden tekrar aktar. Diğer v13 paketleri değişmedi.

## 0.57.0 — Sabit konumlar ve Havoc

v13 paketlerinde ikonların konumu spec başına sabittir. Hedef seçtiğinde veya
bir etki bittiğinde diğer ikonlar kaymaz. Havoc son hedeften kalktığında
istemci bekleme süresi bildiriyorsa aynı ikon kalan süreyi gösterir. Wreak
Havoc ile kısalan süreye 45 saniye filtresi uygulanmaz. Güncellemek için
`/reload` sonrasında yalnız ilgili Rebound grubunu alt göstergeleriyle
birlikte yedekleyip kaldır ve `/rb → Auras` üzerinden yeniden aktar.

## 0.56.0 — Tek ikonda etki ve bekleme süresi

WeakAuras v12 paketlerinde aynı becerinin aktif etkisi ve bekleme süresi tek
ikonu paylaşır. Havoc etkisi devam ederken renkli ikon etki süresini gösterir.
Etki sona erince aynı ikon soluklaşır ve kalan CD'yi gösterir. CD yoksa gizlenir.
Eski paketleri aşağıdaki yöntemle yenile. Ayrı bir güncelleme düğmesi yok.

## 0.55.1 — Havoc ve Warlock talent makrosu

`/reload` sonrasında `/wa` içinde varsa özel düzenlemelerini yedekle.
Yalnızca **Rebound / Warlock / Destruction** grubunu alt göstergeleriyle kaldır.
`/rb → Auras` üzerinden yeniden içe aktar. Havoc hedefinin adı gösterilmez.
Savaş bitince devam eden bekleme süresi görünür kalır.

Warlock'un üç spec'inde beşinci sıranın tek düğmesi Demon Skin seçiliyken
pasifin simgesini ve açıklamasını gösterir. Tuşa basmak bir şey yapmaz.
Burning Rush veya Dark Pact seçildiğinde aynı tuş seçilen beceriyi kullanır.
Etkin Rebound düzeninde eski standart makro savaş dışında yerinde güncellenir.
Elle değiştirilmiş makrolar korunur.

## 0.55.0 — Ortak ElvUI düzeni

Her iki bilgisayarda aynı Bridge sürümünü kurup ElvUI'da **Rebound** profilini
seç. **Group tools** açıkken eski profilin çerçeve konumları ve görsel ayarları
ortak düzene geçirilir. Yükseltmeden sonra `/reload` yeterli.

Parti ve raid varsayılan olarak %90 opak. Menzil dışındakiler soluklaşmaz.
Ölçüler ElvUI'ın kullanılabilir alanına göre hesaplanır. Okunabilirlik ve
aksiyon çubukları için alt sınırlar var. Genel UI ölçeği değişmez.
`/rb move` ile kaydettiğin özel konum, boyut ve opaklık o bilgisayarda kalır.
Önceki sürümlerde elle taşınmış grup konumları ilk geçişte ortak konuma gelebilir.
`/rb test pt` ve `/rb test raid` örnek çubuk çizer. Gerçek üyelerin menzil,
tehdit ve grup değişikliklerini canlandırmaz.

## 0.54.0 — Parti takibi

0.53.0 üzerine kurulumda `/reload` yeterli. ElvUI'da Rebound profilini,
`/rb legacy` içinde Party cooldowns seçeneğini ve çerçevenin solundaki alanı kontrol et.
Kendi göstergelerin için ElvUI parti çerçevesinde oyuncu satırı görünür olmalı.

## 0.53.0 — Utility ve ana bar

0.47.x–0.52.x sürümlerinden güncellerken `/reload` yeterli.
**/rb → Mounts / Utility** ekranında boş düğmeyi ve eylemi istediğin sırayla seç.
Bar 6 anında güncellenir. Dolu veya tuşa bağlı düğme korunur. Taşımak için
Rebound ile eklediğin eyleme, ardından boş düğmeye tıkla. Sağ tık yalnız
Rebound ile eklenmiş ve değiştirilmemiş eylemleri bardan kaldırır.
**Done** pencereyi kapatır. Önceden kayıtlı makrolar **Saved** altında görünür.
Binekler savaş dışında görünür. Standart Rebound düzeninde 1–2–3 ile
başlayan Bar 1, ortadaki aksiyon sıralarının en üstünde yer alır.

## Edit Mode

Savaş dışında `/rb edit` veya **/rb → Unlock UI → Items → Frame settings** aç.
Yeni çerçeveler ve bağımsız kaynak çubuğu ElvUI ve WeakAuras olmadan da çalışır.
İlk açılışta örnek değerler görürsün. Önizleme sırasında oyun alanına tıklama
kapalıdır. Paneli üst kısmından sürükleyebilirsin.

1. Yalnızca kaynak çubuğu için **Resource → Enable in game → Centre** seç.
   **Width** ve **Height** ile ölçüleri değiştir. Örneğin 320 × 24 ile başla.
   Tam orta nişangâhı örtüyorsa Y değerini azalt. **Lock** ile sabitle.
2. Hazır bir düzen için **Compact PvE** seç. Kilitli öğeleri korur. Diğerlerinin
   konumunu koruyarak Player ve Target için 200 × 40, Focus için 160 × 32,
   Pet ve Target of target için 110 × 26, Resource için 240 × 16 uygular.
   Boss, Party ve Raid ayrı açılır. Sekmedeki **+** öğenin etkin olduğunu gösterir.
3. **Apply & close** taslağı o karakter ve spec için kaydeder. Yalnızca
   **In game: ON** olanlar oyunda görünür. **Cancel** veya Esc taslağı atar.
   Savaş veya karşılaşma başladığında ya da spec değiştiğinde editör kaydetmeden kapanır.

- Sürükleyerek taşı. **Grid: 8** sürüklemeyi sekiz birimlik adımlara hizalar.
  Oklar ince ayar yapar. Tekerlek genişliği, Ctrl + tekerlek yüksekliği değiştirir.
  Shift adımı beş katına çıkarır. **Lock all** tüm öğeleri kilitler.
  **Undo** son işlemi geri alır. **Reset item** seçilen öğeyi sıfırlayıp kapatır.
- **Auto** uygun spec için sınıf kaynağını seçer. Destruction için kesirli
  Soul Shard, Windwalker için Chi ve Death Knight için altı rün gösterir.
  **Primary** ana kaynağı seçer. **Mana** modunda mana yoksa çubuk gizlenir.
  **Gold at %** eşiğini sıfıra indirerek altın rengi kapatabilirsin.
- Çerçevelerde portreyi, dokuyu, kenarlığı, arka planı, rengi ve yazıyı
  değiştirebilirsin. **Value** can, yüzde, eksik can veya güç gösterir.
  **Copy style** Player ve Target arasında görünümü ve boyutu kopyalar.
  Oyunda sol tık hedef seçer, sağ tık focus yapar.
- Kaynak çubuğu eşleşen Rebound WeakAuras göstergesini geçici olarak
  gizleyebilir. Auranın kayıtlı içeriğini değiştirmez.

## Tüm taşıma noktaları

Savaş dışında `/rb move`, `/rb unlock`, **/rb → Unlock UI → Items** veya
**Boss mods → Move / Size** ile ortak görünümü aç. **Frame settings** ile
ayarlar arasında geçerken aynı taslak korunur. Paneli üst kısmından sürükleyebilirsin.

1. **Auras** listesi o spec'in etkin olmayan etkilerini de içerir. Simgenin
   üzerine gelerek adını, türünü ve varsa büyü kimliğini gör. Satıra tıklayınca
   ilgili kutu öne gelir. Sekmeler yalnız listeyi filtreler.
2. Hizalanmış simgeleri sıra olarak sürükle. Sıra dışındaki simgelerde Shift ile aynı türü birlikte taşı.
   **Reset aura position** seçilen simgeyi şablondaki yerine döndürür.
   **Tools** altında boss sayaçları, buff, ICD ve grup cooldown alanları var.
   Tekerlekle boyutlarını değiştirebilirsin.
3. **Party / Raid / Raid 40** ile aynı anda gösterilecek grubu seç.
   Kırmızı çerçeveler ve **!** çakışmayı, sarı yıldız kilidi gösterir.
   **Overlaps** ile çakışmaları gez. Sabit kalmasını istediğin öğeleri kilitle.
   **Separate** seçili görünümde boş yer arar. Kilitli öğeleri
   taşımaz. Yer kalmazsa veya iki kilitli öğe çakışırsa uyarı ekranda kalır.
4. **Undo** tek işlemi geri alır. **Cancel** taslağı atar.
   **Apply & close** kaydeder. Değişiklikler karakter ve spec bazında saklanır.

**Template only** o gösterge için şablon önizlemesidir. Oyunda buff takibi
ve kaydettiğin simge konumu için WeakAuras'ta ilgili Rebound spec grubu
kurulu ve varsayılan grup bağlantısı korunmuş olmalı. Kişisel WA grupları
ve NDui AuraWatch bu ekrandan yönetilmez. Çakışma denetimi ekrandaki
Rebound önizleme kutularını kapsar.

## Eski yerleşim ve görünürlük ayarları (0.64 ve öncesi)

ElvUI boyut ve opaklık ayarları ile çerçeveye bağlı grup ikonları için
`/rb legacy` kullan. Bu ekran anında kaydeder.

- Boss timers alanını sürükle. Tekerlekle %65–150 arasında
  boyutlandır. X ve Y değerleri alanın üst ortasını ekranın sol altına göre gösterir.
- Her satırda **On / Off** görünürlüğü, **− / +** boyutu değiştirir.
  Boss sayaçlarını kapatınca sayaç sesi de kapanır. **Reset** yalnız o satırı sıfırlar.
- **Player** veya **Target** seçip turkuaz çerçeveyi sürükle. Hedefin yoksa
  örnek bir Target çubuğu görünür. Standart castbar genişliği çerçeveyi izler.
- **Party**, **Raid** veya **Raid 40** seçip turkuaz çerçeveli örnek grubu
  sürükle. Bırakınca konum ElvUI Rebound profiline kaydolur ve profili kullanan
  karakterlerde geçerli olur. ElvUI'dan taşıdığında da CD ve debuff ikonları
  çerçeveyi takip eder. Group tools ve ilgili ElvUI çerçevesi açık olmalı.
  Diğer profillerde yalnızca önizleme sunulur.
- **Width**, **Height** ve **Opacity** seçilen çerçeveyi veya grup üyelerinin
  çerçevelerini değiştirir. Boyutlar 2 birim, opaklık 5 puan değişir.
  %100 tam opak, %20 en saydam ayardır. Bu bölümdeki **Reset** yalnızca
  seçilen çerçevenin boyutunu ve opaklığını sıfırlar. Konum değişmez.
  Bu ayarlar da ElvUI Rebound profilini kullanan karakterler arasında ortaktır.
- İkon boyutları ve görünürlük karakter ve spec başına kaydolur. **Done**, tekrar
  `/rb legacy` veya savaş başlangıcı düzenlemeyi kapatır.

Rebound profilinde standart parti
çerçeveleri merkeze yaklaştı. Soldaki 22 px CD ikonlarından can çubuğuna
en yakını kesme becerisi. Debuff'lar sağda. Elle taşıdığın parti çerçevesinin
solunda ikonlar için boşluk bırak. Raid 40 dört sütunda onar kişi gösterir.

Varsayılan 231×22 boss sayaçları merkezin sağında başlar. Kalan süre sağda görünür. İnce çizgi kalan süreyle kısalır.
Boşalan satırlar kapanır,
görünmeye devam edenlerin sırası korunur ve yeniler alta eklenir.
En yakın dört boss sayacı gösterilir.

ElvUI **Rebound** profili ve grup araçları açıkken sınıf ikonu çerçevenin
içinde oyuncuda solda, oyuncu hedeflerinde sağda görünür. NPC hedeflerinde
bu alan seviyeyi gösterir. Seviye bilinmiyorsa `??` görünür.
Can çubuğunda kısa isim ve yüzde, altında
kaynak çubuğu bulunur. WA ile izlenen sınıf kaynağı ayrıca açılmaz.
Standart oyuncu ve hedef çerçeveleri 170×34 boyutundadır. Varsayılan yazı
boyutu oyuncu ve hedefte 12, 26 birim yüksekliğindeki Pet'te 10 olur.
Yazılar çerçeve yüksekliğine göre ölçeklenir. Açık can renkleri
koyu renklerden daha fazla kısılır. Metinler bu katmandan etkilenmez. Alt aksiyon
satırlarında 29 birimlik ikonlar kullanılır. Elle taşınmış barlar ve
Utility konumu korunur. Tuşları yeniden atamak gerekmez.

Savaş dışında `/rb test` yaz veya **/rb → Boss mods → Test bars** seç.
20 saniyelik denemede üç sayaç görünür. Ses açıksa INTERRUPT, STUN, MOVE,
DEFENSIVE ve CC uyarılarını sırayla duyarsın. Tekrar `/rb test` yazınca veya savaş başlayınca örnekler
kapanır. Deneme verileri geçmişe eklenmez.

Grup olmadan da **/rb → Boss mods** altındaki grup düğmelerini kullanabilirsin.
Uyarılarla birlikte örnek sınıf renkleri, can, debuff ve CD göstergeleri görünür.

| Komut | Önizleme |
| --- | --- |
| `/rb test pt` veya `/rb test party` | 5 kişilik parti |
| `/rb test raid` | 20 kişilik raid |
| `/rb test raid40` | 40 kişilik raid |

Başka bir grup komutu doğrudan görünümü değiştirir. Aynı komut veya
`/rb test` denemeyi bitirir. Rebound kendi örneklerini çizer. ElvUI'ın
gerçek grup çerçevelerini değiştirmez. Özel büyüme yönleri ve filtreler
bu örneklerden farklı görünebilir.

**Sound on/off** kişisel sesleri açar veya kapatır. Oyunun efekt kanalı
(SFX) kullanılır. Öncelikli kesme uyarısında **Interrupt**, daha önce başarılı
olmuş stun için **Stun**, hasarla bozulabilen CC için **Control**, genel
tehlike için **Watch out** duyulur. Görünen boss sayacının bitmesine iki
saniye kala kısa bir ton çalar. Yakın sesler üst üste binmemesi için sınırlanır.

Oyunu tamamen kapatıp aç. Varsayılan ayarlarda seçim, import veya hedef
değiştirme gerekmez. **/rb → Boss mods** son 250 kişisel gözlemi gösterir.
Yeni kayıtlar karaktere özel `ReboundObservations` içinde tutulur.

- Normal zindandan M+ seviyesine kadar isim plakaları, hedef, focus, fare altı
  ve parti üyelerinin hedefleri taranır. En yüksek öncelikli uygulanabilir
  hamle ilgili düşmanın isim plakasında vurgulanır. Eşit öncelikte önce bitecek cast seçilir.
  Eşzamanlı cast'ler için düşman isim plakalarını açık tut.
  Yalnızca combat log'dan görülen cast'ler öneri oluşturmaz.
- Bir bağışıklık o hedefte ilgili beceriyi 18 saniye devreden çıkarır.
  İki farklı örnekte bağışıklık görülürse aynı yaratık türünde o beceri
  önerilmez. Başarı görülünce tekrar değerlendirilir. Hasarla bozulabilen
  destekli CC'ler ancak başarılı bir uygulamadan sonra önerilir.
  Geçici bağışıklık ve azalan etki süresi ölçümleri etkileyebilir.
- Son beş aralık içinde en az üç tutarlı ölçümden sonra medyan süre kullanılır.
  En uzun ve en kısa süre farkı bir saniye veya medyanın %5'inden büyük olan
  sınırı aşarsa tahmin kullanılmaz. Yedi gün gözlenmeyen veriler geçerliliğini
  kaybeder. Tahminler gözlem kaydında kalır.
- Il'gynoth için seçili ilk mekanik süreleri hazırdır. Diğer bosslarda
  boss1–boss5 birimlerinin cast başlangıçları öğrenilir. DBM'in tüm sesli,
  kişisel veya faz bazlı uyarıları henüz taşınmadı.

### İsteğe bağlı DBM karşılaştırması

Önizleme ve otomatik öğrenme DBM olmadan çalışır. **DBM logs** karşılaştırması
için DBM ve ilgili boss modülü açık olmalı. **DBM** düğmesi DBM ayarlarını açar.

1. **Logging on** varsayılan olarak açıktır. Boss denemesinden sonra **Boss mods → DBM logs**
   ekranını aç. Son 250 eşleşme karaktere özel `ReboundTimerDB` içinde tutulur.
2. Bir satır seç. **30.0s > 25.0s  -5.0s** örneğinde olay DBM barının
   başlangıcından 25 saniye sonra, beklenenden 5 saniye erken geldi.
   **Mean** aynı koşullardaki örneklerin ortalamasıdır. **CD** bazen mümkün olan
   en erken kullanımı gösterir. Tek bir sapma zamanlayıcının bozuk olduğunu kanıtlamaz.
3. Önerilen değer seçilen ölçümdür. Gerekirse yarım saniyelik adımlarla değiştir.
   **Save RB timer** aynı boss, zorluk, modül, mekanik, aşama, sıra ve DBM
   süresi için kişisel bar kaydeder. **Saved timers → Undo timer** geri alır.
4. **Corrections only** yalnızca düzeltilmiş barları gösterir. **All predictions**
   modunda desteklenen en yakın dört sayaç görünür. DBM'in kendi bar ve sesleri
   değişmez. Sonraki denemelerde **RB error** kişisel sayacın sapmasını gösterir.

Genel eşleşme cast başlangıcını veya anlık büyünün başarılı kullanımını izler.
Il'gynoth için Eye ve Heart aşamaları ayrılır. Deathglare ve Corruptor ilk
cast üzerinden, Nightmare Horror emote üzerinden ölçülür. Bunlar yaratığın
doğduğu anı garanti etmez. Diğer bosslarda aşama **Fight** olarak kalır.
İptal edilen, belirsiz kalan veya son tahminden 15 saniye sonra hâlâ
eşleşmeyen sayaçlar ölçüm sayılmaz. DBM'de barı tamamen kapatmak veri
kaynağını da devre dışı bırakabilir.

## Mythic+ ve grup araçları

**/rb → Group tools** varsayılan olarak açıktır. MDT, WA veya özel ElvUI profili gerekmez.
Düşman isim plakalarını aç. Yeşil kesme, sarı stun veya CC, mavi savunma,
kırmızı hareket uyarısını gösterir. Canlı zindanda yalnızca kritik
öneriler seslidir.

- **INTERRUPT** kesilebilir bir büyü için hazır kesme becerini gösterir.
- **STUN** ve **CC** için o yaratık türünde başarılı uygulama kaydı gerekir.
  İstemci bazı alan becerilerinin kesin menzilini bildirmez.
- **DEFENSIVE** yalnızca Coup de Grace, Stygian Blast ve Dark Flay sırasında
  yaratığın mevcut hedefi sensen ve uygun bir savunma hazırsa gösterilir.
  Yaratığın seçili hedefi her zaman büyünün gerçek hedefi olmayabilir.
- **MOVE** konum tehlikesi bildirir. Güvenli yön hesaplanmaz.
- Büyük, renkli işaret öncelikli düşmanı gösterir. Küçük gri işaret,
  bir karşı hamle önerilmeden düşman büyüsünü gösterir.
- Kesme gerçekleştiğinde veya izlenen hedefe stun uygulandığında yalnızca kendi sohbet ekranında bilgi görürsün.
  Otomatik tuşlama ve gruba mesaj gönderimi yoktur. Grup araçlarını kapatınca uyarılar da kapanır.

Solo görünümde oyuncu ve hedefin
can çubukları genişler. Oyuncular sınıf, NPC'ler ilişki rengiyle görünür.
`/rb → Group tools` içinde **Party preview / Sample data** bölümü grupta
değilken örnek sayaçları gösterir. Bu değerler rapora kaydedilmez.

İlk kurulumda oyunu tamamen kapatıp aç. `GroupTools.lua` yeni bir dosya.
ElvUI'da **Rebound** profili etkinse grup görünümü otomatik çalışır.
Kişisel ElvUI profillerinde çerçeveler ve sayaçlar değişmez. Yeni WA aktarımı gerekmez.

`/rb → Group tools` içinde etkin rolü, mevcut ve son dungeon raporunu görebilirsin.
**Disable group tools** takibi kapatır ve Rebound'un değiştirdiği grup ayarlarını
geri alır. Sonradan elle değiştirdiğin alanlara dokunmaz. Bu açma kapama
tercihi hesap genelindedir. Diğer karakterlerin raporları ayrıdır.

Partide çerçeve yanındaki **Kick** interrupt, **Def** kişisel savunma,
**Save** başka oyuncuya koruma, **Clean** dispel, **CC** kitle kontrolü ve
**Group** grup cooldown'ıdır. Takip listesindeki kişisel savunmalar ayrı sayaç kullanır.
Kendi satırında seçili talentler, istemcinin bildirdiği süreler ve kalan kullanım
hakları dikkate alınır. Gruptaki diğer oyuncular için sınıf ve spec bilgisi,
varsa karakter inceleme verisi ve combat log kullanılır. Rebound inceleme başlatmaz.
Bu yüzden başkasının Dark Pact'i ilk kullanıma kadar görünmeyebilir.
Anti-Magic Shell için temel bekleme süresi 60 saniyedir. Kalkan süresi ayrı bir değerdir.
Raid görünümü en fazla yedi grup CD'si veya dış koruma gösterir. Solo oynarken
bu panel gizlenir. Grup çerçevelerinin görünürlüğünü ElvUI yönetir.

| İşaret | Anlamı |
|---|---|
| OK | Bekleme süresi dolmuş. Menzil, kaynak ve hedef koşullarını kontrol et. |
| ~12 veya ~OK | Gözlenen kullanımdan hesaplanan tahmin. Reset ve yetenek etkileri fark yaratabilir. |
| ? | Bekleme süresi bilinmiyor. |
| Battle rez | İstemci bildirirse ortak haklar ve sonraki hak süresi. |
| Lust lock | Kendi karakterindeki Bloodlust benzeri etkilerin tekrar kullanım engeli. |

Healer rolünde ElvUI'ın sınıfa özgü HoT ve kalkan köşe işaretleri ile
temizlenebilen debuff'lar öne çıkar. Raid ve Raid40'da önemli debuff
göstergesi kullanılır. Filtreler kurulu ElvUI verisine dayanır.

Rapor başarılı kesmeleri ve kaldırılan etkileri, diğer sütunlarda izlenen
büyü kullanımlarını sayar. Petin eylemleri sahibine eklenir. Bir toplu
dispel birden çok etki sayabilir. M+ başlangıcı sayacı yeniler, bitiş veya
sıfırlama raporu saklar. Normal dungeon raporu instance'tan çıkarken kapanır.
Rapor yereldir. Combat log menzili dışındaki olaylar eksik kalabilir.

## 0.36.4 — Hunter WeakAuras

Hunter v13 paketinde Focus bağımsızdır. Savaşta takip edilen beceriler
hazırken renkli, beklemedeyken gri görünür. Bir kullanım hakkı kaldıysa
ikon renkli kalır. Mavi sayaç kullanım hakkını, beyaz sayaç kalan süreyi,
sarı sayaç buff birikimini gösterir. Dire Frenzy için pet üzerindeki
1/3–3/3 birikim ve becerinin 0/2–2/2 kullanım hakkı farklı satırlardadır.
İkon rengi menzil, Focus veya hedef uygunluğu garantisi vermez.

1. Addon güncellendiyse `/reload` yap. Eski grubunu özelleştirdiysen dışa aktar.
2. `/wa` içinde yalnız ilgili Rebound Hunter spec grubunu çocuklarıyla kaldır.
3. `/rb → WeakAuras → Open WA import` üzerinden yeni paketi içe aktar. `/wa` ekranını kapat.
4. Savaş sonrasında `/rb → WeakAuras` ekranında **Combat sample** bölümüne bak.
   Bu örnek savaş başladıktan 1,5 saniye sonraki durumu gösterir. **Not loaded**
   yükleme koşulunu, **inactive** tetikleyiciyi, **hidden** veya **off screen**
   ise gösterge konumunu ve görünürlüğü kontrol etmeyi gerektirir. Seçilmeyen
   talentlerin yüklenmemesi normaldir.

## Tuşları sıfırdan ata veya yalnız eksikleri ekle

Eski Rebound profilinde çalışan sayı tuşlarının spelleri görünmüyorsa
`/reload` yap. Eklenti araç dışında gizlenen ana barı gösterip eski çakışan
satırları ayırır. Bu düzeltme için tekrar **Start fresh** kullanma.

**Start fresh** düz 1–0, `-` ve `=` tuşlarını korur. Boş olanları ana barın
1–12 düğmelerine bağlar. Shift+1 gibi kombinasyonlar sıfırlanabilir.
Önizlemede RESTORE satırları geri gelecek tuşları, CLEAR listesi silinecekleri gösterir.

`/rb → Start fresh → Apply reset` ile bar 1–6 kısayollarını ve bu barlarda
karşılığı olan doğrudan spell, item ve makro atamalarını temizleyebilirsin.
Mevcut düğmeler yerinde kalır. Eklenti eksik aksiyonları boş düğmelere ekler.
Hareket tuşları korunur. Önizlemede silinecek tuşları ve kapsamı kontrol et.
**Account-wide** tüm karakterleri, **Character-specific** o karakterin tüm
spec’lerini etkiler. Ardından **Bind on bars** ile tuşlarını ata ve **Save** ile kaydet.

**Undo reset → Confirm undo** aynı spec ve tuş setinde son sıfırlama öncesi
barları, düzeni ve tuşları geri yükler. Sonraki değişikliklerin üzerine yazar.
**Save layout** ile aldığın kayıt ayrıdır. Oluşturulan makrolar kitaplıkta kalır.

### Atamalarını korumak için

`/rb → Actions & tools → Add missing → Apply additions`. Mevcut dolu slot, key, kişisel macro,
tekrar yerleştirilmiş spell ve bar konumu korunur. Tuş bağlı boş buton da
oyuncuya ayrılmıştır. Yeni eylem uygun bölümdeki tuşsuz boş slota girer; yer
kalmazsa yazmadan durur. Gizli/yanlış yerdeki mevcut eylem otomatik taşınmaz.

Rebound'un yeniden yerleştiremediği eylemler kendi yuvalarında korunur.
Yedek bu yuvaların konumunu ve kimliğini kaydeder. Böyle bir yuvayı
değiştirdiysen geri yükleme barlara dokunmadan durur.

Boş bir yuvada büyü veya eşya yerleşimi doğrulanamazsa Rebound aynı
eylem için bir RB_S veya RB_I makrosu oluşturabilir. Bu makro bir makro
yuvası kullanır ve geri yükleme sonrasında da kalır. Makro da doğrulanamazsa
hata mesajında beklenen ve okunan aksiyon kimlikleri görünür.

Talent spelleri gerekirse aynı slotta koşullu RB_T makrosuna dönüşür. Aktif
seçeneği bulunan tier'lar pasif seçimde bile ayrılır; seçim değişince slot/key
aynı kalır. Kişisel makrolar değiştirilmez. Tüm 36 spec aynı yolu kullanır.
Trinket1/2: /use 13 ve /use 14 combat bölümünde. Item değişimi makroyu bozmaz;
pasif trinket için kullanım etkisi yoktur. Belt6/Cloak15 şablonları Utility
menüsünde. Trinket burst şablonu iki slotu sırayla dener; shared cooldown ikinci
kullanımı engelleyebilir. İsteğe bağlı /cast burst spell satırını oyuncu ekler.

Bu sürümün koruma davranışı mock testlerle doğrulandı; canlı Apply henüz yapılmadı.
Önceki sürümün yeniden sıralama açıklamaları güncel davranış değildir.

## Coverage ve kontrol merkezi — 0.34.3

`/rb` ana ekranında mevcut karakterin canlı eylem denetimi bulunur:
- **Missing from bars:** aktif eylem hiçbir native slotta yok.
- **Not visible:** slotta var ama bar/buton gizli, saydam veya farklı sayfa açık.
- **Wrong section:** savaş eylemi Utility tarafında veya tersi.
- **Visibility unverified:** görünürlük API'sinden kesin sonuç alınamadı.
- **No key:** eylemin tuşu yok; görünürse tıklanarak kullanılabilir.

Eski Utility'ye düşmüş savaş spellerini düzeltmek için `/reload → /rb → Place actions
→ Apply placement`. Mevcut tuşlar aynı eylemi izler. Görünürlük denetimi açıkken
saniyede bir yenilenir; pet/stance kendi barındadır, rapor player/prepared eylemler içindir.

## Güncel ana akış — 0.34.3, 11 Aralık 2026

1. Yeni Lua dosyası için oyundan tamamen çıkıp yeniden açın; `/rb` yazın.
2. **Place actions** yerleşimi önizler; **Apply placement** ElvUI barlarına uygular.
   Tüm aktif player spelleri, seçili aktif talentler, hazırladığınız Utility/mount
   makroları ve mevcut bar eylemleri alınır. Henüz öğrenilmeyen planlı talentler
   öğrenilmez; mevcut talent seçimi esas alınır. Hiçbir yeni tuş önerilmez.
3. **Bind on bars** gerçek ElvUI `/kb` modunu açar. Bar butonunun üstüne gelip
   tuşa basın; ElvUI'nin kendi Save düğmesiyle bitirin. Rebound arayüzü kapanır.
4. `/rb` artık numaralı klavye yerine kapsam raporu ve araçları gösterir.
   **WeakAuras** paket ekranını, **Group tools → Raid tools / ExRT**, **Details**, **DBM** kurulu araçları açar.
   ExRT devre dışıysa açıklaması görünür; addon kendiliğinden etkinleştirilmez.
5. **Save layout**, tuşlu/tuşsuz eylemleri ve görünümü bu spec/binding set için
   saklar. **Restore saved** ikinci onayla geri getirir; talent/gear değiştirmez.

Utility, binekler ve meslek eylemleri yan barlarda, savaş becerileri ortadadır.
48 savaş + 12 Utility veya taşma halinde 36 savaş + 24 Utility kapasitesi vardır.
Fazlası sessizce atlanmaz; önizleme kapasite hatası verir. Bütün binek koleksiyonu
kopyalanmaz; seçtiğiniz mount makroları ve mevcut bar binekleri alınır. Nitro/belt
kullanımı için **Mounts / Utility → Macro draft → Belt** şablonu vardır.
Pet/stance kendi barında kalır; araç/override barı Utility'ye ayrılmaz.

Önceki taslak Generate/Bind keys anlatımları eski/ileri düzenleyiciye aittir;
güncel ana kullanımda atamayı yalnız ElvUI yapar.

Talent satırının uyumlu aktif alternatifleri tek koşullu makroda birleşir; eski
alternatiflere bağlı tuşlar bu slota taşınır. Kişisel makrolar yeniden yazılmaz.
Spellbook toplu menüleri (ör. Summon Demon, Portal/Teleport) tek native butondur.

## Eski taslak düzenleyici: geçmiş akışlar (ana /rb menüsü değildir)

### Eksik beceriler ve elle düzenleme — 0.30.0

Planner'daki **Unassigned** sayısı, tuş veya Utility ataması olmayan aktif
becerileri gösterir. Preview listesinde **TALENT** satırları seçili talentten gelen
becerilerdir; **excluded** öneriden bilerek çıkarılanları belirtir. Özel makroların
karmaşık içeriği otomatik olarak beceri ataması sayılmaz; liste danışma amaçlıdır.

ElvUI tuşları düğmeye bağlıdır. Sütunlar sabit kalır; görünür satırların boş
pozisyonlarına yalnız uygun boş tuşlar ayrılır. Tuşu görünen boş düğmeye spell
sürükleyebilirsiniz. Başka işe bağlı, hareket veya engellenmiş tuşlar alınmaz.

**Save → Save current game layout → Save snapshot** mevcut oyundaki tuş/eylem,
talent ve Utility içeriğini yeni adla kaydeder. Taslak aynı kalır. Ana barda tuşsuz
bir eylem varsa kaydetmeden önce tuş atayın veya Utility'ye taşıyın. Kayıt arayüz
pencerelerinin piksel konumunu veya gear'ı içermez.

### Eski taslak akışı — 0.29.0

`/rb` içinde planı düzenle → **Preview** → ortak önizlemede **Apply**.
Tuşlar, talentler, Utility binekleri ve özel makrolar birlikte uygulanır.
Ayrı Learning UI Apply yoktur; eski girişler de aynı plan önizlemesini açar.
Learning UI kutusu bar yerleşimini bu işlemin parçası yapar. Utility için açık
olmalıdır. Macro oluşturma ve WA aktarımı ayrı araç olarak kullanılabilir.
**Save** menüsü mevcut seti kaydetme, farklı adla kaydetme ve kayıtlı setleri açma
işlerini toplar. Kayıtlı set de uygulanmadan önce Preview açar.

Ana ElvUI satırları Normal → Shift → Alt → Ctrl, sütunlar fiziksel tuş sırasıdır.
3 ve Shift-3 aynı sütundadır; becerinin rolü artık tuşu başka satıra taşımaz.
Utility köşede kalır; binek/hazırlık düğmeleri combat dışında görünür.

# Rebound: addon ve web kullanım kılavuzu

11 Aralık 2026 · Bridge 0.34.0. Arayüz İngilizcedir. Masaüstü programı gerekmez; oyun içine yalnız Rebound Bridge addonu kurulur. Henüz herkese açık yayın adresi yoktur.

## Oyun içinden düzenleme (0.24.5)

`/rb` varsayılan olarak kompakt taslak görünümünü açar. Yalnız seçili katmanda atanmış spell ve hareket ikonları görünür; boş tuşlar/satırlar gizlenir. İnce çerçeve ve yarı saydam zemin kullanılır. Katmanlar arasında ana konumlar ve mouse sırası korunur. Bu bir taslak önizlemesidir, combat action bar değildir.

**Edit keys** tam editörü açar. Bir kompakt ikona tıklamak da o tuş seçili editöre geçer. Editörden **Compact view** ile dönülür. Generate taslağı değiştirir; **Preview → Apply** gerçek uygulamadır. Yeni taslakta yalnız hareket tuşları görünebilir; Edit keys ile düzenleyin veya Generate kullanın.

0.24.5 tam editör klavye görünümü: tam Q klavye silueti, F tuşları, yön/navigation bloğu ve mouse sütunu. Spell ikonları tuşu doldurur; tuş etiketi sağ üstte kalır. Harfler, sayılar, F1–F12 (F8 hariç), Tab/Space/Backspace, navigation ve mouse wheel/orta tuş elle atanabilir. Generate aynı ergonomik havuzu kullanır. F8 Learning UI görünürlüğüne ayrılmıştır; noktalama ve bazı sistem tuşları gri bağlam olarak gösterilir. Ek native bar kapasitesi önizlemede denetlenir.

Yeni dosyaların yüklenmesi için WoW’u tamamen kapatıp açın. `/rb` doğrudan Plan ekranını açar.

1. Set adını ve Raid/M+ öneri modunu seçin. Warlock için Pet ve Service tercihini belirtin.
2. Hareket atamak için doğrudan tuşa tıklayın: **A → Strafe Left**. Alttaki altı hareket düğmesi seçili tuşa atar; önceki hareket aksiyonu aynı tuştaysa değiştirilir. Spell ataması varsa önce Clear key kullanın. Movement penceresi toplu düzenleme için de durur; boş bırakılan tuş spell için açılır. Talents mevcut seçimi okur; Keep planned talents yalnız taslağı değiştirir.
3. **Bind keys** ile atama modunu açın; spell ikonunun, sağdaki spell listesinin veya hareket eyleminin üzerine gelip kombinasyona basın. **Delete** atamayı temizler; **Esc / Done binding** modu bitirir. Arama kutusuna tıklamak da modu kapatır. Normal modda önce klavye tuşunu, sonra listeden spelli seçin. Kilitli olmayan eski spell aynı tuştan kaldırılır; kilitli/movement çakışması engellenir. Boş ortak tuşlar görünür kalır; Utility ayrı bölümdür. Değişiklikler Preview → Apply ile oyuna yazılır.
4. Atanmış tuşa sağ tıklamak kilitler. Tuşu seçip Clear key, ardından Block / unblock ile fiziksel tuşu bütün modifier katmanlarında hariç tutabilirsiniz. Spell listesinde sağ tık otomatik öneriye dahil/hariç yapar.
5. Generate taslağı düzenler; kilitleri ve geçici olarak bulunmayan talent atamalarını korur. Role keys açıkken ortak rol kısayolları ayrılır; kapalıyken Normal → Shift → Alt → Ctrl sırası izlenir.
6. Preview & Apply tam set incelemesini açar; Learning UI tercihini kontrol edip Apply ile kaydedin ve uygulayın. Öncesinde gerçek tuşlar değişmez.

Taslaklar karakter/spec ve Raid/M+ başına ayrı saklanır; mod düğmesi ilgili taslağa geçer. Eski taslak kendi modunda korunur. Disk kaydı oyunun logout/reload akışındadır.

**Save** seti kaydeder, oyuna uygulamaz. **Save as** yeni adla kopyalar; var olan ada sessizce yazmaz. **Saved sets → Edit** kayıtlı seti editöre yükler. **Edit active set** son uygulanan Rebound kaydını açar; sonradan oyun barında elle yapılan değişiklikleri okumaz. **Restore previous draft** son set yüklemesinden önceki aynı mod taslağını geri getirir. Reset yalnız açık mod/spec taslağını sıfırlar.

**Utility bar** (kompakt panelde Utility) 12 tuşsuz slotu açar. Sağdaki spell listesinden seçip slota tıklayın veya öğrenilmiş spelli sürükleyin. Sağ tık slotu temizler; dolu başka slot önce temizlenmelidir. Kilitli key önce açılmalıdır. Utility'ye taşınan spell'in key'i kaldırılır; Generate ona tekrar key vermez. Mage Portal/Teleport toplu menüleri de seçilebilir. Save ile saklayın, Preview & Apply ile native Bar 6'ya kurun. Utility varsa Learning UI/native bars gereklidir. Yalnız Utility içeren set desteklenir.

Kayıtlı setin custom/rez macro metni yükle/kaydet sırasında aynı korunur; bu atamalar ilk açılışta kilitlidir. 0.26 ile Utility macro yazımı ve binek seçimi eklendi; çantadan otomatik item seçimi, web JSON taslağı importu ve practice sonraki aşamadır. Tanınmayan/bozuk veri yüklemesi mevcut taslağı değiştirmeden hata verir. Slot/native kapasite ve gerçek kullanım kontrolleri Apply yolunda korunur. Yeni akışın canlı kabulü bekliyor.

## Web üzerinde ilk düzen

1. Üstten **Specialization** seçin; **Saved build** ile Raid veya M+ taslağını açın. **Set name** alanına anlamlı bir ad yazın.
2. **Talents** panelinden talentleri seçin. Artifact yeteneği otomatik olarak düzenin parçasıdır; henüz öğrenilmediyse addon tuşu ayırır. Oyunda öğrenildiğinde ve kullanım koşulları sağlandığında çalışır.
3. **Keyboard settings** ile Türkçe/İngilizce Q, görünüm ve mouse tercihini ayarlayın. **Edit movement keys** içinde hareketi serbestçe değiştirin; WASD zorunlu değildir. Backpedal kullanmıyorsanız S'yi spell için serbest bırakabilirsiniz.
4. Ana klavye editöründe erişemediğiniz tuşları hariç tutun, hareket kilidini kullanın ve öneriyi oluşturun. Sürükle-bırak, tuş menüsü veya tuş yakalama ile atamaları düzeltin.
5. **Macros** panelinde kendi makrolarınızı veya mouseover combat resurrection tercihini hazırlayın. **Practice** hız/doğruluk çalışmasıdır; rotasyon simülasyonu değildir.

## Kaydetme ve yedek

Değişiklikler tarayıcıda spec ve Raid/M+ başına ayrı saklanır. Bu seçimlere geri döndüğünüzde taslak yüklenir. Set adı taslağın adıdır; aynı spec/mod içinde yeni bir ad yazmak ikinci bir tarayıcı taslağı oluşturmaz. Oyundaki addon birden fazla adlandırılmış set saklayabilir.

**Profile & downloads → Download JSON** açık taslağı indirir. Dosya tarayıcınızın indirme konumuna gider. Başka bilgisayarda **Import JSON** ile açın. Site verilerini silmek taslakları siler; tarayıcı kaydı bulut yedeği değildir. Kayıt hatası görünürse sayfadan ayrılmadan JSON indirin.

## WoW'a ilk aktarım

1. **Profile & downloads → Download addon**. ZIP içindeki `ReboundBridge` klasörünü WoW `Interface/AddOns` altına çıkarın.
2. WoW'u yeniden başlatın; karakter ekranında Rebound Bridge'i etkinleştirin.
3. Web'de **Copy to WoW → Copy import string**. Pano engellenirse görünen metni seçip kopyalayın.
4. Oyunda tek komut: `/rb`. **Import / settings → Import text** alanına yapıştırın, **Preview** ile inceleyin.
5. Açılan set incelemesinde **Apply** ile kaydedin ve uygulayın.

Import metni talent seçimi, makrolar ve tuş düzenini taşır. Web sitesi oyun klasörüne erişmez. Değiştirdiğiniz bir taslağı tekrar aktarmanız gerekir; canlı senkronizasyon yoktur.

## Raid / M+ geçişi ve geri dönüş

İki seti ayrı adlarla addona kaydedin; sonra oyun içinden ilgili seti uygulayın. Talent değişimi oyunun izin verdiği koşullarda ve savaş dışında yapılır. Setler spec'e bağlıdır; otomatik gear veya farklı spec geçişi değildir. Hata olursa addonun sonucunu inceleyin; kısmen değişmiş talentleri kontrol edin. Önceki sete dönüş ve import/native geri yükleme seçenekleri `/rb` menüsündedir.

ElvUI etiketleri ve native bar yerleşimi addon tarafındadır. F8 görünürlük değişikliği savaşta ertelenebilir. İlk denemede temel spell, Healthstone, mouseover makro ve geri yüklemeyi güvenli bir alanda doğrulayın. Browser/işletim sistemi bazı tuşları yakalayabilir; son kontrolü oyunda yapın.

## ElvUI yerleşimi ve ortak rol tuşları

**Keyboard settings → Fixed ElvUI positions** açıkken ana satırlar 12 sütun
genişliğinde tutulur. S normal satırın 12. düğmesidir; Shift+S, Alt+S, Ctrl+S de
kendi satırlarında 12. düğmedir. Boş satır görünmez ama yüksekliği ayrılır; kalan
satırlar yukarı/aşağı kaymaz. Kapatırsanız eski sıkışık yerleşim kullanılır.
Tercih JSON ve V4 set aktarımında saklanır; oyunda yeni seti Apply etmelisiniz.
Ek tuşların Bar 1 kapasite dağılımı bu garantinin dışında; aktif ek tuşların
slotları korunur, kaldırılıp yeniden eklenenler boş kapasiteye göre değişebilir.

**Shared role keys across classes** açıkken Generate önce interrupt için Shift+R
(yan tuşlar açıksa Mouse4), ana defansif için Shift+F (Mouse5), hareket yeteneği
için Shift+V, Healthstone için Shift+E, combat rez için Shift+Q dener. Aynı görevi
yapan birden çok spell varsa öneri önceliği yüksek olan önce yerleşir. Yasaklı,
dolu veya kilitli tuş ezilmez; uygun başka tuş seçilir. Bu bir garanti edilen
rotasyon değil, ortak görev tercihidir. Ayarı açmak tek başına atamaları değiştirmez;
Generate kilitleri korur, kilitsiz önerileri yeniden düzenler. Eski JSON profillerinde
iki seçenek kapalı kalır; yeni profillerde açıktır.

## Irk, meslek ve pet yeteneklerini ekleme

1. Güncel addonu kurun. Yeni dosyaların ve TOC sürümünün yüklenmesi için WoW'u
   tamamen kapatıp yeniden açın; yalnız `/reload` sürüm bilgisini yenilemeyebilir.
2. İlgili karakter/spec açıkken `/rb → Character spells` düğmesine basın, Ctrl+C
   ile metni kopyalayın. Pet yetenekleri için istediğiniz pet o sırada çağrılmış olmalı.
3. Web'de aynı spec'i seçin. **Character spells** penceresine yapıştırıp
   **Review spellbook** deyin. Arama ile örneğin Berserking'i bulun.
4. **Add optional** yalnız kütüphaneye ekler; mevcut düzen, tuşlar ve kilitler
   değişmez. Ardından tuş atayın veya öneriye dahil etmeyi açıkça seçin.
5. Oyuncu/meslek spellerini tuşsuz Bar 6'ya da koyabilirsiniz. Pet yetenekleri
   `RBPet...` isimli gözden geçirilebilir cast makrosu olarak eklenir; Bar 6'ya
   konamaz ve ilgili pet olmadan çalışmaz. Makrolar, var olan set aktarımıyla oluşturulur.

Liste pasifleri, gelecek seviyede öğrenilecek spelleri, gizli/başka spec sekmelerini
ve flyout içindeki tek tek hedefleri dışarıda bırakır. General sekmesinde temel
saldırı veya PvP yetenekleri de olabilir: listede görünmeleri PvE önerisi değildir.
Meslek taraması meslek kitabındaki aktif düğmeleri kapsar; tarif listesinin tamamını,
eşya/tinker sahipliğini içermez. Nitro belt/potion/mount için **Macros → Items & utility**
şablonlarını kullanın. Karakter, spec veya pet değişince yeni export alın; eskiden
eklenen isteğe bağlı girdiler kendiliğinden silinmez. **Previously imported actions**
listesi yeni export'ta bulunmayanları uyarıyla gösterir. **Remove** yalnız seçilen
aksiyonun web profilindeki tuş/Bar 6 kaydını kaldırır; diğer atamaları korur.
Kilitli atama için önce kilidi açmalısınız. Oyundaki değişiklik için yeni seti
tekrar aktarmalısınız. Düzenlediğiniz pet makrolarını **Macros** üzerinden yönetin;
aynı isimde farklı bir makronun üzerine yazılmaz. Eklediklerinizi **Download JSON**
ile yedekleyebilirsiniz. Addon geçersiz hale gelen katalog dışı Bar 6 aksiyonunu reddeder.

## Bar 6 ve atama kilitleri

Klavye editöründeki **ElvUI action bars**, Bridge'in oluşturacağı aksiyon barlarını gösterir. Canlı ElvUI profilinizi web'e okumaz. Normal/Shift/Alt/Ctrl yuvalarına spell bırakmak ilgili tuş atamasını değiştirir. Bar 1'deki ek tuşların kesin boş yuva konumu oyundaki mevcut duruma bağlıdır.

**Bar 6 · click only** yuvalarına Demonic Gateway veya Ritual of Summoning gibi yetenekleri sürükleyin; alternatif olarak yuvaya tıklayıp spell seçin. Bu işlem spell'in tuş atamasını kaldırır ve Generate'in tekrar tuş vermesini engeller. Bar 6'da 12 yuva vardır. Oyun içinde sağda iki sütun halinde görünür; F8 bu yardımcı barı gizlemez. Yuvalar JSON ve Raid/M+ setleriyle saklanır. Yuva menüsündeki **Clear slot** yerleşimi kaldırır; yeniden tuş isterseniz klavyeye bırakın.

Spell listesindeki kilit simgesine veya klavye tuşunun menüsünde **Lock binding** düğmesine basın. **Generate recommended layout** kilitli atamaları korur; kalan tuşları yeniden önerir. Kilitli bir spell başka tuşa taşınamaz, kapatılamaz veya click-only yapılamaz; önce **Unlock binding** kullanın. Kilitli fiziksel tuş hariç tutulamaz. Talent değişimiyle tamamen kaybolan spell'in kilidi de kalkar. **Reset to default** kilitleri ve click-only yerleşimini temizler; önce JSON yedeği alın.

Aktarım için güncel **Bridge 0.18.1** ZIP'ini kurun. `/rb → Import text → Preview → Sets` akışında **Native bars** açık olmalıdır; click-only yuvalar varsa başlangıçta otomatik işaretlenir. Review / Save ve Apply ile uygulayın. Bar 6'daki mevcut manuel aksiyonla çakışma varsa addon durur; önce o aksiyonu taşıyın. Click-only yuvaya oyun içinde bir tuş atanmışsa da aktarım durur. Bar içeriği değişiklikleri mevcut geri yükleme sistemine dahildir.

## Toplu seyahat menüleri

Mage listesinde yalnız **Teleport** ve **Portal** bulunur. Bar 6'ya sürükleyin
veya yuvaya tıklayıp seçin. Bunlar click-only native flyout menüleridir; açıldığında
WoW'un kendi öğrenilmiş hedeflerini gösterir. Hedefler için ayrı spell veya makro
oluşturulmaz. Bu sürümde web üzerinden menülere klavye tuşu atanmaz.

**Track Humanoids / Track Beasts** kaldırıldı. Eski profillerde hedeflere verilmiş
tuşlar ve tracking yerleşimleri temizlenir; Bar 6'daki birden fazla hedef ilgili
tek menüye birleştirilir. Diğer spell atamaları ve kilitleri korunur.

Hunter **Play Dead / Wake Up / Fetch** isteğe bağlı listede kalır.
Aktarım için **Bridge 0.17.0** gerekir. `/rb` içinde Native bars açık şekilde seti
uygulayın. İstemcinin spellbook'unda öğrenilmiş ilgili flyout yoksa addon değişiklik
yapmadan durur. Menü açılması ve hedef seçimi için son kontrolü oyunda yapın.
## Native düzenin temizliği ve geri yükleme

Native düzende yalnız atama bulunan tuş satırları gösterilir. İkonlar 40 piksel,
boş yuvaların çerçeveleri gizlidir. Normal/Shift/Alt/Ctrl barlarında eski, tuşsuz
aksiyonlar yedeklenip temizlenir; Restore native layout ile geri alınabilir.
Tuşsuz kullanmak istediğiniz spelleri Bar 6'ya yerleştirin; bu yardımcı bar korunur.
Güncellemeden sonra `/rb → Sets → Apply` ile seti tekrar uygulayın.

Native düzen yedeğinde mount varsa Mount Journal araması/filtreleri nedeniyle
bulunamayan mount için işlem durur; arama ve filtreleri temizleyip tekrar deneyin.
Geri yüklenen eski bir talent spell'i artık öğrenilmemişse yuvası cast makrosuyla
korunur; spell tekrar kullanılabilir olduğunda çalışır.

## Mount, tüketilebilir ve ekipman kısayolları

**Macros → Items & utility** ile kara/uçan/su mount'u, ortama göre mount,
flask, combat/invisibility potion veya kemer/pelerin/trinket şablonu oluşturun.
Mount için oyunun dilindeki tam adı; tüketilebilir için tam ad veya item ID girin
(üretim spell'i veya recipe ID değil). **Review macro → Save macro** ardından
listeden bir klavye tuşuna atayın. Şablonlar otomatik öneriye dahil değildir;
Generate sırasında atamanın korunmasını istiyorsanız tuşu kilitleyin.

**Use Healthstone** zaten tüm spec'lerde listelenir; çantadaki taşı kullanır.
**Create Healthstone** ayrı bir Warlock spell'idir. Aramada `Healthstone` yazın.

Bu aşamada Bar 6, item ve custom macro kabul etmez; bu yardımcılar tuş üzerinden
aktarılır. Import ve addon makro oluşturma akışı diğer custom macro'larla aynıdır.
Mount sahipliği, uçuş izni, item miktarı ve ekipmanın kullanılabilir etkisi oyun
tarafında belirlenir. Ortam şablonu önce yüzmeyi, sonra uçulabilir bölgeyi kontrol
eder; uçuş iznini doğrulamaz ve mevcut mount'tan indirmez. Client denemesi bekliyor.

## Destruction WeakAuras denemesi — Bridge 0.18.1

1. Yeni Lua dosyaları eklendiğinden **WoW'u tamamen kapatıp açın**; yalnız /reload yeterli değil.
2. Destruction karakterinde WeakAuras 2.16.3 (schema26) veya schema86 Legion portu ve WeakAurasOptions etkin olsun. Kişisel auralar için kullandığınız sürümü düşürmeyin.
3. Savaş dışında `/rb → Auras` açın. Üç takibin açıklamasını okuyun;
   **Open WA import** ile WA'nın kendi önizlemesini açın ve orada **Import** ile tamamlayın.
   Bu düğmeye basmak tek başına kurulum yapmaz; önizlemeden vazgeçebilirsiniz.
4. Ekran ortasının altında kaynak barı ve iki ikon görünür. Immolate yalnız yaşayan,
   saldırılabilir hedefte görünür: kendi DoT'unuz yoksa kırmızı ikon, varsa süre.
   Conflagrate charge sayısı ve yenilenme süresini gösterir. Savaş dışında da açıktır.
5. `/wa` içindeki **Rebound / Warlock / Destruction** grubunu taşıyıp ölçekleyebilirsiniz.
   Her alt takibi WA Load seçeneklerinden kapatabilirsiniz. Spec değişince grup yüklenmez.

İlk denemede shard parçalarını, Immolate cast/başka hedef/ölü hedef davranışını ve
Conflagrate charge tüketimi/yenilenmesini karşılaştırın. Bunlar henüz canlı kabul
almadı; hata metnini aynen kaydedin. Özel Lua script veya ses eklenmez.

Auras'ı yeniden açmak mevcut paketi değiştirmez veya ikinci kopya üretmez. Bu ilk
sürüm güncelleme/birleştirme yapmaz; konum ve kullanıcı düzenlemelerini korur.
Eksik/çakışan kurulumda durur: önce `/wa` üzerinden export yedeği alın ve inceleyin.
Baştan kurmak isterseniz yalnız Rebound grubunu tüm çocuklarıyla kendiniz kaldırın.
Kişisel diğer grupları silmeyin. Keybind Restore, WA grubunu geri yüklemez.

### 0.18.0 import hatasından dönüş — 0.18.1

`ReloadTriggerOptions: childData nil` hatası parent grubun çocuklardan önce
kurulurken mevcut olmayan çocuk isimlerine erişmesinden kaynaklanıyordu. 0.18.1
aktarımı WA'nın kendi parent/child bağlantı sırasına bırakır.

0.18.0 zaten yüklüyse dosyalar güncellendikten sonra `/reload` yeterlidir (TOC sürüm
etiketi tam restart'a kadar eski kalabilir). `/rb → Auras` açın:

- **INCOMPLETE ... 0 / 3 TRACKERS** görünürse **Complete WA import** kullanın.
  Bu onay, boş Rebound grubunun kopyasını ReboundSettings.auraRepairBackups içinde
  saklar ve yalnız eksik Rebound çocuk referanslarını temizler; WA önizlemesinde
  aynı grubun güncellemesini tamamlayın. Konum/ayarlar korunur. İptal sonrası tekrar denenebilir.
- Yeni kurulumsa **Open WA import** görünür.
- Tam kurulumsa **already installed** görünür; üç tracker'ın parent bağlantıları da kontrol edilir.

Yalnız tanınan boş Rebound parent otomatik tamamlamaya uygundur. Bazı çocuklar
kurulmuşsa, yabancı referans/UID çakışması veya kopuk parent bağlantısı varsa işlem
durur; hata metnini paylaşın. Kişisel auraları silmeyin. Bu kurtarma, genel aura
update/merge veya kullanıcı değişikliklerini üzerine yazma özelliği değildir.

### Beş bölümlü shard görünümü — 0.18.3

Kaynak barı beş eşit bölümdür; her tam dolu bölüm bir shard. Örneğin 3.4,
üç dolu bölüm ve dördüncünün %40 dolumudur. Barın üzerinde yazı veya sayı yoktur.

Destruction aktifken savaş dışında `/reload` yapın. Schema 86 üzerinde tam v14–v20
grubunu v21'e geçirmek için `/rb → WeakAuras → Update WA package` yolunu izleyin.
WeakAuras önizlemesinde **Update** seçin. Conditions, Display, Trigger ve Load Conditions
seçili kalsın. Yerleşimi korumak için Size & Position kapalı kalsın. Seçilen
alanlardaki kişisel değişiklikler değiştirilebilir. İptal ederseniz eski grup korunur.
İlk kurulum için **Open WA import** kullanın.

Boyut değiştirirken grup ölçeğini kullanın;
barın tek başına genişliğini değiştirmek sabit ayırıcı hizalarını değiştirmez.

## Destruction mekanik paketi — 0.19.0

Eski kişisel aura paketlerinize ihtiyaç duymaz. Life Tap takibi dahil edildi:
Empowered Life Tap seçiliyken savaş dışında da buff yoksa kırmızı Life Tap ikonu,
varsa kalan süre görünür. Bu bir buff eksikliği bildirimi; otomatik cast yapmaz.
Düşük mana ayrı uyarıdır. Backdraft, Eradication, Havoc, aktif talent/artifact,
pet/Sacrifice hazırlığı ve savunmalar da kendi load koşullarıyla pakettedir.

`/reload` sonrası `/wa` içinde yalnız **Rebound / Warlock / Destruction** grubunu
çocuklarıyla kaldırın; `/rb → Auras → Open WA import` ile yeniden aktarın. Kendi
konum düzenlemelerinizi saklayacaksanız önce export yedeği alın. Talent değişince
load koşulları yenilenir; yeniden import gerekmez. Ayrıntılar ve henüz doğrulanmayan
mekanikler [Destruction matrisinde](WEAKAURAS_DESTRUCTION.tr.md).

## 0.20.0 — Destruction, Windwalker ve Frost DK auraları

Güncel addon dosyalarıyla `/reload` yap. İlgili karakter/spec'te `/rb → Auras →
Open WA import` doğru spec grubunu açar; kurulumu WeakAuras penceresinde tamamla.
WW'nin son saldırı göstergesi bir custom Lua tetikleyicisi içerir; import açıklamasını
ve WA kod incelemesini değerlendir. Diğer takipler native tetikleyicilerdir.

Son saldırı ikonu tekrar etmemek için hatırlatıcıdır; rotasyon önerisi değildir.
Hit Combo gerçek buff stackini ayrıca gösterir. Frost rune ikonları yenilenirken
gri/süreli, hazırken normaldir. Talent seçimleri ilgili takipleri açar/kapatır.
[Spec audit](WEAKAURAS_SPEC_AUDIT.tr.md) kapsam ve kalan doğrulamaları listeler.
Canlı kabul henüz yapılmadı. Önceki aynı paket varsa gerekirse export al, sadece o
Rebound grubunu çocuklarıyla sil ve yeniden import et; kişisel diğer grupları koru.

## 0.21.0 — bütün Legion spec'leri

36 spec'in tümü desteklenen WA import paketine sahip. Addonu güncelle, `/reload`
yap, istediğin spec'te `/rb → Auras → Open WA import` yolunu kullan. Menü aktif
spec'i okur; ayrı class seçim ekranı gerekmiyor. Yeni Lua dosyası eklenmedi.

Healer grup ikonlarının sayısı, senin ilgili auranın bulunduğu kişi sayısıdır;
alttaki süre ilk bitecek eşleşmenindir. Başka healer'ın buff'ı sayılmaz.
Yeni paketlerde cooldown ikonları yalnız CD sürerken görünür; hazır ikonların
bulunmaması spellin eksik olduğu anlamına gelmez. Proc/buff ikonları etkisi
varken görünür. Gizlenen ikonların yerini görünür ikonlar doldurur; `/wa` ile grubun ölçeğini
ve konumunu ayarlayabilirsin. Tanklarda rune, Bone Shield, Ironfur veya Stagger
spec'e uygun gösterilir; hesaplanmış hasar/rotasyon tavsiyesi verilmez.

Tüm paketlerde yerleşim için custom Lua vardır; WW son saldırı takibi ayrıca custom tetikleyici kullanır. Mevcut kişisel gruplar değişmez. Daha önce
aynı Rebound paketi kuruluysa değişiklikleri almak için gerekirse export yedeği al,
yalnız ilgili Rebound grubunu çocuklarıyla silip tekrar import et.

[36 spec kapsam listesi](WEAKAURAS_ALL_SPECS.tr.md) açık kalan özel mekanikleri
belirtir. 756 talentin envantere alınması, her etkileşimin canlı doğrulandığı veya
bütün özel takiplerin tamamlandığı anlamına gelmez.

## 0.21.7 — ortak kompakt aura görünümü

Bütün 36 spec sabit yerleşim kullanır. 32×32 ikonlar, 4px aralık ve en fazla
8 sütun. Cooldownlar ayrı satırda 24×24, en fazla 10 sütundur.
Mekanik ikonları kaynaklara daha yakın durur.
Gizlenen ikonun yeri boş kalır ve diğer ikonlar konumunu korur. Kaynaklar alt
merkezde, ikonlar hemen üstlerinde durur. Varsayılan alt kenar ekran tabanından
280 UI piksel yukarıdadır; öğrenme barlarına yer bırakır. Spell isimleri ikon
altında yazmaz. Süre/stack/charge/grup sayısı ve gerekli uyarılar korunur. Channel barı
spell adını tekrarlamaz; kaynak türü ve gerektiğinde hedef kimliği okunur kalır.
Spell isimleri /wa düzenleme listesinde bulunmaya devam eder.

/reload sonrası görünümü yenilemek için yalnız kullandığın eski Rebound grubunu
çocuklarıyla silip /rb → Auras ile yeniden import et. Kişisel başka grupları silme.

## 0.21.4 — öğrenme düzenini uygulama

`/rb → Learning UI` yalnız önizleme açar. Aynı üst sağ düğmenin adı **Apply**
olur; yerleşimi kontrol ettikten sonra buna basın. Menüden çıkınca veya hata
olunca yeniden önizleme gerekir. Party/raid çerçeveleri solda; oyuncu/hedef
çerçeveleri öğrenme barlarının üstündedir. Learning UI yeniden uygulandığında
bu konumlar tekrar ayarlanır. `Restore native layout` eski konumları da geri getirir.
Güncel addon yüklendikten sonra `/reload` yeterlidir.

Öneri motoru bütün spec'lerde öneriye dahil edilen bütün aksiyonlar için Normal → Shift →
Alt → Ctrl sırasını kullanır. Shared role keys açıkken ortak rol kısayolları,
mouse tercihleri ve kilitli atamalar önceliklidir. Opsiyonel aksiyonlar da aynı havuzu kullanır; önceliği düşük
olanlar daha sonra yerleşir ancak boş katman atlamaz. Güncel öneriyi almak için web sayfasını yenileyip
Generate kullanın; kayıtlı düzen yüklenirken veya talent değiştirirken mevcut
atamalar kendiliğinden taşınmaz.

## 0.21.5 — castbar ve sınıf kaynakları

Learning UI uygulanınca castbarlar kendi oyuncu/hedef/focus/pet çerçevelerine
bağlanır. Rebound WA paketindeki ilgili class-resource trackerları kuruluysa
ElvUI'nin ikinci chi/shard/rune vb. göstergesi gizlenir. Paket eksik/silinmiş veya
Never load seçiliyse eski ElvUI classbar ayarı geri gelir; combat bitişi beklenir.
Kişisel WA paketleri ve özel load koşulları otomatik tanınmaz. Classbar fallback
oyuncu çerçevesine bağlıdır. Restore eski classbar ayarını geri getirir.
Kurulum güncellemesi ardından savaş dışında /reload → /rb ui → Apply gerekir.

Yerleşim Lua kodu yalnız görünür öğelerin konumunu hesaplar; import sırasında
custom code uyarısı çıkması Lua hatası değildir. Mevcut WA grupları otomatik
değiştirilmez. Kişisel konum/ölçek ayarları için `/wa` kullanılabilir.

Kişisel buff eksikliği savaş dışında da görünür. Shadow DoT'ları ve kanama
etkileri gibi düşmana uygulanan etkiler hedef koşullarını korur.
Bu bir yenileme zamanı veya rotasyon tavsiyesi değildir; talent ve kendi caster
filtreleri korunur. Healer grup HoT'larına genel eksiklik uyarısı eklenmez.

## 0.21.8 — mekanik ve alıcı düzeltmeleri

28 spec'e 35 kaynak destekli aktif buff/DoT takibi eklendi; yeni ikonlar etki
varken görünür. Elemental Flame Shock ayrıca savaşta kendi DoT'un eksikse uyarır.
Arcane Nether Tempest/Erosion, Rogue Hemorrhage/Internal Bleeding/Ghostly Strike,
Enhancement Earthen Spike, Unholy Blighted Rune Weapon ve Guardian Pulverize
örneklerdir. Erosion/Focused Rage/Bombardment stack gösterir.

Beast Cleave artık oyuncuda değil pet üzerinde aranır; petin uyguladığı etki
oyuncu-caster filtresiyle yanlışlıkla elenmez. Spellwarding, Ancestral Vigor,
Essence of G'Hanir, Clarity of Will ve Cenarion Ward dost grup alıcılarında
izlenir; kendi uyguladığın etkiler sayılır. Bunlar heal hedefi tavsiyesi değildir.
Her yeni takip talent kataloğu/yerel aura kaynağıyla eşleştirildi; canlı kabul,
özel gear/set etkileşimleri ve kesin absorb miktarları hâlâ bekler.

Görünüm güncellemesi: `/reload`, gerekiyorsa export yedeği, yalnız ilgili eski
Rebound grubu ve çocuklarını kaldırma, ardından `/rb → Auras` ile tekrar import.


### 0.22.1 — kompakt çerçeveler, uzun CD ve Plater

`/reload` ardından `/rb → Learning UI → Apply`: player/target 180×44.
Yeni WA paketleri v8: kaynak/channel çubukları 240 genişlikte; kaynak metni
sayısal ve gölgesiz. Eski Rebound grupları kendiliğinden güncellenmez. Önce export
yedeği alıp yalnız ilgili Rebound spec grubunu çocuklarıyla kaldırarak
`/rb → Auras` üzerinden yeniden import et; kişisel grupları silme.

Hunter dışındaki paketlerde CD ve charge ikonları savaş dışında da bekleme süresi boyunca görünür.
Ek salt-okunur gate, oyunun toplam base/charge/cooldown süresinde en az 45 saniye
arar; kalan süreyi kullanmaz. Son 5 saniye kaybolmaz. Crusader Strike gibi kısa
rotasyon CD'leri aksiyon barındadır. Süre bilinmiyorsa ikon gizlidir. Proc, DoT,
kaynak ve rune mekanikleri bu filtreden etkilenmez. Bu bir rotasyon önerisi değildir.
API birimi: [GetSpellBaseCooldown](https://warcraft.wiki.gg/wiki/API:GetSpellBaseCooldown)
milisaniye; cooldown/charge süreleri saniye. Sunucuya ait tooltip metadata'sı
bazı spellerde tutarsız olduğundan süre eşiği canlı API'den değerlendirilir.

`/rb plater` etkin profili, düşman görünürlüğünü, mesafeyi ve seçili düşmanın
plaka durumunu gösterir. `absent` plakayı oyun oluşturmamış, `hidden` ise
plaka oluşturulmuş ama çerçevesi gizli demektir.
`/rb plater apply` ayrı **Rebound** Plater profilini oluşturur
ve seçer. Eski profil kopyalanıp korunur. Düşman sağlık barı 120×12, cast 120×14,
okunabilir isim/süre, stacking ve 1.1 dikey aralık uygulanır. Dost plate ayarları,
aura filtreleri ve kişisel scriptler korunur; bunlar görünümü ayrıca etkileyebilir.
`apply` düşman plakalarını savaş dışında da açar. Menzil dışı opaklık en az
%85, savaşa katılmayanların opaklık ayarı en az %80 olur. Önceki Rebound
profilinde karakter yedeği varsa ilk savaş dışı girişte bir kez uygulanır.
Sonrasında V ile yaptığın seçim korunur. Kişisel kaynak çubuğu ayrı ayarlanır.
`/rb plater restore` bu karakterin önceki profilini, görünürlük ve stacking/aralık ayarlarını
getirir. Combat sırasında değişiklik yok; aynı adlı kullanıcı profili ezilmez.
Bunlar kurulu Legion Plater yapısına yönelik ayarlardır; tüm Plater sürümleri için
uyumluluk iddiası yok. Canlı dungeon/raid görsel kabulü bekliyor.


### 0.22.2 — hareket eşleşmesi ve metin ayrımı

Web'de Ctrl+F5 ardından Generate, yeni spell–tuş eşleşmesini oluşturur. Durağan
cast'ler ileri hareket parmağının alanını önce kullanır (W düzeninde S/2/X),
hareketli saldırılar diğer uygun tuşlara gider. Kilitli/manual/preserve atamalar
kendiliğinden taşınmaz. Gerekirse kilidi kaldırıp yeniden Generate yapın.
Tüm36spec denetimi: [hareket raporu](MOVEMENT_BINDING_AUDIT.tr.md).

`/reload`, ardından `/rb plater apply`: düşman adı sağlık barı üstünde, cast
barı sağlık barı altında; cast adı solda, süresi sağda; buff alanı isim üstünde.
Eski Plater profili ve restore yolu korunur.
WA paketleri v9: aynı ikonun stack/count ve süre yazıları üst/alt köşelerde;
küçük charge ikonlarında9puntoluk iki ayrı satır; hedef adı ikon genişliğine
sınırlandırılır. v8'in >=45s CD filtresi korunur. Kayıtlı v7/v8 paketler otomatik
update edilmez: ilgili Rebound spec grubunu export ile yedekleyip yalnız o grubu
çocuklarıyla kaldırarak `/rb → Auras` üzerinden yeni paketi import edin. Kişisel
WA gruplarını silmeyin. Yeni grup sürümü9 olmalıdır.

Retri'nin üç/iki/tek aktif tracker geçişleri gerçek kurulu WA'nın yerleştirme
metotlarıyla mock frame ortamında test edildi. Bu canlı combat kabulü değildir.


### 0.22.3 — Disc Flash Heal → Shadow Mend

Planlayıcıdaki Shadow Mend tuşunu koruyun. Disc'te Shadow Mend öğrenilene kadar
native bardaki Rebound makrosu Flash Heal kullanır; öğrenilince aynı tuş/index ile
Shadow Mend'e geçer. İkon ve mouseover heal koşulları korunur. Seviye sayısına
değil öğrenilmiş spell'e bakılır. Combat sırasında geçiş savaş bitimine ertelenir.
Kişisel düzenlenmiş macro metni otomatik ezilmez.

`/reload`; makro henüz oluşmadıysa `/rb → Learning UI → Apply`. İlk importta
Reserve unlearned spells açık olsun. Learning UI olmadan yalnız direct spell
binding bu macro geçişini sağlamaz. Sonraki öğrenmede yeniden export gerekmez.


### 0.22.4 — ayrı pet komut satırı

`/reload → /rb → Learning UI → Apply` pet barı ana barların üstünde, WA kaynak
çubuğunun altında ayrı10butonluk24px satıra yerleştirir. Yalnız pet varken ve
vehicle/override/possess/petbattle dışında görünür. Pet tuşları değişmez;
F8 ana barları gizlerken pet kontrolünü kapatmaz. Her Learning UI Apply bu ortak
pet konumunu yeniden uygular; eski profil native restore ile korunur.


### 7 Aralık — 2/X normal tuş önceliği

S durağan spell için ayrılmaya devam eder. 2/X ve diğer tuşlardaki parmak
çakışmaları artık yasak değil, aynı katmanda tercih sırasıdır: uygun normal tuş
boşken Shift'e, uygun Shift boşken Alt'a geçilmez. Açık ortak rol tercihleri
(ör. Shift-F defansif) ve kilitli/manüel korunan atamalar istisnadır.
Web'i Ctrl+F5 ile yenileyip Generate yapın, sonra seti oyuna tekrar aktarın.
Kilitli eski atamayı değiştirmek için önce kilidi kaldırın. Addon güncellemesi
bu öneri motoru düzeltmesi için gerekli değildir.

### 0.22.6 — WA import incelemesi

Schema 86 portunda boş/yarım Rebound grubuna legacy onarım düğmesi sunulmaz.
Gerekirse export yedeği alın, yalnız ilgili Rebound grubu ve çocuklarını kaldırıp
Auras menüsünden yeniden import edin. Schema 26 boş-grup onarımı korunur.
Bu sürüm tek başına aura şablonunu değiştirmez (v9); kurulu v9'u silmeniz gerekmez.

### 0.23.0 — günlük import akışı

`/rb` → Import text → yapıştır → Preview. Setin talent, macro ve binding incelemesi
hemen açılır. İsmi ve Learning UI tercihini kontrol et; **Apply** tek seferde seti
kaydeder ve geçişi başlatır. Eksik custom/rez makroları mevcut preflight/kapasite
kurallarıyla bu akışta oluşturulur. Talent değişimi oyun tarafından engellenirse
sebep gösterilir; combat sonrası habersiz set uygulama yoktur. Aynı isim varsa
inceleme, kayıtlı setin değiştirileceğini belirtir. Başarısız uygulamada kayıtlı
set kalabilir; durum mesajını kontrol et ve gerekirse Recovery kullan.

Learning UI tercihi sonraki importta hatırlanır; click-only slotlar için açık
olmalıdır. Önceden kurulmuş native düzen güncellenirken kişisel unitframe/aura/pet
konumları korunur; ana skill satırları yeni binding düzenini izler. Settings &
recovery içindeki Learning UI'ı ayrıca Apply yapmak görünümü bilerek yeniden kurar.

Ana ekranda tanılama, macro araçları, Auras ve geri yükleme düğmeleri gizlidir;
**Settings & recovery** altında bulunur. Import text ile geri dön; taslak korunur.
**Sets** içinde kaydettiğin Raid/M+ setini tek Apply ile seçebilirsin; nadir set
kurtarma/capture işleri Recovery altında açılır. WA ve Plater otomatik kurulmaz;
kişisel WA grupları değiştirilmez. Bu sürüm aura şablonunu değiştirmez (v9).

## Learning UI / ElvUI kurulumu (0.24.5)

`/reload` → `/rb` → kompakt panelde **Learning UI / ElvUI**. Aynı giriş tam editörde de vardır. Ayrı önizleme açılır; burada henüz değişiklik yapılmaz. Makro ve yerleşim listesini inceleyip alttaki **Apply Learning UI** düğmesine basın. **F8** öğrenme barlarını gösterir/gizler. Bu işlem Rebound ElvUI yerleşimini yeniden kurar; kişisel frame konumları sıfırlanabilir. Eski yerleşim için **Restore native layout**, planlayıcıya dönüş için **Back to planner** kullanılır. Tercih değişince **Refresh preview** ile tekrar inceleyin. `/rb ui` de aynı ekrana gider. Oyun kısıtları ve mevcut önizleme/geri yükleme kontrolleri korunur.

## Rebound teması (0.24.5)

Planlayıcı, set ekranı ve Learning UI kontrol paneli özgün ThemeSurface.tga dokusu,
ince kenarlar, koyu giriş kutuları ve düz kapatma düğmeleri kullanır. ElvUI artwork
kopyalanmaz ve üçüncü parti addonlar skinlenmez. Yeni texture dosyası için bu
sürümü kurduktan sonra WoW'u tamamen kapatıp açın. Tema değişimi tuş atamalarını
ve kayıtlı setleri değiştirmez. Canlı görsel kabul henüz yapılmadı.

## Binek ve macro Utility

1. **/rb → Mounts / Utility** içinde boş bir düğme seç.
2. **Mounts** listesindeki bineğe sağ tıkla. Ground, Flying veya Aquatic seç.
3. Makro seçtiğin düğmeye hemen yerleşir. Bineği önce seçtiysen boş düğmeye tıkla.
   Seçim makroyu çalıştırmaz ve kısayol değiştirmez.

Rol seçimleri açık Raid/M+ taslağında saklanır. Bunlar kullanıcı tercihleridir;
uçuş yeteneğini veya bölge koşullarını değiştirmez. “Unavailable here” bineği
başka yerde kullanmak üzere planlayabilirsiniz. **Smart mount**, seçilen su/uçan/
kara rollerinden koşullu macro üretir; kara seçimi gereklidir. Macro255byte sınırını
aşarsa ayrı binek düğmeleri kullanın. Gerçek uçuş/zone koşulları canlı test bekler.

**Macro draft** kendi metninizi veya Belt/Cloak/Trinket1/2 şablonlarını hazırlar.
**Use draft** seçili boş düğmeye makroyu yerleştirir. Düğme seçmediysen
boş bir düğmeye tıklayarak yerleştirmeyi tamamla.
İsim1-16byte, gövde1-255byte. Önce atanmış macro slotuna tıklayarak seçip Macro draft
ile metnini açabilirsiniz. Aynı isimde farklı kişisel makro varsa yeni isim kullanın.

Binek macrosunun adı spellID'den, Smart mount adı gövdesinden deterministik üretilir;
aynı seçim tekrar macro çoğaltmaz. Farklı binek veya farklı smart kombinasyonu
yeni macro kullanabilir; eskileri otomatik silmeyiz, kapasite Apply öncesi denetlenir.
Sağ tık menüsü Rebound mount listesindedir; Blizzard Mount Journal değiştirilmedi.
Yeni Utility macro taşıması named-set V5 gerektirir; önceki addon sürümü okuyamaz.


### Clear ve tus denemesi (0.26.5)
Clear key sadece mevcut atamayi siler; sonraki Generate spell'i tekrar kullanir.
Kalici dislama spell listesinde sag tik ile yapilir. Onceki surumde Clear ile
Excluded kalan spell'i bir kez sag tiklayarak tekrar dahil edin.
Edit keys acikken klavyeden bastiginiz tus mavi yanar; modifier ve kombinasyon
Pressed satirinda gorunur. Mouse3/4/5 ve panel uzerinde wheel desteklenir.
Normal gozlem oyun girdisini engellemez; metin kutusunda yazarken yanma yapmaz.
Kompakt gorunumde yalniz gorunen tuslar aydinlanir; tum tuslar icin Edit keys.


### Practice / Destruction observation (0.27.0)
New addon files and a SavedVariables entry were added: fully exit and reopen WoW
once after installation. Open /rb -> Practice. This is a real-cast observation
experiment, not the web key-speed exercise. Select Destruction,
a living hostile training dummy, and wait for any Backdraft buff to expire.
Start outside combat. For the Backdraft experiment, select Backdraft first.
Cast Incinerate without its buff, Conflagrate, then two
Incinerates; repeat at least three times, then Stop test. Keep target/gear/pet
unchanged. Closing the panel does not stop recording; it stops at five minutes
or 4000 events, death or context changes. No spells are cast automatically.

Trigger and consumption observed means correlated events were seen; it does NOT
certify the talent's damage/cast-time percentage. The local source has a 0%
placeholder, so no numeric verdict is issued. Cast intervals are observations,
not latency-free server timings. Interrupted casts and changed conditions are
reported separately. Details snapshots describe segments, not exact session totals.
Previous result cycles through five saved reports; Copy report opens anonymized
JSON for Ctrl+C. This report is not an import string. Do not paste it into an
addon import box. No report is uploaded automatically.


### Practice için klavye erişimi

`/rb test results` sonuç ekranını açar. `/rb test start` Destruction, hedef ve combat
önkoşullarını kontrol ederek kaydı başlatır; `/rb test stop` kaydı durdurur.
Bu üç komut spell atmaz, talent veya bind değiştirmez. Backdraft seçili olmak
genel kayıt için zorunlu değildir.

İleri testlerde `/rb test pets`, kasıtlı pet geçişlerini işaretleyerek kaydeder;
bu kayıt sabit petli bir hasar karşılaştırması değildir. `/rb test talent ROW COLUMN`
yalnız kayıt dışı ve combat dışında talent değişimi ister; ilk seçimleri ayrı
test yedeğinde tutar. Oyun kısıtları hâlâ geçerlidir. Bitince `/rb test restore talents`
ile geri yükle; işlem asenkron ise aynı komutu tekrar çalıştırarak doğrula.
Yedek yalnız seçimler gerçekten eşleşince temizlenir. Bind/gear profilleri değişmez.

[Destruction test kapsamı](DESTRUCTION_COVERAGE.tr.md) ve
[canlı sonuçlar](DESTRUCTION_EXTENDED_TRIAL_2026-12-08.tr.md), hangi mekaniklerin
yalnız gözlendiğini ve hangilerinde ek koşul gerektiğini ayrı gösterir.


Çok hedef tanılama için `/rb test multi` planlı hedef geçişlerini işaretleyerek
kayıt başlatır. `/rb test ground` aynı kaydı pencereyi gizleyerek başlatır;
zemin hedeflemesini panel engellemez. Bunlar otomatik cast yapmaz. `/rb test stop`
kaydı bitirir. Hedef değişimi ve aura erken silinmesi ayrı incelenmelidir;
"recorded" tek başına mekanik doğrulaması değildir.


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
