# Destruction: Life Tap ve Immolate ek kontrolleri

8 Aralık 2026. VM arka planda kullanıldı; host odağı alınmadı. Talent/gear
değiştirilmedi, Details sıfırlanmadı. Üç kayıt da stop + reload ile kaydedildi.
Ham SavedVariables, karakter bilgileri ve SimC debug çıktıları ignored build'de.

## Life Tap

122,613 saniye, 1269 olay, 37 durum, issues boş; 22 Incinerate isabeti.
Analyzer yalnız ELT dışında aynı stat/aura/debuff ve crit koşullarını eşler.
API yüzde değerlerindeki float gürültüsü karşılaştırmada 0,001 yüzde puanına
yuvarlanır; raw rating ve diğer statlar değiştirilmez, ham kayıt korunur.
Eşleşen noncrit grupların baseline/ELT örnek sayıları 1/1, 8/2, 1/2;
ortalama oranları sırasıyla 1,0716 / 1,1436 / 1,1293.

Bu oranlar %10 eşdeğerlik kanıtı değildir: mastery RNG ve düşük örnek sayısı
sürüyor. Hit anı koşulları kullanılır; cast anı buff snapshot davranışı henüz
ayrıca sınanmadı. Sunucu hatası veya tam doğrulama sonucu çıkarılmadı.

## Immolate: ayrı uygulamalar

94,116 saniye, 297 olay, 43 durum, issues boş. Başlangıç 30/50 fragment;
bir Chaos Bolt 20 harcadı. İkinci deneme yeterli shard olmadığından başarılı
cast sayılmadı. İki ayrı Immolate 18,074 ve 18,059 saniyede kaldırıldı.
17 periodic damage olayı, toplam19 fragment artışı; iki ekstra fragment kritik
tick ile aynı zamanda geldi. Kaynak cap'ine ulaşılmadı.

Yerel SimC spell348 açıklaması her tick1 fragment, kritiklerde %50 ek1 der.
Temel üretim gözlendi; %50 olasılık bu küçük örnekle doğrulanamaz. Son kısmi
tick dahil kaydedildi, bunun ayrı miktar/hasar oranı kontrolü açık.

## Immolate: erken yenileme

52,262 saniye, 265 olay, 30 durum, issues boş. Başarılı iki Immolate cast'i.
İlk uygulama t7,619; refresh t13,465; kaldırılma t36,971.
UnitDebuff duration ilk18, refresh sonrası23,4 saniye.
Yerel SimC735-02 kontrollü fixture debug: old_remains9,997;
refresh_duration18; duration23,4. Süre taşıması aynı sonucu veriyor.
Combat logdaki23,506 saniyelik gözlem aralığı aura duration API değeriyle
karıştırılmadı; teslim/zamanlama gecikmesini server süresi saymıyoruz.
Sim fixture40s/1iteration, yalnız süre kuralı içindir; DPS/proc olasılığı testi değil.

## Kayıt/analiz değişiklikleri

- Cast event parsing gerçek spell slotundan yapılır; lineID spellID sanılmaz.
- Tüm player spell cast süreleri kaydedilir; Backdraft hesabı hâlâ yalnız
  Incinerate/Chaos Bolt kullanır. Immolate cast kaydı canlıda görüldü.
- İlk shard miktarı, Immolate olayları/aura süreleri ve kaynak olayları çıkarılır.
- Değişmeyen power olayları tekrar yazılmaz. Bu son filtre synthetic testten
  geçti ve VM'ye reload ile yüklendi; henüz yeni canlı kayıtta sınanmadı.
- Mekanik/UI zinciri ve analyzer regresyonları geçti; mock testler canlı
  kabul yerine sayılmadı. Commit/push yapılmadı.

Sırada: Life Tap daha büyük eş koşullu A/B; Immolate geç refresh/kısmi tick,
kritik fragment olasılığı; RPPM/ICD, Sephuz active ve artifact bağlamı.
