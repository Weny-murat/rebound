# NDui 2.16.0 ve Rebound 0.62.0 ile Legion PvE

**Güncel yön** — Kullanıcı 24 maddeyi onayladı. Bridge 0.63.0 ile [Edit Mode](USER_GUIDE.tr.md#edit-mode), Rebound çerçeveleri, kaynak çubuğu ve kompakt önizleme eklendi. 0.64.0 ile `/rb move` ortak yerleşim ekranına dönüştü. `/rb unlock` ile de spec göstergelerini görüp çakışmaları ayırabilirsin. Bridge 0.65.0 ile ElvUI gerektirmeyen barlar ve tuş atama, cast bar'lar, bağımsız raid CD listesi, ayrı buff ve iç bekleme süresi göstergeleri ile BigWigs için seçilebilir mat tema eklendi. WeakAuras korundu. Oyun içi doğrulama bekliyor.

## 0.66.0 uygulama durumu

Aşağıdaki liste ilk öneriyi gösterir. Sonradan verilen kararlar ve
[kullanım rehberi](USER_GUIDE.tr.md) güncel davranışı açıklar.

| Maddeler | Uygulama ve sınırlar |
|---|---|
| 1–7 | Bağımsız çerçeve ve yerleşim editörü, kaynak, hedef debuff, cast ve kompakt düzen. Vuruş işaretleri sabit sayısı bilinen kanallarda var. |
| 8–12 | Ölçek ve parlama için elle seçim, sohbet zemini, kanal sırası, kopyalama ve görünüm ayarları. İlk girişte toplu sıfırlama yapılmaz. |
| 13–14 | Rebound panelleri mat temalıdır. Dış pencereler için seçmeli kenarlıklar ve BigWigs için ayrı tam stil var. Diğer eklentilerin kendi dokuları ve yazı tipleri korunur. |
| 15–16 | 36 hazır uzmanlık paketi ve mevcut WA davranışları sürer. Yeni sesler ertelendi. Her yetenek ve tetikleyici için canlı kabul bekleniyor. |
| 17 | Main, Extra, Side, Utility, Pet ve mevcutsa Stances. Eski Spare işlevi ayrı bir slot kopyası üretmeden mevcut yan ve ek çubuklardan karşılanır. |
| 18–20 | Blizzard plaka vurgusu, mevcut Plater profili, grup gösterge ayarları, ayrı raid listesi ve sayaçlar. Plaka boyutu ayarı vurguyu değiştirir. Dungeon Advice kartı kaldırıldı. |
| 21–24 | Seçmeli önizleme, ortak görünüm ve uzmanlık ayarları, yerleşim aktarımı ve geri alma. Aktif akışta ElvUI gerekmez. Kullanıcı kararıyla WeakAuras korunur. |

## Rebound için seçim listesi

### Görünüm ve yerleşim

1. **Yerleşim editörü.** Mevcut `/rb move` ekranını genişlet. Sürükleme, tek tek ve toplu kilit, klavyeyle ince ayar, hizalama, geri al ve seçili öğeyi sıfırlama.
2. **Frame boyutları.** Player, Target, Party ve Raid için mevcut ElvUI kontrollerini görünür yap. Focus, Pet, Target of Target ve Boss ekle. Genişlik, yükseklik ve opaklık birbirinden bağımsız olsun.
3. **Frame görünümü.** Doku, kenarlık, arka plan, sınıf rengi, portre ve güç çubuğu kalınlığı. Player ile Target ayarlarını isteğe bağlı eşleştir.
4. **Metin.** İsim, can miktarı, yüzde, eksik can ve güç değeri için yazı tipi, boyut ve hizalama. Uzun isimlerde değerler okunur kalsın.
5. **Bağımsız kaynak çubuğu.** Ekranın ortasına sürükle, genişlet, kalınlaştır ve kilitle. Bölme aralığı, renk, sayı, eşik göstergesi ve spec bazlı konum. WA veya ElvUI ile çift gösterimi önle.
6. **Cast bar.** Player, Target, Focus ve Pet için ayrı ölçü ve konum. İkon, süre, kesilebilirlik ve kanal vuruşları.
7. **Hazır kompakt düzen.** Player/Target 200×40, Focus 160×32, Pet/ToT 110×26, kaynak 240×16 ile önizleme. Elle taşınan öğeleri koru.
8. **UI ölçeği.** İlk girişte ve profil geçişinde mevcut ölçeği koru. Yalnız kullanıcı değiştirirse önizle, onayla veya eski değere dön.
9. **Parlama.** Tam ekran parlamasını diğer oyun ayarlarından bağımsız açıp kapat. Mevcut değeri göster. Gamma ve parlaklık sabit kalsın.

### Sohbet ve temalar

10. **Sohbet zemini.** Başlangıç önerisi %45 opaklık. Fare üzerindeyken isteğe bağlı %70. Metin tam görünür kalsın.
11. **Kanal düğmeleri.** Say, Whisper, Party, Raid, Instance ve Guild. Tıklamak yalnızca yazma alanını doğru kanalda açsın. Sıra ve görünürlük ayarlansın.
12. **Sohbet kolaylıkları.** Metin ve bağlantı kopyalama, sınıf renkleri, yazı boyutu ve konum kilidi. Sekmeler ve kanal üyelikleri korunsun.
13. **Ortak tema.** Rebound pencereleri, çubuklar, tooltip, minimap, çanta ve menüler için uyumlu yazı, doku, kenarlık ve vurgu rengi. Modül bazlı seçim.
14. **Eklenti temaları.** BigWigs/LittleWigs, DBM, Details, Skada ve WeakAuras için yüklü ve desteklenen sürümlerde ayrı görsel seçenekler. Mevcut profil tabloları silinmesin. Kalıcı değişiklikler önizleme ve geri alma ile uygulansın.

### Savaş ve PvE

15. **Hazır spec profilleri.** 36 spec için mevcut Rebound tanımlarından başlangıç düzeni oluştur. Talent değişince ilgili göstergeler uyarlansın. Kullanıcıdan tek tek büyü tanımı beklenmesin.
16. **Savaş göstergeleri.** Mevcut sabit ikon, yük, birikim, etki ve cooldown davranışlarını koru. Eksik etki, yenileme, ses ve hedef değişimi kurallarını spec bazında genişlet.
17. **Aksiyon çubukları.** Mevcut 8×3 düzen, Utility, Pet, Stance ve Spare için satır, sütun, aralık ve görünürlük ayarı. Yerleşim değişince tuş, makro ve slot korunmalı.
18. **Nameplate.** Genişlik, yükseklik, hedef vurgusu, tehdit, önemli debuff ve kesilebilir büyü. Plater kullanılırken aynı iş için çift çizim yapılmasın.
19. **Party ve Raid.** Mevcut kesme, savunma ve dispel göstergelerinin ölçüleri, sıra ve görünürlüğü. DPS, tank ve healer için önizleme.
20. **Mythic+ ve boss.** Mevcut kritik düşman büyüsü, karşı hamle ve boss sayaçlarını tek düzen içinde konumlandır. Aynı mekaniğin ses ve sayacını tekrarlama.

### Kurulum ve karakterler

21. **Seçmeli kurulum.** Değişecek ayarları önce göster. İşaretlenenleri tek seferde uygula. Atlanan seçim daha sonraki girişte çalışmasın.
22. **Profil yönetimi.** Ortak görünüm, karakter ve spec istisnaları, profili kopyalama ve içe/dışa aktarma. Tuşlar ve kişisel makrolar görünüm kopyasının dışında kalsın.
23. **Geri alma.** Değişiklik öncesi durum, modül bazlı geri yükleme, savaş kilidi ve yarıda kalan değişiklikten kurtarma.
24. **Bağımlılıkları azaltma.** Önce ElvUI olmadan frame ve tuş işlemlerini, ardından WA olmadan savaş kurallarını ayrı ayrı değerlendirme. Mevcut seçenekleri eşdeğer işlevler doğrulanana kadar koru.

**Kapsam dışında** — NDui tarzı zorunlu combat text, ilk açılışta ölçek sıfırlama veya küçültme, tamamen saydam sohbet, otomatik ekipman değişimi, zorunlu Shift + tık, kamera ve profil sıfırlama. NDui kaynakları başka bir eklentiye gömülmeyecek. Rebound'un mevcut kodu ve özgün Lua uygulaması kullanılacak.

## NDui inceleme notları

## Kurulumdaki beş Apply

[Settings.lua içindeki düğme kodu](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Core/Settings.lua#L373-L417) her sayfada ayrı işlem yapıyor. İlk dört sayfada Skip o adımı atlar. Daha önce uygulananları geri almaz.

| Adım | Apply ile gerçekleşen işlem | Öneri |
| --- | --- | --- |
| 1 · Default Settings | 25 oyun ayarı yazar. Tam ekran parlama efektini kapatır. Tuşa basıldığı anda kullanım, otomatik yağma ve kendine büyü, ek çubuklar ve çubuk kilidi, düşman plakaları, savaş yazıları, görev takibi gibi seçenekleri değiştirir. Seçili Blizzard raid profili varsa sınıf rengi ve kaynak çubuğunu açar, kenarlığı kapatır. | Sadece daha yumuşak ışık isteniyorsa ilk sayfayı tekrar uygulamaya gerek yok. |
| 2 · UI Scale | Otomatik ölçeği kilitler. Çözünürlük bilgisi alınabilirse 0,8 × 768 / ekran yüksekliği, en az 0,5. 1080 yükseklikte yaklaşık 0,569. 0,64 altındaki değerleri doğrudan UIParent üzerine uygular. | Küçük yazı sorunu için önce UI Settings içinden Lock UIScale ve Setup UIScale kontrol edilmeli. Genel ölçek çerçeve oranını değiştirmez. |
| 3 · ChatFrame | Ana sohbeti sol alta 380×190 yerleştirip kilitler. İlk 10 pencerede arka planı saydam yapar ve CHANNEL mesaj grubunu kaldırır. İsimlerde sınıf renklerini etkinleştirir. | Kişisel sohbet sekmeleri varsa atla. Kilit açıksa girişte tekrar uygulanır. |
| 4 · Skins | Yüklü DBM'nin sayaç tablosunu temizler, Default uyarılarını değiştirir. Skada ve BigWigs'in profil tablolarını temizleyip yeni varsayılanlar kurar. Details hedeflenmiyor. | Özel profiller varsa atla. Önceden sıraya alınmış istekler için ayrıca koruma gerekiyor. |
| 5 · Tips | Sihirbazı kapatır ve arayüzü yeniden yükleme onayı açar. | Son onay ReloadUI çağırır. Önceki değişiklikler zaten uygulanmıştır. |

**Parlama.** [İlk sayfa](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Core/Settings.lua#L26-L53) `ffxGlow` değerini 0 yapıyor. [Fullscreen Glow](https://warcraft.wiki.gg/wiki/CVar_ffxGlow) parlak yüzeylerin çevresindeki ışık yayılımını etkiler. Daha koyu veya daha az göz alıcı görünebilir. Sihirbaz gamma, kontrast ve monitör parlaklığını değiştirmiyor. Göz konforu amacıyla tasarlandığını gösteren bir açıklama yok. Yerel Config.wtf kaydında ffxGlow 0, Gamma 1,0. Canlı kare karşılaştırması yapılmadı.

**Girişte ayrıca** [ölçek ve kamera ayarı](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Core/Settings.lua#L473-L486) uygulanır. Otomatik ölçek kapalı olsa bile kayıtlı sabit ölçek kullanılır. Kamera üst sınırı 2,6 yapılır. NDui'nin kendi savaş yazısı etkinse Blizzard'ın savaş yazısı tekrar kapatılabilir. Nameplate modülü de bazı oyun ayarlarını kendi yapılandırmasına göre yazar. Sihirbazın açılmış olması bütün sayfaların onaylandığını kanıtlamaz.

**Profil riski.** [Dördüncü adımın kodu](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Core/Settings.lua#L137-L336) ilgili eklenti yüklenmediyse isteği sonraki girişe bırakır. İncelenen dört yerel karakter kaydında DBMRequest açıktı. BigWigs ve Skada için bekleyen istek görülmedi. Bu kayıtlardan önceki bir profilin kaybolduğu sonucu çıkarılamaz. Mevcut Skip eski isteği iptal etmiyor. DBM'yi NDui ile birlikte etkinleştirmeden önce DBM-Core ve DBM-StatusBarTimers kayıtları korunmalı. Önerilen ilk düzeltme, bekleyen istekleri otomatik çalıştırmadan göstermek ve iptal seçeneği vermek. Ardından eklenti bazında önizleme ve geri yükleme eklenmeli.

## Mevcut sürümlerin teknik farkları

| Öncelik | Mevcut fark | Tamamlanma ölçütü |
| --- | --- | --- |
| 1 · Kişisel ayarlar | Dördüncü adım profil sıfırlayabiliyor. [Auto Equip](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Modules/Misc/Misc.lua#L185-L207) spec adıyla aynı isimdeki ekipman setini uygun koşullarda giyebiliyor. [Easy Focus](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Modules/Misc/Focuser.lua) Shift + sol tık için öncelikli atama yapıyor. | Parlama ayrı açılıp kapatılır. Seçilmeyen profil, chat, tuş ve ekipman değişmez. Bekleyen istek kullanıcı onayı olmadan çalışmaz. Ekipman değişmesin isteniyorsa Misc altındaki Auto Equip Manager by Same Spec Name kapatılır. |
| 2 · Tuş ve aksiyon | [LearningGuide](../addon/ReboundBridge/LearningGuide.lua#L137-L155) ve [NativeWorkspace](../addon/ReboundBridge/NativeWorkspace.lua#L493-L505) ElvUI düğmelerine bağlı. NDui'nin [kısayol ekranı](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Modules/ActionBar/Keybind.lua#L220-L227) kaydetme ve iptalde 2 numaralı karakter setini kullanıyor. | ElvUI kapalıyken mevcut slot ve tuşları doğru önizle. Yalnız eksikleri ekle. Hesap ve karakter setlerini ayrı koru. Elle düzenlenmiş makro, kilitli tuş, pet, form, araç ve spec geçişini test et. Savaşta yazma. İptal ve geri alma başlangıç durumunu korusun. |
| 3 · Okunabilir ekran | [Player ve Target 245×24](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Modules/UFs/Spawns.lua#L6-L52). Cast, kaynak ve [aura grupları](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Config/Modules.lua) ayrı ölçülere ve konumlara sahip. Raid ölçeği mevcut. | Önerilen ilk önizleme Player/Target 200×40, Focus 160×32, Pet/ToT 110×26. İsim ve can etiketleri çakışmasın. Genişlik, yükseklik, yazı ve portre ayrı ayarlansın. Tutma alanı, mana, cast, kaynak ve ikonlar beraber hizalansın. Elle taşınan konumlar ve karakter tercihleri korunsun. |
| 4 · Savaş göstergeleri | [AuraWatch](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Modules/Auras/AuraWatch.lua) aktif etkileri ve tanımlı cooldown'ları gösterir. Varsayılan sıralama aktif etkilere bağlı. Grup başına 12 gösterim alanı var. [Ayrı Reminder listesi](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Core/Database.lua#L86-L149) Mage, Druid, Shaman ve Rogue için seçili durumları içeriyor. | Rebound'un mevcut spec/talent tanımlarından hazır profil üret. Öncelikli ikonlar sabit yerde kalsın. Etki bitince aynı ikon süreye geçsin. Eksik etki, yenileme, yük, kaynak ve ses kurallarını uygula. Bilinmeyen veya test edilmemiş mekanikleri ayrıca işaretle. |
| 5 · Grup ve M+ | NDui'nin interrupt seçeneği gerçekleşen kesme veya çalmayı gruba yazıyor. [DungeonStops](../addon/ReboundBridge/DungeonStops.lua) önceden karşı hamle öneriyor. [GroupTools](../addon/ReboundBridge/GroupTools.lua) bazı satırları ElvUF çerçevelerine bağlıyor. | NDui party satırında doğru oyuncuya kesme, savunma ve healer dispel süresini bağla. Hedef değişince uyarı doğru plakada kalsın. Boss zamanlayıcısı ve kritik uyarı iki defa görünmesin. Sohbete bildirim ayrı ve isteğe bağlı kalsın. |

### Çubuk numarası değişse de tuş aynı kalmalı

[NDui çubukları](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Modules/ActionBar/bars/bar1.lua) ile Rebound'un normal sayfa eşlemesi aşağıda. Düzeni taşırken görsel sıra yerine gerçek komut ve yuvayı kullanmak gerekir.

| Rebound / ElvUI | NDui | Normal yuva |
| --- | --- | --- |
| Bar 1 | Bar 1 | 1–12, sayfa değişebilir |
| Bar 2 | Bar 3 | 49–60 |
| Bar 3 | Bar 2 | 61–72 |
| Bar 4 | Bar 5 | 37–48 |
| Bar 5 | Bar 4 | 25–36 |
| Bar 6 · Utility | Ayrı sabit çubuk yok. Ana çubuk sayfa 2 üzerinden erişebilir. | 13–24 |

İlk hedef 8×3 düzeni düğmeleri yeniden yerleştirerek elde etmek. Utility için 13–24 yuvalarını koruyan ayrı bir çubuk ve açık tuş eşlemesi gerekir. Hazırlık düğmeleri gizlenirken Healthstone, savaş diriltmesi ve kişisel eylemler erişilebilir kalmalı. F8, yedek çubuk ve geri yükleme ayrıca doğrulanmalı.

### İlk savaş denemesi

- **Destruction** için [hazır liste](https://github.com/siweia/NDui/blob/4561e5002d6279a7dbb990ff00b1b837d5c1c729/Interface/AddOns/NDui/Config/AuraWatchList/Warlock.lua) hedef ve focus Immolate, hedef Havoc, Eradication, Backdraft, Empowered Life Tap gibi temel etkileri kapsıyor. [Rebound](../addon/ReboundBridge/AuraDefinitions.lua#L19-L50) ile aynı davranış için hedef değişince Havoc takibi, Conflagrate ve Rift yükleri, Sacrifice, Conflagration of Chaos, pet ve Healthstone hazırlığı eklenmeli. 3,5 shard uyarısı ve 5'te tekrar, eksik Immolate, son 5 saniye ve Demonfire koşulu ayrı ayrı denenmeli.
- **Windwalker** için aynı vuruşun tekrarı, **Havoc DH** için Chaos Blades, **Vengeance** için 4/5 ve 5/5 Soul Fragments sınırları ikinci kontrol grubu. NDui'nin mevcut sınıf kaynak çubuğunu çift göstermemek gerekir.
- **Geçiş** sırasında aynı ikon ve sesin tek sahibi olsun. Önceden kurulmuş WA gruplarını silmeden test et. Rebound'un bugünkü sesleri WA durumlarını okuyor. WA kapalı kullanmak için koşulları doğrudan Legion verisinden değerlendiren kod gerekir. Rebound'da tamamlanmamış mekanikler [mevcut listede](WEAKAURAS_ALL_SPECS.tr.md) ayrıca takip ediliyor.

## 36 spec için hazır liste karşılaştırması

NDui 2.16.0'ın 234 dosyası yerel paketle aynı. Lua 5.1 simülasyonunda sınıf ve ortak AuraWatch listeleri yüklendi. Rebound 0.62.0 [tanımları](../addon/ReboundBridge/AuraDefinitions.lua) ve [birleştirme kodu](../addon/ReboundBridge/AuraTemplates.lua#L79-L107) sonrasındaki 843 göstergeden iki alt küme karşılaştırıldı.

- Aura sütunu, Rebound auraId değeri NDui AuraID listesinde olanları gösterir. **345/386** kayıt eşleşti.
- CD/yük sütunu, ayrı kalan cooldown ve charges türlerindeki castId değerini NDui SpellID listesinde arar. **12/386** kayıt eşleşti. Aksiyon düğmelerinin kendi sayaçları, eşya ve özel türler bu ölçümün dışında.
- Birleşen 178 etki ve cooldown çiftinin 26'sında iki kimlik de tanımlı. Aynı ikonda geçiş yapıldığı anlamına gelmez. Bu çiftler ayrıca toplama eklenmez.

Bunlar spec başına kimlik eşleşmesi. Hedef, kaynak, talent, eşik, öncelik veya gerçek görünürlük doğrulaması sayılmaz. Alternatif kimlikler ve diğer NDui modülleri tabloyu etkileyebilir. Örneğin Affliction'da genel Unstable Affliction kimliği eşleşmese de varyantları NDui listesinde var. Tablo doğrudan ekleme listesi olarak kullanılmamalı.

| Spec | Aura | CD/yük | AuraWatch içinde aynı kimlikle bulunmayan etkiler |
| --- | ---: | ---: | --- |
| Death Knight / Blood | 11/12 | 0/19 | Blood Shield (77535) |
| Death Knight / Frost | 13/17 | 0/6 | Razorice (51714), Dark Succor (178819), Frozen Soul (204957), Permafrost (207203) |
| Death Knight / Unholy | 10/12 | 1/14 | Necrosis (216974), Blighted Rune Weapon (194918) |
| Demon Hunter / Havoc | 8/9 | 0/5 | Chaos Blades (211048) |
| Demon Hunter / Vengeance | 8/10 | 0/9 | Soul Fragments (203981), Blade Turning (207709) |
| Druid / Balance | 9/11 | 0/8 | Blessing of Elune (202737), Blessing of An'she (202739) |
| Druid / Feral | 11/12 | 1/7 | Ashamane's Frenzy (210723) |
| Druid / Guardian | 12/12 | 0/10 | — |
| Druid / Restoration | 12/13 | 0/8 | Spring Blossoms (207386) |
| Hunter / Beast Mastery | 8/8 | 2/9 | — |
| Hunter / Marksmanship | 11/11 | 1/10 | — |
| Hunter / Survival | 9/9 | 0/13 | — |
| Mage / Arcane | 7/8 | 0/11 | Arcane Familiar (210126) |
| Mage / Fire | 8/9 | 0/9 | Enhanced Pyrotechnics (157644) |
| Mage / Frost | 6/9 | 0/11 | Brainfreeze (190446), Chain Reaction (195418), Ray of Frost (208166) |
| Monk / Brewmaster | 6/8 | 0/13 | Elusive Brawler (195630), Elusive Dance (196739) |
| Monk / Mistweaver | 10/10 | 1/12 | — |
| Monk / Windwalker | 9/12 | 0/14 | Eye of the Tiger (196608), Power Strikes (129914), Rushing Jade Wind active (116847) |
| Paladin / Holy | 12/12 | 0/10 | — |
| Paladin / Protection | 9/10 | 0/13 | Light of the Titans (209540) |
| Paladin / Retribution | 9/10 | 0/11 | Execution Sentence (213757) |
| Priest / Discipline | 11/11 | 0/10 | — |
| Priest / Holy | 9/9 | 1/9 | — |
| Priest / Shadow | 10/10 | 0/10 | — |
| Rogue / Assassination | 11/14 | 0/11 | Toxic Blade (245389), Deadly Poison (2818), Internal Bleeding (154953) |
| Rogue / Outlaw | 13/13 | 0/16 | — |
| Rogue / Subtlety | 9/9 | 0/10 | — |
| Shaman / Elemental | 11/11 | 0/9 | — |
| Shaman / Enhancement | 9/11 | 0/8 | Crash Lightning (187878), Landslide (202004) |
| Shaman / Restoration | 8/8 | 2/11 | — |
| Warlock / Affliction | 11/13 | 1/17 | Unstable Affliction (30108), Demonic Power (196099) |
| Warlock / Demonology | 7/8 | 1/15 | Demonic Synergy (171982) |
| Warlock / Destruction | 9/11 | 1/12 | Sacrifice buff (196099), Conflagration proc (196546) |
| Warrior / Arms | 10/11 | 0/9 | Trauma (215537) |
| Warrior / Fury | 9/12 | 0/7 | Juggernaut (200875), Massacre (206316), War Machine (215557) |
| Warrior / Protection | 10/11 | 0/10 | Neltharion's Fury (203524) |

## Doğrulama sınırı

Beş kurulum sayfası, ölçek, sohbet kilidi ve eklenti istekleri sahte oyun API'leri ve geçici profil tablolarıyla denendi. DBM kapalıyken bekleyen isteğin Skip sonrası sürdüğü ve sonraki simüle girişte sayaç tablosunu değiştirdiği doğrulandı. Gerçek karakter kayıtları yalnızca okundu. Canlı oyun, görsel konfor, performans ve savaş kabulü yapılmadı.
