# Destruction takip matrisi — Legion 7.3.5

19 Aralık 2026 · spec 267 · v21 · 30 gösterge. [Ortak altyapı](WEAKAURAS_PLAN.tr.md).
**0.19.0: kendi başına kullanılacak Destruction kapsamı genişletildi; canlı kabul bekliyor.** Cast ve aura ID'leri
ayrı tutulur. Aşağıdaki aura ID'leri yerel WA şablonundan adaydır; canlı doğrulama
bekler. Tooltip placeholder yüzdeleri/süreleri runtime'a yazılmayacak.

## İlk mekanik kapsamı — 0.19.0

34 tracker tanımı üretildi. Talent, combat, gerçek buff/pet/öğrenilme koşulları
nedeniyle hepsi aynı anda görünmez. Eski kişisel auralar hiçbir takip için önkoşul değildir.

| Mekanik | Uygulanan davranış |
| --- | --- |
| Empowered Life Tap | Talent 235157/index6, player buff 235156. Savaşta ve savaş dışında hedefsizken de eksikse kırmızı ikon, mevcutsa kalan süre. Başka talentte yüklenmez |
| Mana | Ayrı, talentten bağımsız %20 altı düşük mana bildirimi; otomatik Life Tap/can harcama tavsiyesi değil |
| Backdraft / Eradication | Seçili talent kapısı; gerçek stack/süre veya kendi hedef debuff'ı. Eradication doğru index5 |
| Havoc | Tek ikonda önce kendi etkinin süresi, sonra kalan CD. NPC adı yok. Çok hedefli takibin görüş sınırları canlı doğrulanmalı. |
| Rift / aktif talentler | Rift charges; Shadowburn, Cataclysm, Harvest, Demonfire son 3 sn; Harvest buff ve gerçek Demonfire channel |
| Pet/Sacrifice/Service | Sacrifice seçiliyken son iki dakika Demonic Power sayacı, eksikken kırmızı ikon; Supremacy/Service'de pet yok bildirimi; mevcut pet şartlı Command Demon; dört Service CD tek ikon |
| Hazırlık ve yardımcılar | Çantada Healthstone yok, Healthstone CD; Supremacy dışındaki Doomguard/Infernal CD |
| Savunma / control | Burning Rush aktif, Resolve/Dark Pact aktif ve CD; Coil/Shadowfury/Circle teleport ve Soulstone kişisel CD |
| Artifact proc | Yerel şablondaki Conflagration of Chaos aura196546 yalnız gerçek buff görünürken |

**Kalan doğrulama/eksikler:** Roaring Blaze bonus stack'inin güvenilir aura temsili;
absorb miktarı (Dark Pact/Soul Leech); legendary/set-bonus kapsamı; Circle ve
Shadowburn gibi sunucuya özgü learned/replacement davranışı. İlgili pasif talentler
(Reverse Entropy, Fire and Brimstone, Demon Skin, Wreak Havoc, Soul Conduit) sahte
proc/timer üretmez. Kaynak/absorbu değiştiren etkilerin tamamı canlı doğrulanmış
sayılmaz. Bütün Warlock specleri veya bütün sınıflar için eksiksizlik iddiası yok.

Destruction aktifken savaş dışında `/reload` yapın. Schema 86 üzerinde tam v14–v20
grubunu v21'e geçirmek için `/rb → WeakAuras → Update WA package` yolunu izleyin.
WeakAuras önizlemesinde **Update** seçin. Conditions, Display, Trigger ve Load Conditions
seçili kalsın. Yerleşimi korumak için Size & Position kapalı kalsın. Seçilen
alanlardaki kişisel değişiklikler değiştirilebilir. İptal ederseniz eski grup korunur.
İlk kurulum için **Open WA import** kullanın.

## Destruction v21 sesleri

ReboundBridge açık olmalı. 0.61.2 ile sesler Master kanalını kullanır. `/rb → WeakAuras → Test voice` ses dosyasını doğrudan çalar. Yeni MP3 dosyaları
oyun açıkken eklendiyse ve ses duyulmuyorsa istemciyi tamamen yeniden başlatın.
WeakAuras Conditions içindeki kısa Lua çağrıları ReboundAuras:Voice üzerinden
sıraya girer. Sesli hatırlatmaların çalışması için güncellemede Conditions seçili kalmalıdır.
Sesler arasında en az bir saniye vardır. Koşul biterse bekleyen tekrarlar durur.
Schema86 üzerinde kayıtlı v19, v20 veya v21 ses koşulu etkin olduğu halde çağrı kaçırılırsa
Bridge bunu 250 ms aralıkla kontrol eder. Eksik etkilerde altın çerçeve görünür.
PvE HUD içinde shard barı 10 birim yüksekliğinde ve çerçevesizdir. Demonfire ve Sacrifice için v21 gerekir.

| Ses | Koşul | Tekrar |
| --- | --- | --- |
| Shard | Savaşta 3,5 shard | Yalnızca 5 tam shard varken 5 sn |
| Tap | Empowered Life Tap bitimine 5 sn kaldı veya buff eksik | 8 sn |
| Mana | Savaşta mana %20 altında | 10 sn |
| Immolate | Bitimine 5 sn kaldı veya yeni hedefte 2 sn eksik | 9 sn |
| Bolt | Eradication bitimine 5 sn kaldı veya seçili talent yeni hedefte 4 sn eksik | 12 sn |
| Havoc, Harvest | Havoc veya Soul Harvest aktifleşti | Bir kez |
| Conflag | Conflagration of Chaos (196546) buffı aktifleşti | Bir kez |
| Demonfire | Savaşta kendi Immolate etkin, talent seçili ve Channel Demonfire bekleme süresi 3 sn veya daha az | Pencere açıldığında bir kez |
| Sacrifice geri sayımı | Demonic Power oyuncu buff kaydına göre son 120 saniyede, dinlenme alanı dışında, hedef gerektirmez | Bir kez |
| Pet veya Sacrifice | Savaş dışında canlı düşman seçiliyken ilgili hazırlık eksik | 15 sn |
| Stone | Aynı hazırlık koşullarında Healthstone yok | 20 sn |

0.61.6 erken uyarıları savaşta mevcut v19 grubundan okur. Yeni hedefte henüz
uygulanmamış etkilerin kısa beklemesi devam eder. Erken uyarıdan sonra süre
dolduğunda ikinci bir ses eklenmez. Yenileme bekleyen tekrarı iptal eder.
Test voice düğmesi her tıklamada sıradaki kelimeyi çalar ve sohbete yazar.

Hazırlık sesleri dinlenme alanında kapalıdır. Bu süreler ilk deneme ayarlarıdır.

## İlk prototipin temel üç takibi

| Takip | Veri / kimlik | Gösterim | Kabul kontrolü |
| --- | --- | --- | --- |
| Soul Shards | Player powerType 7; yerel WA raw / 10 kullanıyor | Kesirli kaynak ve max; doluluk, integer'a yuvarlayarak parça kaybetme yok | Parça üreten castler, harcama/refund, cap ve spec/reload; gösterim oyun kaynağıyla aynı |
| Kendi Immolate'ım | Cast 348; hedef debuff adayı 157736; caster player | Kalan süre; geçerli canlı düşman hedefte gerçek eksiklik uyarısı | İki Warlock, yeni hedef, ölüm/dost/hedefsiz durum, refresh; başkasının DoT'u yeterli sayılmaz |
| Conflagrate | Cast 17962; charges/max/start/duration API | Mevcut/max charge ve bir sonraki charge süresi; cap vurgusu | 0/1/max charge, haste/recharge, GCD ayrımı; max hardcode edilmez |

Bu üçlü teknik prototiptir, "Destruction paketi tamamlandı" anlamına gelmez.
Immolate refresh/pandemic eşiği ilk sürümde kapalıdır. Roaring Blaze seçiliyken
refresh'in mevcut güçlendirmeyi etkileyebileceği kaynakta yazdığı için sırf düşük
süreye bakarak "yenile" önerisi vermek özellikle yanlış olabilir.

## Kaynak göstergesi kararı — 3 Aralık

Kullanıcı kesirli dolum varsa barın kalmasını, yalnız tam shard kazanılıyorsa
farklı gösterim kullanılmasını istedi. [Blizzard 7.2.5 yama notları](https://worldofwarcraft.blizzard.com/en-us/news/20812012/world-of-warcraft-725-patch-notes)
Destruction için her shard'ın 10 fragment'a ayrıldığını açıklar. Örneğin 3.4 shard,
3 tam shard + 4 fragment demektir; toplam kapasitenin %34'ü değildir. Bu mekanik
nedeniyle mevcut kesirli kaynak barı korundu. Yerel WA powerType7 raw/10 yolu da
aynı gösterimi destekliyor. Sunucuya özgü gerçek cast/parça kazanımı canlı ölçülmedi.
Sonraki kullanıcı isteğiyle 0.18.2 barına beş eşit bölüm eklendi; dört ayırıcı tam
shard sınırlarını gösterir. v16 ile barın üzerindeki metin kaldırıldı.
Oyun içi görsel kontrol bekliyor.

## Mekanik katmanları

Öncelikler önerilen uygulama sırasıdır; DPS rotasyon sırası değildir.

| Öncelik / takip | Cast veya talent → aura adayı | Takip ve görünme kuralı | Bilinmeyen / sınır |
| --- | --- | --- | --- |
| P1 Backdraft | Talent 196406 → player 117828; tetikleyen Conflagrate 17962 | Gerçek kalan stack/charges ve süre; talent seçili ve buff varsa göster | Incinerate/Chaos Bolt tüketimi, cast iptali ve gerçek stack API davranışı canlı test |
| P1 Eradication | Talent 196412, Chaos Bolt 116858 → target 196414 | Kendi hedef debuff süresi/eksikliği; yalnız talent seçiliyken | Şablondaki index 10 yanlış; katalog index 5. Uçuş süresi bitmeden uygulandı varsayma |
| P1 Empowered Life Tap | Talent 235157, Life Tap 1454 → player 235156 | Buff süresi ve eksiklik takibi savaş dışında da açık | Otomatik Life Tap veya can harcama tavsiyesi yok. Gerçek aura doğrulanacak |
| P1 Havoc | 80240 | Aktif debuff ve CD aynı ikonda | Hedef değişiminde ve erken ölümde geçişi doğrula |
| P2 Channel Demonfire | Talent/cast 196447 | CD + gerçek channel progress; Immolate bağlamı | Kendi target'ında DoT yok diye hiçbir geçerli hedef yok denmez; menzil/LOS/tüm düşmanlar bilinmiyor |
| P2 Cataclysm | Talent/cast 152108 | CD ve cast durumu; Immolate sonucunu gerçek aura sorgusu doğrular | Ground-target cast başarı/iptali, etkilenen hedef sayısı tahmin edilmez |
| P2 Soul Harvest | Talent/cast/aura adayı 196098 | CD + gerçek aktif buff süresi | Çok hedefle uzayan duration sabit timer'a çevrilmez |
| P2 Dimensional Rift | Artifact cast 196586 | Öğrenilmişken charge/recharge; artifact yokken unavailable/gizli | Rebound'un öğrenilmeden tuş ayırması WA'da "hazır" göstermek değildir; trait/gear değişimi test |
| P2 Shadowburn | Talent/cast 17877 | API'nin gerçek cooldown/charge bilgisi | learned/known uyuşmazlığı var; Conflagrate'i replacement diye gizleme; kill refund gerçek power değişiminden |
| P2 Roaring Blaze | Talent 205184 → güvenilir aura ID henüz belirlenmedi | Immolate güçlendirme bağlamı isteniyor | Stack/effect bağımsız aura olarak görünmeyebilir; source/live keşfi olmadan sahte stack sayacı üretme, blocked |
| P2 Sacrifice / pet | Talent 108503 → Demonic Power adayı player 196099; pet varlığı | Savaş dışında hazırlık eksikliği; seçili talent ile gerçek buff ayrı | Health Funnel/Command Demon pet yokken ready alarmı yok; dövüş ortasında summon önceliği dayatma |
| P2 Service / Supremacy | 108501 / 152107; seçilen gerçek summon | İsteğe bağlı CD/pet bağlamı; Service ve kalıcı pet ayrı | Summon başarısı petin bütün yaşam süresini kanıtlamaz; sabit pet timer yok |
| P3 Burning Rush | Talent/cast/aura adayı 111400 | Aktifken belirgin ama sessiz uyarı; savaş dışında da açık | Tooltip 25 days gibi placeholder kullanılmaz; gerçek aktif durum ve sağlık |
| P3 Defansif / self sustain | Resolve 104773, Dark Pact 108416, Soul Leech aura adayı 108366 | İsteğe bağlı aktif buff/absorb; cooldown ElvUI zaten gösteriyor | Absorb miktarı uygun API'den; salt stack absorbu temsil etmez |
| P3 Mana / Healthstone | Power mana; item 5512 | İsteğe bağlı düşük mana/taş yok ve gerçek item CD | Create Healthstone ayrı; miktar kullanım hakkına eşit varsayılmaz; heal öneri motoru yok |
| P3 Circle / rez / control | Circle 48018/48020, Soulstone 20707; seçili control | İsteğe bağlı utility durumları; temel paketi doldurmaz | Circle cast/teleport ve gerçek range; Soulstone kişisel CD grup combat-rez hakkı değildir |

Havoc için WeakAuras çok hedefli aura takibi kullanılır. Aktif etki ile
bekleme süresi çakıştığında aktif etki önceliklidir.

## Yedi talent sırasının tamamı

Kaynak: [talents.json](../assets/data/talents.json), Destruction 7×3.
Talent ID seçim kapısıdır; listede olması ayrı aura veya yeni tuş gerektirmez.

| Sıra | Talent | Karar |
| --- | --- | --- |
| 1/1 | Backdraft 196406 | P1 stack/süre ve tüketim |
| 1/2 | Roaring Blaze 205184 | P2 araştırma; bağımsız aura/stack kanıtı yok |
| 1/3 | Shadowburn 17877 | P2 CD/charge; replacement çıkarımı yok |
| 2/1 | Reverse Entropy 205148 | Kaynakta mana geri kazanımı/damage pasifi; retail haste-proc tracker'ı taşınmaz |
| 2/2 | Eradication 196412 | P1 hedef debuff; doğru talent index 5 |
| 2/3 | Empowered Life Tap 235157 | P1 player buff |
| 3/1 | Demonic Circle 48018 | İsteğe bağlı utility; teleport varlığı/range kanıtı gerekir |
| 3/2 | Mortal Coil 6789 | İsteğe bağlı CD; core mekanik ikonu değil |
| 3/3 | Shadowfury 30283 | İsteğe bağlı CD; core mekanik ikonu değil |
| 4/1 | Cataclysm 152108 | P2 CD/cast, Immolate sonucu sorgulanır |
| 4/2 | Fire and Brimstone 196408 | Pasif AoE davranışı; varsayılan ayrı takip yok |
| 4/3 | Soul Harvest 196098 | P2 buff ve CD |
| 5/1 | Demon Skin 219272 | Ayrı proc yok; opsiyonel Soul Leech absorb bağlamı |
| 5/2 | Burning Rush 111400 | P3 aktiflik uyarısı |
| 5/3 | Dark Pact 108416 | P3 buff/absorb/CD |
| 6/1 | Supremacy 152107 | Pet hazırlığı; Doomguard/Infernal için her durumda büyük-CD alarmı yok |
| 6/2 | Service 108501 | Seçilen Service summon CD'si; kalıcı petten bağımsız |
| 6/3 | Sacrifice 108503 | Gerçek Demonic Power buff'ı/pet durumu; talent seçimi buff değildir |
| 7/1 | Wreak Havoc 196410 | Havoc CD'sini API'den oku; ayrı aura gerekmez |
| 7/2 | Channel Demonfire 196447 | P2 CD/channel/Immolate bağlamı |
| 7/3 | Soul Conduit 215941 | Refund gerçek kaynaktan; varsayılan ayrı proc/tahmin sayacı yok |

## Artifact, legendary ve set bonusları

Dimensional Rift temel artifact takibidir. Trait proc adayları (ör. yerel WA
şablonundaki Conflagration of Chaos 196546), legendary etkiler ve T19/T20/T21
bonusları ayrı ekipman/trait inceleme katmanıdır; bu taslakta doğrulanmış kapsam
olarak sunulmaz. Spec seçmek sahipliği kanıtlamaz. İlk pakete körlemesine eklenmez.

Özellikle mevcut WA Destruction şablonundaki Tormented Souls, Corruption veya
Drain Soul gibi girdiler sırf o tabloda bulunduğu için Rebound'a alınmayacak.
Rare summon/travel/preparation ikonları da default combat alanını doldurmayacak.

## Canlı kanıt toplama ve kabul

Her deneme: client/WA sürümü, spec, seçili talent, ilgili gear/pet; cast ID,
UnitAura'da görülen aura ID/caster/count/duration/expiration ve gözlenen sonuç.
Kendi buff'ı ile başka oyuncunun buff'ı veya ground-target iptali karıştırılmamalı.
Bu bilgiler gelecekte salt-okunur bir diagnostic ile alınabilir; bugün eklenmedi.

- P0: kaynak parçaları, kendi Immolate filtresi ve charge ekranı başarılı olmalı.
- P1: Backdraft başarılı/iptal cast tüketimi; Eradication projectile sonrası gerçek
  uygulama; Life Tap buff yenileme; Havoc hedef değiştirme ve süre sonu.
- P2: talent değişince eski takip kapanır; farklı pet/sacrifice, artifact çıkarma,
  channel kesme ve ölüm/rez sonrası eski state kalmaz.
- Import: iptal veri yazmaz; iki import kopya üretmez; export/import/reload sonrası
  UID ve konum korunur; kullanıcı değişikliği önizlemesiz ezilmez.

Şu an hiçbir satır canlı WA kabulü almış değildir. İlk kod dilimi P0 üçlüsüydü;
0.19.0 genişlemesinin tamamı da canlı doğrulama bekler.
