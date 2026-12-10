# Destruction çok hedef denemesi — 8 Aralık 2026

VM arka planda kullanıldı; host odağı ve fare konumu değiştirilmedi. Kullanıcı
imleci dört Rebellious Imp'in ortasına bıraktı. Bunlar NPC102052, level110,
AoE Training Dummy olarak görüldü. Sonuçlar tam hasar/proc sertifikası değildir.

| Deneme | Canlı gözlem | Sonuç sınırı |
|---|---|---|
| Fire and Brimstone | 3 Incinerate, dört Imp'in her birinde 3 isabet | İlk cast ayrıca NPC113678'e vurdu; bu beşinci hedefin sonraki isabetleri yok. Dört Imp'te eksik isabet yok |
| Cataclysm | 4 hasar, 4 Immolate uygulaması | Ana hedef yaklaşık18s; üç yan hedef 3,90/3,90/4,92s sonra aura kaybetti. Süre davranışı temiz kabul edilmedi |
| Rain of Fire | Dört hedefin her birinde5 isabet, toplam20 | Yerleştirme ve çok hedef hasar görüldü; toplam süre/tick katsayısı henüz doğrulanmadı |
| Shadowfury | 4 IMMUNE | Stun ve Sephuz aktif tetik testi bu kuklalarla yapılamaz |
| Havoc + Conflagrate | Tek cast iki farklı hedefe hasar; raw shard30→35→40 | Kopyalama görüldü; hasar oranı/mastery ve kaynak kurallarının referans karşılaştırması ayrıca gerekli |
| Havoc + Chaos Bolt | İki denemede tek hedefe hasar | Havoc önce6,747s, tekrarda3,948s sonra silindi; CB sırasıyla14,370 ve11,912s kayıt anında ulaştı. Kopyalamama bug'ı kanıtı değil |

## Öncelikli şüpheli davranış

Yan kuklalarda DoT ve Havoc erken temizleniyor. Kukla combat/reset davranışı
olabilir; nedeni sunucu içinden görülmediği için kesinleştirilmedi. Cataclysm
uygulamasının eksikliğiyle veya Chaos Bolt kopyalama hatasıyla karıştırılmamalı.
Sonraki denemede sürekli hasarla aktif tutulan ikinci hedef veya reset atmayan
uygun hedefler kullanılmalı. Soul Harvest çok hedef süresi ve CDF cleave için
bu engel çözülmeden süre/katsayı kabulü verilmemeli.

## Kayıt ve doğrulama

Ham dosyalar ignored `build/vm-access` altında:

- `fire-brimstone-twentyfirst-trial.lua`:15,236s/79event/13state.
- `ground-twentysecond-trial.lua`:230,247s/211event/24state; sorun bayrağı yok.
- `havoc-twentythird-trial.lua`:26,050s/60event/11state; planlı hedef geçişi.
- `havoc-twentyfourth-trial.lua`:16,376s/22event/4state; planlı hedef geçişi.

Analyzer artık aura uygulama/silinmesini hasarla aynı anonim hedef etiketiyle
gösterir (`targetAuras`); GUID dışarı aktarılmaz. Analyzer ve mechanic/UI
regresyon zinciri geçti; bunlar synthetic doğrulama, canlı kabul değildir.
Cataclysm için geçici row4 değiştirildi; son geri yükleme durumu SHARED_MEMORY'de.
Gear, bindings ve profil değiştirilmedi. Affliction'a geçilmedi; push yapılmadı.
