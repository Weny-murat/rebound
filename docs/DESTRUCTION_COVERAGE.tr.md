# Destruction test kapsamı — 7.3.5

Bu liste bir başarı listesi değildir. Bir aura/cast görülmesi, talent'in hasar
oranını veya proc olasılığını doğrulamaz. Referans yerel SimC735-02/build25901;
canlı istemci26972. Affliction'a geçişten önce açık koşullar görünür kalmalıdır.

**Son nicel deneme:** [katsayı/artifact/proc raporu](DESTRUCTION_COEFFICIENT_TRIAL_2026-12-08.tr.md).
Rain of Fire'da iki haste koşulunda referansa göre tick kaybı tekrarlandı;
Destruction için genel başarı verilemez. Artifact/relic envanteri ve gerçek
gear stat eşleşmesi artık çıkarıldı. Aşağıdaki tarihsel küçük örnekler tek
başına kabul sonucu değildir; son rapordaki filtreler ve sınırlamalar geçerlidir.

## Talent kapsamı

| Talent | Ölçülen / gereken |
|---|---|
| Backdraft | İki tüketim ve4stack üst sınır görüldü; cancel ve haste/gecikme ayrımı açık |
| Roaring Blaze |28/51tekrarı: ikinciConflag sonrası tamtickler ikiartış referansının altında; tekartış aralığında. Refresh sıfırlaması görüldü; uyumsuzluk açık |
| Shadowburn | Her isabet5fragment;2charge tüketimi/üçüncücast reddi/yeniden dolma görüldü; öldürme bonusu ertelendi |
| Reverse Entropy | CB gerçekmana64988→449988:385000=%35maxmana doğrulandı. RoF ve%10hasar ayrı açık; eski cast-time açıklamasını kullanma |
| Eradication | Seçim doğrulandı;7sdebuff ve tekrarları görüldü; %15 hasar dağılımı ayrı ölçülmeli |
| Empowered Life Tap |A/B ve tersA/B havuzu: baseline38hit171793, ELT35hit187223; %10model188312 ile tutarlı. Kesin istatistiksel eşdeğerlik kabulü değil |
| Demonic Circle |48018yerleştirme/48020teleport castleri görüldü; menzil ve hareket kısıtı temizleme açık |
| Mortal Coil |20%maxHP heal/overheal ayrıldı; kontrol etkisine uygun hedef gerekli |
| Shadowfury | Dört AoE kuklasında4IMMUNE; stun/Sephuz için uygun hedef gerekli |
| Cataclysm | Dört hedefe hasar ve Immolate uygulandı; yan hedeflerde aura kaybıyla combat kapanıp can dolduğu doğrulandı (kukla reseti) |
| Fire and Brimstone | Üç Incinerate dört Imp'in her birine3kez vurdu; katsayı/kaynak ayrımı açık |
| Soul Harvest |TekImmolate16s, ikiImmolate20s; hedef başına4s artış görüldü, üstcap/hasar çarpanı açık |
| Demon Skin |Saniyede24271absorb, maxHP2427121, cap485424 görüldü; gelen hasarda yenileme açık |
| Burning Rush |6HP tüketimtick'i ve manuel kapanma görüldü; hız ve düşükHP otomatik kapanma açık |
| Dark Pact |Petsiz485424/1994306; petli242712/997153 maliyet/absorb.400% maliyet×versatility ile uyumlu; gelenhasar açık |
| Grimoire of Supremacy |Doomguard157757/9DoomBolt; Infernal157898 summon, ownedmelee/AoE görüldü. Özel yetenekler/katsayılar açık |
| Grimoire of Service |Imp111859summon ve11Firebolt görüldü; süre/özel dispel/diğer petler açık |
| Grimoire of Sacrifice |Imp fedası,196099buff3600s,8ekhasar görüldü;20RPPM(haste) uzun model açık |
| Wreak Havoc |25scooldown/10saura. TemelHavoc Conflag veCB ikihedef kopyası görüldü; Wreak altında ayrı kopya/istisnalar açık |
| Channel Demonfire |Immolate yokken failed;52tekImmolate ile15primary/45splash, crit-normalize splash oran0.4975. Cancel/kısmi sınır açık |
| Soul Conduit |5başarılıCB/10shard harcama,2×1shard iade; Destruction için %15olasılık için yetersiz örnek |

## Temel spell, artifact ve ekipman

- Incinerate/Conflagrate/Chaos Bolt: cast ve kaynak olayları var; tüm katsayı,
  crit, mastery dağılımı ve çok-hedef etkileşimleri tamamlanmadı.
- Immolate:18s, erkenrefresh23.4s,17tick/19fragment gözlendi; geçrefresh,
  kısmi tick katsayısı ve kritiklerde ek fragment olasılığı açık.
- Dimensional Rift: üç temel varyant gözlendi;3charge/4.cast reddi,45s dolum,
  85uygun Incinerate içinde2erkencharge. Rift hasarı referansa göre yaklaşık
  +%15; normalImp kontrolü eşleşti. Proc oranı ve katsayı farkının nedeni açık.
- Fear: mevcut kuklada IMMUNE; Sephuz aktif testine uygun hedef değil.
- Unending Resolve:8s aura görüldü; hasar azaltma ve interrupt bağışıklığı açık.
- Rain of Fire: pet-maintained/reset olmayan primary dahil3hedef; baseline6,
  Berserking5tick vs referans8. Havoc CB kopyası reset kontrolüyle doğrulandı.
  [Son katsayı bulguları](DESTRUCTION_COEFFICIENT_TRIAL_2026-12-08.tr.md).
- Chrono860: SimC6573.85 vs canlı6574haste uyumlu; proc oranı/ICD açık.
- Sephuz pasifhaste %2 ile tutarlı; aktifproc ve hareket hızı henüz doğrulanmadı.
- Nightwell+3000haste: head134424/shoulder134432 seti doğrulandı; uzun proc modeli açık.
- Artifact35puan/tier1 ve üçrelic envanteri doğrulandı. Incinerate efektif5hasar/
  4cast rankı ve statlar referansla uyumlu. Rank0traitler ve sahip olunmayan
  legendaryler test edilmiş sayılmaz; farklı ekipman etkileşimleri açık.
- Lord of Flames: rank1,226802600s expiry ve ardından226804üçeksummon görüldü;
  ICD içi tekrar ek summon üretmedi. Tüm guardian hasar katsayıları ayrı açık.
- Soulstone/Healthstone, gateway/summoning ve interrupt gibi grup yardımcıları
  uygun oyuncu/ölüm/grup koşulu ister; kukla DPS testi bunları doğrulamaz.

## Test altyapısının sınırları

Recording/Start/Stop cast veya talent değiştirmez. Yetkili canlı test için ayrı
`/rb test talent ROW COLUMN` seçimi ilk seçimleri test yedeğinde saklar;
`/rb test restore talents` yedeği yalnız gözlenen eşleşmeden sonra temizler.
Oyun izinleri hâlâ geçerlidir; komutun dönmesi başarılı seçim kanıtı değildir.
Tuş/gear/loadout profilleri bu komutlarla değiştirilmez. Kayıt sırasında geçiş
engellenir. UI'ye yeni bir buton eklenmedi.

Canlı ve synthetic sonuçlar ayrıdır. Ham kayıtlar ignored build/vm-access
altındadır. Yayın/push yapılmadı.

Güncel kullanıcı sınırı: yalnız kukla testleri; normal düşman/öldürme/gelen hasar
gerektiren kontroller ertelendi. [Reset deneyi](DESTRUCTION_RESET_TRIAL_2026-12-08.tr.md)
erken aura kaybını can/combat verisiyle ayırır. Ertelenen koşullar başarılı sayılmaz.
