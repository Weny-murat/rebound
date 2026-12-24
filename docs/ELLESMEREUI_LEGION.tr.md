# EllesmereUI için Legion 7.3.5 uyumluluk incelemesi

**Kısmi port mümkün.** İlk denemeyi bağımsız bir kaynak çubuğuyla yapmak en düşük riskli yol. Tam pakette ortak çekirdeğin yanı sıra aura takibi, savaş süreleri ve aksiyon düğmeleri için Legion'a özgü kod gerekiyor.

## İncelenen sürümler

- Kaynak [EllesmereUI 10.2.3](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUI.toc) (`1bfba2023e1b`). [Paket tanımındaki](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/.pkgmeta) 23 alt eklenti de ana eklentiye bağımlı. Ana ve alt TOC dosyalarında harici Libs girdileri hariç 785 Lua girdisi sayıldı. Buna dil dosyaları, seçenekler ve Forever'a özel kod da dahil. Bu sayı taşınacak dosya sayısını göstermez. Seçili çalışma yolları incelendi.
- Yerel WoW yürütülebilir dosyaları 7.3.5.26972. [ReboundBridge 0.62.0](../addon/ReboundBridge/ReboundBridge.toc), kurulu ElvUI 10.73, WeakAuras 2.16.3, Plater ve Details TOC dosyalarında Interface 70300 kullanılıyor.

## Yükleme engeli

[İlk yüklenen dosya](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUI_ClientGate.lua#L22-L40) sürümü doğrudan `GetBuildInfo()` ile okuyor. 70300 için `EUI_CLIENT_BLOCKED` etkinleşiyor. Dolayısıyla TOC değerini değiştirmek yeterli olmaz. 16001 istisnası farklı bir oyun motoru kullanan Forever'a ait. Koruma eski ayarların uyumsuz profil dönüşümlerinden etkilenmesini önlüyor. İlk denemede orijinal başlatma, kurulum ve profil dönüşümlerini yüklememek gerekir.

## Modül bazında karar

| Alan | Kaynakta görülen bağımlılık | Legion için öneri |
| --- | --- | --- |
| [Resource Bars](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUIResourceBars/EUI_ResourceBars_Update.lua#L2788-L2799) | Destruction için ham Soul Shard değerini okuyor. Spec sorgusu modern API kullanıyor. | İlk aday. Spec 267 için `GetSpecializationInfo` ve [Rebound'un ham güç hesabı](../addon/ReboundBridge/Auras.lua#L288-L294) ile beş bölme ve kesirli dolum. |
| [Unit Frames](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUIUnitFrames/EUI_UnitFrames_Engine.lua#L223-L279) | Cast ve kanal süreleri nesne olarak alınıyor. Dönüş değerlerinin sırası Legion'dan farklı. | Önce tıklamayan oyuncu/hedef önizlemesi. [DungeonStops](../addon/ReboundBridge/DungeonStops.lua#L356-L357) gibi başlangıç ve bitişi 5. ve 6. alanlardan milisaniye olarak al. Hedef değiştirme, kanal kesilmesi ve güvenli tıklamayı ayrıca test et. |
| [AuraKit](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUI_AuraKit.lua#L2225-L2275) | Aura örnek kimliğiyle tekil sorgu yapıyor. | `UNIT_AURA` olayında ilgili birimi yeniden tara. Aynı büyüyü farklı oyuncular uygulayabildiği için yalnız büyü kimliğini anahtar yapma. |
| [Cooldown Manager](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUICooldownManager/EUI_CDM_Blizzard.lua#L25-L35) | Blizzard'ın hazır izleyici çerçeveleri ve Edit Mode yerleşimleriyle çalışıyor. | Legion için ayrı takip kodu gerekir. Mevcut [büyü süreleri ve yük sorguları](../addon/ReboundBridge/AuraTemplates.lua#L604-L605) ile WeakAuras ilk aşamada kullanılabilir. |
| [Damage Meters](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUIDamageMeters/EUI_DamageMeters_Window.lua#L2235-L2240) | Oturum verisini `C_DamageMeter` üzerinden alıyor. | İlk aşamada Details kalsın. Aynı görünüm istenirse Details verisini okuyacak ayrı bir katman değerlendirilebilir. |
| [Action Bars](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/EllesmereUIActionBars/EUI_ActionBars_Secure.lua#L352-L378) | Sayfalar, tuş komutları ve güvenli düğme şablonları farklı. | Mevcut ElvUI çubuklarını koru. Form, araç, sayfa değişimi ve savaş kilidi testlerinden önce yeni düğmelere geçme. |

### Tuşları korumak için sayfa eşlemesi

[Rebound'un standart sayfaları](../addon/ReboundBridge/LearningGuide.lua#L137-L139) ile EllesmereUI'nin varsayılan sabit yuvaları karşılaştırıldı. Ana çubuk sayfa değiştirirken bu eşleme geçerli olmayabilir.

| Rebound / ElvUI | Yuva | EllesmereUI |
| --- | --- | --- |
| Bar 1 | 1–12 | MainBar |
| Bar 2 | 49–60 | Bar 3 |
| Bar 3 | 61–72 | Bar 2 |
| Bar 4 | 37–48 | Bar 5 |
| Bar 5 | 25–36 | Bar 4 |
| Bar 6 (Utility) | 13–24 | Bar 9 |

EllesmereUI Bar 6, 145–156 aralığını kullanır. Bar numarasıyla otomatik geçiş yapmak yanlış eylemi gösterebilir. Aynı yuvaya erişmek de tek başına eski tuş komutunu korumaz.

## İlk denemenin kabul ölçütleri

1. Ayrı bir eklentiyle, SavedVariables yazmadan ve mevcut HUD'ı gizlemeden, yalnızca önizleme açıldığında beş bölmeli çubuğu göster.
2. 0, 3,5 ve 5 shard değerlerinde boş, üç buçuk ve tam dolumu doğrula. Spec değişince çubuğu gizle. Yeniden girişte çift gösterge olmadığını kontrol et.
3. Canlı istemcide savaş başlangıcı ve bitişi, hedef değişimi ve `/reload` sonrasında Lua hatası, tuş değişikliği veya profil değişikliği olmadığını doğrula. Sonra oyuncu/hedef can ve cast çubuklarına geç.

**Dağıtım.** [Kaynak lisansı](https://github.com/EllesmereGaming/EllesmereUI/blob/1bfba2023e1b91aac78d74652dd28ea855ec0ecf/license.txt) üçüncü taraf kaynaklar dışındaki içerik için hakları saklı tutuyor. Değiştirilmiş kodu veya medyayı Rebound ZIP'ine ekleyip dağıtmak için açık izin görünmüyor. Paylaşılacak sürüm için yazardan izin almak veya özgün kod ve dağıtımına izin verilen görseller kullanmak uygun olur.

## Yapılan kontroller

Yalnızca sürüm kontrol dosyası Lua 5.1 altında sahte `GetBuildInfo` ve çerçeve API'siyle çalıştırıldı. 70300 ve 120007 engellendi, 16001 Forever yoluna girdi, 120100 engellenmedi. Açılır pencere ve paketin geri kalanı çalıştırılmadı.

Rebound için `python tools/test_compact_hud.py`, `python tools/test_legacy_voice.py` ve `python tools/test_aura_layout.py` simülasyonları geçti. Bu kontroller mevcut Rebound davranışını kapsıyor. Port geliştirilmedi ve canlı istemcide deneme yapılmadı.
