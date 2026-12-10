# Kukla reset kontrolü — 8 Aralık 2026

## Doğrulanan reset belirtileri

Hedef canı, combat durumu ve debuff listesi 0,25 saniyelik aralıklarla,
yalnız değişince kaydedildi. Target/focus/nameplate aynı GUID ise tek örnek
alınır. Yok olan nameplate için durum uydurulmaz. Kayıt üst sınırı korunur.

`reset-26.lua`:50,395s,183event,21state, planlı hedef geçişi. İlk hedefe
Immolate atıldı; ikinci hedefe dört Incinerate kullanıldı (FaB seçili).

- İlk hedefte14,52s: combat true→false, Immolate kayboldu.
- 15,27s: can10.392.670/10.392.670 oldu.
- FaB yan isabetleri hedefleri tekrar combat'a soktu; yan kuklalar sonraki
  isabetlerden önce yine combat'tan çıkıp tam cana döndü.
- Doğrudan saldırılan ikinci hedefin canı10.392.670→9.506.485 düştü;
  gözlem penceresinde aynı reset görülmedi.

`pet-havoc-27.lua`:40,503s,129event,13state. Imp ilk hedefe saldırırken
Havoc15,469→25,530s, yaklaşık10,061s kaldı. Imp8Firebolt attı. Pet pasife
alınınca32,074s combat kapandı;32,324s hedef tam cana döndü.

Bu gözlemler erken aura silinmesinin resetle birlikte gerçekleştiğini doğrular.
Sunucunun reseti hangi iç koşulla başlattığı görülmedi; her NPC/talent için
genellenmez. Pet ile aktif tutmak bu denemede erken reseti önledi.

27. kayıttaki Chaos Bolt28,974s'de ulaştı; Havoc bitmişti. Bu kayıt CB
kopyalama kabulü değildir. Kayıt pet modu içinde kasıtlı hedef değişimi de
içerdiği için issues.petTransition ve targetChanged bayrakları korunmuştur.

## Reset kontrolünden sonraki tekrarlar

- `focus-havoc-29.lua`:38,018s/129event/14state. Pet ilk hedefi aktif tuttu;
  Havoc focus üzerinden15,16s'de uygulandı ve25,30s'de kalktı. Tek Chaos Bolt
  iki hedefe21,409/21,509s'de924820/948979 hasar verdi. Kopyalama görüldü;
  tek örneğin farklı hasarı mastery/crit modelini doğrulamaz.
- `harvest-cdf-30.lua`:59,992s/461event/46state. İkiImmolate ile SoulHarvest
 20s. CDF dört hedefte15'erhit/toplam60hit. Tam cleave katsayısı ve SoulHarvest
 üst süre sınırı bu örnekle doğrulanmadı.
- `roaring-28.lua`:44,811s/184event/35state. Seçim205184, ikiConflag,
 Immolate6,34s uygulama/21,29refresh/43,68silinme. Hasar artışı/yenileme sonrası
 düşüş görüldü; düşük örnek, crit/mastery ve sonpartialtick nedeniyle %25
 katsayı veya çoklu uygulama davranışına kesin kabul verilmedi.

Ham kayıtlar ignored build/vm-access altında. İstemci ve analyzer değişiklikleri
synthetic testlerle doğrulandı; bunlar canlı mekanik kabulünün yerine geçmez.

## Kaynak ve pet maliyeti devamı

- `pact-mana-31.lua`:56,741s/492event/37state, issues boş. Imp HP1213561→970849
  (242712maliyet), playerHP değişmedi; ilkabsorb997153. 242712×4×1,0270947361
  =997152,87. Petsiz deneyle aynı ölçek, petten maliyet alındı. Gelenhasar yok.
- ReverseEntropy aynı kayıtta ikiCB için nominal385000mana; ilkinde gerçek
  mana970332→1100000. Tavana çarptığı için tam385000net doğrulaması sayılmaz.
- `charges-32.lua`:45,622s/360event/46state, issues boş. Shadowburn2→1→0,
  üçüncü kullanım10,900s'de Not yet recovered. Rift3→2→1→0, dördüncü22,715s'de
  aynı hata. Shadowburn15,19s'de1,25,15s'de2charge'a döndü. Rift recharge
  süresinin tamamı bu kayıt penceresinde gözlenmedi.
- `mana-33.lua`:51,420s/931event/105state, issues boş. SekizDrainLife ardından
  CB47,213s'de mana64988→449988, tam385000artış. Maxmana1100000'in%35'i;
  tavana çarpmıyor. Aynıandaki sonraki452463/453431 değerleri ayrı regen
  bildirimleri; iade ile birleştirilmedi. Mana iadesi yalnız log varsayımı değil.

## Hasar ve Infernal ek gözlemleri

- `elt-34.lua`:201,75s/2758event/126state,41Incinerate,7crit, issues boş.
  Aynıkoşullu en büyük noncrit hücrede buffsız9hit ort176765,89;
  buff'lı16hit ort186578,31; oran1,05551. Diğer küçük eşleşmeler1,0619–1,0772.
  Yerel235156 effect1=10%. Bu bir araştırma adayıdır; örnek/mastery ve gerçek
  hasar formülü ayrıştırılmadan sunucu bug'ı ilan edilmedi. Ters sıra tekrar açık.
- Yerel `elt-isolated.simc`:735-02,1000iteration,10s, iki eşit basitaktör;
  yalnız Incinerate, birinde precombatLifeTap. NoncritHit ort135081 vs148590
  (yaklaşık1,10001). Tamkarakter/APL/DPS karşılaştırması değildir.
- `infernal-35.lua`:49,056s/620event/25state, planlıpetgeçişi. Supremacy157898
  summon;226802LordOfFlames aura ve226804üçeksummon. İlkhedefte sahip olunan
  guardian20153alanhasarı55hit, melee47hit. Sayılar birdençok ownedguardianı
  içerir; tekInfernal atak hızı veya toplamdamage katsayısı diye sunulmaz.
  Yerel226802 kaydı600s/3basevalue; cooldown'ın tamamı canlıda beklenmedi.
- `elt-reverse-36.lua`:253,6s/3044event/121state,41Incinerate(8crit),issuesboş.
  ÖnceELT, sonra25sbekleme ve buffsız20cast. Enbüyük eşnoncrit hücrede
 10baseline ort168689,5 ve10ELT ort188813,7; oran1,11930. İlk1,05551 tekrar
 etmedi. "ELT%5çalışıyor" iddiası desteklenmedi. Farklıbuff koşullarındaki iki
 kaydın hücreleri körlemesine havuzlanmadı; kesin%10eşdeğerlik de ilan edilmedi.
 İlk tersdeneme combat yüzündenStart reddettiği için durduruldu;36 yalnız
 sonrasında Recording ekranı doğrulanarak alınan geçerli kayıttır.

## Son durum

`final-check-37.lua`:6,202s/5event/1state, stopped ve issuesboş. Orijinal7talent,
testyedeksilinmiş,petyok,HP2427121/2427121,absorb0. Client235156/235157açıklamaları
da%10 diyor. Son kayıtçı modülü yedekli VM'ye kuruldu ve reload yapıldı.
Aktifdeney yok; gear/binding değişmedi. Affliction'a geçilmedi, push yapılmadı.
Kukla dışı koşullar kullanıcı isteğiyle ertelendi; kalan niceliksel testler
[kapsam matrisinde](DESTRUCTION_COVERAGE.tr.md) açık tutuluyor.
