# Destruction katsayı, artifact ve proc deneyi — 8 Aralık 2026

Canlı VM, 7.3.5 build26972, Troll Destruction; Rebellious Imp kuklaları.
Yerel SimC735-02/build25901 ayrı referanstır. Tam spec kabulü veya tam DPS
eşleşmesi değildir. Ham kayıtlar kişisel veriler nedeniyle ignored
`build/vm-access` altında kalır. Affliction'a geçilmedi.

## Artifact / relic

`/rb test artifact` yalnız takılı artifact ekranını açıp API/tooltip okur;
AP harcamaz, relic takmaz. Yeni menü düğmesi eklenmedi. Artifact38 ve Rain41
kayıtları: Scepter128941, ilvl897,35puan,tier1. Relicler137542/860,
139256/870,137351/880; +46,+49,+52ilvl. İki Master of Disaster relic'i
3taban+2bonus=5rank (%15Incinerate); Fire and the Flames3+1=4rank (%8cast).
Haste-normalize planned Incinerate süresi1.8393–1.8398s: beklenen1.84s ile uyumlu.

Stolen Power rank1: genel GetSpellDescription %1 derken artifact tooltip %5
diyor; yerel SimC rank eğrisi de %5. Genel açıklamadan yanlış bug çıkarma.
Concordance, Flame Rift, Cry Havoc ve yeni Conflag trait'i rank0; sahip olunmayan
traitler test edilmiş veya bozuk sayılmaz.

Ranklı tooltip kontrolü başka yanlış referansları da ayırdı: Soulsnatcher3rank
%9 (genel açıklamadaki taban5% ×3 değildir); Devourer of Life3rank %45.
Soul Conduit Destruction tooltip'i%15: SimC taban20'ye spec137046effect4 -5
uygular. Önceki kapsam raporlarındaki%20 hedefi düzeltildi. Genel açıklama,
rank eğrisi ve spec modifier birlikte okunmalıdır.

GetItemStats silah için taban değer3297int/340haste verir; equipped tooltip
13623int/3166stamina/818haste/818mastery gösterir. SimC JSON silah özeti yalnız
11513int gösterdiği için fark şüphesi oluştu; **debug çıktısı bunu çözdü**:
aynı silahta ayrı+2110Int ve+11513Int kalemleri var, toplam13623. JSON tek
intellect anahtarı tam toplamı temsil etmiyor. Silah damage5524–7476 ve diğer
statlar da eşleşiyor. Bu bir sunucu item scaling bug'ı olarak raporlanmadı.

`full-gear-matched.simc` stat override olmadan gerçek16slot, ilvl, iki150rating
gem, relic/ranklar ve An'she trinket bonus604/3432/1497/3527 ile kuruldu.
Bonus604 atlanırsa926haste eksik çıkar; bu da server bug'ı değildir.
Sonuç SP/int36654, critrating6561, hasterating6854, masteryrating6154,
versrating1287 ile canlı eşleşti. Haste20.64288%,crit21.4025%,vers2.70947%.
ModelHP2427120/canlı2427121 (yuvarlama1HP); mastery46.78/canlı46.77 küçük
gösterim/model farkı açık. Bu stat eşleşmesidir; APL/tümDPS kabulü değildir.

Nightwell3000haste kaynağı trinket değil: Collar of Enclosure134424 +
Amice of the Unfurling Tempest134432 ikili seti; equipped tooltip doğrulandı.
Chrono+Strand ikilisi de tooltip ve6574rating gözlemiyle eşleştirildi.
205s/4.3s-paced/2000iterasyon referansında Chrono ortalama3.743,
Nightwell3.812proc/refresh; başlangıç beklemesi/BLP ve canlıcast dizisi farklı
olduğu için bu sayı birebir olasılık kabulü değildir. İki effect yerel DBC'de
1RPPM; tek kısa tekrar aralığından hayali bir sabitICD çıkarılmadı.

## Katsayı modeli

Yerel `measured-destro.simc`: Troll, SP36654, crit21.4025%, haste20.6429%,
vers2.70947%, mastery46.78% (istemci46.77%), aynı relic/ranklar. Measured-stat
override kullanır; HP/tümgear/APL eşleşmesi iddiası yoktur.
Temel noncrit Incinerate SimC ortalama171192.97, örnek aralığı156377.44–186019.72.
Run34/36/39 filtreli baseline38hit ortalama171793.29 (%+0.35);
ELT35hit187222.77, %10model188312.26 (%-0.58). Bunlar modelle tutarlı
gözlemlerdir; tüm mekanikler için başarı veya kesin eşdeğerlik sonucu değildir.

`tools/compare_destro_incinerate.py` crit/mitigation/overkill/bilinmeyen aura ve
Eradication cast-travel geçiş sınırlarını ayırır. Yalnız hasarı değiştirmeyen
haste/absorb auralarını bilerek birleştirir; bağımsız örnek varsayımıyla seeded
bootstrap aralığı raporlar. Eski küçük parçalı ELT hücreleri tek başına bug
kanıtı değildir. Cast çıkışı ile isabet arasındaki Eradication expiry ayrıca
ayıklanır; son API görüntüsü hasarın hangi anda hesaplandığının kanıtı değildir.

Run39: temiz251.17s,3102olay,38Incinerate/12CB. Son kısımda kukla1HP'ye indi;
overkill örnekleri katsayı kabulüne dahil edilmedi. Soul Conduit215942 dört
ayrı1shard iadesi/24harcama. Destruction için %15olasılığı kesinleştirecek örnek değildir.
Chrono214128 proc/refresh zamanları40.909,79.022,172.500,237.946,240.801;
Nightwell22414740.909,45.031,50.039,121.719,143.024. Kısa tekrarlar mümkün;
gözlenen minimum aralık tek başına gerçek ICD veya RPPM tahmini değildir.

Run46: temiz193.465s/1981olay. 3Rift,8CB,8Conflag,16Incinerate,1DrainLife
kanalı. Reverse Entropy seçili/Soul Conduit kapalıyken196234 ayrı1shard iadesi
görüldü: Soulsnatcher tetikleniyor (1/8 oran doğrulaması değildir). CB ilk5
overkill olmayan sonuç961136–1043831; aynı model+ReverseEntropy aralığı
937974–1115705 ile uyumlu. 385000 nominal mana dönüşü8kez tekrarlandı.
Conflagration of Chaos1965464kez uygulandı; buff'ı tüketen3Conflag kritik,
330512/347824/329720. Sonuncu overkill; ilkikisi temiz. Crit damage artışı
crit-chance çarpanı1.214025 ile beklenen yaklaşık320975–381729 aralığında.
Son buff20s sonunda kullanılmadan bitti. %50proc oranı için örnek küçüktür.

Rift guardianları94584(ikiShadowyTear),108493(birChaosTear); üçcharge tüketildi.
Charge dönüşleri ilk tüketimden45.025/90.139/135.164s sonra: normal45s dolum.
Bu16Incinerate içinde ek Dimension Ripper charge'ı yok; %5proc için bu
olasılık dışı değildir ve “bozuk” anlamına gelmez. Devam kayıtları aşağıda bu dalı tamamlar.
Eternal Struggle1963046s, Devourer21516515s ve iki refresh görüldü. DrainLife
ilk4tick'ten sonra son2tick bufflı; hedef1HP/overkill olduğu için katsayı
kabulüne dahil edilmedi. Gelen hasar azaltma koşulu kullanıcı kapsamı dışında.

Dimension Ripper devamı:48temiz223.028s/40Incinerate, tüm40cast chargecap
altında; normal45s dolum dışında gain yok.50temiz194.110s/40Incinerate;
31cast capaltında/9cap'te.23.107s'de0→1 (doğal timer49.396),64.897s'de2→3
(doğal timer94.474): iki erken charge artışı Incinerate tamamlanmasına denk
geldi.46/48/50toplam85uygun castte2erken gain; tetiklenme doğrulandı, kesin%5
olasılık eşdeğerliği iddiası yok. İlk sıfır-proc grubu bug olarak sunulmadı.
`tools/analyze_rift_charges.py` timer/cap ayrımını tekrar üretir; doğal timer
için0.5s marj vardır. Eş zamanlı/çok kısa gecikmeli belirsizlikler açık kalır.

## Lord of Flames ICD

43ilk Infernal çağrısı226802aura'yı uyguladı; kayıt beklenmeyen pet değişiminde
6.948s'de durdu, temiz/tamhasar deneyi sayılmadı. Bu eksikliği gidermek için
`/rb test ground pets` açık pet-geçişli ve paneli gizleyen tanı yolu eklendi;
yeni menü düğmesi yok. 44ICD içi yeniden summon başarılı ama226804extrası yok.
47'de önceki aura599.760s sonra kalktı (epoch saniye çözünürlüğü/event farkı);
603.123s sonra yeniden uygulandı ve226804ile3ekInfernal (NPC108452) oluştu.
44/47planlıpettransition işareti taşır; kazara değişen context gibi sunulmaz.
600s iç engel ve süre sonrası yeniden tetik dalı bu düzende gözlendi.

## Rain of Fire — tekrarlanan referans uyumsuzluğu

Run41:2başarılı kullanım,3hedefin her birinde6+6tick. Üçüncü deneme shard
yetersizliğinden reddedildi ve başarılı cast olarak sayılmadı.
Run42: Imp primary hedefi combat'ta tutarken tekrar1cast/3hedef/6'şartick.
Primary aura8.724'te uygulandı,15.207'de kalktı (~6.483s). Tickler9.541,
10.438,11.421,12.572,13.439,14.389; yaklaşık1s aralık. Primary hedefte bu
pencerede reset sinyali yok; yan hedef resetleri ancak16.59s sonrasında.
Başlangıçhaste20.6429%. Sabit imleç/karakter, yer değiştirme yapılmadı.

Aynı stat/rank referansında SimC8tick üretir. Tek noncrit tick referans aralığı
53669–63842; canlı42primary54031–63235 aralığında. Hasar katsayısından çok
tick/duration davranışı farklı görünüyor: duration haste ile kısalırken tick
aralığı yaklaşık1s kalıyor olabilir. Haste kontrollü tekrar aşağıda.
Bu uyumsuzluk çözülmeden “Destruction tamamen doğru” denemez.

Run45 farklı haste tekrarı: Berserking26297 ile cast öncesi38.7394%haste,
aynı sabit yerleşim ve Imp-maintained primary. Aura13.128–18.896 (~5.768s),
primary dahil3hedefin her birinde5tick. Referans8tick. Baseline duration yaklaşık
8/1.206429=6.631s, Berserking duration8/1.387394=5.766s; ikinci kayıt doğrudan
bu kısalmayla örtüşüyor. Yaklaşık1s tick aralığı korunuyor. Haste artışıyla
cast başına6→5tick düşmesi tekrarlandı; normal hedefte benzerliği ayrı koşuldur.
Doğrulanan sonuç **bu kukla düzeninde retail SimC referansına göre tick kaybı**;
sunucunun iç uygulaması veya tüm hedef türleri hakkında kesin sebep iddiası yok.

## Roaring Blaze birikimi — tekrar deneyi

28kaydı yeniden incelendi;51ile pet-maintained hedefte tekrarlandı:
51temiz66.701s/518olay, hedefte reset yok. Immolate10.162'de uygulandı,
Conflagrate13.034 ve17.473'te vurdu; refresh27.983'te gerçekleşti.
İlk tam baseline tick54659. İkinci Conflag sonrasındaki sınırdan uzak tam
tickler64311,63121,71817,64155 (sonuncu128310crit/2). Refresh sonrası
normal tamtickler yaklaşık49813–59037 aralığına döndü.

Yerel735-02aynıstat/rank modelinde ikiConflag, Immolate'a1.25²=1.5625
çarpanı verir. Tam noncrit tick için ikiuygulama alt sınırı yaklaşık77600;
canlı ikinciuygulama sonrası tickler bu sınırın altında, tekuygulama aralığında.
28'deki aynıbulgu51'de tekrarlandı; sonkısmi tick ve kritikler ham haliyle
birleştirilmedi. **Bu düzende ikinci Roaring Blaze artışı referans gibi
birikmiyor.** Yeni Immolate refresh'inin artışı sıfırlama dalı gözlendi.
Bu sonuç yalnız aura adının görülmesine dayanmıyor; spell sırası, tamtick,
hasar dağılımı ve reset kontrolü birlikte kullanıldı.

## Rift guardian katsayıları — referans farkı

Üç temel varyant da görüldü; yalnız son kayıt grubuna bakarak üçüncü varyant
“eksik” sayılmadı. Eski8/32 ve yeni52, NPC99887/196657 varyantını içerir.
Aynı SP36654, damage buff olmayan tam vuruşlar:

| Spell | Canlı | Yerel SimC735-02 | Fark |
| --- | ---: | ---: | ---: |
| 187394 normal tam tick | 25004 | 21742 | yaklaşık +%15 |
| 196657 normal tam vuruş | 90919 | 79060 | yaklaşık +%15 |
| 215279 kritik vuruş | 883012 | 767839 | yaklaşık +%15 |

Kontrol olarak normal Imp3110 normal vuruş53643 her iki tarafta eşleşti.
Rift46/48/50 ve52 tekrarları; üçüncü varyant52'de9vuruşla yeniden görüldü.
Kısmi tickler tam tick katsayısı ile karıştırılmadı. Bu **referans farkıdır**;
server bug'ı ile SimC sürüm/model eksiği ayrımı henüz kapatılmadı. Guardian
modifier kök nedeni kanıtlanmadan sunucu iç uygulaması hakkında hüküm verilmez.

## Son çok hedef / kanal tekrarı — kayıt52

Temiz135.833s,2018olay; başarısız cast yok. Bir Immolate ile Soul Harvest
12.873–28.888 arasında16.015s sürdü. Üç bufflı Incinerate'ın crit-normalize
hasarı188960/202993/211084; sonraki üçü174083/167821/176547. Örnek küçüktür;
%20 kesin olasılıksal kabulü olarak sunulmaz. Imp'in aynı Immolate koşulunda
80464→96558 artışı yaklaşık1.20çarpanını ayrıca gösterir.

Channel Demonfire15primary +45yanhedef vuruşu; crit-normalize ortalama
63650.6 /31667.73, oran0.4975. Overkill yok; tek Immolate hedefi doğrudan
vuruşlarla splash'i ayırır. Tam kanalın15mermisi ve yaklaşıkyarım splash
kontrolü olumlu; yarıda kesilen kanal/kısmi sınır testi ayrı açık.

Drain Life iki kanal/12tick, overkill yok. İlk devourer öncesi normalleştirilmiş
vuruşlar23752/22922; proc ile aynı an25064 sınır örneğidir, kabul için ayrılır.
Sonraki tam bufflı normalleştirilmiş vuruşlar28547–33531. İyileştirme olayları
her tick hasarının tam6katı; amount brüt heal, overhealing ayrıca çıkarılır.
İlk heal285024, overheal63141; diğerleri çoğunlukla tamamen overheal.
Bu kayıt katsayı için önceki1HP/overkill kaydından daha uygundur; proc oranını
ve gelen hasar azaltmasını doğrulamaz.

## Kabul kararı ve kalan sınırlar

**Destruction tam kabul almadı; Affliction'a geçilmedi.** Rain of Fire ve
Roaring Blaze farkları tekrarlandı; Rift +%15 farkının referans/kök nedeni açık.
Çalışan dal ile tam olasılık dağılımı farklıdır: Dimension Ripper2/85,
Soulsnatcher1/8 ve kısa diğer proc örnekleri kesin proc oranı kanıtı değildir.
Eradication geçiş/overkill filtreli örnek az; daha uzun temiz örnek gerekir.
Soul Harvest36s üst sınır için en az6Immolate hedefi gerekir; mevcut4kukla
bu sınırı doğrulamaz. Rank0traitler, elde olmayan legendaryler ve kullanıcının
ertelediği öldürme/CC/gelen hasar koşulları test edilmiş sayılmaz.

Altyapı doğrulaması: mechanic replay/UI zinciri, analiz mahremiyeti/ownership,
coefficient filtreleri ve Rift charge timer/cap synthetic testleri geçti.
Bunlar canlı sunucu kabulünün yerine geçmez. Release ZIP yenilenmedi; push yok.

Son temizlik53: hasarsız5.24s kayıt; orijinal7talent doğrulandı, test yedeği
kapalı, pet yok, HP2427121/2427121. Gear/binding değiştirilmedi.
