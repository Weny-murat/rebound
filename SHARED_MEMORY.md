# Rebound — ortak ajan hafızası

Son güncelleme: **25 Aralık 2026, Europe/Istanbul**.
Güncel çalışma: **Bridge 0.66.10 / Destruction v23 / diğerleri v16**.
Dal `main`. Git durumunu her makinede yeniden doğrula. Kişisel profiller, WTF,
yedekler, editör ayarları ve Flutter geçici çıktıları commit dışında kalır.

## 0.66.10 teslim kontrolü

1f7f891 tabanındaki 0.66.1–0.66.10 değişiklikleri ve iki dağıtım ZIP'i
birlikte hazırlandı. WEAKAURAS_ALL_SPECS.tr.md sürüm başlığı üreticiyle
yenilendi, katalog ve paket tekrar doğrulandı. 42 test betiğinden 41'i geçti.
Yerel schema 86 kaynaklarıyla test_auras_modern.py Arcane Mage Rune of Power CD
metin çakışmasında duruyor. Aynı hata temiz 1f7f891 kopyasında da doğrulandı.
Bu konu ve aşağıdaki canlı kabul kontrolleri açık.

## 0.66.10 — World Quest ve bölge yeteneği

NativeBars.lua, HudMovers.lua, GroupTools.lua ve ReboundBridge.lua ile
ExtraActionBarFrame ve ZoneAbilityFrame ayrı konum ve boyut kazanır.
Barlar açıkken /rb quest ve /rb zone ile düzenlenir. TOC, ZIP'ler ve rehber
güncel. test_standalone.py içinde sürükleme, iptal, kaydetme, görünürlük,
savaş ertelemesi ve geri yükleme simülasyonu geçti. test_hud_editor,
test_group_tools, test_native_workspace, test_addon_release ve git diff
--check geçti. C:\Tauri\legion içinde beş dosya doğrulandı. Önceki 53 dosya
build/addon-backups/pre-06610-20261224-223400 altında. Canlı WQ testi bekliyor.

## 0.66.9 — kompakt sohbet

Kullanıcı 0.66.8 çanta görünümünü canlı onayladı. Appearance.lua ve
Preferences.lua içinde Compact left için All/Group/Guild/Whisper/Loot/World
okuma sekmeleri ve yeni mesaj noktaları eklendi. ChatFrame1'e teslim edilen
mesajlar kullanılır. Gönderme kanalı ve yerel sekmeler korunur. TOC, rehber,
iki ZIP ve test_standalone.py güncel. Lua gruplama simülasyonu,
test_addon_release.py ve git diff --check geçti. C:\Tauri\legion kurulumunda
üç dosya doğrulandı. Yedek build/addon-backups/pre-0669-20261224-222156.
Canlı /reload sonrası sekmeler, bağlantılar ve mesaj türü eşlemesi bekliyor.

## 0.66.8 — çanta ikon katmanı

0.66.7 ekran görüntüsünde başlık netken tüm eşya alanı panel arkasında
silik görünüyordu. Appearance.lua içinde ek ışık kaldırıldı. İkon, adet,
ilvl ve cooldown doğrudan ReboundInventory üzerinde çizilir. Fare girişi
Blizzard düğmelerinde kalır. TOC ve ZIP'ler güncel. test_standalone.py
(katman, opaklık, filtre, adet, fare ve açılış simülasyonu), test_addon_release.py
ve git diff --check geçti. C:\Tauri\legion içinde iki dosya doğrulandı.
Yedek build/addon-backups/pre-0668-20261224-221658. Canlı /reload sonrası
görünürlük, eşya ipucu ve tıklama kontrolü bekliyor.

## 0.66.7 — çanta okunabilirliği ve sınıf renkleri

Kullanıcı 0.66.6 açılış düzeltmesini canlı doğruladı. Appearance.lua birleşik
çantada tam opaklık, kilitsiz ikonlara hafif ek ışık, daha açık boş yuvalar
ve filtre eşleşmelerine alt çizgi uygular. HudFrames.lua DH soğuk mor,
Warlock mavi-mor, Paladin pembe. TOC, iki ZIP ve kullanıcı rehberi güncel.
test_standalone, test_hud_editor, test_group_tools, test_addon_release ve
git diff --check geçti. Simülasyonda düşük başlangıç opaklığı, filtre ve
geri yükleme kontrol edildi. C:\Tauri\legion içinde üç dosya doğrulandı.
Yedek build/addon-backups/pre-0667-20261224-221409. Canlı renk kontrolü bekliyor.

## 0.66.6 — birleşik çanta açılışı

Appearance.lua artık OnShow/OnHide ile çanta açılışını ve kapanışını 150 ms
kontrolünden önce işler. Orijinal pencere ilk çizimde gizlenir ve geçici
saydamlık aynı güncellemede geri alınır. TOC ve iki ZIP güncellendi.
test_standalone.py içinde 4 ms adımla tek ve toplu açma, tekrar kapatma,
banka, savaş ve iptal simülasyonu geçti. test_addon_release.py ve git diff
--check geçti. C:\Tauri\legion içinde iki dosya doğrulandı. 53 dosya yedeği
build/addon-backups/pre-0666-20261224-221057. Canlı /reload ve B testi bekliyor.

## 0.66.5 — mat çerçeve paleti

HudFrames.lua ile GroupTools.lua çerçeve ve grup örneklerinde mat sınıf
renklerini kullanır. Kaynak ve güç çubukları yumuşatıldı. Appearance.lua ve
Preferences.lua üzerinden /rb settings → Display → Matte frame colours
varsayılan açık. Kapalıyken önceki palet geçerli. TOC, iki ZIP, rehber ve
testler güncellendi. C:\Tauri\legion içinde değişen beş dosya doğrulandı.
Yedek build/addon-backups/pre-0665-20261224-220628. test_hud_editor,
test_standalone, test_group_tools, test_addon_release ve git diff --check
geçti. Sabit HP'de palet değişimi ve iptal simülasyonda doğrulandı.
Canlı renk ve okunabilirlik denemesi bekliyor.

## 0.66.4 — çanta ve araç katmanı

Appearance.lua içinde birleşik çanta FULLSCREEN, yerel eşya düğmeleri ve
kontroller panelin üstünde. Kapanışta eski düğme katmanları geri yüklenir.
NativeWorkspace.lua araç paneli FULLSCREEN_DIALOG. TOC ve iki ZIP güncel.
C:\Tauri\legion kurulumunda üç değişen dosya doğrulandı. Önceki 53 dosya
build/addon-backups/pre-0664-20261224-220413 altında. test_standalone.py
(katman sırası ve geri yükleme simülasyonu), test_addon_release.py ve
git diff --check geçti. Canlı Quest Log ve Details! üstünde tıklama bekliyor.

## 0.66.3 — menü ve önizleme

NativeWorkspace.lua, ReboundBridge.lua ve Preferences.lua menü düğmelerinde
fare kaydını açıkça yapar. Sürükleme başlıkla sınırlı. Önizlemede ayar paneli
kapanır ve üstte küçük onay çubuğu kalır. /rb keep ve /rb cancel desteklenir.
TOC, iki ZIP ve rehber güncellendi. test_standalone.py içinde düğme kaydı,
onay, iptal, süre sonu ve ana menüye dönüş simülasyonu geçti. test_addon_release.py
ve git diff --check geçti. C:\Tauri\legion kurulumundaki dört değişen dosya
doğrulandı. Yedek build/addon-backups/pre-0663-20261224-220107. Oyuna müdahale
edilmedi. Canlı fare tıklaması ve menü kontrolü bekliyor.

## 0.66.2 — D sürücüsü, bağımsız çanta ve sohbet

Yerel ElvUI çanta ve sohbet modülleri incelendi, bağımlılık eklenmedi.
Appearance.lua içinde arama, Gear/Junk, eşya seviyesi, kalite kenarları,
para ve gri satış değeri, elle Sort, başlıktan taşıma, sekme ve giriş
vurgusu, bağlantı ipuçları ve Latest eklendi. TOC, ZIP'ler, USER_GUIDE.tr.md
ve test_standalone.py güncel. C:\Tauri\legion kurulumunda 52 dosya doğrulandı.
Yedek build/addon-backups/pre-0662-20261224-215428. Lua simülasyonunda filtre,
değer, önizlemede sıralama engeli, Latest ve geri alma geçti. test_addon_release.py
ve git diff --check geçti. Canlı kabul bekliyor. /reload, gerekirse /rb compact.
Bankada standart çantalar kullanılır. Gerçek eşya taşıma ve Sort denenmedi.

## 0.66.1 — D sürücüsü, birleşik çanta ve sol alt sohbet

Appearance.lua, Preferences.lua, ReboundBridge.lua, TOC, iki ZIP, USER_GUIDE.tr.md
ve test_standalone.py güncellendi. C:\Tauri\legion içinde 52 kaynak dosyası
doğrulandı. DesktopImport.lua korundu. 53 dosyalık önceki kurulumun yedeği
build/addon-backups/pre-0661-20261224-210737 altında. Oyun öne getirilmedi.
test_standalone.py (Lua simülasyonu, 5 çanta, banka, kapanış ve sohbetin
geri alınması), test_addon_release.py ve git diff --check geçti. Canlı deneme
bekliyor. Savaş dışında /reload → /rb compact → B → Keep changes. Özellikle
eşya sürükleme, satıcı, tekrar açma ve sohbet girişini kontrol et.

## D sürücüsündeki çalışma kopyası — 24 Aralık

`D:\Repositories\rebound` main dalı origin/main ile 1f7f891'de eşitlendi.
Yerel 0.61.16–17 Priest ve Fill keys değişiklikleri bu makinede Git stash
135a809 içinde korunuyor. Yeni bar sistemine uygulanmadı. windows/ korundu.
test_addon_release, test_standalone, test_hud_editor ve test_native_workspace
geçti (paket ve simülasyon). Ardından `C:\Tauri\legion` oyun klasörüne
0.66.0 kuruldu. 0.61.17'nin 44 dosyası build/addon-backups/pre-0660-20261224-201121
altında doğrulandı. Kaynaktaki 52 dosya kurulumla eşleşti. check_addon_install
ek DesktopImport.lua ve referanstan farklı WA modülleri nedeniyle 1 döndü.
DesktopImport.lua yedekle aynı. WA, WTF ve ElvUI korundu. Canlı kabul bekliyor.

## 0.66.0 — güncel uygulama ve diğer PC'deki kurulum

Kullanıcı [24 maddeyi](docs/NDUI_REBOUND.tr.md) kabul etti. Son yönlendirme
ElvUI bağımlılığını kaldırmak, WeakAuras'ı tutmak, raid CD listesini grup
çerçevesinden tamamen ayırıp varsayılan kapatmak, buff ve ICD'yi ayrı tutmak,
mat renkler ve isteğe bağlı BigWigs stili. Sesler sonraya kaldı. Combat text,
ilk açılış UI ölçeği, kamera ve kişisel profiller korunacak. NDui kodu
gömülmedi. Aşağıdaki eski ElvUI sürüm notları tarihsel bağlamdır.

Kullanıcının onayıyla bu PC'deki
`C:\Repositories\Tauri\Legion\Interface\AddOns\ReboundBridge` 0.66.0'a güncellendi.
0.65.7'nin 49 dosyası
`backups/ReboundBridge-0.65.7-before-0.66.0-20261224-174823/ReboundBridge`
altında hash ile doğrulandı. Önceki yerel yedekler de Git dışında tutuluyor.
Kaynak, oyun ve iki ZIP'teki 52 dosya eşleşti. WA 2.16.3 beş modül eşleşti.
ElvUI, NDui, BigWigs, WeakAuras, AddOns.txt ve WTF değiştirilmedi.
Çalışan oyuna müdahale edilmedi. Canlı kabul bekleniyor.

0.66.0 için istemciyi tamamen kapatıp aç. TOC üç yeni dosya yüklüyor.
`/rb → Settings` ile Appearance.lua ve Preferences.lua üzerinden Display,
Chat, Skins, Combat ve Profiles açılır. 15 saniye önizleme ve Keep ile
onay, savaşta iptal, zaman aşımı, önceki ayar ve hesap/uzmanlık kapsamı var.
İlk girişte ölçek ve parlama değişmez. ChatFrame1 zemini %45, hover %70
önerisi elle etkinleştirilir. Dış pencereler için ayrı mat kenarlıklar,
BigWigs / LittleWigs için ayrıca `/rb matte` stili var. Plater açıkken ikinci
plaka vurgusu yok. Raid CD listesi kapalı ve bağımsız kalır.

LayoutProfiles.lua yalnızca görünüm bilgilerini RB1 metni olarak paylaşır.
`/rb profiles` ile shared, previous, import / export ve bölüm seçimi var.
Aktarım editörde önizlenir. Tuş ve makrolar aktarılmaz. NativeBars,
HudMovers, HudEditor, GroupTools ile boşluk, gizleme, duruşlar, pet ve
grup gösterge seçenekleri eklendi. TimerTools BigWigs'in aynı büyüye
ait yakın süreli sayacını yinelemez. Trackers sabit vuruşlu bazı kanallarda
bölmeler çizer. ReboundBridge, NativeWorkspace, TOC, iki ZIP, rehber, README,
NDui listesi, spec tablosu, test_standalone ve test_boss_mods güncellendi.

0.62.0'dan bu yana bağımsız bar ve HUD sağlayıcıları, güvenli birim düğmeleri,
sağ tık ayarları, kilit ve çakışma düzenleyicisi, ayrı buff / ICD ve iki
BigWigs taşıyıcısı devrede. Aktif TOC yolu ElvUI gerektirmez. Eski uyumluluk
kodu kaynakta korunuyor. WA standart Rebound grubu oyun ve /wa önizlemesinde
tek sıra, çift kaynak ve kanal gizleme ile çalışır. Eski profillerde elle
kilitli koordinatlar korunur. Önceki ayrıntılar [yerel günlükte](docs/LOCAL_TRIAL.tr.md).
[24 maddenin durumu](docs/NDUI_REBOUND.tr.md) ve [kullanım](docs/USER_GUIDE.tr.md).

41 Python test betiği, Lua 5.1 simülasyonları, üretim kontrolü ve kurulum
karşılaştırması geçti. 36 uzmanlık için görünüm aktarımı ve 4 çözünürlükte
başlangıç yerleşimi sınandı. Modern schema86 kaynağı olmadığından
test_auras_modern.py çalışmadı. Dağıtılan sürüm WeakAuras 2.16.3.
Canlı istemci kabulü bekleniyor. Özellikle ölçek geri alma, sohbet,
Plater, stance, taraf değiştiren eklenti pencereleri, combat lock, araç,
grup ve spec geçişleri, eski kilitli yerleşimler ve WA önizlemesini kontrol et.
Kullanıcı bu değişikliklerin Git'e gönderilmesini istedi. Kişisel editör ve
sanal makine araçları kapsam dışında. Yeni sesler sonraya bırakıldı.

## NDui 2.16.0 ve Rebound karşılaştırması

Kullanıcı tek tek WA kuralı tarif etmek yerine hazır paket istiyor. Yerel NDui
234/234 paketle eşleşti. [İnceleme ve 36 spec tablosu](docs/NDUI_REBOUND.tr.md).
İlk Apply ffxGlow=0. Dördüncü Apply profil tablolarını temizleyebilir.
Karakter kayıtlarında bekleyen DBMRequest var. Eski isteği Skip iptal etmiyor.
Settings.lua beş adımı ve sonraki giriş Lua 5.1 sahte API ile sınandı. AuraWatch
hazır listelerinde Rebound aura kimliği 345/386, ayrı CD/yük 12/386 eşleşti.
Bunlar davranış eşitliği değil. İlk öneriler profil koruması, ElvUI bağımlı
tuş ve çubuk eşlemesi, çerçeve ebatları, hazır spec uyarıları ve grup araçları.
Analiz sırasında oyun, ürün kodu ve kayıtlar değiştirilmedi. Canlı kabul yok.
EllesmereUI portu başlamadı. NDui kaynağı siweia/NDui 4561e5002d62.
Yerel build/legion-ui-review/NDui-2.16.0-AddOns.zip yalnız NDui klasörüdür.
12 sınıfın AuraWatch listesi, Warlock hedef/focus ve kesirli shard güncellemesi
Lua 5.1 simülasyonunda geçti. Özel ses ve her spec için tam kapsam doğrulanmadı.
İkinci seçenek Shestak/ShestakUI 5d4d41dd9389 (6.20). Aynı dizindeki
ShestakUI-6.20-AddOns.zip içinde eksik CheckItemTransmogrify.lua için
XML çağrısı kaldırıldı. İki ZIP için TOC/XML dosya yolları, ZIP bütünlüğü
ve Lua sözdizimi kontrol edildi. Arşivler yalnız bu bilgisayarda, Git dışında.
NDui girişte ölçek ve kamera ayarını değiştirir.

## EllesmereUI 7.3.5 incelemesi

main e91f963 üzerinde [uyumluluk incelemesi](docs/ELLESMEREUI_LEGION.tr.md)
hazırlandı. Yerel istemci 7.3.5.26972. EllesmereUI 10.2.3 (1bfba2023e1b)
ClientGate, 70300'ü izole Lua 5.1 simülasyonunda engelledi. Rebound
test_compact_hud, test_legacy_voice ve test_aura_layout simülasyonları geçti.
İlk deneme önerisi ayrı Destruction shard önizlemesi. Utility 13–24
EllesmereUI Bar 9 ile eşleşiyor. Dağıtım izni lisans metninde görünmüyor.
Yalnız belge ve bu not değişti. Port, kurulum ve canlı test yapılmadı.

## 0.62.0 — Legion paketi ve 36 spec

Evde ilk kontrol için main güncellemesinden sonra `python tools/test_addon_release.py`
çalıştır. Oyun klasöründeki Bridge kopyasını da güncelle. Schema86'da
`/rb → WeakAuras → Update WA package` önizlemesinde birleşen eski CD ikonları
için Remove Obsolete Auras seçeneğini kontrol et. Önce ilgili grubu yedekle.

Yeni kurulum için assets/downloads/Rebound-Legion.zip içindeki Bridge ve beş
WeakAuras 2.16.3 modülü standart. tools/package_addon.py mevcut tam ZIP'teki
WA'yı korur, tools/data/weak_auras_reference.json dışındaki sürümleri reddeder.
Evde schema86 kuruluysa düşürme. ReboundBridge.zip yalnız Bridge günceller.
Flutter indirme menüsü ve USER_GUIDE.tr.md iki seçeneği açıklar. WTF değişmedi.

AuraTemplates, AuraDefinitions, Auras, aura_rules ve build_auras güncellendi.
843 gösterge, 178 birleşik süre, 25 farklı kullanım/etki çifti, 52 seçili
bağımsız cooldown. Öncelikli sürelerde son 3 saniye, kaynak ve birikim
eşikleri, Vengeance 4/5 ve 5/5, Affliction UA varyantları. İnceleme ve açık
mekanikler docs/WEAKAURAS_ALL_SPECS.tr.md ve docs/aura-coverage.json içinde.

İş PC'si yedeği build/before-0620-20261224-091457. tools/check_addon_install.py
iki ZIP ve kurulumda 43 Bridge dosyasını ve beş WA modülünü doğruladı.
39 Python betiği ve 99 Flutter testi geçti. WA 2.16.3 kodlu simülasyon ve
schema86 eski kimlik geçiş mock testi yapıldı. Gerçek schema86 kaynağı yok,
test_auras_modern ve canlı oyun kabulü bekliyor. Schema26 mevcut grubu
yerinde güncellemez. Yedek sonrası sadece ilgili Rebound spec grubunu yeniden al.

## 0.61.15 — Destruction v21

İş bilgisayarında main e9e13f8'e çekildi. 0.61.0 yedeği
build/before-06115-20261224-085250. Legion kurulumu ZIP ile 43/43 eşleşti.
WA 2.16.3 ile compact_hud, legacy_voice, auras ve aura_layout simülasyonları
geçti. Karakterin kayıtlı WA grupları değiştirilmedi. Canlı kontrol bekliyor.

Git teslimi için 7bbd1f1 tabanındaki 0.61.1–0.61.15 değişiklikleri birlikte
hazırlandı. ZIP içindeki 43 dosya kaynakla birebir aynı. Üretici kontrolü
36 paket ve 756 talent için geçti. Yeni VoiceDemonfire.mp3 pakete dahil.
Yerel windows/flutter/ephemeral çıktıları hariç tutuldu.

AuraDefinitions.lua, AuraTemplates.lua, Auras.lua. Demonfire kendi Immolate
etkinken son 3 saniyede uyarır. Sacrifice görünürlüğü ve geri sayım tek
UnitBuff tetikleyicisinden gelir. Yenileme eski zamanlayıcıyı iptal eder.
TOC, iki rehber, web ZIP ve test_auras, test_auras_modern, test_aura_catalog
güncellendi. 39 betik geçti. Kurulu WA koduyla 3 sn sınırı, simüle edilmiş
buff ile yenileme ve 120 sn kontrol edildi. Diskteki v19 kopyasından v21
önizlemesi açıldı, v20 geçişi de simüle edildi. Yedek
build/addon-backups/pre-06115-destro21. Tauri 43/43 eşleşti. Canlı onay
bekliyor. /rb → WeakAuras → Update WA package, Installed v21 kontrolü.
Önceki kırmızı ikonun canlı nedeni kesinleşmedi.

## 0.61.14 — Destruction v20

AuraDefinitions.lua, AuraTemplates.lua ve Auras.lua. Channel Demonfire 45 sn
filtresinden çıkarıldı. Seçili talent, savaş, kendi Immolate ve hazır büyü
koşullarında ikon ve VoiceDemonfire.mp3. Sacrifice 196099/108503 için son
120 sn WA sayacı, bir erken ses, eksikken kırmızı ikon. Diğer eşikler aynı.
TOC, iki rehber, ZIP, test_auras.py, test_auras_modern.py ve test_aura_catalog.py
güncellendi. 39 test betiği geçti. Schema86 v19 kayıt kopyasında 30→30
güncelleme önizlemesi simüle edildi. Yedek build/addon-backups/pre-06114-destro20.
Tauri 43/43 dosya eşleşti. Yeni ses için istemciyi yeniden başlatıp Destruction
ile /rb → WeakAuras → Update WA package onayı ve canlı kontrol bekliyor.

## 0.61.13 — PvE HUD 8×3

LearningGuide.lua ve NativeWorkspace.lua artık iki yerel 4×3 barı yan yana
gösterir. Butonlar 34, aralık 2, varsayılan PetAB y=116. Kısayollar ve
slotlar taşınmaz. Üçüncü bar gizli, /rb → Spare bar ile solda açılır.
Add missing gizli bara yeni aksiyon atamaz. Mevcut Compact PvE profilinde
savaş dışında tek sefer geçiş var. test_compact_hud.py, test_native_workspace.py,
TOC, USER_GUIDE ve ZIP güncel. 39 test betiği geçti. İki yerel kayıt kopyasında
geçiş, utility ölçü/konum ve görünürlük koruması simülasyonda doğrulandı.
Yedek build/addon-backups/pre-06113-grid. Tauri 42/42 eşleşti. Canlı /reload
sonrasında tuşlar, pet çubuğu ve Spare bar kontrolü bekliyor.

## 0.61.12 — Slot 29 yerleşim doğrulaması

Canlı 0.61.11 önizlemeyi geçti, 29. yuvada doğrulama başarısız oldu, oyun
önceki düzenin geri geldiğini bildirdi. Aksiyon kimlikleri eski hatada yok.
LearningGuide.lua, NativeWorkspace.lua eşdeğer büyüleri override API ile
karşılaştırır. Makro adı/gövdesi kontrol edilir. Yeni boş düğmelerde boş
sonuçta tekrar denenir, doğrudan büyü/eşya uyuşmazlığında makro denenir.
Başarısızlıkta beklenen ve okunan kimlikler raporlanır. test_native_workspace.py
slot 29 için dört simülasyon ve 69 koruması içeriyor. 39 test betiği geçti.
TOC, USER_GUIDE, ZIP ve web kopyası güncel. Tauri 42/42 eşleşti.
Yedek build/addon-backups/pre-06112-slot29. Canlı /reload → Add missing
→ Apply additions bekliyor. Tekrar ederse tam hata metnini incele.

## 0.61.11 — Slot 69

LearningGuide.lua ve NativeWorkspace.lua içinde Add missing ve Start fresh
eski boş tuş temizliğinden ayrıldı. Yeniden oluşturulamayan eylemler yerinde
korunur. Geri yüklemede kimlik değişmişse yazmadan durur. Ekrandaki 69.
yuvanın gerçek türü bilinmiyor. test_native_workspace.py ve test_learning_guide.py
ekipman seti, companion, eski önizleme, kayıt/geri alma ve hata sonrası
kurtarmayı kapsıyor. 39 test betiği geçti (oyun API simülasyonu).
TOC, USER_GUIDE, ZIP ve yerel web kopyası güncel. Yedek
build/addon-backups/pre-06111-slot69. Tauri 42/42 paketle eşleşti.
Canlı /reload ardından /rb → Add missing → Apply additions kontrolü bekliyor.

## 0.61.10 — Monk v14

AuraDefinitions.lua, AuraTemplates.lua ve tools/build_auras.py ile üç Monk
paketinde saniye yazısı kaldırıldı. İkon dolumu ve kaynak/stack/yük/grup
sayıları kaldı. WW son vuruş ikonunda yazı yok, tekrar kırmızı. Auras.lua
schema86 WW v9 için birleşen yedi eski CD kimliğini kontrol edip standart WA
Update önizlemesine izin verir. Kişisel ek çocuklar reddedilir. TOC,
tools/test_auras_modern.py, USER_GUIDE ve ZIP güncellendi. 39 betik geçti.
Kayıtlı v9 kopyasında simülasyon 37→30 güncelleme önizlemesini açtı.
Yedek build/addon-backups/pre-0620-monk. Oyuna Bridge kuruldu, WTF değişmedi.
Canlı /reload ve /rb → WeakAuras → Update WA package bekliyor.
Remove Obsolete Auras seçili, Size & Position kapalı. Tekrar rengi ve
ikon dolumlarını oyunda doğrula.

## 0.61.9 — Parti can metni

LearningGuide.lua ve GroupTools.lua parti için kısa can miktarı ve yüzde
gösterir. Parti önizlemesi de güncellendi. Player ve target can yazısı isimden
1 punto küçük, raid eksik can gösterimi aynı. TOC ve web ZIP güncellendi.
tools/test_group_tools.py genişletildi, 39 test betiği geçti. Kayıtlı Compact
profil kopyasıyla Lua simülasyonunda parti etiketi ve can/isim 14/15 doğrulandı.
Yedek build/addon-backups/pre-0619-party-health. Kurulum 42/42 paketle uyumlu.
Canlı /reload sonrası /rb test pt ve gerçek partide okunabilirlik bekliyor.

## 0.61.8 — Plater düşman görünürlüğü

Fellick DH kaydında Rebound etkin, ElvUI plakaları ve kişisel çubuk kapalı.
Düşman plakalarının kaybolma nedeni canlı doğrulanmadı. LearningGuide.lua
Plater v3 ile düşman ve sürekli görünürlük ayarlarını yedekleyip açar,
menzil dışı / savaş dışı opaklık ayarlarına %85 / %80 alt sınır koyar.
Aktif Rebound profilinde eski karakter yedeği varsa savaş dışında bir kez
geçiş yapılır. Sonraki V seçimi korunur. /rb plater hedef durumunu gösterir.
TOC, docs/USER_GUIDE.tr.md, tools/test_ui_policy.py ve paket güncellendi.
39 Python test betiği geçti (Plater taklit API), git diff --check temiz.
Yerel yedek build/addon-backups/pre-0618-20261219-114600. Web ZIP yenilendi,
Tauri kurulumu 42/42 paket dosyasıyla eşleşti (satır sonları normalize).
Kalan kontrol DH ile girişte yakındaki düşmanları savaş içinde ve dışında
gözlemlemek, gerekirse hedef seçiliyken /rb plater çıktısını almak.

## 0.61.7 — Conflag

Evde kuruldu. Yedek build/addon-backups/pre-0617-20261219-014407.
Trinket ile karışmaması için VoiceProc.mp3 artık Conflag diyor. Auras.lua
Test voice ve Last cue içinde Conflagration of Chaos (196546) adını gösteriyor.
Tetikleyici ve WA v19 aynı. TOC, rehber, ZIP ve dinleme örneği güncellendi.
test_legacy_voice ve test_auras_modern geçti. Üç dosya doğrulandı.
Oyun içi dinleme bekliyor.

## 0.61.6 — Destruction erken ses uyarıları

Evde kuruldu. Yedek build/addon-backups/pre-0616-20261219-014208.
Auras.lua, TOC, ZIP, iki rehber ve modern/legacy ses testleri güncellendi.
Savaşta ilk Shard 3,5 seviyesinde, tekrar yalnızca 5 tam shard varsa.
Immolate, seçili Empowered Life Tap ve Eradication bitmeden 5 saniye önce
uyarılır. Yeni hedefte baştan eksik Immolate 2, Eradication 4 sn bekler.
v19 aktarımı gerekmez. Test voice her tıklamada sonraki kelimeyi çalar.
Yerel dinleme örneği build/Destruction-11-ses.mp3. 39 test geçti.
42 dosya satır sonları hariç eşleşti. Canlı savaş zamanlaması bekliyor.

## 0.61.5 — Player ve Target hizası

Evde kuruldu. Yedek build/addon-backups/pre-0615-20261219-005442.
LearningGuide, AuraTemplates, TimerTools, GroupTools ve TOC değişti.
PvE HUD Player ve Target merkezleri Destruction WA ana sırasıyla hizalı.
Pet, TargetTarget, Focus, savunma ikonları ve grup boşluğu uyarlandı.
Özel çerçeve konumları korunuyor. WA v19 tekrar import gerektirmiyor.
Kılavuz, testler ve ZIP güncel. 39 betik geçti. Kayıtlı profillerin kopyasıyla
960 yükseklikte iki ana çerçeve de 368 merkezine geldi. 42 dosya satır sonları
hariç eşleşti. Canlı görünüm kontrolü bekliyor.

## 0.61.4 — PvE HUD oranları

Evde kuruldu. Yedek build/addon-backups/pre-0614-20261219-004925.
LearningGuide, GroupTools, TimerTools ve TOC güncellendi. Standart Player ve
Target girişte savaş dışında 170×34 yerine 208×44 olur. İç kenarlar ve alt
hiza sabit. Pet ve TargetTarget dışa taşındı. Özel boyut ve konumlar korunur.
AuraTemplates ve Auras içinde standart Destruction v19 PvE shard barı çalışma
anında 22 yerine 10 yüksekliğinde, beş bölmeli, dolunca altın çerçeve yok.
Ses korundu. WA aktarımı gerekmez. Rehberler, testler ve ZIP güncel.
39 test geçti, kurulu 42 dosya satır sonları hariç eşleşti. Canlı kontrol bekliyor.

## 0.61.3 — Destruction PvE HUD

Evde 0.61.3 kuruldu. Yedek build/addon-backups/pre-0613-20261219-004446.
AuraTemplates.lua kayıtlı standart Rebound grubunda savaş göstergelerini
karakterin altında topluyor. Life Tap veya Eradication solda, Immolate sağda,
shard barı hemen altta. Konumlar ekran yüksekliğine uyarlanır. Savunmalar
oyuncu altında, uzun CD'ler cast üstünde. v19 aynı kaldı, import gerekmez.
TOC, iki ZIP, USER_GUIDE ve test_aura_layout güncel. 10 betik geçti.
36 spec, Destruction için 5 ekran yüksekliği ve salt okunur v19 kaydıyla
simülasyon geçti. 42 dosya satır sonları hariç eşleşti. Canlı savaş kontrolü bekliyor.

## 0.61.2 — PvE renkleri ve Destruction uyarıları

Evde 0.61.2 kuruldu. Yedek build/addon-backups/pre-0612-20261219-001711.
LearningGuide.lua PvE profilinde ElvUI UpdateColors sonrası koyulaştırmayı
hafifletir. Warlock açık lavanta, DH fuşya, ana barlar savaşta %72, dışarıda %90.
Auras.lua kayıtlı schema86 v19 koşullarını izler, kaçan ses çağrılarını telafi eder.
Eksik etkiler ve düşük mana için altın çerçeve var. 11 Voice MP3
güçlendirildi. Master kanalında /rb → WeakAuras → Test voice ve Last cue eklendi.
Diskteki ana ses %9, değiştirilmedi. v19 için yeniden aktarım gerekmez.
TOC, ZIP, rehberler ve üç test güncellendi. 39 betik geçti. 42 dosya satır
sonları hariç eşleşti. ElvUI kaynağı, WTF ve DesktopImport korunuyor.
Canlı ses, çerçeve ve renk kontrolü bekliyor. Duyulmama sebebi kesinleşmedi.

## 0.61.1 — PvE HUD Utility

Evde 0.61.1 kuruldu. 0.61.0 yedeği build/addon-backups/pre-0611-20261218-204059.
LearningGuide ve NativeWorkspace artık PvE HUD sağdaki Bar 6'yı savaşta ve F8
kapalıyken tam görünür tutuyor. Hazırlık düğmeleri de görünür. Eski 0.61.0
gizleme kuralı girişte veya /reload sonrası savaş dışında onarılır. Bar 5
kişisel kuralını korur, bu profilde savaşta gizlenir. Tuş ve eşya taşınmadı.
TOC, ZIP, kılavuz ve test_compact_hud güncel. 39 betik geçti. Kurulu 42 dosya
satır sonları hariç paketle eşleşti. Canlı savaşta Bar 6 tıklama kontrolü bekliyor.

## 0.61.0 — Hedef ve grup uyarıları

LearningGuide ve GroupTools iki ayrı ElvUI etiketiyle tam canda da miktar
ve yüzde gösterir. Party satırı interrupt ve kişisel savunmalar, healer
için ayrıca dispel içerir. Group cooldowns ayrı taşınır. TimerTools PvE
sayaçlarını 10 saniye eşiğiyle hedefin sağında üst ve alt gruplara böler.
DungeonStops seçili hedefte küçük durdurma ikonu, diğerlerinde tek kart
kullanır. test_group_tools, test_compact_hud ve test_boss_mods güncellendi.
38 betik geçti (schema86 hariç, simülasyon). ZIP güncel, 42 kurulu dosya
eşleşti. Yedek build/before-target-alerts-20261218-093342. Canlı doğrulama
için hedef seçili /rb test pt ve gerçek grup denemesi bekliyor.

### Ev bilgisayarında 0.61.0 kontrolü

18 Aralık ev incelemesi. main ve origin/main 7bbd1f1, c21e125 üzerinden
fast-forward. Kurulu schema86 ve ElvUI kaynaklarıyla 39 Python betiği geçti.
build_auras.py --check 36 spec ve 756 talent için geçti. Bunlar simülasyondur.
Ev kurulumu tamamlandı. ReboundBridge 0.61.0 ZIP SHA-256
`3e32472b105277283b455db903ee50bac7e2ba4abfd5edf433f58516ca1de8e4`.
Önceki 0.59.3-local8 yedeği build/addon-backups/pre-0610-20261218-193608.
8 içerik ve 10 satır sonu farkı güncellendi. 42 dosya ZIP ile birebir eşleşti.
DesktopImport.lua ve 52 ReboundBridge/ElvUI/WeakAuras kayıt dosyası değişmedi.
Diskteki Destruction v19, schema86, x=0, y=280, ölçek 1. WA aktarımı gerekmez.
Oyun içi profil seçimi ve canlı test bekliyor.

- Oyunda /rb başlığı 0.61.11 olmalı. Önceki Compact profili local8 ise yeni
  yerleşim için PvE HUD seçilmeli. Özel konumları yeniden düzenleyebilir.
  Hedef seçili /rb test pt ile hedef ikonu, diğer düşman kartı ve grup
  sayaçlarını kontrol et. Elle taşınmış boss sayaçları sabit kalır.

## Güncel WA çalışma biçimi

0.60.1 iş bilgisayarına kuruldu, 42 dosya eşleşti. Yedek
build/before-legacy-voice-20261218-091155. Auras.lua ve LearningGuide.lua
schema26 üzerindeki mevcut Destruction v14 için çalışma anında eski Soul Shards
metnini gizler ve WA tetikleyici durumlarından 11 sesi sıraya alır. Kayıtlı
grup v14 kalır. NativeWorkspace başlığında Bridge, WA panelinde kurulu grup,
paket ve schema sürümleri var. ZIP yenilendi. test_legacy_voice dahil 38 betik
geçti (schema86 harici fixture yok). Canlı ses ve yazı kontrolü bekliyor.
Her makinede Git HEAD, kurulu eklenti dosya hash'leri ve WA grup sürümünü
ayrı doğrula. Yerel kurulum veya push diğer bilgisayara kurulum sağlamaz.

- Şablonu ReboundBridge içinde değiştir. Etkilenen paketin templateVersion
  değerini artır, mevcut UID ve anahtarları koru. İlk kurulum ve güncelleme
  aynı `/rb → WeakAuras` panelinden başlar. Harici import metni, tek seferlik
  düzeltme komutu veya kişisel SavedVariables düzenlemesi gerekmez.
- İlk kurulumda **Open WA import**, uyumlu eski schema86 grubunda **Update WA
  package** seçilir. WeakAuras önizlemesinde **Update** ile onaylanır. Conditions,
  Display, Trigger ve Load Conditions seçili, Size & Position kapalı kalır.
  Seçili alanlardaki kişisel düzenlemeler değişebilir. İptal eski grubu korur.
  Kısmi, karışık veya yabancı bağlantılı gruplar otomatik değiştirilmez.
  Schema26 eski grup yerinde güncellemesini desteklemez. Evde schema86 test edildi.
- Destruction v19, 30 gösterge. Auras.lua schema86 için spec ve aktif talent
  kontrollerini hazırlar. Sacrifice varken pet uyarısı bastırılır. Beş bölmeli
  kaynak barı ve renkli eksik ikonları yazısızdır. Süre ve yük sayıları korunur.
  Conditions, ReboundAuras:Voice üzerinden 11 kısa MP3'ü sıraya alır.
  Bekleyen uyarı varsa 250 ms arayla koşullar kontrol edilir. Sesler arasında
  en az bir saniye vardır. Tüm aralıklar ve koşullar
  [Destruction rehberinde](docs/WEAKAURAS_DESTRUCTION.tr.md) kayıtlı.
- Her değişiklikte ilgili testleri çalıştır, `python tools/package_addon.py`
  ile indirilebilir ZIP'i yenile. Oyun klasörüne kurulum tek başına mevcut
  WA grubunu güncellemez. Aktarım için oyuncunun WA onayı gerekir.

## 17 Aralık doğrulaması ve kalan işler

İş bilgisayarında main c21e125 üzerine 0.60.0 hazırlandı. LearningGuide,
NativeWorkspace ve GroupTools içinde isteğe bağlı PvE HUD, Learning mode,
Class icons, kompakt parti ve bar saydamlığı değişti. TimerTools yakın
sayaçları merkeze taşır ve tekrarları süzer. AuraTemplates yalnızca varsayılan
Rebound dinamik grubunun çalışma anındaki konumlarını değiştirir. Kayıtlı
şablonlar ve UID'ler korunur. /wa düzenleyicisinde standart konuma döner.
Details profili değiştirilmedi. README, STATUS, USER_GUIDE, TOC ve ZIP güncel.
test_compact_hud, test_boss_mods ve test_aura_layout genişletildi. 37 betik
ve build_auras.py --check geçti. Schema86 fixture yok. Kurulu schema26
Destruction v14 grubunun 30 çocuk kaydı salt okunur konum kontrolünden geçti.
42 dosya yerel Legion'a kuruldu, hash eşleşti. Yedek build/before-pve-hud-20261218-090404.
Oyun kontrol edilmedi. /rb → PvE HUD, /rb test pt ve canlı savaş kabulü bekliyor.

Evde local8 için 38 Python test betiği ve `tools/build_auras.py --check` geçti (36 spec, 756
talent). Kurulu ElvUI ve schema86 kaynaklarıyla mock test yapıldı. Salt okunur
v17 kayıt örneği v19 önizlemesine geçti. Ses, süre, hedef değişimi, iptal ve
çakışma testleri simülasyondur. Kaynak, oyun kurulumu ve iki ZIP'teki 42 dosya
eşleşti. Canlı WA onayı, ses dengesi, talent geçişleri, parti titremesi,
boss sayaçları ve dungeon önerileri oyun içinde doğrulanmayı bekliyor.
Compact PvE düzeni, sınıf ikonları ve eski taslak/makro uyumluluğu korunuyor.
Yerel stash'ler korunuyor: 498db467 (eski0.25 geliştirmeleri), 75d154a (önceki
local1 geçişi/notları/testi). Tam macro priority/editör portu hâlâ bu stash'tedir;
kurulu compatibility patch eski atama/metni korur, tam editör portu değildir.

Bu dosya iş ve ev ortamındaki ajanlar için ortak başlangıç ve ilerleme kaydıdır.
Git üzerinden taşınır; ajanlar arasında kendiliğinden canlı senkronizasyon sağlamaz.

## Her oturumda oku ve doğrula

1. Bu dosyayı oku; `git status --short`, branch ve son commitleri kontrol et.
2. Kullanıcı uzak değişiklikleri çekmeni istediyse önce fetch et; yerel değişiklikleri
   koruyarak birleştir. Kirli çalışma ağacını reset/clean ile silme, force push yapma.
3. Aşağıdaki durumu kodla karşılaştır. Daha yeni kullanıcı talimatı ve doğrulanmış
   kod, eski hafıza notundan önceliklidir. Belirsiz bir işi tamamlanmış sayma.
4. Anlamlı ilerlemeden sonra bu dosyanın ilgili bölümünü güncelle. Değişiklik,
   gerekçe, test sonucu, canlı doğrulama sınırı ve sonraki adımı açık yaz.
5. Push açıkça istendiğinde kaynak, test, doküman ve bu dosyayı birlikte gönder.
   Önceki push iznini sonraki bütün oturumlar için sürekli izin sayma.

İki ajan aynı dosyaları değiştirdiyse iki tarafın değişikliklerini inceleyerek
birleştir. Tarihi daha yeni olan not otomatik olarak doğru değildir. Tamamlanmış
işi yeniden yapmadan önce commit/diff ve test kanıtını kontrol et.

## Ürün ve kullanıcı kararları

- Amaç: WoW **Legion 7.3.5 build 26972** için kişiselleştirilebilir PvE keybind
  planlama, oyun dışı hız/doğruluk pratiği ve companion addon ile aktarım.
- Güncel karar: planlama addon içine taşınıyor; **Flutter web** eksik özellikler tamamlanana kadar korunuyor. Arayüz **İngilizce**, iletişim Türkçe.
  Masaüstü istemci kaldırıldı. Lokal deneme; kullanıcı istemeden public yayın yok.
- TR Q ve EN Q; standart/iki yan tuşlu mouse. WASD sabit değil: S/backpedal dahil
  tüm hareket tuşları düzenlenebilir. Boşa çıkan hareket tuşları öneride kullanılabilir.
- Öncelik Normal → Shift → Alt → Ctrl; ergonomik harfler Shift+sayılardan önce.
  Nadir hazırlık spelleri kolay tuşları doldurmamalı; talent/pet/sacrifice bağlamı önemli.
- Kilitli atamalar ve dışlanan fiziksel tuşlar korunmalı. Talent değişimi tüm
  düzeni sıfırlamamalı. Reset açık bir kullanıcı işlemi.
- Tek oyun giriş komutu `/rb`. Eski aliaslar uyumluluk için kalabilir.
- İçe aktarma metni; named Raid/M+ setleri talent/macro/binding içerir. Gear değişimi yok.
- Mage Portal/Teleport tek tek 42 giriş yerine iki toplu native flyout; tracking
  aksiyonları otomatik öneriye geri eklenmemeli.
- 3 Aralık güncel karar: **36 Legion spec için WA paketleri** hazırlandı; hiçbir spec
  popülerliğe göre atlanmadı. Paket kapsamı özel mekaniklerin tamamlandığı anlamına
  gelmez. Canlı kabul bekliyor; CI ertelendi. Kullanıcı Git gönderimini ve ardından ayrıntılı incelemeyi istedi.
- Arka planda çalışma tercihi varsayılan olarak korunur. 4 Aralık'ta kullanıcı
  Learning UI / eksik kısayol etiketleri için açık istemcide denemeye açıkça izin
  verdi; bu dar kapsamda oyun öne getirildi ve menü kullanıldı.
- Bu canlı kontrolde Learning UI önizlemesi ardından ikinci tıklamayla düzen
  uygulandı; ElvUI butonlarında Q/E/R/F/G/S ve Shift kısayolları görüldü.
  Etiket kutusu zaten açıktı. 0.21.4 ile önizleme sonrası düğme Apply adını alır;
  uygulama/hata/menü değişimi/kapatma sonrası Learning UI adına döner.

## Önceki sürümlerin uygulama ve test geçmişi

## 0.59.3 — Boss sayaçları ve Dungeon Advice

Git gönderimi öncesi 0.59.3 için 35 test betiği geçti. Harici schema86
verisi gerektiren test hariç. ZIP içeriği kaynak dosyalarla eşleşti.

TimerTools.lua sayaçları ikon ve yazılarla birlikte %10 büyüttü (231×22).
GroupTools.lua taşıma alanı 231×95. Kayıtlı ölçek ve konum korunur.
test_boss_mods.py boyut ve dört satır kontrolü ile test_group_tools.py
simülasyonları geçti. ZIP güncellendi. Kurulu dosya hash'leri eşleşti.
Yedek build/before-timer-size-20261217-173141. Canlı görünüm bekliyor.

Kart 220×42. DungeonStops.lua renkli başlık, 2 birim çerçeve, yeşil kare,
sarı çift çizgi, mavi kalkan ve kırmızı ok kullanır. Ok yön tavsiyesi vermez.
Öncelikli plaka çizgisi 3 birim ve sabit. test_boss_mods.py beş örnekte
şekil geçişlerini ve renk eşleşmesini kontrol eder.

DungeonStops.lua tüm speclerde önceliğe ve bitiş zamanına göre tek kişisel
öneri seçiyor. Diğer cast'ler isim plakalarında işaretleniyor. Canlı öneri
için birim gerekiyor. Yalnız kritik öneriler sesli. CC/stun aynı NPC türünde
başarı kaydı ister. Savunma 214003, 248133, 248184 ve mobun oyuncuyu
hedeflemesiyle sınırlı. Bu hedef gerçek cast hedefinden farklı olabilir.
LearningGuide.lua etkin tuşu okur. GroupTools.lua kart alanı 220×42.
TimerTools.lua /rb test 20 saniye, beş örnek ve temsili tuşlar gösterir.
README, USER_GUIDE, STATUS, TOC ve ZIP güncel. test_group_tools.py 36 spec
katalog örneği, eşzamanlı cast, plaka, bağışıklık ve kesilme kontrolü içerir.
test_learning_guide.py ve test_boss_mods.py kısayol ve demo akışını sınar.
0.59.1'de 35 Python betiği geçti (harici schema86 hariç). 0.59.2'de
DungeonStops.lua kart ve plaka renkleri yumuşatıldı. Başlık kontrastı
6.09–7.32 aralığında hesaplandı. test_boss_mods.py renk sınırı ve
test_group_tools.py Lua simülasyonları geçti. ZIP yeniden üretildi.
Yerel Legion dosya hash'leri eşleşti. Yedek build/before-muted-advice-20261217-172946.
Canlı zindan, plaka konumu ve beceri menzilleri doğrulanmadı.
Kullanıcı Empowered Life Tap'in /reload ile savaş dışında düzeldiğini bildirdi.

## 0.58.1 — ElvUI Auras ve kişisel buff takibi

Warlock kaydında karaktere özel ElvUI Auras kapalıydı. LearningGuide.lua
özel listeyi kaldırdı. Rebound profilinde ElvUI Auras açılır ve Blizzard
kopyası gizlenir. ReboundGuideState.elvAuraBackup önceki ayarları saklar,
profil çıkışında geri yükler. Savaşta değişiklik ertelenir. ElvUI gerekirse
PRIVATE_RL gösterir. SavedVariables dosyaları elle düzenlenmedi.
tools/test_player_auras.py kurulu ElvUI başlatıcısını sahte WoW API'leriyle
çalıştırdı. Tek başlatma, profil değişimi ve savaş ertelemesi doğrulandı.
AuraDefinitions,
Auras, build_auras.py ve kapsam raporunda hedef gerektirmeyen bakım buff'ları
savaş dışında da açık. Destro/Affliction Life Tap, Blood Bone Shield ve
Enhancement Flametongue v14 yeniden import ister. Diğerleri v13.
35 test betiği geçti (test_player_auras, test_auras, test_aura_catalog dahil).
Harici schema86 testi hariç. Canlı kabul bekliyor. TOC, ZIP ve kılavuzlar
güncel. Kurulu dosyalar hash ile eşleşti. Yedek build/before-native-elv-auras-20261217-164301.

## 0.57.0 — WeakAuras v13

Yerel v12 Havoc kaydında çok hedefli tetikleyici sıfır eşleşmede de görünür
kalabiliyordu. AuraTemplates artık pozitif eşleşme ister. Havoc gerçek CD'yi
45 saniye filtresinden bağımsız okur. 36 spec için içe aktarımda konumlar
bir kez hesaplanır. Gizlenen ikonun yeri boş kalır. AuraDefinitions, üretici,
TOC, ZIP, kılavuzlar ve testler güncellendi. V12 kullanıcıları ilgili grubu
alt göstergeleriyle yedekleyip kaldırmalı ve yeniden aktarmalı.

34 betik geçti. Yerel WA 2.16.3 eşleşme ve seçim koduyla sentetik olaylarda
eski hata ve yeni etki → CD → gizli geçişi sınandı. 868 konum sabit.
Schema86 testi harici kaynak eksikliğinden çalışmadı. Canlı hedef değişimi,
erken ölüm ve Wreak Havoc kontrolü bekliyor. Legion dosyaları hash ile
doğrulandı. Yedek build/before-fixed-auras-20261217-163142.

## 0.56.0 — WeakAuras v12

AuraDefinitions, AuraTemplates, Auras ve build_auras.py güncellendi. 36 spec
1021 ham tanımdan 153 eşleşmeyi tek ikonda birleştirip 868 gösterge kurar.
WA ilk aktif tetikleyicisi önce etkiyi, sonra kalan CD'yi seçer. Havoc,
Dark Pact, Unending Resolve ve Soul Harvest aynı kuralda. Pet stack ve charge
metinleri ayrı köşelerde. Kanal çubukları ve eksik bakım uyarıları bağımsız.
Eski gruplar kullanıcı tarafından ilgili spec için silinip yeniden aktarılmalı.
TOC, ZIP ve kılavuzlar güncel. 34 test betiği geçti, harici schema86 testi
hariç. Kurulu WA 2.16.3 seçici kodu sentetik durumlarla sınandı. Canlı oyunda
erken ölüm, hedef değişimi ve etkiden CD'ye geçiş kontrolü bekliyor. Legion
kurulumu hash ile doğrulandı. Yedek build/before-unified-auras-20261217-162222.

## 0.55.1 — Havoc ve Warlock beşinci talent sırası

AuraTemplates / AuraDefinitions ve build_auras.py ile Hunter dışı v10
paketlerde showOnCooldown savaş bitince yükten düşmez. Havoc aktif göstergesinde
NPC adı kalktı. Hunter v13 hazır ikonları değişmedi. Eski WA grubu otomatik
yazılmaz. Kullanıcı yalnız ilgili grubu çocuklarıyla silip tekrar import etmeli.
ActionSlots / LearningGuide üç Warlock spec'inde RB_T…R5 için Demon Skin pasif
tooltip'i ekler. Etkin düzende yalnız tam eşleşen eski makro savaş dışında
yerinde güncellenir. Burning Rush ve Dark Pact aynı makronun aktif dalları.
34 betik geçti. test_action_slots, test_aura_catalog ve test_auras güncel.
Yerel WA 2.16.3 kodu taklit verilerle çalıştı, schema86 kaynağı yok.
Canlı sunucu ve pasif tooltip henüz doğrulanmadı. TOC, ZIP ve kılavuzlar güncel.
Legion dosyaları kaynakla eşleşti. Yedek build/before-havoc-20261217-161029.

## 0.55.0 — Ortak ElvUI çerçeve düzeni

GroupTools.lua içinde G:Style yönetilen görünümün tek kaynağı. LearningGuide.lua
yalnız grup araçları kapalıyken eski sabit konumları kullanıyor. Rebound profilinde
1920 × 1080 mantıksal alan referanslı ölçek, ortak font ve sağlık dokusu, %90
grup opaklığı, menzil solukluğu kapalı, grup boyuna göre görünürlük kullanılır.
Eski sürümde moved işareti olmayan grup konumları geçişte değişebilir.
Yeni elle taşıma, boyut ve opaklık değişiklikleri lokaldir. Global UI ölçeği
ve diğer profiller değiştirilmez. TOC, ZIP, README, STATUS ve kılavuz güncellendi.
test_group_tools.py iki başlangıç profili, 900/1080/1200/1440 yükseklikleri,
özel ayar ve geri dönüşü sınar. Gerçek parti ve raid titremesi canlı doğrulanmadı.
34 test betiği geçti. Harici schema86 kaynağı gereken test_auras_modern hariç.
Legion kurulumunda dosya hash'leri eşleşti. Yedek build/before-shared-frames-20261217-154556.

## 0.54.0 — Parti sayaçları ve ElvUI

Başlangıçta main ve origin/main 9444af5, kurulu Bridge kaynakla aynıydı.
GroupTools.lua artık kendi seçili talentlerini ve kullanım haklarını, diğer
oyuncuların hazır inspect verisini ve görülen cast'leri kullanır. İnceleme
başlatmaz. AMS ve Dark Pact dahil 11 ID eklendi. Gecikmeli interrupt/dispel
sonucu aktif sayacı uzatmaz. Grup can dokusuna periyodik alfa yazımı ve sabit
ikonları gizleyip tekrar konumlandırma kaldırıldı. Threat için HEALTHBORDER.
TOC, ZIP, README, STATUS ve Türkçe kılavuz güncel. Kurulu Legion dosyaları
hash ile eşleşti. Yedek build/before-party-cd-20261217-153330.

tools/test_group_tools.py dahil 34 test betiği geçti. Schema86 kaynağı
olmadığından test_auras_modern çalıştırılmadı. tools/audit_group_cooldowns.py
ile SimC 735-02 build 25901 temel sürelerinin 92/94'ü eşleşti. 119910 ve
171140 için sonuç yok. Sunucu değişiklikleri ve CD azaltmaları doğrulanmadı.
Canlı parti ve raid titremesi, talent geçişi ve AMS kontrolü bekliyor.

## 0.53.0 — Doğrudan Utility yerleştirme ve ana sıra

NativeWorkspace.lua, PlannerUI.lua ve LearningGuide.lua ile /rb → Mounts / Utility
seçili boş ve tuşsuz düğmeye hemen yazar. Eylem veya düğme önce seçilebilir.
Review/Apply kaldırıldı. Done kapatır. Yalnız Rebound'un yerleştirdiği ve
değişmemiş eylem taşınır veya sağ tıkla bardan kaldırılır. Ana kısayollar ve
diğer taslaklar korunur. Eski plan düzenleyicisi taslak olarak kaldı.
Standart Rebound kompakt satırları Bar 1 en üstte olacak şekilde sıralanır.
TOC, ZIP, README, STATUS, USER_GUIDE, test_dialog_layout.py ve test_native_workspace.py güncel.
34 test geçti (harici modern WA hariç). Lua mock'larında iki seçim sırası,
taşıma, temizleme, koruma ve hata geri alma geçti. ZIP ve kurulum doğrulandı.
Yedek build/before-direct-utility-20261215-150705. 0.53.0 gönderimi öncesi
34 betik yeniden geçti ve ZIP içindeki 31 dosya kaynakla birebir eşleşti.
Canlı kabul için /reload ardından Utility seçimlerinde Bar 6'yı kontrol et.

## 0.51.0 — Player, Target ve Pet

GroupTools.lua içindeki /rb move paneli Player ve Target için bağımsız
sürükleme, ölçü, opaklık ve reset sunar. Hedef yoksa örnek çerçeve çıkar.
LearningGuide.lua açık sıfırlamada /rb move ile işaretlenmiş konumları
korur. Diğer manuel konumlar için eski sıfırlama davranışı sürer.
Varsayılan Pet isim/can/kaynak yazısı 10, Player ve Target 12 birimdir.
TOC, ZIP, README, STATUS, USER_GUIDE, test_group_tools.py ve
test_learning_guide.py güncel. 34 test betiği geçti (modern WA hariç).
Kurulu Legion dosyaları ve ZIP kaynakla eşleşti. Yedek
build/before-player-target-20261215-144024. Bu değişiklikler 0.53.0 paketinde.
Canlı kabul bekliyor. /reload ve /rb move ile hedef yokken taşıma,
hedef seçildiğinde opaklık ve pet yazılarını kontrol et.

## 0.50.0 — Grup çerçevesi ölçüleri ve opaklık

GroupTools.lua içinde /rb move → Party, Raid veya Raid 40 seçilince Width,
Height, Opacity (%20–100) açılır. Reset yalnız bu üç alanı seçilen grup
için sıfırlar. ElvUI Rebound profili grup ölçülerini ve opaklığı paylaşır.
Üst çerçevenin opaklığı kullanılır. 0.55.0 ile menzil solukluğu kapatıldı.
LearningGuide.lua tekrar uygulamada ölçüleri korur. TOC, ZIP, README, STATUS,
USER_GUIDE ve test_group_tools.py güncellendi. Yerelde 34 betik geçti
(harici modern WA hariç). Lua mock testleri boyut, opaklık, profil değişimi,
savaş ve grup sıfırlamayı kapsar. ZIP ve Legion dosyaları kaynakla eşleşti.
Yedek build/before-frame-size-20261215-141621. Canlı kabul bekliyor.
/reload ardından gerçek grupta boyut, sabit opaklık ve kayıt kontrolü yap.

## 0.49.0 — ElvUI grup konumları

GroupTools.lua /rb move içindeki Party, Raid ve Raid 40 önizlemelerine
sürükleme ekler. Bırakınca ElvUI SaveMoverPosition ile aktif Rebound
profiline kaydeder. Konum profil ortak, CD ve debuff boyutları spec bazlı.
LearningGuide.lua mevcut grup konumlarını tekrar uygulamada korur.
TOC, ZIP, README, STATUS, USER_GUIDE ve iki ilgili test güncellendi.
34 betik geçti (modern WA hariç). test_group_tools.py ve test_learning_guide.py
ölçek, takip, savaş iptali, profil ayrımı ve tekrar uygulamayı mock ile sınadı.
Legion dosyaları doğrulandı. Yedek build/before-elv-group-move-20261215-140642.
Canlı kabul bekliyor. /reload ve /rb move ile çift yönlü konumu kontrol et.

## 0.48.1 — Modüler görünüm

15 Aralık 13:54 FrameXML.log kaydında 0.48.0 Layout.lua yüklenemedi.
ReboundLayout artık GroupTools.lua içinde, TOC ayrı dosya istemiyor.
ReboundBridge.lua /rb move yükleme hatalarını bildirir. TimerTools.lua
ve DungeonStops.lua aynı konumu demo ve canlı uyarılarda kullanır.
Boss mods → Move / Size, sürükleme, tekerlek, boyut ve modül sıfırlama.
İki uyarı bölgesi taşınır. GroupTools.lua parti/raid CD ve debuff ikonlarını
çerçeveye bağlı tutar. Altı öğenin boyut ve aç/kapat bilgileri karakterde
ReboundLayoutDB içinde spec bazında. Savaşta editör kapanır.
README, STATUS, USER_GUIDE, ZIP, test_group_tools.py, test_boss_mods.py güncel.
34 betik geçti (harici modern WA hariç), ZIP ve kurulu dosyalar kaynakla aynı.
Kurulu TOC dosyaları Lua 5.1 derleme ve /rb move mock testinden geçti.
Yedek build/before-layout-fix-20261215-135555. Canlı kabul yapılmadı.
/reload sonrası /rb move, /rb test pt,
raid40 ve spec değişiminden sonra gerçek ElvUI görünümü kontrol bekliyor.

## 0.47.0 — Kompakt parti ve raid

GroupTools.lua ve LearningGuide.lua standart parti konumunu merkeze yaklaştırır.
Mouseover alanı açık kalır. Solda 22 px CD ikonları, çubuğa en yakın kesme,
sağda debuff'lar var. Özel konumlar korunur. Raid40 dört sütunda onar kişi.
Raid ortak sayaçları solda, özel konumda yer yetmezse sağda.
TOC, ZIP, README, STATUS ve USER_GUIDE güncellendi. test_group_tools.py ve
test_learning_guide.py dahil 34 betik geçti. Harici modern WA testi hariç.
Legion'a kuruldu, dosya hash'leri eşleşti. Yedek build/before-compact-group-20261215-134039.
Canlı kabul yapılmadı. 0.46.0'dan /reload ile geçip /rb test pt ve
/rb test raid40 görünümünü, gerçek grupta mouseover'ı kontrol et.

## 0.46.0 — Grup önizlemeleri

ReboundBridge.lua, GroupTools.lua ve TimerTools.lua ile /rb test pt (party),
raid, raid40 ve Boss mods ekranında 5/20/40 kişi örneği eklendi. /rb test
tek başına eski uyarı demosu. Açıkken aynı komut veya /rb test kapatır.
20 saniye veya savaş başlangıcında örnekler temizlenir. ElvUI HeaderConfig
korumalı birimleri değiştirdiği için kullanılmadı. Rebound kendi temsili
çerçevelerini üretir ve gerçek CD çizim kodunu kullanır. Özel dizilim ve
canlı görsel sonuç doğrulanmadı. TOC, test_group_tools.py, README, durum,
kılavuz ve ZIP güncel. 34 Python test dosyası geçti (schema86 dış fixture
hariç, Lua mock). Host hash eşleşti. Yedek build/before-group-preview-20261215-133114.
0.45.0'dan /reload yeterli. Oyunu öne getirme.

## 0.45.0 — Oyuncu ve hedef çerçeveleri

GroupTools.lua ElvUI 2D portre alanını sınıf ikonu veya NPC seviyesi için
opak iç bölme olarak kullanır. Model görünmez. 170×34, bölme 32, standart
14 punto ad/yüzde 12. Can renklerine parlaklıkla artan koyu katman, güç
çubuğuna %18. Raid, parti, sayaç ve aksiyon yerleşimi değişmedi.
TOC, ZIP, test_group_tools.py, README, STATUS ve kılavuz güncellendi.
34 Python test dosyası geçti (schema86 dış fixture hariç, Lua mock).
Host hash eşleşti. Yedek build/before-inset-20261215-132411. /reload yeterli.
Oyunu öne getirme. Gerçek ElvUI katman sırası, metin ve renkler canlı
doğrulanmadı. Özellikle oyuncu/NPC geçişinde ikon alanını kontrol et.

## 0.44.0 — Kompakt PvE

PvP görsel referansındaki boş merkez ve küçük çubuklar PvE'ye uyarlandı.
TimerTools 210×20 sabit x+206, DungeonStops 264×36 y+94 ve süre çizgisi.
0.43 sıra davranışı korunur. GroupTools standart çerçeveler 170×38, kaynak
6, ikon 28. LearningGuide ve NativeWorkspace alt workspace barlarını 29 px,
2 px aralık, 32 px satır adımına taşır. Eski varsayılanlarla eşleşmeyen
mover'lar ve Utility değişmez. TOC, README, STATUS, kılavuz, ZIP ve üç test
güncellendi. 34 Python test dosyası geçti (schema86 dış fixture hariç, Lua
mock). Kurulu dosyalar hash eşleşti. Yedek build/before-compact-pve-20261215-121956.
0.43.0'dan /reload yeterli. Aktif oyunu öne getirme. Gerçek görünüm, uzun
büyü adları ve PvE grup yerleşimi canlı doğrulanmadı.

## 0.43.0 — Önceki HUD

0.42.0 portre ve sabit satır kararı değişti. GroupTools oyuncu ve oyuncu
hedeflerinde dış kenarda 30 px sınıf ikonu gösterir, NPC'de gizler.
TimerTools ve DungeonStops sabit başlangıç noktaları kayıtlı DBM genel
ve özel uyarılarına göre merkez +260 ve +75. Kısa ekranda sayaç bloğu
raid alanı üstüne sabitlenir. Boşluklar kapanır, yeni girişler alta eklenir.
DBM ayarlarına yazılmadı. TOC, ZIP, README, kılavuz ve durum güncellendi.
34 Python dosyası geçti (schema86 harici fixture hariç), son profil geçişi
düzeltmesi ardından test_group_tools tekrar geçti. test_boss_mods 720–1080
yüksekliklerini ve sıra değişimini Lua mock ile kontrol etti. Canlı görünüm
doğrulanmadı. Host hash eşleşti. Yedek build/before-class-icons-20261215-120939.
0.42.0'dan /reload yeterli. Oyunu öne getirme.

## 0.42.0 — Önceki görünüm

Kullanıcı sabit konum istiyor. Boş alan arama yok. TimerTools üst orta
16 px aşağıda dört sabit sıra, DungeonStops 144 px aşağıda iki sabit kart.
Diğer uyarı kaybolunca sıra korunur. GroupTools ve LearningGuide Rebound
profilinde oyuncu/target 204×56, dış kenarlarda 54 px 3D portre, kısa ad ve
can yüzdesi, 10 px güç. Sınıf kaynağının WA görünürlük kararı korunur.
Raid satırları 32 px, dar ekran parti CD sütunları sıklaştırıldı. TOC, ZIP,
README, durum ve kılavuz güncellendi. 34 Python testi geçti (schema86 dış
fixture hariç), son sabit kart değişikliği sonrası grup ve boss Lua mock
testleri tekrar geçti. Host hash eşleşti. Yedek build/before-portraits-20261215-115902.
0.41.0'dan /reload yeterli. Oyunu öne getirme. Canlı görünüm doğrulanmadı.
Özel yerleşimler üst ortayı kapatabilir. Gerçek raid içinde kontrol bekliyor.

## 0.41.0 — Kişisel sesler ve HUD önizlemesi

ReboundBridge.lua /rb test komutunu görsel ve sesli denemeye,
eski Destruction sonuçlarını /rb test results komutuna yönlendirir. TimerTools,
DungeonStops ve TOC değişti. Boss mods → Test bars aynı HUD üzerinde çalışır.
Cue*.ogg dört İngilizce yerel Zira sesi ve üretilmiş sayaç tonu içerir.
SFX kanalı, karaktere özel Sound on/off. test_boss_mods.py demo ve kesilmeyi
doğrular. 34 Python dosyası geçti (schema86 dış fixture hariç, Lua 5.1 mock).
Sesler FFmpeg ile çözüldü ve dinlendi. ZIP, README, STATUS, kılavuz güncel.
Host hash eşleşti, build/before-cues-20261215-114827 yedeği alındı.
Tam restart önerilir. Canlı yerleşim ve ses kontrol edilmedi. Oyunu öne getirme.

## 0.40.0 — Otomatik takip

Kullanıcı oyun içinde seçim veya import yapmadan kişisel uyarılar istiyor.
ServerData.lua ve karaktere özel ReboundObservations eklendi. MDT Legion
267 NPC kimliği, realm/instance/difficulty ayrımı, 7 gün geçerlilik, 3–5 tutarlı
örnekte medyan. GroupTools ve DungeonStops tüm party zorluklarında solo dahil
iki cast/channel gösterir. CC kararı NPC ve beceri bazında. İki farklı GUID'de
bağışıklık öneriyi bastırır, başarılı uygulama geri açar. BossMods ve TimerTools
bağımsız Il'gynoth başlangıç tahminleri, boss birimi cast gözlemleri, otomatik
kayıt ekranı ve isteğe bağlı DBM karşılaştırması sunar. TOC, ZIP, README, durum,
kılavuz ve iki Lua test dosyası güncellendi. DBM ve WA kapatılmadı. Tam boss
mekanikleri ve sesler taşınmadı. Channel için erişilebilir unit gerekli.
34 Python dosyası geçti (schema86 dış fixture hariç, Lua 5.1 mock).
Host hash eşleşti, yedek build/before-auto-20261215-114321. Tam restart gerekli.
Oyunu öne getirme. Canlı deneme yok. Sonraki adım gerçek zindan cast/CC
gözlemleri ve Il'gynoth zaman verilerini doğrulamak.

## 0.39.0 — Boss mods ve süre denetimi

BossMods.lua kurulu DBM-Core TimerStart/Update/Stop olaylarını okur. ENCOUNTER
sırasında CLEU eşleştirme ve Il'gynoth 1873 özel aşama, ilk cast ve emote
kuralları var. TimerTools.lua barları ve raporu, DungeonStops.lua M+ örneğini
sağlar. NativeWorkspace, ReboundBridge, TOC, README, kılavuz, STATUS ve ZIP
güncellendi. /rb → Boss mods → Test bars 10 saniye. DBM dosyaları ve sesleri
değişmedi. ReboundTimerDB karakter başına 250 eşleşme ve ayrı kişisel süreler
tutar. Diğer bosslarda genel Fight aşaması.
test_boss_mods.py dahil 34 Python dosyası geçti (schema86 harici fixture hariç).
30 → 25 yalnızca Lua 5.1 testidir. Canlı hatalı sayaç bilinmiyor. Il'gynoth
ölçümleriyle doğrula. Host dosyaları hash eşleşti, yedek build/before-boss-mods-20261215-113319.
Tam yeniden başlatma gerekli. Canlı arayüz ve raid doğrulanmadı. Oyunu öne getirme.

## 0.38.0 — yalnızca kişisel M+ uyarıları

DungeonStops.lua, GroupTools.lua, TOC, test_group_tools.py, README, durum,
kılavuz ve ZIP güncellendi. Kullanıcı tüm öneri ve duyuruları sadece kendi
ekranında istiyor. Parti/raid veya addon mesajı yok. Legion DBM/LittleWigs
35 öncelikli cast ve 4 konum uyarısı, MDT b49fde222f boss hariç tutma listesi.
MDT kurulumu gerekmez. Kendi kick/stun, gözlenen grup CD tahmini ve koşullu
Leg Sweep önerisi. Sadece SPELL_INTERRUPT veya izlenen hedefte stun aura
olayına yerel duyuru. Bağışıklık hedef GUID'si için o koşuda hatırlanır.
33 Python test dosyası geçti (schema86 dış fixture hariç), Lua 5.1 mock.
Host kurulumu hash eşleşti. Yedek build/before-stops-20261215-112446.
Yeni Lua nedeniyle tam yeniden başlatma gerekir. Oyunu öne getirme.
Canlı M+ doğrulaması yok. Sunucu cast kimlikleri, HUD konumu, stun bağışıklığı
ve ek zindan mekanikleri canlı grupta kontrol edilecek.

## 0.37.1 — grup araçları

Hunter kaydı 0.37.0'ın grup stilini aldığını gösterdi. Solo çerçeveler bu
sürümde değişmemişti. 0.37.1 GroupTools ve NativeWorkspace ile oyuncu ve
hedef 180×44 varsayılanından 204×40'a geçer, castbar genişliği eşleşir.
Oyuncu, hedef, odak, pet ve hedefin hedefi için renk ve saydamlık uygulandı.
Group tools solo ekranda etiketli örnek parti gösterir. Gerçek rapora karışmaz.
test_group_tools, native_workspace, learning_guide, theme, dialog_layout,
native_workflows mock geçti. ZIP ve host güncellendi, hashler eşleşti.
Yedek build/before-solo-frames-20261214-173302. Canlı görüntü doğrulanmadı.

GroupTools.lua, TOC, NativeWorkspace, ReboundBridge menüsü, test_group_tools.py,
README, STATUS, kılavuz ve ZIP güncellendi. ElvUI Rebound profilinde otomatik
sınıf rengi, %87 can ve %72 arka plan çarpanı, rol bazlı debuff/HoT, threat,
range, heal prediction. ElvUI'ın yerel aura listelerini kullanır. Diğer
profillerde görsel değişiklik yok. /rb → Group tools kapatma ve rapor ekranı.
ExRT erişimi burada. Combat log olaylarından parti CD, pet, raid özeti,
istemci 20484 charge ve oyuncu lust engeli. Başka oyuncularda ~ tahmini, ?
bilinmiyor. Aktif inspect veya grup mesajı yok. Karakter bazlı ReboundGroupRun
ve ReboundLastGroupRun. Süreler ve spell kapsamı sunucuda doğrulanacak.

33 Python test dosyası geçti (schema86 dış fixture hariç). Lua 5.1 grup
mock testleri rol/sıra/savaş erteleme, sayaçlar, rapor ve geri almayı sınadı.
Kurulu kaynak hashleri eşleşti. Yedek build/before-group-tools-20261214-172516.
Yeni TOC/Lua nedeniyle tam restart gerekli. Oyunu öne getirme. Canlı 5'li grup,
raid/raid40 konumu, pet ve spec geçişi ve M+ bitiş raporu bekliyor.

## 0.36.4 — Hunter WA ve ElvUI

BM schema26 kayıtlarında v9 grup ve 22 çocuk var. Kısa CD filtresi Kill
Command ve Dire Beast'i eliyordu. Focus'un görünmeme nedeni canlı doğrulanmadı.
Kullanıcı oyunu öne getirmememizi istedi. Hunter v13 şablonları için yalnız
ilgili Rebound grubu yedeklenip /wa üzerinden yeniden import edilmeli.
build_auras.py, AuraDefinitions, AuraTemplates, aura-coverage güncellendi.
Focus yalnız Power kullanır. Üç Hunter spec'inde takip edilen CD'ler savaşta
hazır ve beklerken görünür. 45 saniye filtresi Hunter'dan kaldırıldı. aura_rules.py
ve üretici SimC 735-02 build 25901 spell 217200 effect 2 ile pet buff'ını ekler.
Hak ve stack metinleri kurulu WA koduyla mock ortamında sınandı. BM 23 takip.
Auras.lua menüsünde canlı durum ve savaşın
1,5. saniyesinde alınan son örnek var (ReboundPlannerDB.auraCombat).
LearningGuide ElvUI classbar için WA görünürlüğünü de denetler.
test_aura_catalog, test_aura_review, test_aura_layout, test_auras,
test_learning_guide, test_native_workspace, test_binding_labels, test_ui_policy
geçti. 36 spec / 1021 tracker, kurulu WA 2.16.3 kaynaklarıyla mock, canlı değil.
0.36.4 ZIP üretildi, host hashleri kaynakla aynı. Yedek
build/before-hunter-v11-20261214-120731. Kişisel WA verileri değiştirilmedi.

## 0.36.2 — kısayolları sıfırla veya yalnız eksikleri ekle

Hunter yedeğinde ACTIONBUTTON3 slotunda Bestial Wrath (19574) var. Eski
Rebound profilinde ana bar araç durumları dışında gizli ve Bar 2 ile çakışıyordu.
NativeWorkspace girişte ve kayıt geri yüklemede bu eski visibility kuralını
tanıyıp ana barı gösteriyor, eski merkez sıralarını ayırıyor. LearningGuide
aynı gizleme kuralını tekrar yazmıyor. Tuşlar ve paging değişmiyor. Hunter
regresyonu dahil aşağıdaki altı mock test dosyası ile test_binding_labels geçti.
0.36.2 öncesi yedek build/before-bar-fix-20261214-104931.
Canlı görüntü ve 3 tuşu /reload sonrası doğrulanmalı, tekrar reset gerekmiyor.

0.36.0 sayı satırını da temizliyordu. Start fresh artık düz 1–0, - ve =
atamalarını korur, boş olanları ACTIONBUTTON1–12'ye bağlar. Shift+1 gibi
kombinasyonlar sıfırlanabilir. Yalnız sayı onarımında eski Undo kaydı korunur.
Mock testleri yeniden geçti, kurulum hashleri eşleşti. Önceki 0.36.0 yedeği
build/before-number-fix-20261214-104513. Canlı tuşlara müdahale edilmedi.

NativeWorkspace ve LearningGuide içinde Start fresh → Apply reset, 1–6 bar
kısayolları ile barlarda karşılığı bulunan doğrudan spell/item/macro tuşlarını
temizler. Mevcut düğmeler yerinde kalır, boşalan alan eksikler için kullanılır.
Hesap/karakter kapsamı ve tuş listesi önizlenir. Undo reset son sıfırlama
öncesi tam düzeni geri getirir, manuel kayıt ayrıdır. Bind on bars ile yeniden ata.
ReboundBridge ikonları, TOC, ZIP, README, STATUS ve kılavuz güncellendi.
test_native_workspace genişletildi. Bu test ve test_action_slots, test_bridge,
test_learning_guide, test_loadouts, test_native_workflows geçti (mock).
36 spec, 195 tier, geri alma, kayıt hatası ve eski önizleme denetlendi.
Host yedeği build/before-fresh-20261214-102444. Kurulu dosyaların hashleri
kaynakla aynı. Canlı /reload, Apply ve Undo doğrulaması bekliyor.

`/rb → Add missing → Apply additions`. Mevcut dolu slot, key, kişisel macro,
tekrar yerleştirilmiş spell ve bar konumu korunur. Tuş bağlı boş buton da
oyuncuya ayrılmıştır. Yeni eylem uygun bölümdeki tuşsuz boş slota girer; yer
kalmazsa yazmadan durur. Gizli/yanlış yerdeki mevcut eylem otomatik taşınmaz.

Talent spelleri gerekirse aynı slotta koşullu RB_T makrosuna dönüşür. Aktif
seçeneği bulunan tier'lar pasif seçimde bile ayrılır; seçim değişince slot/key
aynı kalır. Kişisel makrolar değiştirilmez. Tüm 36 spec aynı yolu kullanır.
Trinket1/2: /use 13 ve /use 14 combat bölümünde. Item değişimi makroyu bozmaz;
pasif trinket için kullanım etkisi yoktur. Belt6/Cloak15 şablonları Utility
menüsünde. Trinket burst şablonu iki slotu sırayla dener; shared cooldown ikinci
kullanımı engelleyebilir. İsteğe bağlı /cast burst spell satırını oyuncu ekler.

Bu sürümün koruma davranışı mock testlerle doğrulandı; canlı Apply henüz yapılmadı.
Önceki sürümün yeniden sıralama açıklamaları güncel davranış değildir.

- NativeWorkspace aday/eksik ayrımı ve minimal presentation; LearningGuide additive
  transaction full profile rewrite/clear/binding/F8 yolunu kullanmaz. Rollback var.
- 32 Python test dosyası geçti (schema86 dış fixture testi hariç). Yeni regression:
  36 spec/195 tier, key/slot/profile eşitliği, reserved boşluk, duplicate/personal
  macro, stale preview, rollback, no-op repeat ve save/restore. Canlı test değildir.
- NativeWorkspace, LearningGuide, PlannerUI burst şablonu, ReboundBridge ikonları,
  TOC, test ve dokümanlar değişti. Önceki 33 eylemlik canlı sonuç 0.34.3'e aittir.


### 0.34.3 — kontrol merkezi, ortak talent slotları ve canlı kapsam (11 Aralık)

- Güncel kullanıcı kararı: `/rb` ana ekranındaki numaralı klavye kaldırıldı.
  Place actions → Apply placement → gerçek ElvUI /kb → Save layout korunuyor;
  ana alan Coverage, WeakAuras ve kurulu ExRT/Details/DBM erişimine ayrıldı.
- Kullanıcı bu tur oyunu öne getirip denetlemeye açık izin verdi. Host karakterde
  (Destruction) yerleşim uygulandı; ilk raporda Auto Attack, Honorable Medallion,
  RBM_23161 binek makrosu eksikti. Create Healthstone yanlış bölümdeydi;
  Create Soulwell (29893) hazırlık rolüne eklendi (önce yanlış sınıflanıyordu).
- Spellbook flyout'ları eskiden kapsam dışında kalıyordu. CollectFlyouts ayrı,
  öğrenilmiş/current-spec taraması: tek native menü yerleştirir, portal/demon
  seçeneklerini dağıtmaz, eski spell export şemasını değiştirmez. Canlı karakterde
  bu tarama Summon Demon eksikliğini buldu; ikinci Apply ile yerleştirildi.
- Son canlı rapor: **33 eylem; missing=0, hidden=0, misplaced=0, unknown=0**.
  18 eylem tuşsuz ama görünür/tıklanabilir; yeni tuş uydurulmadı. Bu sonuç mevcut
  karakter ve combat dışı ekran içindir; 36 spec canlı kabulü anlamına gelmez.
- WorkspaceRows aynı talent tier'ındaki exact generated macro/spell kopyalarını
  bir slotta toplar, mevcut bütün tuşları korur. Legacy draft bindings ortak
  koşullu makroyu engellemez. Özel makro metinleri birleştirilmez/değiştirilmez.
- Testler: 32 Python dosyası geçti (schema86 dış fixture isteyen modern test hariç).
  Son flyout/UI düzeltmelerinden sonra ilgili Spellbook/NativeWorkspace testleri
  tekrar geçti; 195 talent tier / 36 spec, 758 combat rolü mock denetimi var.
- Canlı UI'da önizleme üstüne çıkan araç düğmeleri frame-level ile düzeltildi.
  Legion SlashCmdList proxy'si pairs ile taranamıyor: araçların bilinen handler
  adlarına doğrudan erişim eklendi, proxy regresyon testi geçti. Son reload sonrası
  **Details Options ve DBM arayüzleri yeni düğmelerden canlı açıldı/kapatıldı**.
- ExRT 3910 diskte kurulu fakat bu karakterde disabled. Menü bunu belirtir;
  otomatik etkinleştirme veya raid'e rapor gönderimi yapılmaz. Ayrı geliştirme
  önerisi: isteğe bağlı pull hazırlığı + wipe sonrası kişisel olay özeti.
- Kaynak/ZIP/host 0.34.3. Eski host addon build/addon-backups altında yedekli.
  Push yapılmadı; mevcut talep canlı kontrol ve iyileştirme. Önceki kişisel dosyalar
  (.vscode ve VMware helper'ları) commit dışı kalmalı.


### 0.34.2 — bar rolü ve görünürlük kapsamı (11 Aralık)

- Incinerate/benzeri savaş eylemi eski Bar6/draft Utility kaydında bulunduğunda
  `add` içindeki utility=true doğru sınıflandırmayı eziyordu. Konumdan role çıkarımı
  kaldırıldı; spell/generated macro kimliği ve katalog rolü öncelikli. GetMacroSpell
  ile katalogda tanınan kişisel makronun rolü de okunur; makro metni değiştirilmez.
- Katalog dışı her spell artık Utility sayılmaz. Meslek taraması `profession`
  işaretini verir (önce General'de görülen aynı spell de işaretlenir). Tanınmayan
  diğer player eylemleri combat support; bilinen hazırlık/mountlar yanlarda kalır.
  Merkezde rol, ardından kullanım önceliği ve isim sırası kullanılır.
- NativeWorkspaceCoverage: aktif/seçili talent eylemleri ve hazırlanmış Utility
  için tüm native slotlar, gerçek bindings ve ElvUI visible count/IsShown/alpha/
  action page okunur. Missing, hidden, misplaced, visibility unknown ve unbound
  ayrı raporlanır. API görünürlüğü yoksa görünür olduğu varsayılmaz.
- /rb Coverage otomatik yenilenir; Apply sonrası ve açıkken 1sn kontrol, olaylar
  .15sn birleştirilir. Tuşsuz ama görünür eylem missing sayılmaz. Bar5 yan taşma
  metadata'sı backup/restore ile korunur.
- Testte 36 spec / 758 katalog combat eylemi, Incinerate eski Bar6+draft kaydı,
  generated macro, bilinmeyen racial, profession duplicate ve kayıp/gizli/alpha0/
  yanlış page/unverified/unbound ayrımı doğrulandı. 32 Python betiği geçti; harici
  schema86 fixture testi hariç. 0.34.2 ZIP ve host addon yedek/hash doğrulamasıyla
  güncellendi. /reload sonrası Place actions → Apply placement gerekir. Canlı oyun
  kontrolü yapılmadı; mevcut karakterde eksik yok iddiası yok. Push yapılmadı.

### 0.34.1 — Place actions yarım ekran / önizleme düzeltmesi (11 Aralık)

- Kullanıcı Place actions sonrası ekranın takılı kaldığını bildirdi. Testte gerçek
  bir hata yeniden üretildi: boş native slota bağlı tuşun resolve sonucu kind=nil;
  Refresh caption bunu string'e birleştirirken hata veriyordu. Boş slot artık açık
  Empty action slot olarak gösterilir; eksik ID'de texture çağrılmaz.
- Önizleme ve canlı binding listesi EditBox yerine input almayan Frame/FontString;
  metin üstten sabitlenir, yükseklik ölçülür. Apply/Close/menu kontrolleri metnin
  üst frame seviyesindedir. Uzun önizleme klavye odağı/click capture oluşturmaz.
- Hatalar tam metin paneli + chat'te görünür; stale review temizlenir, Cancel/retry
  mümkün. Olaylar .15sn birleştirilir, bar işlemi sırasında yenileme ertelenir.
- Regresyon: boş tuş (önce kırmızı/sonra yeşil), readonly panel, uzun hata gösterimi,
  50-event tek refresh, busy sırasında defer, Apply frame seviyesi ve tekrar preview.
- 32 Python test betiği geçti; harici schema86 fixture testi hariç. ZIP ve host
  addon 0.34.1 yedek + hash doğrulamasıyla güncellendi. /reload yeterli; push yok.
- Canlı hata doğrulanmadı. Sky ile yalnız arka plan screenshot istendi; oyun yerine
  örtüşen tarayıcı görüntüsü döndü. Hiç aktivasyon veya input yapılmadı. BugGrabber
  disk kaydı eski olduğundan bu denemeye ait delil sayılmadı.

### 0.34.0 — gerçek ElvUI /kb, önce bar yerleşimi (11 Aralık)

- Kullanıcı 0.33 yakalama yaklaşımını istemedi. `/rb` artık NativeWorkspace.lua
  üzerinden yerleştir/önizle/uygula → ElvUI ActionBars:ActivateBindMode akışını açar.
  Ana klavye salt okunur; gerçek GetBinding / GetBindingAction ve action slotlarını
  okur, UPDATE_BINDINGS/ACTIONBAR_SLOT_CHANGED sonrası yenilenir. Eski özel capture
  ana girişte kullanılmaz; önceki editor yalnız Utility hazırlığı/uyumlulukta kalır.
- Tüm aktif player spellbook + mevcut seçili talentler, hazırlanmış macro/mount
  Utility ve mevcut kişisel bar eylemleri birlikte yerleşir. Normal eylemler merkez,
  Utility/meslek yan barlar. Koleksiyondaki tüm mountlar otomatik kopyalanmaz;
  tercih edilen mount makroları ve zaten yerleşik mountlar alınır. Belt şablonu var.
- 48 combat + 12 Utility veya 36 combat + 24 Utility taşması; kapasite aşımı açık
  hata, sessiz eksiltme yok. Main Bar1 sadece araç/override; pet/stance ayrı.
- Gerçek eski tuşlar aynı eylemi izler; hiçbir yeni tuş üretilmez. Yerleştirme
  önizleme imzasıyla korunur, 72 slot/key/profile yedeği ve hata rollback'i kullanır.
  Generated item macro identity tekrar yerleştirmede kopyalanmaz.
- Save layout / Restore saved: spec + binding-set snapshot, tuşsuz eylemler dahil;
  talent/gear değiştirmez. Restore onaylı ve rollback'li; başarısız rollback recovery'de.
- NativeWorkspace/Guide/TOC/UI, yeni test_native_workspace.py ve dokümanlar değişti.
  Yeni Lua dosyası nedeniyle tam client restart gerekir. Oyun kontrolü yapılmadı;
  mock testleri canlı kabul sayma. 32 Python betiği geçti; schema86 harici fixture
  testi hariç. 0.34.0 ZIP ve host addon yedek/hash doğrulamasıyla güncellendi;
  VM güncellenmedi. Bu tur push istenmedi.

### 0.33.0 — tek Bind keys modu (11 Aralık)

- Kullanıcı karmaşık atama akışı yerine /kb benzeri kullanım istedi. ElvUI /kb
  komutu çağrılmıyor; aynı hover+key davranışı draft üzerinde tek klavye sahibiyle
  uygulanıyor. Gerçek oyun atamaları halen ortak Preview → Apply'de yapılır.
- Compact ve tam editörde Bind keys / Done binding; ikon, spell listesi ve hareket
  eylemi hover hedefi. Delete temizler, Esc bitirir; mouse3/4/5 ve wheel destekli.
  Arama/metin odağı modu bitirir. Tuş başına OnKeyDown kaldırıldı; eski seçimin
  sonraki spell tıklamasını yanlış tuşa göndermesi engellendi.
- Rebind kilitsiz eski eylemi atomik değiştirir; kilit, hareket ve kapalı tuşlar
  korunur. Utility ayrı kalır; boş ortak tuşlar compact'ta da etiketlidir.
- 31 Python regresyon betiği geçti (mock); schema86 harici fixture testi hariç.
  Oyun ön plana alınmadı; canlı etkileşim/görsel kabul henüz yapılmadı.
- Değişen dosyalar: Planner.lua, PlannerUI.lua, ReboundBridge.lua (ikon), TOC,
  test_bind_mode.py, test_planner_ui.py, kullanıcı kılavuzu, README ve paket.
  0.33.0 ZIP üretildi; host addon dört değişen dosyası yedeklenip hash ile
  doğrulandı. /reload gerekir; VM güncellenmedi. Bu tur Git push istenmedi;
  değişiklikler yerel bırakılır.

### 0.32.0 — tüm spec Generate denetimi (10 Aralık)

- `Planner.lua`: seçili aktif talentler ortak kuraldan önerilir; tanım veya geçici
  spell adı eksikliği onları sessizce listeden düşürmez. Pasif ve başka seçili
  talentin değiştirdiği eylem filtrelenir. Apply doğrulamaları korunur.
- Eski `included=false`, önerilen normal becerileri de susturmaz; yeni bilinçli
  `explicitExcluded` korunur. Toparlanan eski kayıtlar Preview'de bildirilir.
  Opsiyonel hazırlık spelleri sırf eski false temizlendi diye önerilmez.
- Save/Load otomatik atamayı artık yanlışlıkla manual yapmaz. Metadata içindeki
  gerçek manual atama ve açık dışlama korunur; metadata'sız import elle kabul edilir.
- `test_talent_generation.py`: 36 spec × 2 mod × 21 talent seçimi = 1512 senaryo,
  792 aktif grant kontrolü; normal önerilerin legacy false sonrası kapsamı da kontrol.
  Diğer satırlarda ilk seçim kullanılır; tüm olası talent kombinasyonları değildir.
- 99 Flutter testi geçti. 30 bağımsız Python test betiği geçti; schema86 dış kaynak
  gerektiren test bu makinede fixture olmadığı için çalıştırılamadı. Bunlar mock/
  otomatik doğrulama; canlı oyun kabulü değil. Oyun öne getirilmedi.
- 0.32.0 ZIP yeniden üretildi; host addon değişen dosyaları yedeklenip hash ile
  doğrulandı. Oyunda yüklenmesi için /reload gerekir; VM kopyası güncellenmedi.
- Kişisel `.vscode/`, VM erişim yardımcıları, SavedVariables ve yedekler commit dışı.
  Ayrıntı: `docs/GENERATION_AUDIT.tr.md`. Eski notlardaki genel included=false koruma
  davranışının yerine artık açık dışlama kökeni kullanılır.

### 0.31.2 — seçili aktif talent ve boş hotkey (10 Aralık)

- Energizing Elixir (115288) katalogda raid/dungeon priority40 olmasına rağmen
  Vukuf disk kaydında included=false idi. ShouldRecommend seçili aktif talent
  grant'ini eski excluded/eksik priority nedeniyle atlamaz; Generate eski false
  değerini true yapar. IsPassiveSpell filtresi var, Utility eylemi tekrarlanmaz.
- Yeni bilinçli sağ-tık dışlaması explicitExcluded ile kaydedilir/Save-Load taşınır;
  Generate bunu korur. Assign bu işareti kaldırır. Ortak UI Auto/Excluded ve eksik
  sayı hesabı aynı ShouldRecommend kullanır. Eski unknown exclusion kökeni sadece
  seçili aktif talent için temizlenir, normal spell dışlamaları korunur.
- RefreshEmptyHotkeys gerçek key bound boş native düğmede sadece b.HotKey metnini
  gösterir; ikinci overlay yoktur. Event + .25sn kozmetik yenileme, native Rebound
  profili dışında işlem yok. Atanmamış tuş adı uydurulmaz.
- Generate safety testine Elixir eski false, Utility, explicitExclude ve 36
  katalogdaki selected grant kapsamı eklendi; key_columns native HotKey testi
  eklendi. İkisi de action_slots/planner zinciriyle geçti (mock, canlı kabul yok).
  Host + ZIP 0.31.2; /reload > Generate > Preview > Apply. Push yapılmadı.

### 0.31.1 — işlevsiz sütunlar ve çift etiket (10 Aralık)

- Kullanıcı screenshot'ında Alt-E boş ama ayrılmış olduğu için etiketliydi;
  etiketsiz siyah sütunlar 12 sütun grid'inden kalan işlevsiz pozisyonlardı.
  LearningGuide KeyColumns etkin Bar2–5 için action veya gerçek aktif key içeren
  sütunların birleşimini kullanır; bütün katmanlar aynı sütun listesiyle daralır.
  Görünüm değişir, action slot/key mapping değişmez. Bir katmanda boş hücre,
  başka katmanda aynı sütun kullanılıyorsa hizalama için yerini korur ama
  işlevsiz hücrenin kendisi görünmez/tıklanmaz. Utility/ek bar etkilenmez.
- Native bars için custom empty-label overlay kaldırıldı; kurulu ElvUI LAB
  UpdateHotkeys zaten boş slotun gerçek kısayolunu gösteriyor. Çift yazı giderildi.
- ACTIONBAR_SLOT_CHANGED/UPDATE_BINDINGS ve ElvUI PositionAndSizeBar sonrası
  yerleşim güncellenir; combat sırasında bekletilir, regen sonrası uygulanır.
  Restore önce görünürlük/mouse değerlerini geri alır, ElvUI profil restore'u
  kendi koordinatlarını yeniden üretir.
- test_key_columns.py: boş sütun kaldırma, çapraz katman hizası, Alt-E boş
  bağlı slotu koruma, eylem eklenince geri getirme, no-rebind ve combat deferral
  geçti; action_slots zinciri de geçti. Lua mock, canlı görsel kabul değil.
  Host + ZIP 0.31.1; /reload yeterli, Git push yok.

### 0.31.0 — Generate yanlış basma riski ve ikon kapsamı (10 Aralık)

- Addon Generate geneldir, WW/Leg Sweep özel tuş istisnası yok. Base cooldown
  >=120 sn eylemler korunacak grupta; istemci bilgisi yoksa Cooldown veya yüksek
  öncelik sayılı Talent rolü fallback'tir. Kontrol/interrupt ve sık/reaktif
  eylemlerle aynı fiziksel tuşun modifier varyantı ve aynı katmanda Q-klavye
  komşuluğu cezalandırılır. Önce daha düşük risk, sonra Normal/Shift/Alt/Ctrl,
  sonra eski ergonomik maliyet sıralanır. Bu güvenlik amacıyla katman atlayabilir.
- Base cooldown sınıflaması Generate başına eylem başına bir kere hesaplanır;
  her aday karşılaştırmasında client API çağrılmaz. Bu bir ergonomi sezgisidir,
  yanlış basmayı garantiyle önleme veya kişisel el ölçümü değildir.
- Assign manuel key metadata'sı tutar, Generate manuel/kilitli atamayı korur;
  Clear manuel işaretini siler. Talent paylaşımında manuel bilgi aktarılır,
  Save/Load metadata ile taşınır. Önceki sürümden kaynağı belirsiz unlocked
  atamalarda manuel/otomatik ayrımı geriye dönük tahmin edilmez.
- Yer kısıtı veya manuel atama riski bırakırsa generateSafetyWarnings ortak
  Preview'da KEY SAFETY olarak görünür; spell sessizce atamasız bırakılmaz.
- Menü ikonları kategori eşlemeleri + idempotent fallback ile genişletildi;
  20px ölçü/metin ayrımı korunur. Boş spell/key düğmelerine ikon eklenmez.
- test_generate_safety.py: manuel seçim, komşu/modifier riski, kapasite,
  36 katalogda deterministik/çakışmasız sonuç kontrolleri geçti. Dialog layout,
  theme, learning panel regresyonları mock'tur; canlı Generate/görsel kabul yok.
  Web öneri motoru bu değişiklikte değiştirilmedi. Host + ZIP 0.31.0; push yok.

### 0.30.1 — pencere izolasyonu ve ölçü düzeni (10 Aralık)

- Kullanıcı screenshot'ında Utility/Binek listesi aynı anda görünüyordu. Planner
  dialog helper artık UIParent altında bağımsız, opak ekran açar; opener'ı gizler.
  Suspend flag ile Utility > mounts > role üç seviyede yalnız aktif ekran görünür;
  kapatma opener'ı geri getirir. Macro, Utility, Save/Save-as aynı geçişi kullanır.
- Compact üst toolbar 4 eşit 118x32 düğme, 118x28 katman seçiciler; minimum genişlik
  528. Utility başlığı/ikonları, Unassigned özeti, feedback ve footer ayrı düşey
  alanlardır. 12 Utility öğesiyle artık uyarı satırı ikonların üstüne yazılmaz.
  Hem yükseklik hem genişlik ekrana göre ölçeklenir.
- Utility/mount/macro/Save menülerinde 32px eylem düğmeleri, düzenli 8px aralıklar;
  menü ikonları 20px ve ayrılmış metin alanı. Uzun düğme yazıları sınırlanır;
  Utility slot isimleri kısaltılır. Macro gövdesi scroll viewport içindedir.
- test_dialog_layout.py: event-aware Show/Hide mock, üç seviyeli geri dönüş,
  12 Utility doluyken düğme sınırı/örtüşme kontrolleri geçti. Gerçek Lua frame
  koordinatlarından build/ui-previews mock görselleri üretildi ve incelendi;
  bunlar canlı oyun screenshot'ı değildir. theme, learning_panel,
  plan_completeness ve mount_utility bağlı regresyonları geçti.
- Host + ZIP 0.30.1; oyun odağı, VM ve SavedVariables değişmedi. `/reload` ile
  görsel kabul bekleniyor. Git push yapılmadı.

### 0.30.0 — eksik eylemler, boş düğmeler ve canlı düzen kaydı (10 Aralık)

- Planner:Unassigned aktif katalog/spellbook eylemlerini tuş ve Utility ile
  karşılaştırır; seçili talent grant'leri öncelikli, explicit excluded olanlar
  etiketlidir. Compact/editörde sayı, ortak Preview'da isim listesi gösterilir.
  Pasifler listelenmez; karmaşık custom makrolar spell içeriyor diye tahmin
  edilmez, bunun dolaylı kapsama olabileceği review'da açıklanır.
- Native tuşlar düğmeye bağlıdır. ROLE görünümünde sabit sütunlar/grid korunur;
  etkin satırlardaki boş pozisyonlara yalnız boşta olan veya Rebound'un önceki
  boş-slot sahipliğindeki tuşlar ayrılır. Movement/excluded/diğer bağlı eylemler
  korunur. Ayrılan boş düğme kısayolu overlay gösterir; restore yeni tuşları da
  geri alır. Inactive katmanlar gösterilmez.
- Save > Save current game layout > yeni isim > Save snapshot: gerçek current
  binding eylemlerini, talentleri ve Bar6 Utility içeriğini kaydeder, taslağı
  değiştirmez. Unbound ana bar eylemi, desteklenmeyen action veya key varsa
  eksik kaydetmek yerine hata verir. Bu kayıt UI mover geometrisi/gear profili
  değildir; keys/actions/Utility setidir. Kişisel makro gövdeleri aynen korunur.
- Ana Preview/Apply/Save/Generate/Utility/Mounts/Macro/Edit keys düğmelerine
  oyun içi küçük ikonlar eklendi; metinler korunur.
- test_plan_completeness.py (new), action_slots, learning_panel, mount_utility,
  theme, bridge geçti. Lua mock; gerçek UI/giriş doğrulaması yapılmadı.
  Host + ZIP 0.30.0, VM/SavedVariables değişmedi. Kullanıcı /reload ardından
  Preview/Apply ile boş-slot düzenini deneyebilir; Git push yapılmadı.

### 0.29.0 — tek plan Apply ve tuş sırası (10 Aralık, güncel karar)

- Ayrı Learning UI Apply ekranı kaldırıldı. Planner Preview ve eski Learning UI
  girişleri aynı güncel draft üzerinden Loadouts review açar. Tuşlar, talentler,
  Utility binekleri ve özel makrolar tek Apply işlemine girer. Yeni planda Learning
  UI varsayılan açık; yalnız binding isteyenler review kutusunu kullanabilir
  (Utility varsa native bar gerekir). Makro hazırlama ve WA ayrı araçlardır.
- Ana planner'da Preview ve Save; Save menüsünde mevcut/farklı kaydet ve kayıtlı
  setler vardır. Set listesindeki doğrudan Apply yerine Preview ortak incelemeyi
  açar. Apply mevcut named-set kaydetme davranışını da sürdürür.
- Kullanıcının yeni görsel düzeltmesi: role grupları Normal 3'ü Shift-3'ten ayrı
  sıraya dağıtıyordu. Artık ROLE transport eski adı korusa da ana yerleşim
  Normal/Shift/Alt/Ctrl ve sabit fiziksel sütunlardır; satırlar aynı düğme boyutu.
  1/2/3 ve Shift-3 regresyonu eklendi. Talent paylaşımı korunur; Utility köşede,
  yalnız preparation Utility düğmeleri combat'ta gizlenir. Ek tuşlar köşede
  görünür kalır. Bu karar eski 0.28 görev bazlı bar bölünmesini geçersiz kılar.
- Mock testler: action_slots, learning_panel, mount_utility (UI Apply'den gerçek
  Lua yerleştirme akışı), simple_flow, bridge, theme geçti. Canlı oyun tıklaması
  veya görsel kabul yapılmadı. Host kurulumu + ZIP 0.29.0; VM değişmedi.

### 0.28.2 — metin girişi ve Utility görünürlüğü (10 Aralık)

- Planner klavye gözlemcileri metin odağı sırasında kapanır. ReboundUI:Input
  focus hook'u capture düğmelerini de durdurur; OnKeyDown hook'u yalnız tuş
  ışığı/Pressed bilgisini gösterir, metin düzenleme tuşlarını değiştirmez.
  Hover capture ayrıca metin odağı/capture durumu denetler ve giriş yayılımını açar.
- Host Vukuf son SavedVariables kaydında draft ve uygulanmış Utility boştu;
  canlı bellek okunmadı. Compact artık boş Utility'yi açıkça gösterir.
  Dolu Bar 6 yeniden Apply edildiğinde eski mouseover/global fade/hide/button
  count ayarları temizlenir. Mount/preparation için yalnız ilgili düğmeler
  combat sırasında gizlenir; combat rez gibi diğer Utility öğeleri kalır.
- test_action_slots.py, test_theme.py, test_mount_utility.py ve
  test_learning_panel.py geçti (Lua mock; canlı klavye/görsel kabul değil).
  ZIP/host kurulumu 0.28.2; `/reload` sonrası kullanıcı denemesi bekleniyor.
  VM, SavedVariables ve oyun odağı değiştirilmedi.

### 0.28.1 — Learning UI Apply tıklama düzeltmesi (10 Aralık)

- Kullanıcı ekran görüntüsünde geçerli önizleme ve etkin Apply gösterdi ancak
  tıklama çalışmıyordu. Yeni Learning UI alt düğmelerinde, eski import alt
  düğmelerindeki Legion multiline editbox üstüne çıkma koruması eksikti.
  Apply/Back/Refresh artık iki editörün frame level değerinden yukarıda.
- Learning ekranı diğer doğrudan panel kontrollerini (Import/Sets dahil) gizler;
  çıkışta önceki görünürlüklerini geri getirir. Apply doğrudan incelenen planı
  uygular; tekrar tıklama yeni önizleme veya ikinci uygulama üretmez.
- `tools/test_learning_panel.py` yeni mock regresyonu, `test_action_slots.py`,
  `test_theme.py` ve `git diff --check` geçti. Gerçek oyun tıklaması denenmedi;
  screenshot + kod bulgusu ve mock test sonucu canlı kabul sayılmaz.
- ZIP yenilendi; host Legion addon klasörüne yalnız Bridge.lua/TOC yedeklenerek
  kuruldu ve hash eşitliği doğrulandı. `/reload` sonrası kullanıcı denemesi bekliyor.
  VM güncellenmedi, oyun odağı değiştirilmedi, SavedVariables değiştirilmedi.

### Web, profil ve aktarım

- Tek çalışma alanı; klavye üzerinde sürükle-bırak, tuş menüsü ve hover tuş yakalama.
- Tarayıcıda spec/mod taslakları, JSON indir/yükle, kilitler, hariç tuşlar, reset.
- 36 spec için curated spell/talent katalogları; bu, bütün spec mekaniklerinin
  derinlemesine doğrulandığı anlamına gelmez.
- Custom macro, mouseover rez ve item/mount/equipment şablonları var.
- `/rb → Character spells` aktif oyuncu/genel/meslek kitabı ve mevcut pet girdilerini
  dışa verir. Web'de Review → Add optional; mevcut tuşlar/kilitler bozulmaz.
- Eklenen aksiyonlar varsayılan otomatik öneriye girmez. Oyuncu spelleri tuşa veya
  Bar 6'ya yerleşebilir; pet girdileri `RBPet...` cast makrosudur, key-only.
- Güncel export'ta bulunmayan eski karakter aksiyonları uyarıyla gösterilir;
  Remove yalnız seçileni temizler ve kilitliyse reddeder. Değiştirilmiş pet makroları
  korunur; aynı ad/farklı gövde üzerine yazılmaz. Metin değişince eski review iptal olur.

### Yerleşim sürekliliği — 0.17.0

- `Keyboard settings → Fixed ElvUI positions`: ana barlar 12 sütun ve sabit satır
  yüksekliği kullanır. Boş satır gizlidir ama yeri ayrılır. Compact eski davranıştır.
- Normal Bar 2, Shift Bar 3, Alt Bar 4, Ctrl Bar 5. Ana sütun sırası:
  `1 2 3 4 5 Q E R T F G S`. **S her ilgili satırda 12. düğmedir.**
- Bar 1 ek tuşlara ayrılır: aktif eşleşmeler korunur fakat kapasiteye göre
  yerleştirilir; kaldırıp ekleme sonrası mutlak koordinat garantisi yoktur.
- Bar 6 bağımsız click-only yardımcı bar; kullanıcı konumu korunur. F8 onu gizlemez.
- `Shared role keys across classes`: interrupt Shift+R/Mouse4, defansif
  Shift+F/Mouse5, hareket yeteneği Shift+V, Healthstone Shift+E, combat rez Shift+Q.
  Rol tercihleri Generate sırasında öncelikle denenir; kilit, mevcut korunmuş
  binding, hareket ve hariç tuşlar önceliklidir. Bir rolde çok spell varsa öneri
  önceliği belirleyicidir. Bu bir rotasyon öneri motoru değildir.
- İki tercih yeni profillerde açık; eski JSON'da alan yoksa kapalı yüklenir.
  Ayarı açmak tek başına mevcut bindingleri yeniden yazmaz.
- Yeni export **REBOUND_SET:4:70305** ve `LAYOUT:FIXED|COMPACT` içerir;
  **Bridge 0.17.0 gerekir**. Addon eski V1–V3 setleri de okur. Binding payloadları
  V1–V5 ayrı protokoldür; bu sürüm numaralarını karıştırma.

## Son doğrulama ve sınırları

- 2 Aralık 2026 tarihinde 0.17.0 kaynak için **89 Flutter testi geçti**, `flutter analyze` temiz;
  `flutter build web --no-web-resources-cdn --no-wasm-dry-run` başarılı.
- `test_bridge.py`, `test_binding_labels.py`, `test_loadouts.py`, `test_spellbook.py`
  geçti. Loadout paketi native/recovery testlerini de çalıştırır.
- Yeni Lua testi: V4 fixed/compact, boş satır aralığı, 12 sütun ve önceki sete
  dönünce sabit koordinatların geri gelmesi. Bunlar **mock** testlerdir.
- 1 Aralık canlı Destruction kontrolü: F8 dışarıda gizle/göster ve Bar 6 açık kalması;
  Create Healthstone, F Life Tap, Shift+E Healthstone kullanımı; MDung yeniden apply
  ve **aynı** sete restore gözlendi. Farklı talentli set geçişi kanıtlanmadı.
- 2 Aralık yeni özellikler için canlı oyun girdisi verilmedi. Kullanıcının oyunu
  yeniden başlatmış olması, yeni özelliğin başarıyla çalıştığının kanıtı değildir.
- Yerel log/build/backuplar Git'te yoktur; ev ortamında bunların bulunduğunu varsayma.

## Sıradaki işler

1. Kullanıcı oyunu kontrol etmeye izin verdiğinde 0.17.0 ile native sabit/compact
   yerleşim, boş satırlar, S/Shift+S, başka spec'te aynı konum ve geri dönüşü dene.
2. Farklı talentli M+ → Raid → M+, spec A → B → A, hesap/karakter binding-set
   izolasyonu, restart/restore, combat sırasında F8 kuyruğu ve hata sonrası toparlanma.
3. Gerçek mouseover Soulstone/Raise Ally, pet/sacrifice/service, Mage flyout,
   mount/potion/equipment ve fiziksel TR Q/mouse kontrolleri. Uygun karakter/koşul gerekir.
4. Character spells gerçek-client round trip: racial, profession, current pet;
   kaybolan aksiyon ve farklı karakterde eski export davranışı.
5. Katalogdaki belirsiz replacement adayları: Affliction Shadow Bolt 232670;
   Assassination Sinister Strike 1752 / Eviscerate 196819; Discipline Flash Heal
   2061; Arcane Invisibility 66. Gerçek spec kitabı doğrulanmadan otomatik ekleme yapma.
6. WA 0.21.0: 36 paketin canlı import/iptal/reload ve görsel kabulü; healer group
   sayımı, tank kaynakları, talent/spec geçişi. `docs/WEAKAURAS_ALL_SPECS.tr.md`
   spec bazlı özel mekanik eksiklerini listeler. Genel otomatik update/merge yok.

### WeakAuras için kayıtlı beklenti

Sadece cooldown ikonları değil, spec mekaniklerini takip eden paketler isteniyor.
Örnek WW Monk: Hit Combo seçiliyse gerçek buff stack/süresi; combo sistemine dahil
son başarılı saldırı; aynı saldırıyı tekrarlama uyarısı. Tuşa basılması cast başarısı
sayılmaz. Başarısız cast, channel, pet/auto attack, talent/spec değişimi ve reset
kuralları Legion'da doğrulanmalı. “Son spell'i tekrarlama” ile “sırada şu spell'i
kullan” rotasyon önerisi ayrı kapsamlardır. 36 paketin temel kaynak/proc/aura/CD seçimi ve 756 talent envanteri var;
bütün özel mekaniklerin derin incelemesi/canlı kabulü tamamlanmadı.
Yerel WA hedefi önceki incelemede 2.16.3; ev ortamında sürümü yeniden doğrula.
Mevcut kişisel WA gruplarının üzerine yazma. Ayrıntı: `docs/WEAKAURAS_PLAN.tr.md`.

## Dosya haritası ve çalışma ortamı

| Alan | Dosyalar |
| --- | --- |
| Model/öneri/profil/export | `lib/model.dart`, `lib/recommendation_rules.dart` |
| Web arayüz | `lib/main.dart`, `lib/binding_editor.dart`, `lib/elvui_bar_editor.dart` |
| Karakter aksiyonları | `lib/character_spells.dart`, `lib/character_spell_panel.dart`, `addon/ReboundBridge/Spellbook.lua` |
| Import/menü | `addon/ReboundBridge/ReboundBridge.lua` |
| Native slot/restore/F8 | `addon/ReboundBridge/LearningGuide.lua` |
| Named set/talent/backup | `addon/ReboundBridge/Loadouts.lua` |
| Testler | `test/`, `tools/test_*.py` |
| Güncel kapsam/kılavuz | `docs/FEATURE_SET.md`, `docs/USER_GUIDE.tr.md`, `docs/ROADMAP.md` |
| Güncel durum / doküman dizini | `docs/STATUS.md`, `docs/README.md` |
| Tarihsel gözlem / kabul kontrolü | `docs/LOCAL_TRIAL.tr.md` / `docs/client-verification.md` |

Bu makinedeki repo `C:\Repositories\rebound`, Flutter `C:\sdk\flutter\bin`,
oyun `C:\Repositories\Tauri\Legion`. **Ev makinesinde yolları keşfet; varsayma.**
Kurulu addon burada 0.21.1 ile eşitlendi; önceki dosya yedeği
`backups/before-0.21.1-5d83876b/ReboundBridge`. 0.18.0 zaten yüklenmişse /reload
yeterli; ilk 0.17→0.18 geçişi yeni dosyalar nedeniyle tam restart ister.
Tarayıcı profilini, oyun SavedVariables dosyalarını, hesap/karakter özel verilerini,
referans addon arşivlerini ve `.vscode/` kişisel ayarlarını commit etme.

Doğrulama komutları (kurulu araç yollarını ortama uyarla):

```text
flutter analyze
flutter test --reporter expanded
python tools/test_bridge.py
python tools/test_binding_labels.py
python tools/test_loadouts.py
python tools/test_spellbook.py
python tools/test_auras.py
python tools/test_aura_catalog.py
python tools/build_auras.py --check
python tools/package_addon.py
flutter build web --no-web-resources-cdn --no-wasm-dry-run
```

Python test bağımlılıkları `tools/requirements-test.txt`; kurulu değilse README'deki
`build/test_deps` kurulumunu kullan. Addon kaynağı değiştiğinde indirilebilir
`assets/downloads/ReboundBridge.zip` yeniden üretilmeli; web build de güncellenmeli.
Yalnız paket hazırlamak public yayın değildir. Oyun kurulumunu güncellemeden önce
yerel yedek al; yeni dosya/TOC için tam istemci yeniden başlatması gerekebilir.

## Güncel WA devam noktası — 0.21.1

İlk WA teslimi `47af6c7` ile origin/main'e gönderildi. Kullanıcı ardından detaylı
inceleme istedi; hataları karakter karakter kendisinin bulmasını beklememek gerekir.
Bu tur 0.21.1 düzeltmeleri ve denetim raporu hazırlandı. Gerçek HEAD/gönderim için
`git log` ve remote karşılaştırmasını kullan; commit kimliğini tahmin etme.

- `AuraDefinitions.lua`: ilk Destruction(v3), WW(v2), Frost DK(v2) manifestleri
  korunur; 33 ek spec generated bölümde; Blood/Unholy v2, diğerleri v1. `tools/aura_rules.py` seçilmiş aura ID,
  talent alias, resource ve açık mekanik listeleri; `tools/build_auras.py` offline
  üretici. `tools/data/legion_aura_evidence.json` yerel WA template kaynak hash/line
  ve spell facts snapshot'ı. Kaynak executable kodu depoya kopyalanmadı.
- 36 spec / 985 tracker / 756 talent envanteri. Mevcut bütün emitted talent kapıları
  katalogla test edildi. `tracked` sadece native aura/CD bağının varlığıdır;
  `review-required` mekanik tamamlanmış sayılmaz. Snapshot/guardian süreleri,
  exact absorbs, gear/legendary/set ve rotasyon kararları açıkça listelenir.
- Healer group aura: `unit=group`, ownOnly, unitCount, showLowest, >0 group count;
  kendi aurası bulunan kişi sayısı/ilk expiry, raid frame veya heal prediction değil.
  Brew Stagger native Power99, Blood/Unholy altı rune, Voidform/Festering Wound/
  Bone Shield/Roll the Bones gibi temel proc/stack takipleri var.
- Yeni paketlerde CD yalnız gerçek cooldown sırasında (GCD hariç), native learned
  kontrolüyle; hazır spell listesi/rotasyon tavsiyesi değil. Sabit 8 sütunlu grid,
  kısaltılmış iki satır caption; talent/proc kaybolunca diğer ikonların yeri değişmez.
- WW tek custom TSU: kendi GUID + SPELL_CAST_SUCCESS whitelist; pet/tick/failed/
  utility sayılmaz. Reload/world/death/spec reset; combat bitişinde reset yok.
  ToD/FSK/channel eligibility sunucuda henüz doğrulanmadı. Hit Combo gerçek buff
  stacki ayrıca okunur. Diğer paketler native trigger kullanır.
- Import transport parent controlledChildren boş, çocuk parent alanı yok; gerçek
  WA import çocukları oluşturup bağlar (eski childData nil hatasını tekrar üretme).
  Tam kurulum korunur; yalnız doğrulanmış boş-parent hata kurtarması desteklenir.
  Tek-seferlik güncelleme düğmesi eklenmez. Yenilemede kullanıcı yalnız ilgili
  Rebound grubunu/çocuklarını silip yeniden import eder, gerekirse önce export alır.

Doğrulama: `test_aura_catalog`, `test_auras` (yerel WA kaynak yolu ile), bridge,
loadouts/native/recovery, binding labels, spellbook geçti. 36 grup gerçek yerel
Transmission coroutine kodu kullanılarak birlikte mock ortamda kuruldu; UID/ad
çakışması yok. Native Power/Stagger/Rune, solo-party-raid unit iteration ve custom
CLEU forwarding kodu mock client ile yürütüldü. Bunlar canlı kabul değildir.
Flutter kaynak değişmedi; web build geçti. ZIP, built web ZIP ve kurulu 13 addon
dosyası kaynakla eşleşti. Kurulum yedeği `backups/before-0.21.1-5d83876b/ReboundBridge`.
Oyun odağı/girdisi, SavedVariables ve kişisel auralar değiştirilmedi.

Sonraki adım: kullanıcı `/reload`, istediği spec'te `/rb → Auras → Open WA import`.
WW özel kod inceleme/izin adımı kullanıcıya ait. Canlı görsel ve özel mekanik
kabulünden önce bütün class'ları eksiksiz/canlı onaylı diye niteleme.
Ayrıntı: `docs/WEAKAURAS_ALL_SPECS.tr.md`, `docs/aura-coverage.json`,
`docs/WEAKAURAS_SPEC_AUDIT.tr.md`, `docs/WEAKAURAS_DESTRUCTION.tr.md`.

## Handoff kayıt kuralı

Bu dosyayı sonraki ajan güncellediğinde üstteki tarih/checkpoint'i ve etkilenen
bölümleri değiştir. “Çalışıyor” yerine hangi testin hangi ortamda geçtiğini yaz.
Yeni bir engel varsa sebebini ve kullanıcıdan gereken somut adımı belirt. Uzun
konuşma dökümü, gizli veri ve varsayımsal başarı ekleme. Commit kimliğini aynı
commitin içine tahmin ederek yazma; güncel teslimi `git log` ile bul.

## 0.21.1 son inceleme

`docs/WEAKAURAS_REVIEW.tr.md` 36 spec satırı ve test/kapsam ayrımını kaydeder.
306 talentte aura/CD bağı var; 450 review-required. Bu, 450 eksik aura veya
306 tamamlanmış mekanik demek değildir. Aktif takip/special-case kapsamı kapanmadı.

Düzeltmeler: bütün DK spell CD'lerine native use_matchedRune=true (Ignore Rune CD);
Destro/WW/Frost ikon grid'i kompakt8sütun, channel üstte, kaynak/rune yerleri korunur;
Auras UI expectedSpec saklar, spec değişirse Import çağrılmadan yeniden review ister.
Manifest sürümleri arttı, UID'ler korundu. Kullanıcı yalnız ilgili eski Rebound
grubunu silip yeniden import eder; tek-seferlik update düğmesi yok.

Yeni testler: native WA cache seçicisi/prototype ile rune açlığı eski hatası;
36 paketin etiket payıyla768yüksekliğe sığması; stale-spec import çağrısının olmaması.
Gerçek WA known helper, Shadowburn learned=true/known=false verisini kabul ediyor.
SubText offset alanları actual modify'da kontrol edildi ve doğru oldukları için
değiştirilmedi. Yeni kontroller mock/source-backed; canlı kabul yapılmadı.

0.21.1: aura/catalog, bridge, loadouts/native/recovery, labels, spellbook ve web build geçti.
Kaynak/ZIP/build ZIP/kurulu13dosya eşleşti; yedek `backups/before-0.21.1-5d83876b/ReboundBridge`.

## 4 Aralık — bütün spec'ler için ortak sade görünüm

Kullanıcının kalıcı tercihi: yalnız WW değil bütün aura tasarımında spell isimleri
ikon altında yazılmayacak. 36 spec ortak builder'da48x48kompaktgrid kullanır;
spell/rune isim etiketleri kaldırılır. Stack/süre/charge/grup sayımı ve gerekli
uyarılar korunur; WW son saldırı uyarısı ikon içinde. Channel barında spell adı
tekrarlanmaz, süre kalır. Kaynak türü ve hedef kimliği gibi anlamlı metin korunur.
Yeni paketler de aynı politikayı miras alır; WW'ye özel hideSpellLabels dalı yok.

Bütün manifestler v4, addon0.21.3. UID/adlar değişmedi; WA düzenleme listesindeki
isimler kalır, oyun üstü etiketler kalkar. Kullanıcı /reload sonrası yalnız kullandığı
eski Rebound grubunu çocuklarıyla silip /rb → Auras ile yeniden import eder.
Tek-seferlik güncelleme düğmesi veya kişisel auralara arka plan müdahalesi yok.

Kullanıcının import hatası sandığı metin custom Lua uyarısıydı; kendisi doğruladı.
Custom WW TSU korunur; yeni bir import crash doğrulanmış sayılmayacak.
Aura/catalog ve gerçek yerel WA kaynaklı mock kontrolleri ile web build geçti;
kaynak/ZIP/build ZIP ve kurulu13dosya eşleşti. Yedek:
`backups/before-0.21.3-7b5fd90e/ReboundBridge`. Yeni görünüm canlı kabul edilmedi.
Yeni değişiklikler commit/push edilmedi; önceki gönderilen HEAD c0b6477.

Lokal web http://127.0.0.1:8085 gizli Start-Process Python sunucusuyla çalıştırıldı,
HTTP200 önceki adımda doğrulandı. PID29064 yalnız oturum bilgisi; tekrar keşfet.
Loglar build/local-web.*.log. Oyun odağı/SavedVariables/kişisel ayarlar değişmedi.

## 0.21.4 — Learning UI onayı ve çerçeve yerleşimi

ReboundBridge.lua native review durumuyla Learning UI / Apply etiketini birlikte
sıfırlar. LearningGuide.lua party/raid/raid40 moverlarını solda bottom330'a,
player/target300 ve pet/targettarget270'e taşır; beş öğrenme satırının üstünde
alan bırakır. Mevcut mover yedeği restore/rollback için korunur. Her Learning UI
uygulaması bu konumları uygular; manuel konumlandırma sonrasında yapılabilir.
Bridge etiket yaşam döngüsü ve loadouts/native/recovery mock testleri geçti;
web build ve ZIP üretildi. Kurulu addon kaynakla hash eşleşti; yedek
`backups/before-0.21.4-ed64a3a5`. Yeni yerleşim canlı party/raid testinden geçmedi;
/reload ve /rb → Learning UI → Apply ile yüklenir. Git gönderimi yapılmadı.

## 4 Aralık — ortak öneri motorunda katman önceliği

lib/model.dart suggest: combat utility için doğrudan Shift'e geçen ayrı havuz
kaldırıldı. Otomatik combat aksiyonları priority sırasıyla Normal → Shift → Alt →
Ctrl havuzunu doldurur; sadece rotasyon için normal tuş ayırma yok. Açık shared-role
tercihleri ve mouse rolleri önceden ayrılmaya devam eder; manuel kilitler korunur.
Opsiyonel olarak dahil edilen aksiyonlar da AYNI havuzu kullanır; Alt/Ctrl'ye
atlama istisnası kaldırıldı. Priority yalnız yerleşme sırasını belirler. Talent değişikliği ve
profil yüklemesi mevcut düzeni yeniden dağıtmaz; yeni sıralama Generate ile alınır.
Bu WW özel düzeltmesi değildir; 36 spec ortak motoru kullanır. Bütün spec'lerde
ortak rol dışındaki otomatik modifier ataması varsa normal havuzun dolu olması,
WW 2/3/4 örneği, kilit ve excluded kontrolleri eklendi. Eski utility=Shift bekleyen
üç test yeni sözleşmeye uyarlandı. Flutter analyze ve lokal web build başarılı.

Sonuç: opsiyonel aksiyonlar dahil 36 spec / excluded / preserve senaryolarıyla
92 Flutter testi geçti. Oyun girdisi veya Git gönderimi yapılmadı.

## 4 Aralık — uçtan uca öneri denetimi

`docs/RECOMMENDATION_AUDIT.tr.md` güncel kuralları, istisnaları ve sınırları kaydeder.
Ek düzeltmeler: ortak rol hareketin fiziksel tuşunu atlamaz; replacement macro
spell/talent rolünü mouse atamalarında da kullanır; kilit macroya ve kaldırılınca
orijinal spelle geri taşınır. Yeni spec draft'ı sharedRoleKeys/fixedBarPositions
tercihlerini devralır. Rol önceliği ayar açıklamasında açıkça yazıyor.
95 Flutter testi geçti; 1512 talent/mouse senaryosu, determinism ve JSON round-trip
kontrol edildi; tüm talent kombinasyonları veya canlı rotasyon optimumu kanıtı değil.
Analyze temiz. Kullanıcı Generate ile yeni sıralamayı alır; kayıtlı atamalar
kendiliğinden taşınmadı. Git gönderimi/oyun girdisi yok.

## 4 Aralık — 0.21.4 yerleşimin canlı uygulanması

Kullanıcı hâlâ party/raid çakışmasını bildirdi. Açık istemcide /moveui ile Party
Frames'ın Shift barı üzerinde, Raid/Raid40 alanlarının da alt merkezde olduğu
görüldü. Diskte LearningGuide kaynak/kurulum hashleri aynıydı. /reload ardından
/rb ui → Apply uygulandı. Yeniden /moveui: Party, Raid, Raid40 mover alanları
solda (ekran x17–561/y605–781), öğrenme barları altta (x704–1217/y997–1084);
çakışmıyor. Move UI kilitlenip kapatıldı. Bu gerçek mover konumu doğrulamasıdır;
40 oyunculu raid/combat kabul testi değildir. Yeni kod değişikliği yapılmadı.

## 0.21.5 — castbar ve WA class resource paylaşımı

LearningGuide: player/target/focus castbarları kendi unit frame'lerine bağlanır;
player classbar fallback için28px boşluk, pet castbar pet altında. Eski merkez
mover koordinatları devralınmaz. Classbar detach kapalı; aktif spec'in Rebound
WA class-resource trackerları (chi/shard/holy power/combo/arcane/rune) mevcutsa
ElvUI classbar gizlenir. Yok/eksik/use_never ise eski enable ayarı geri döner.
2sn kontrol ve event güncellemesi combat dışında çalışır. Bu algılama kişisel
WA paketlerini veya keyfi custom load koşullarını tanımaz. Mana/energy barları
unitframe'den kaldırılmaz. Eski classbar ayarı capture/restore ve legacy backup
fallback ile korunur. Mock native/loadout/recovery/bridge kontrolleri geçti.
Kurulum yedeği before-0.21.5-c8c17296. Oyun görünümü incelendi fakat senaryo
ilerlediğinden reload/apply yapılmadı; yeni castbar geometrisi canlı doğrulanmadı.
Kullanıcı savaş dışında /reload → /rb ui → Apply yapmalı. Git gönderimi yok.

## 0.21.6 — tüm spec'lerde kompakt dinamik WA yerleşimi

36 paketin templateVersion değeri 5; group yerine dynamicgroup. Ortak customGrow
sunum Lua kodu görünür öğeleri toplar: altta 284px kaynak/channel barları, sonra
rune satırı, üstte 32px ikonlar / 4px boşluk / en fazla 8 sütun. Son satır ortalanır.
Ekran BOTTOM anchor y=280 UIpx, scale=1 bütün spec'lerde aynı. Gizlenen ikonların
sabit yuvaları artık boşluk bırakmaz; kaynaklar ikon görünürlüğüyle yer değiştirmez.
Dış spell isimleri yok; shard sayısı bar içinde, hedef kimliği ikon içinde.
AuraTemplates/Auras, v5 manifestler ve üretici güncellendi; kullanılmayan üretilmiş
sabit grid koordinatları kaldırıldı. README/kılavuz/all-spec kapsam notları güncel.
Tüm paketlerin import'u artık sunum amaçlı custom Lua içerir (WW mechanic trigger
ayrıca custom). Kullanıcı grupları otomatik değiştirilmez; güncellemek için ilgili
eski Rebound grubunu çocuklarıyla kaldırıp /rb → Auras üzerinden tekrar import eder.

Doğrulama: 36 spec / 985 tracker katalog, actual installed WA dynamicgroup grow
adapter ile dolu/seyrek/boş kümeler, çakışma ve 768px baseline sınırları geçti.
WA import coroutine, loadouts ve bridge testleri geçti. Bunlar kaynak destekli
mock testlerdir; yeni yerleşim canlı istemcide henüz kabul edilmedi. ZIP ve lokal
web build yenilendi. Kurulu addonun bütün dosyaları hash ile doğrulandı; yedek
backups/before-0.21.6-67fee21d. Oyuna girdi verilmedi; /reload ve eski ilgili WA
grubunu kaldırıp yeniden import etme kullanıcıda. Git gönderimi yapılmadı.

## 4 Aralık — Git teslimi ve iki spec kapsam değerlendirmesi

Kullanıcı mevcut değişikliklerin Git’e gönderilmesini istedi. 0.21.6 ortak WA
yerleşimi, önceki öneri motoru ve Learning UI düzeltmeleri birlikte teslim edilir.
Kişisel .vscode ayarları, profiller ve backups kapsam dışıdır. Destruction/Frost
tanımları koddan yeniden okundu: temel kaynak/proc/CD takibi var; Roaring Blaze,
Inexorable Assault/Winter is Coming, kesin absorb, gear/set katmanı ve canlı
kabul eksikleri sürüyor. Frost import açıklamasındaki eski no-custom-Lua iddiası
ortak sunum Lua koduna uygun düzeltildi. Bu değerlendirme yeni mekanik eklemez.

## 0.21.7 — 36 spec ortak görünürlük ve mekanik denetimi

Kullanıcı kapsamı bütün class/spec'ler olarak netleştirdi. Ortak şablonda mekanik
ikonları 32px/8 sütun, cooldown/item/service 24px/10 sütun ayrı üst satır; kaynaklar
ve rune sabit alt bölgededir. Tüm sıradan cooldownlar combat + showOnCooldown;
charge göstergeleri hazırken de görünür. Elle hazırlanmış paketlerin showAlways
CD istisnası kaldırıldı. Hiçbir aktif mekanik ekran kapasitesi uğruna kesilmez.
Generator: 21 kaynak-doğrulanmış aura ID için combat-only eksiklik bildirimi
(DoT/bleed, Flametongue, Bone Shield, Empowered Life Tap) eklendi. Talent ve
own-caster/yaşayan düşman hedef koşulları korunur; healer group aura eksiklik
alarmına çevrilmez. Missing bir refresh/rotasyon emri değildir.

756 talent coverage alanı artık mechanic-and-cooldown=68, mechanic=69,
cooldown-only=169, review-required=450 olarak ayrılır. Son kategori otomatik
olarak eksik demek değildir: pasifler/özel etkileşimler değerlendirme bekler.
36 paketin tümünde ayrı gaps/liveAcceptance/gearSetCoverage bilgisi vardır.
768 unselectedAuraCandidates kaynağa dayalı inceleme adaylarıdır, otomatik
kurulacak eksikler değildir. Winter is Coming için kaynak iki farklı ID
(207171/211794) içeriyor; stack/stun ayrımı canlı kanıt olmadan uydurulmadı.
Inexorable Assault/Roaring Blaze için güvenilir ayrı aura kanıtı bulunmadı.
Kesin absorb, guardian sayımı, gear/set ve spec'e özel açık mekanikler bitmedi.

Değişenler: AuraTemplates, v6 definitions/generator/aura_rules, coverage JSON,
ortak katalog/layout/import testleri ve kullanıcı dokümanı. 36 spec/985 tracker
katalog + dolu/seyrek/boş geometry + mechanic-before-CD + visibility/maintenance
regresyonları geçti. Kurulu WA grow/import kaynakları mock ortamda geçti;
LearningGuide testleri geçti. Canlı oyun kabulü değil. Önceki Git teslimi
main e49664e; bu yeni çalışma için push yapılmadı.

0.21.7 ZIP ve lokal web build tamamlandı; kurulu addon bütün dosyalarda hash ile
doğrulandı. Kurulum yedeği backups/before-0.21.7-125d73d4. Oyun girdisi yok.
Kullanıcı /reload ardından yalnız ilgili eski Rebound grubunu çocuklarıyla
kaldırıp /rb → Auras ile yeniden import etmeli; kişisel gruplar korunur.

## 0.21.8 — tüm paketlerde aura alıcısı denetimi ve 35 ek mekanik

Kapsam yine bütün36spec. Yerel WA template dosyasının SHA256 değeri snapshot ile
birebir doğrulandı; her kaynak satırının spellId eşleşmesi kontrol edilerek unit
alanı tools/data/legion_aura_evidence.json içine eklendi. Generator artık bu unit'i
taşır. Beast Cleave (118455) pet üzerinde ve ownOnly=false: petin cast ettiği buff
oyuncu-caster filtresiyle elenmez. Diğerleri ownOnly=true. Spellwarding204018,
Ancestral Vigor207400, Essence of G'Hanir208253 dost group takibine düzeltildi;
yeni Clarity of Will152118 ve Cenarion Ward102351 de group olarak eklendi.

28spec'e35 native aura takibi eklendi (ADDITIONAL_MECHANICS); talent aliasları
katalogla doğrulanır. Erosion/Focused Rage/Bombardment stacks; Elemental Flame
Shock combat/own-target missing. Diğer eklenenler yalnız aktif etkiyi gösterir.
Kaynakta mevcut olmak canlı doğrulama değildir; guardian zamanı, snapshot veya
kesin absorb hesapları eklenmedi. 756talent: mechanic-and-cooldown82, mechanic78,
cooldown-only155, review-required441. Son kategori eksik aura sayısı değildir.

Yeni testler her üretilmiş aura'nın unit/ownOnly değerini kaynakla karşılaştırır;
pet/group ve yeni mekanik regresyonları içerir. 36spec/1020tracker katalog testi,
WA kaynak destekli import ve layout testleri geçti (mock, canlı kabul değil).
Template v7, Bridge0.21.8. README/kılavuz/coverage güncellendi. Yeni Git push yok.

0.21.8 ZIP/lokal web build tamamlandı. Legion addon kopyası bütün dosyalarda
hash ile doğrulandı; yedek backups/before-0.21.8-da88a1f1. Oyun girdisi yok.
Mevcut WA grupları otomatik değiştirilmedi; reload + ilgili eski Rebound grubu
ve çocuklarını kaldırıp yeniden import kullanıcıda.

## 4 Aralık — teslim ve genel durum raporu

Kullanıcı0.21.8 değişikliklerinin Git’e gönderilmesini istedi; sonraki düzeltmeleri
kendi denemelerine göre isteyecek. STATUS/ROADMAP/FEATURE_SET/client-verification
eski prototip bilgileri güncellendi. .vscode, kişisel profiller ve backups kapsam
dışında. Sonraki ajanın başlangıç noktası docs/STATUS.md ve bu dosyanın son durumudur.


## Ev ortamı kurulumu — 5 Aralık 2026 (güncel)

- Kullanıcı çekme, güncelleme ve kurulum istedi. `main` fast-forward ile
  `c0b6477` → `f4b8c84` güncellendi. Önce tüm yerel yedi dosya
  `Home work preserved before 0.21.8 install 2026-12-05` stash'inde korundu;
  önceki stash'ler ve `windows/` yerel build artıkları da duruyor.
- Yerel Normal → Shift → Alt → Ctrl düzeltmesi ve regresyon kapsamı uzak sürümde
  mevcut. Yeni upstream macro lock devri, talent macro rolü ve fiziksel hareket
  tuşu koruması tutuldu; eski model bütün olarak geri uygulanmadı. Yerel
  `test/binding_editor_test.dart` açık Shift fixture/dinamik satır kontrolü taşındı.
  Önceki ev notları stash'te; güncel ortam/test/kurulum bilgisi bu bölümde.
- Ev yolları: repo `D:\Repositories\rebound`, Flutter `C:\sdk\flutter\bin`,
  oyun `C:\Tauri\legion`. Rebound **0.21.8**, 13 dosya hash eşleşti.
  Yedek: `build/addon-backups/before-0.21.8-20261205-151658/ReboundBridge`.
- Kurulu WA schema86 uyumsuzluğu çözüldü: kullanıcı eski sürüme geçişin kişisel
  aura uyumluluğu riskini öğrendikten sonra açıkça “Yedekle ve 2.16.3’ü kur” dedi.
  `C:/Users/Murat/Downloads/WeakAuras_BFA_to_legion.zip` önce build altında
  açılıp gerçek kaynak testlerinden geçirildi, sonra 5 addon klasörü kuruldu.
  Eski schema86'nın WeakAurasLegionCompat dahil 6 klasörü taşınarak yedeklendi.
  Yeni WA **2.16.3/schema26**, 541 kurulu dosya hash ile doğrulandı.
- WA yedeği: `build/addon-backups/wa-before-2.16.3-20261205-151737`.
  Bu dizindeki AddOns eski modülleri; WTF ise 9 SavedVariables dosyasının kopyası.
  Aktif SavedVariables dosyaları silinmedi/değiştirilmedi. Kişisel gruplar import,
  update veya merge edilmedi. Yerel yedekleri/verileri commit etme.
- Bu makinede **95 Flutter testi geçti**, analyze temiz, web build
  `--no-web-resources-cdn --no-wasm-dry-run` başarılı. Bridge, binding labels,
  loadouts (native/recovery dahil), spellbook, auras, aura catalog ve layout geçti.
  WA 2.16.3 gerçek kaynaklarıyla import/grow/power/rune testleri de geçti;
  bunlar mock/source-backed, canlı kabul değildir.
- Güncel web `build/web`; yerel sunucu `http://127.0.0.1:8085`. Oyun kontrolü
  veya canlı test yapılmadı; kurulum sırasında Wow/Wow-64 prosesi bulunmadı.
- Kalan: istemciyi tamamen açıp/yeniden başlatıp `/rb`; keybind/learning layout ve
  `/rb → Auras` canlı kabulü. Kişisel auraların downgrade sonrası görünmesi ve
  hata vermemesi henüz doğrulanmadı. Eski Rebound grupları otomatik güncellenmez;
  gerekiyorsa yalnız ilgili Rebound grubu yeniden import edilir.
- Git push/commit yapılmadı. Bu oturumdaki dosya değişiklikleri arayüz testi ve
  SHARED_MEMORY.md; addon kaynakları remote ile aynı.


## Evde genel UI ölçeği incelemesi — 5 Aralık 2026

Kullanıcı genel oyun arayüzü/ElvUI barlarını diğer PC'den büyük buldu. Diskteki
Config.wtf: uiScale=0.84, useUiScale=1; ElvUI SavedVariables içinde autoScale=false
ve uiScale=0.84 görüldü. Çalışan istemcinin anlık ölçeği/çözünürlüğü ve diğer
PC ölçeği ölçülmedi; farkın kesin oranı bilinmiyor. Rebound barları40 UI birimi,
profil kurulumu global ElvUI ölçeğini ayarlamıyor. Kurulu ElvUI autoScale açıkken
768/ekran yüksekliği hesabını minUiScale(0.64 varsayılan)–1.15 aralığına sınırlıyor.
Önerilen ilk canlı kontrol `/ec → General → Auto Scale`, ardından reload.
Bu global ElvUI ayarıdır; henüz değiştirilmedi, oyun girdisi verilmedi.
Kullanıcı Auto Scale sonrası görünümün düzeldiğini bildirdi; gerekirse ekran/aktif ölçekle
Rebound bar boyutlarını ayrıca değerlendirmek. Diğer PC ile birebir eşleşme
kanıtlanmadan düzeldi denmemeli.


## Kişisel WA geri dönüşü — 5 Aralık 2026 (tamamlandı)

Kullanıcı downgrade/Repair uyarısı sonrası önceki güncel WeakAuras'ını geri istedi.
İlk girişim WoW açık olduğu için hiçbir dosya değiştirmeden durdu. Kullanıcı
“kapattım” dedikten sonra yükseltilmiş süreç kontrolüyle oyun kapalı doğrulandı.
- Orijinal kaynak: `build/addon-backups/wa-before-2.16.3-20261205-151737`.
- Geri dönüşten hemen önceki durum ayrıca
  `build/addon-backups/wa-before-restore-20261205-153531` içine yedeklendi:
  kurulu 2.16.3 modülleri ve o andaki 9 WA kayıt dosyası korunuyor.
- Orijinal 6 addon modülü (WeakAurasLegionCompat dahil), **863 dosya** ve
  downgrade öncesi **9 kayıt dosyası** geri yüklendi; bütün hash'ler eşleşti.
  Kurulu WeakAuras tekrar **schema86**. Kişisel auralar eski kayıt noktasına döndü;
  downgrade sonrasındaki deneme değişiklikleri ayrı yedekte tutuluyor.
- Rebound 0.21.8 ve ElvUI dosya/ayarları bu geri dönüşte değiştirilmedi.
  Rebound Auras modülü schema86'yı kabul etmez; uyumluluk geliştirilene kadar
  Rebound WA importu kullanılmamalı. Kişisel WA öncelikli; tekrar downgrade önerme.
- Kullanıcı oyuna girince hata göstermediğini bildirdi. Bu, bütün kişisel
  sınıf auralarının mekanik/görsel kabulü değildir; ayrıntılı kontrol hâlâ açık.
  Oyun girdisi, commit/push yapılmadı. Yedekleri ve kişisel kayıtları commit etme.


## Schema86 uyumluluk denetimi — 5 Aralık 2026

Kullanıcı hatasız giriş sonrası Rebound auralarının mevcut WA ile uyumunu sordu.
Sonuç: **mevcut Rebound 0.21.8 aura entegrasyonu uyumlu değil**. Yalnız sürüm
kontrolünü kaldırmak yeterli değil. Kurulu gerçek Transmission.lua içindeki
WeakAuras.Import fonksiyonu Lua5.1 mock ortamda doğrudan çalıştırıldı:
- Mevcut ReboundAuraTemplates:Build payload'ında `v` yok. Schema86 Import
  `version < 2000` satırında nil/number karşılaştırmasıyla PreAdd/preview öncesi
  hata veriyor. Bu gerçek kaynak koduyla yeniden üretildi.
- Deneysel kopyada legacy transport `v=1421` verildiğinde import parent/child
  bağlantılarını hazırladı ve preview çağrısı **nil** döndü. Rebound mevcut kodu
  nil dönüşü hata sayıyor. Bu deney PreAdd ve preview mocklarıyla yapıldı;
  şema dönüşümünün doğrulandığı veya kuruluma hazır olduğu anlamına gelmez.
- GetDataByUID, LoadOptions, SetImporting bu portta WeakAuras public API'sinden
  Private alanına taşınmış; kurulu kaynakta public tanımları yok. regionTypes
  erişimi de Private. Eski boş-parent repair yolunun aynen taşınması güvenli değil.
- Modernize.lua schema26→86 dönüşümleri içeriyor: trigger türleri, load ve
  diğer alanlar değişiyor. Üretilen 36 paketin bu gerçek migration hattından
  geçişi, native trigger semantiği ve custom grow/WW event yönlendirmesi ayrı
  doğrulanmadan schema86 desteği ilan edilmeyecek.
Bu denetim oyun girdisi/SavedVariables yazımı içermedi. Sürüm engeli kaldırılmadı,
kurulu kaynak veya kişisel WA değiştirilmedi. Sonraki iş: schema86 için ayrı
import adapter + gerçek migration/trigger/grow regresyonları; legacy schema26
korunabilir. Kişisel WA downgrade edilmeyecek. Şimdilik `/rb → Auras` kullanma;
keybind/ElvUI özellikleri bu WA import bağımlılığından ayrıdır.


## Ekran üzerinden okunabilirlik — 5 Aralık 2026 / 0.21.9

Kullanıcı açık oyunun ekran görüntüsünü almaya açıkça izin verdi. Computer Use
ile 2560x1440 oyun penceresi görüntülendi: altta büyük aksiyon ikonları, küçük
kısayol yazıları ve oyuncu sağlık/kaynak yazısı görüldü. O anda çift buff göstergesi
aktif değildi; kaynağı doğrulanmadı. Oyun girdisi gönderilmedi.
Kod: Rebound 40 UI birimi ikonları ayarlarken Actionbar/Unitframe fontunu önceki
ElvUI profilinden miras alıyordu (kurulu varsayılan unitframe Homespun10).
- LearningGuide.lua Rebound profilinde ana/utility ikonları32, satır aralığı38;
  Actionbar ve Unitframe fontu Expressway14/OUTLINE. Global UI ölçeği, kişisel
  WeakAuras ve özgün ElvUI profili değiştirilmedi. Stance24 korundu.
- Native/loadouts/recovery ve fixed koordinat testleri geçti; font/orijinal
  profil korunumu assertions eklendi. ZIP yeniden üretildi; yerel web indirilebilir
  ZIP kopyası güncellendi. Flutter kaynak değişmedi, Flutter test/build tekrarlanmadı.
- Bridge0.21.9 kaynağı oyuna hash doğrulanarak kuruldu; önceki addon yedeği
  `build/addon-backups/before-0.21.9-20261205-154341/ReboundBridge`.
- Kalan: `/reload`, `/rb → Learning UI → Apply` ile profil ayarları uygulanıp
  görsel kabul yapılacak. Henüz yeni görünüm ekran görüntüsü alınmadı; uygulandı
  veya diğer PC ile eşleşti denmemeli. Çift buff aktifken tekrar görüntülenmeli;
  ElvUI Aura Bars veya kişisel WA kaynağı belirlenmeden hiçbirini kapatma/silme.
- Schema86 Rebound Auras uyumsuzluğu ayrı açık iş; 0.21.9 bunu çözmez.


## Unitframe düzeni — 5 Aralık 2026 / 0.21.10

Kullanıcı skillbarların düzeldiğini, karakter/hedef/party/raid UI'larının da
uyarlanmasını istedi. LearningGuide.lua Rebound profilinde ortak düzen ekledi:
player/target220x44, focus180x36, pet/targettarget140x26, party170x46,
raid/raid40 82x42. İsim üst sol, sağlık yüzde (raidlerde deficit) alt sağ;
power barı korunur, sayısal power etiketi çakışmayı azaltmak için boş. Castbar
çerçeve genişliğiyle aynı,18 yükseklik. Oyuncu/hedef x±250,y280; küçük çerçeveler
y242; focus x250,y410. Grup çerçeveleri sol16,y380, UP_RIGHT ve4 aralık;
mevcut visibility, aura filtreleri, healPrediction ve gösterge ayarları korunur.
Skillbar32 ve yazı14 ayarları değişmedi; kişisel WA/global ölçek değiştirilmedi.
Native/loadouts/recovery testleri geçti; orijinal profil ve heal/buff/visibility
korunumu ile boyut/yazı ayrımı test edildi (mock, canlı raid kabulü değil).
Addon0.21.10 kuruldu ve tüm kaynak dosyaları hash doğrulandı; yedek:
`build/addon-backups/before-0.21.10-20261205-155935/ReboundBridge`.
ZIP ve yerel web indirme ZIP'i güncellendi; Flutter kaynak değişmedi.
Kalan: kullanıcı `/reload → /rb → Learning UI → Apply` ile uygulayıp player/target
ve gerçek party/raid okunabilirliğini kontrol edecek. Yeni görüntü henüz alınmadı.
Schema86 aura uyumluluğu ve çift buff incelemesi hâlâ ayrı açık işler. Push yok.


## Aura/Talking Head sunumu — 5 Aralık 2026 / 0.21.11

Kullanıcı frame ayrımını beğendi, buff/talking head tutarlılığını istedi. Süreli
ikon sunumu seçildi: Rebound profilinde player/target/focus aurabar kapalı;
hedef/focus buff/debuff ikonları açık, filtre öncelikleri değişmedi. Oyuncu buff
ikonları global auraya bırakıldı (unitframe buff kapalı, debuff korunuyor).
Global ikon28, süre/stack yazısı12,10sütun; buff4satır ve debuff2satır;
minimap solunda x-240, buff y-20, debuff y-210. Unitframe ikonları castbar üstünde
ayrı offsetlerde (buff76/debuff42),8ikon1satır. Grup healer aura ayarlarına dokunulmadı.
TalkingHead ölçek0.6 ve TOP y-80. Global ölçek/kişisel WA değişmedi.
Native/loadouts/recovery mock testleri geçti; ikon/bar ayrımı, eski profil ve
filtre korunumu test edildi. 0.21.11 kuruldu, hash doğrulandı; ZIP/web ZIP güncel.
Yedek `build/addon-backups/before-0.21.11-20261205-160244/ReboundBridge`.
Kalan: reload+Learning UI Apply sonrası aktif buff/debuff ve Talking Head,
raid/dungeon canlı çakışma kontrolü. Kişisel WA ile olası tekrar bu değişiklikle
otomatik çözülmez; kaynağı belirlenmeden kişisel aura kapatma/silme yok.
Makro/mouseover aktarım testleri geçti ama tüm sınıf canlı kabulü tamam değil.
Rebound WA schema86 portu hâlâ tamamlanmadı; mevcut kişisel WA çalışmasını bozma.


## Hedef aura mesafesi — 0.21.12 / 5 Aralık

Kullanıcı hedef bufflarının çok uzak olduğunu bildirdi. 0.21.11'deki sabit76/42
boşluk hedef/focus için kaldırıldı: debuff FRAME+4, buff DEBUFFS+4 ile zincirli.
Hedef/focus castbarları çerçevenin altına6 boşlukla taşındı; targettarget y218
ile castbar altına alındı. Oyuncu/global aura alanı değişmedi.
Native/loadouts/recovery testleri geçti; yeni anchor/offset regresyonları eklendi.
0.21.12 yedekli kuruldu, hash doğrulandı; ZIP ve web indirme ZIP'i güncellendi.
Kalan: reload+Learning UI Apply sonrası aktif hedef auralarıyla canlı kontrol.


## Schema86 desteği — 0.22.0 / 5 Aralık 2026 (güncel)

Kullanıcının yeni WA sürümüne uyarlama isteği uygulandı. Önceki “schema86 importu
kullanma/uyumsuz” notları 0.21.x için tarihsel; **0.22.0 ayrı schema86 Legion
adaptörü içerir**. Kişisel WA sürümü ve SavedVariables değiştirilmedi.
- Auras.lua schema26+2.16.3 legacy yolunu korur; schema86 için IsLegion ve gerekli
  public API kontrolleri yapar. Private namespace kullanılmaz. UID araması modern
  portun WeakAurasSaved.displays indeksini yalnız okur; yeniden adlandırılmış UID
  ve çift UID çakışmalarını korur. OpenOptions/IsOptionsOpen public yolunu kullanır.
- Yeni transport v1421/m=d: gerçek WA Import parent/child graph'ını kurup kendi
  PreAdd/Modernize schema26→86 dönüşümünü çalıştırır. Eski veri doğrudan86 diye
  etiketlenmez. Yeni Import'un başarılı nil dönüşü kabul edilir; nil+error ve
  false hata dönüşleri reddedilir. Başarı metni yalnız preview isteğini belirtir.
- Modern paket işaretçisi compatibility86; önceki Rebound paketleri kullanıcı
  export yedeğinden sonra yalnız ilgili grup/çocuklarını kaldırıp yeniden import
  etmelidir. Kişisel grupların üzerine yazılmaz. Eski boş-parent otomatik repair
  modern portta kapalı (private API gerektiriyor); legacy yol korunur.
- WW custom olayında COMBAT_LOG_EVENT_UNFILTERED:SPELL_CAST_SUCCESS filtresi:
  yeni port filtresiz CLEU dinleyicisini devre dışı bırakıyor. Başarısız cast,
  damage ve pet olayları geçmiş saldırıyı değiştirmez. Native aura/CD tanımları
  ve class/spec/talent kapıları migration ile taşınır.
- LearningGuide kaynak çubuğu tespiti yeni UID adaptörünü de kullanır; WA kaynak
  göstergesi varsa ElvUI classbar gizleme/geri gelme testi geçer.
- Yeni `tools/test_auras_modern.py <WeakAuras yolu>` kurulu gerçek Modernize.lua,
  Transmission.Import, custom-grow wrapper ve filtered CLEU forwarding kodunu
  Lua5.1 mock ortamda çalıştırır. **36paket/1056grup+tracker** migration, class/spec/
  talent, unit/caster korunumu; preview/cancel/stale spec/isim-UID çakışması;
  full/sparse/empty geometri; WW başarılı/tekrar/pet/damage/reset geçti.
  PreAdd default validation, options pencere çizimi ve kullanıcı onayından
  sonraki modern install akışı bu testte mock; canlı kabul diye nitelenmez.
- Legacy test_auras, aura_catalog (36spec/1020tracker), bridge, loadouts/native/
  recovery testleri geçti. Ek modern-resource testiyle test_learning_guide geçti.
  Flutter kaynak değişmedi; tam Flutter test/build tekrarlanmadı.
- Bridge0.22.0 kaynak/kurulum hash eşleşti; kaynak ZIP ve build/web indirme ZIP'i
  güncellendi. Yedek: `build/addon-backups/before-0.22.0-20261205-191324/ReboundBridge`.
  README ve kullanıcı kılavuzuna iki desteklenen port bilgisi eklendi.
- Sıradaki canlı adım: `/reload → /rb → Auras → Open WA import`, preview'i
  kullanıcı inceleyip tamamlar/iptal eder. Kişisel grupları silme; eski Rebound
  varsa yalnız ilgili spec grubunu yenile. Gerçek combat/talent/pet/grup takibi
  ve görsel kabul hâlâ açık. Custom kod izin adımı kullanıcıya ait. Push yok.


## Web denemesi — 6 Aralık 2026

Kullanıcı isteğiyle mevcut build/web için 127.0.0.1:8085 yerel HTTP sunucusu
yeniden başlatıldı (PID18260); HTTP200 doğrulandı ve varsayılan tarayıcıda açıldı.
Kaynak/build değişikliği veya public yayın yok. Sonraki adım kullanıcı denemesi.


## Güncel UI/CD/Plater düzenlemesi — 6 Aralık 2026 / 0.22.1

Kullanıcı WA çakışması, geniş player/target, Plater profili ve kısa rotasyon
CD'lerinin kaldırılmasını istedi. Salt-okunur canlı ekran görüntüsü alındı:
Retri karakter kaynak çubuğu player/target iç kenarlarına dayanıyor. Cooldown
ikonları o anda aktif değildi; combat içi çakışma yeniden üretilmedi. Oyun girdisi
verilmedi; kişisel WA SavedVariables veya profilleri diskten değiştirilmedi.

- LearningGuide player/target 220→180×44; x±250 korunur. WA kaynak/channel
  çubukları 284→240; sayısal kaynak metni ve sıfır gölge offset'i. Dinamik grup
  BOTTOM anchor kullanıyor; kaynak incelemesi mevcut geometrinin bottom tabanlı
  olduğunu doğruladı, center varsayımıyla grow algoritması değiştirilmedi.
- Tüm36 spec template v8. CD/charge ikonları secondary lane ve combat-only;
  native cooldown zamanlayıcısına salt-okunur custom status gate eklendi.
  GetSpellBaseCooldown(ms), GetSpellCooldown/Charges(s) toplam sürelerinden
  herhangi biri >=45 ise CD adayı görünür; kalan süre kullanılmaz. Kısa CD/GCD
  gizli, uzun CD son saniyelerinde kalır, bilinmeyen süre kapalı. Spell candidate
  listesi1020 tracker olarak korunur, hepsi görünür CD değildir. Proc/DoT/rune/
  kaynaklar değişmez. Local metadata bazı spell sürelerinde tutarsız olduğundan
  tooltip metni veya tahmini statik süre listesi kullanılmadı.
- LearningGuide içinde ayrı ReboundPlater adapter: `/rb plater` yardım,
  `/rb plater apply`, `/rb plater restore`. Kurulu Legion Plater profile API ve
  plate_config alanları incelendi. Kaynak profil kopyalanıp korunur; sahiplenilmemiş
  aynı adlı profil engellenir. Düşman health120×12/cast120×14, isim12/cast11,
  stacking ve1.1 aralık; eski profil/CVarlar karakter başına yedeklenir. Combat
  engeli ve apply hatasında önceki profile/CVarlara dönüş var. Dost plate/script/
  aura filtreleri korunur; kişisel scriptlerin sonucu ayrıca etkileyebileceği açık.
- Testler: test_ui_policy (kısa/uzun/charge/bilinmeyen süre, profil create/reapply/
  restore/conflict/combat/failure), test_auras, test_aura_catalog, test_aura_layout,
  test_auras_modern gerçek schema86 migration/import/grow/CLEU, test_bridge,
  test_learning_guide ve test_loadouts/native/recovery geçti. Bunlar mock/kaynak
  destekli; canlı combat/dungeon/raid kabulü değil. Flutter kaynağı değişmedi.
- ZIP ve build/web indirme ZIP'i güncellendi; kurulu kaynak hashleri eşleşti.
  Yedek: build/addon-backups/before-0.22.1-20261206-130838/ReboundBridge.
  Yeni TOC dosyası yok: /reload yeterli. Git commit/push yapılmadı.

Kalan canlı adımlar: `/reload → /rb → Learning UI → Apply`; eski ilgili Rebound
WA grubunun export yedeği ardından yalnız o grup+çocuklarını kaldırıp Auras'tan
v8 yeniden import; `/rb plater apply`. Custom kod onayı kullanıcıda. Eski import
kendiliğinden güncellenmez. Aynı anda aktif kişisel WA grubunun üst üste binmesi
ayrı incelenmeli; hiçbir kişisel grup otomatik silinmedi. Yoğun fight, uzun CD'nin
son saniyeleri, Plater kalabalık hedef/cast ve eski profile restore canlı bekliyor.


## S ergonomisi — 6 Aralık 2026 (aşağıdaki genel hareket modeliyle genişletildi)

Kullanıcı Retri Crusader Strike'ın S'ye atanmasını yanlış buldu. İlk önerilen
S'yi sona taşıma çözümünü açıkça reddetti: S öncelikli kalmalı, fakat durarak
kullanılan spell'e gitmeli. Final kodda tuş sırası eski haline getirildi.
`lib/recommendation_rules.dart` muhafazakâr stationaryCastSpells sınıflaması;
`lib/model.dart` S ve modifier-S adaylarını spell kullanımına göre filtreler.
Replacement macro roleAbility üzerinden orijinal spell uygunluğunu devralır;
bilinmeyen/custom macro S'ye otomatik atanmaz. Hareketli channel'lar otomatik
olarak durağan sayılmaz. Geçici instant proc'lar tuşları oynatmaz.

Normal→Shift→Alt→Ctrl kuralı sürer; uygun durağan spell yoksa S bilerek boş
kalabilir. Manual/locked/preserve atamalar korunur. Kullanıcının eski CS=S
atamasını değiştirmek için kilitliyse kilidini kaldırıp Generate yapması gerekir;
talent/spec geçişi kayıtlı tuşları otomatik yeniden dizmez.

Test edilen W/A/D, S serbest Retri: Crusader Strike E, Blade of Justice Q,
Judgment R, Templar's Verdict F; opsiyonel Flash of Light dahil edilince S.
Destro Incinerate S önceliğini korur. 97 Flutter testi geçti, analyze temiz.
İlgili testler model_test/recommendation_test; kapsam ve istisna
`docs/RECOMMENDATION_AUDIT.tr.md` içinde. Web build başarılı; build/web güncellendi.
Addon kaynak/kurulum değişmedi; Git push/commit yok, oyuna girdi verilmedi.
Canlı oyuncu ergonomisi kabulü henüz yapılmadı.


## Genel hareket modeli + Plater/WA — 6 Aralık 2026 / 0.22.2 (güncel)

Kullanıcı S mantığının tüm tuşlara/sınıflara genişletilmesini, Plater isim/cast
çakışmasının ve Retri WA birkaç spell sonrası üst üste görünmesinin incelenmesini
istedi. Kullanıcı kararı: S öncelikli kalır, durağan spell için kullanılır.

- model.dart keyFinger/conflictsWithForward/suitableSuggestedKey/movementKeyCost:
  ileri hareketin parmağıyla çakışan tuşlar durağan cast için tercih edilir;
  hareketli/belirsiz aksiyonlar bunları atlar. W düzeninde2/S/X; E ileri hareket
  gibi remaplerde aynı mantık gerçek tuşa uygulanır. Strafe/turn parmak çakışması
  daha düşük tercihtir. Katman önceliği uygun tuşlar arasında Normal→Shift→Alt→Ctrl.
  Standart sol el oyun parmak varsayımı; bütün el boyutları/mouse hareket tarzları
  için optimum iddiası yok. Manuel/kilit/preserve korunur. Shared-role otomatik
  rezervasyonları da uygunluk filtresinden geçer. Replacement macro kaynak spell
  kullanımını devralır. Bilinmeyen macro/spell muhafazakâr hareketli gruptadır.
- recommendation_rules durağan cast listesi genişletildi; hareketli channel,
  proc odaklı Pyroblast/Flurry ve artifact ile yürüyen Tranquility gibi örnekler
  ayrı tutulur. Geçici buff, gear ve tüm talent etkileşimleri canlı simüle edilmez.
- tools/audit_movement_bindings.dart üretimi docs/MOVEMENT_BINDING_AUDIT.tr.md:
  36spec×21tek-talent×2mouse×3hareket=4536 senaryo geçti; her spec için örnek
  atama tablosu. Tümtalent kombinasyonları/canlı ergonomi kabulü değildir.
  98 Flutter testi geçti; analyze temiz; web build başarılı. Testler remap/W2SX,
  durağan/mobile ayrımı, eski kilit ve katman kuralları için güncellendi.
- Plater profil v2: order3 sağlık üst/cast alt; actorname side8/y3 (sağlık üstü),
  cast name side10/x2 ve süre side11/x-2; buff offset20 ile isim üstü alan.
  Önceki uygulama isim anchor'ını eski profilden alıyordu, side4 isimleri cast
  alanına indirebiliyordu. Original profil/restore ve kişisel scriptler korunur.
- Salt-okunur WoW screenshot: istemci karakter seçiminde, oyun girdisi yok.
  Kayıtlı WA incelendi: Retri grubu/çocukları HALA v7 ve eski284 kaynak genişliği;
  v8 kısa-CD düzeltmesi mevcut import'a uygulanmamış. Disk SavedVariables'a yazılmadı.
- AuraTemplates v9: iki metinli ikonlarda stack/count üst sağ, süre alt sol;
  küçük charge ikonları9pt; hedef adı ikon genişliğine kırpılır. Gerçek migration
  sonrası text-band testi eski center14+bottom10 örtüşmesini (Havoc dahil) yakaladı;
  düzeltme tüm paketlerde geçti. Önceki >=45s cooldown gate korunur.
- test_auras_modern artık kurulu dynamicgroup DoPositionChildren ve
  DoPositionChildrenPerFrame metotlarını da çalıştırıyor; Retri bütün üçlü
  kümeleri ardından iki/tek aktif geçişleri, gerçek BOTTOM anchor ve rectangle
  ayrımı geçti. Frame/metin ölçüleri mock; gerçek font rendering/combat kabulü değil.
  All36 schema migration/import/grow/CLEU, legacy auras, aura_catalog, ui_policy,
  bridge ve loadouts/native/recovery testleri geçti.
- Bridge0.22.2 kuruldu; tüm kaynak dosyaları hash eşleşti. ZIP ve build/web ZIP'i
  güncel. Yedek build/addon-backups/before-0.22.2-20261206-132424/ReboundBridge.
  Yeni addon dosyası yok; /reload yeterli. Git commit/push yapılmadı.

Kalan: web Ctrl+F5→Generate→oyuna aktar (kilitler eski atamayı korur).
Oyunda /reload→/rb plater apply. WA için yalnız ilgili Rebound spec grubu+çocukları
export yedeği sonrası kaldırılıp /rb→Auras'tan v9 import edilmeli; kişisel gruplar
korunur. Custom kod onayı kullanıcıda. Yeni import sonrası gerçek Retri combatta
ikonların üst üste binip binmediği ve Plater cast gösterimi hâlâ canlı kabul ister.


## Disc Flash Heal sorgusu — 6 Aralık 2026

Katalogda Discipline256 Flash Heal2061 yok; Shadow Mend186263 Core/priority11.
Holy257 Flash Heal içeriyor. Legion kaynakları Shadow Mend'in Disc'te Flash Heal'i
öğrenilince değiştirdiğini doğruluyor (Warcraft Wiki Shadow_Mend patch7.1 notu;
BlizzardWatch 18Temmuz2016 Legion Priest healing talents/specs). Bu nedenle
maksimum-seviye Disc tercihi kasıtlı; düşük seviyede Shadow Mend öncesi Flash Heal
fallback'i katalogda eksik. Kullanıcının mevcut Disc seviyesi/spellbook sonucu
bu soruda verilmedi; gerçek client teyidi olmadan ikisi aynı anda otomatik
öneriye eklenmedi. Kod değişmedi.


## Disc öğrenilmiş heal geçişi — 6 Aralık 2026 / 0.22.3

Kullanıcı macro'nun seviyesine göre değişmesini istedi. LearningGuide.lua sabit
level eşiği yerine learned/known kontrolü kullanır: Disc256 Shadow Mend186263
bilinmiyor ve Flash Heal2061 biliniyorsa üretilen RB_M186263/RB_S186263 gövdesi ve
ikon Flash Heal olur. Shadow Mend öğrenilince aynı macro adı/index ve tuş korunarak
ona döner. Mouseover help/nodead→friendly target→player koşulu korunur; mouseover
kapalıysa direct cast sürümü korunur. Shadow258 geçişinde macro Shadow Mend'e
normalleştirilir; Holy ve diğer spec'lerde refresh yazımı yok.

Yalnız tam tanınan Rebound gövdeleri otomatik güncellenir; ek satır/kişisel edit
korunur. SPELLS_CHANGED/LEARNED_SPELL/LEVEL_UP/world/spec/macro eventleri kontrol
eder; combat içi yazım yok, PLAYER_REGEN_ENABLED sonrası yenilenir. Recursion
guard var. Generated-spell tanıma, learned işareti, managed slot/binding sahipliği
ve snapshot pickup/karşılaştırma iki tanınan heal gövdesini aynı canonical spell
olarak kabul eder. Mouseover kapalı olsa da186263 native barda macro olarak kalır.

Web canonical aksiyonu Shadow Mend olarak kalır. İlk kurulumda unlearned reserve
kutusu açık olmalı; native Learning UI Apply makroyu oluşturur. Salt direct SPELL
binding kullanan, Learning UI kurmamış profil kendiliğinden adaptive macro olmaz.
Mevcut native Rebound makrosu varsa reload event'i onu yeniler. Seviye geçişinde
tekrar web export gerekmez. Kişisel macro veya SavedVariables diskten değişmedi.

Test_learning_guide yeni learned/unlearned, mouseover/direct, ikon, combat
bekletme, stableidentity, edited/offspec korunumu kontrolleri geçti; bridge ve
loadouts/native/recovery geçti (mock; gerçek level-up canlı kabul değil).
0.22.3 ZIP/build-web ZIP/kurulu kaynak eşleşti; yedek:
build/addon-backups/before-0.22.3-20261206-174826/ReboundBridge.
Flutter kaynak değişmedi, test/build tekrarlanmadı. Git commit/push ve oyun girdisi
yok. Kullanıcı /reload; gerekirse /rb→Learning UI→Apply, ardından mouseover heal
ve gerçek öğrenme geçişini denemeli.


## Pet bar yerleşimi — 7 Aralık 2026 / 0.22.4

Kullanıcı pet barın ana skillbarlara girdiğini bildirdi. LearningGuide daha önce
barPet/PetAB ayarlamıyor, kaynak ElvUI profilindeki konumu devralıyordu. Kurulu
ElvUI petBar.lua/Profile.lua ile alan/mover adları doğrulandı. Rebound profilinde
pet bar10×24px,3aralık,tek satır,scale multiplier1,backdrop kapalı; PetAB merkez
BOTTOM y230. Beş ana satır y28..180, en üst buton212+padding; petbar230..254+padding,
WA kaynakları280. Pet unitframe ile yatay alan da ayrıdır. Native pet/no vehicle/
no override/no possess görünürlük koşulu korunur. Ana bar F8 listesine eklenmedi;
pete özel keybind/action/macro değiştirilmedi. Önceki profil/actionbar/mover
snapshot restore yolu bu değişikliği zaten kapsar.

Native/loadouts/recovery ve ui_policy testleri geçti; beşsatır+framepadding,
petframe ve WA geometrisi, görünürlük ve özgün profil korunumu assertions eklendi.
Bunlar mock test; canlı pet summon/combat/vehicle görünümü henüz kabul edilmedi.
0.22.4 kaynakları yedekli kuruldu, dosya hashleri eşleşti; kaynak ZIP ve web indirme
ZIP'i güncel. Yedek build/addon-backups/before-0.22.4-* dizininde. Flutter kaynak
ve oyun SavedVariables değiştirilmedi. Git commit/push veya oyun girdisi yok.
Kullanıcı /reload ardından /rb→Learning UI→Apply uygulamalı; yalnız reload eski
profildeki PetAB konumunu değiştirmez.


## 2/X hard-filter düzeltmesi — 7 Aralık 2026 (güncel)

Kullanıcı Hunter'da2/X boşken Shift ataması gördü; önceki ileri-hareket parmağını
uygunsuz sayan hard-filter yanlış bulunup geri alındı. Kullanıcı açıkça S
kuralının kalmasını, diğer uygun normal tuşlar boşken modifier'a geçilmemesini istedi.
model.dart suitableSuggestedKey artık yalnız S/modifier-S için durağan sınırlaması
uygular. İleri parmak çakışması movementKeyCost içinde10puan tercih maliyetidir;
katman önce sıralandığından2/X normal tuşları Shift'ten önce kullanılabilir.
Kilit/preserve ve açık shared-role atamaları korunur. Önceki notlarda2/X boşluğunu
bilinçli sayan açıklamalar bu kullanıcı düzeltmesiyle geçersizdir.

Audit4536 senaryosu36spec×21tek-talent×2mouse×3hareket için yeniden geçti;
yalnız key eligibility değil, her otomatik modifier atamasında uygun alt katman
tuşlarının dolu olması da artık denetlenir (açık shared-role rezervasyonu hariç).
Hunter'ın üç spec'i için2/X doluluğu, modifier geçişi ve S korunumu regresyonu
model_test içine eklendi. recommendation_test altkatman kontrollerinde2/X istisnası
kaldırıldı; katman içi Shift-letter kontrolü forward-compatible harfleri kapsar.
Report docs/MOVEMENT_BINDING_AUDIT.tr.md yeniden üretildi; USER_GUIDE ve
RECOMMENDATION_AUDIT güncellendi. 99 Flutter testi geçti; flutter analyze temiz; web build başarılı. Bu kontroller otomatik testtir, canlı oyun kabulü değildir.
Addon0.22.4 değişmedi; kişisel profiller/oyun/gitrepo geçmişi değiştirilmedi.
Kullanıcı web Ctrl+F5→Generate→yeniden oyun importu yapmalı; eski kilitli atama
korunacağı için yeniden yerleşmesini istediği spellin kilidini önce kaldırmalı.

## Eksiksiz Hunter importu / hareket kontrolü — 7 Aralık 2026
Kullanıcının SPEC253 V4 payloadında altı hareket satırı eksiksiz; NONE geçerlidir.
Canlı hatanın kesin nedeni henüz doğrulanmadı. İncelemede Validate/Apply yollarının
payloadı EditBox'a yazıp tekrar okuduğu bulundu. ReboundBridge.lua artık API'den
verilen metni doğrudan parse eder, UI taslağını değiştirmez. Boş metne ayrı hata,
eksik hareket satırlarına isimli hata eklendi; manuel Preview korunur.
tools/test_import_payload.py kullanıcının tam bindings payloadı ile boş editor,
API validate/apply, eksik TURNLEFT ve manuel Preview regresyonlarını doğruladı.
test_bridge ve test_loadouts (native/recovery/workflows dahil) geçti. Bunlar Lua5.1
API mock testleridir; canlı istemci kabulü bekliyor. 0.22.5 TOC, kaynak ve web ZIP
güncellendi; kurulu iki dosya güncellendi, Lua hash eşleşti. Yedek:
build/addon-backups/before-0.22.5-20261207-004231/ReboundBridge.
Kişisel kayıtlar değiştirilmedi, push yapılmadı. Sonraki adım kullanıcı /reload ve
aynı seti tekrar Apply; sürerse yeni hata metniyle canlı neden ayrıştırılmalı.
## Git teslimi — 7 Aralık 2026
Kullanıcının açık push talebi üzerine origin fetch edildi; uzak dal ile HEAD
arasında ayrışma yoktu. Mevcut kaynak, test, doküman ve paket değişiklikleri birlikte
commit için hazırlandı. windows/ yerel üretilmiş dosyaları, build/ yedekleri,
kişisel SavedVariables ve profiller teslim dışındadır. git diff --check temiz.
Son doğrulamalar: 99 Flutter testi, 4536 öneri senaryosu, analyze ve web build;
0.22.5 import/bridge/loadouts Lua mock testleri başarılı. Canlı import hatasının
kesin nedeni ve /reload sonrası kullanıcı kabulü hâlâ bekliyor.

## 4 Aralık — girişte WeakAuras BuffTrigger.lua:900 hatası

Kullanıcı yeniden giriş sonrası table index is nil bildirdi (14:49:57).
Kurulu WeakAuras/BuffTrigger.lua:900, groupMembers[WeakAuras.myGUID] = WeakAuras.me.
GroupRosterUpdate, myGUID boşsa UnitGUID(player) alıyor fakat bunun da nil döndüğü
ilk giriş durumunu kontrol etmiyor. Fonksiyon gerçek kaynak dosyasından çıkarılıp
Lua5.1 mock ortamda, hiçbir Rebound/aura tanımı yüklenmeden çalıştırıldı: GUID nil
iken aynı table index is nil; geçerli GUID ile başarılı. Rebound kaynaklarında
myGUID/GroupRosterUpdate değişikliği yok. Bu, WA portunun erken giriş GUID guard
hatasıdır; belirli bir aura payload bozulması kanıtı değildir. Canlı olay sırası
ölçülmedi. Rebound veya üçüncü parti addon/SavedVariables değiştirilmedi. Kalıcı
çözüm WA fonksiyonunda GUID hazır değilken tabloya yazmayıp gecikmeli tekrar
kontrol etmektir. Kullanıcıya teşhis bildirildi; aura silme gerekmiyor.

## 4 Aralık — WW Flying Serpent Kick itirazının doğrulanması

Kullanıcı FSK'nın utility olduğu için son combo saldırısı olarak görünmemesi
olasılığını bildirdi. İlk yanıt çıkarılacağını ima etti; araştırma bu varsayımı
desteklemedi. Babylonius'un 26Temmuz2016 doğrudan test matrisi FSK/ToD/CJL dahil
13 saldırının combo filler olduğunu, Roll/Karma/SEF/Serenity vb. hariç olduğunu
belirtiyor: https://www.peakofserenity.com/2016/07/26/spotlight-hit-combo-and-mastery/
Runtime eligible listesi bu kaynakla eşleşiyor; FSK çıkarılmadı. Planner hareket
rolüyle mastery eligibility karıştırılmamalı. 13 kabul ve20 utility ret kontrolü,
TP→Roll→TP repeat / TP→FSK→TP nonrepeat regresyonu eklendi. Bunlar tarihsel liste
ve olay işleme testidir; Tauri canlı mekanik kanıtı değildir. Hit Combo stacki
zaten gerçek aura196741 üzerinden bağımsız okunuyor. Addon sürümü değiştirilmedi;
yeniden import/kurulum gerekmez. Test ve provenance dokümanı güncellendi.

## 7 Aralık — iş bilgisayarında Git güncelleme ve değerlendirme

Güncel HEAD/main ve origin/main:57ad016 (f4b8c84 üzerinden fast-forward).
Kaynak Bridge0.22.5; bu makinede kurulu addon hâlâ0.21.8 ve WA2.16.3/schema26.
Bu işlem oyun kurulumu/web build veya publish/push yapmadı; yalnız Git alındı.
Evdeki kurulum/test notları bu makinede kurulum yapıldığı anlamına gelmez.

Yerel FSK kanıtı/testleri ve BuffTrigger900 teşhisi korundu. Geçici stash
pre-pull local FSK audit 2026-12-07 yedek olarak tutuluyor; apply tamamlandı.
SHARED_MEMORY/LOCAL_TRIAL metin çakışmaları her iki içeriği koruyarak çözüldü;
kod çakışması yok. .vscode korunuyor. Commitlenmemiş değişiklikler bu yerel
inceleme notları/testleridir; upstream kaynaklar eski sürümle değiştirilmedi.

Bu makinede yeniden:99Flutter testi PASS, analyze temiz,4536 hareket/talent/mouse
senaryosu PASS. Python test_bridge/binding_labels/loadouts/spellbook/import_payload/
ui_policy/aura_catalog/aura_layout/auras PASS; mevcut WA26 kaynak destekli
import/grow testleri PASS. WA86 gerçek kaynak testi uygun kurulum olmadığı için
burada tekrarlanmadı. Hiçbiri canlı istemci kabulü değildir.

İnceleme: import Validate/Apply editor round-trip kaldırılmış; payload doğrudan
parse ediliyor. S durağan spell ayrımı kullanıcı ev tercihi;2/X soft-cost,
katman sırası korunuyor. WA >=45sCD filtresi charges dahil (önceki tüm charge
sürekli görünür yaklaşımını değiştirir); templatev9. ElvUI pet bar/unitframe,
Plater apply/restore ve Disc adaptive heal macro eklenmiş. İncelenen yollar ve
testlerde yeni bloklayıcı kod hatası saptanmadı; kapsamlı canlı doğruluk iddiası yok.
README ve STATUS hâlâ0.21.8 gösteriyor; genel rapor/feature metinleri son davranışla
senkronize edilmeli. MOVEMENT_BINDING_AUDIT generator metnindeki unknown→forward
finger verilmez cümlesi artık hard-filter olmayan2/X kuralıyla çelişiyor; kod/test
2/X'i uygun alt katmanda dolduruyor. Canlı Hunter import hatasının kesin nedeni,
modernWA, petbar ve adaptiveheal geçiş kabulü açık.

## Güncel teslim — 7 Aralık / 0.25.0 oyun içi Plan

`/rb` artık ReboundPlanner:Show açar; Import / settings eski import/recovery/WA
menüsüne, Saved sets mevcut set ekranına gider. Web kaldırılmadı. Yeni TOC dosyaları
nedeniyle TAM oyun restart gerekir. Oyun girdisi/canlı kabul/push yok.

Yeni PlannerData.lua Dart web modelinden tools/build_planner_data.dart ile üretilir.
Planner.lua saf Lua öneri + draft işlemleri; PlannerUI.lua klavye/spell/talent ekranı.
Normal/Shift/Alt/Ctrl, hareket, mouse, pet/Service, ortak rol tercihi, capture,
drag/drop, lock, physical exclude, reset, Generate ve mevcut tam reviewed Apply.
Generate doğrudan oyun binding/macro/talent yazmaz. Reset öncesi draft lastReset'te.
ReboundPlannerDB karakter/spec başına tek draft; Raid/M+ ayrı draft değildir.
Talent kaybolunca assignment park edilir, Generate o tuşu ayırır; dönüşte çakışmaz.
Aktif player spellbook + seçili talent grantleri + Use Healthstone listelenir;
pasif/pet book doğrudan spell olarak eklenmez. Bilinmeyen karakter spelleri optional.
Warlock pet/Service tercihi manuel seçilir. Öğrenilmemiş artifact otomatik listelenmez.

Eksikler: custom macro authoring, click-only editörü, mevcut seti/JSON profili
Plan taslağına yükleme, practice, geniş klavye/layout seçimi ve canlı UI kabulü.
Eski set/import yolları bu özellikleri uygulamaya devam eder. Web kaynakları korunur.

Doğrulama: 36 spec için 900 deterministik web-Lua exact assignment/priority
senaryosu PASS; planner_ui mock: locks/exclusions, parked talent, filtering,
export->Loadouts decode, no game writes, reset/spec isolation PASS.
Simple_flow, bridge/import_payload ve içerdikleri loadouts/native/recovery testleri
PASS (mock). Flutter web build PASS. ZIP web/source hash eşleşti.
Bu tur yeni WA template değişimi yok; önceki0.22.6 boş schema86-grup Review guardı
ve0.23.0 tek Apply akışı/kişisel ElvUI mover koruması korunuyor.

Kurulum: 16 addon dosyası hash ile eşleşti; önceki sürüm yedeği
`backups/before-0.24.0-02a47e2f`. README/STATUS/FEATURE_SET/USER_GUIDE güncellendi.
0.24.1 kullanıcı geri bildirimi: A'ya Strafe Left atamak bulunamıyordu. Doğrudan
tuş seçimi altında altı okunabilir hareket düğmesi var. AssignMovement aynı tuştaki
eski hareketi atomik değiştirir; spell/lock/blocked çakışması tüm hareketi koruyarak
reddedilir. Clear key hareketi de temizler. Klavye şaşırtmalı sıralar, geniş modifier
kapları, 29px ikon, cyan seçili/yeşil hareket çerçevesi ve seçili aksiyon başlığına
geçti; ekran boyutuna sığacak ölçek var. Tab/Caps/Space görsel bağlam (editör değil).
Mock A→Strafe Left, eski Turn Left kaldırma, Generate koruması, Clear ve kilitli
spell çakışması testi PASS; 900 parity PASS. Gerçek görünüm henüz doğrulanmadı.
0.24.1 kuruldu/hash kontrolü: backups/before-0.24.1-f8448045; web build PASS.
0.24.0 yüklüyse /reload yeterli; ilk 0.24 kurulumu için tam restart gerekir.

0.24.2 kullanıcı görsel referansı: tam klavye silueti + ayrı navigation/mouse,
full-key spell texture, sağ üst key label, movement glyph, ölçeklenen1400x760panel.
Bütün harf/rakamlar, F1-12 hariçF8, Tab/Space/Backspace/navigation/Mouse3/wheel
explicit allowed list'e eklendi; Generate havuzu aynı. F8 native visibility için
korunur. Noktalama/Enter/Esc/OS tuşları read-only bağlam; modifier cap katman seçer.
Önceki0.24.1 'Tab/Space yalnız görsel' notu artık geçerli değil.
Planner UI + import_payload mock ve900parity PASS; canlı görünüm kabulü yok.
Kurulum hash eşleşti, backup before-0.24.2-829cf5c6; web build PASS. /reload yeterli.

0.24.3 son referans: varsayılan /rb kompakt draft preview. Yalnız dolu spell/movement
ikonları,38px kare/1px çerçeve, yarı saydam zemin; boş satır kırpma, yatay konumları
ve modifierlar arası mouse sırasını koruma. Edit keys→ShowEditor tam editör;
kompakt ikonuna tıklamak ilgili tuş seçili editörü açar. Compact view geri döner.
Generate/Preview kompakt üst araçlarda. Bu secure combat action bar DEĞİL;
aktif oyun bindings yerine planlanan taslağı gösterir. Yeni taslak movement-only
olabilir. Show() varsayılan compact, ShowEditor() eski geniş editördür.
Mock: compact açılış, Shift'te boş S gizleme/Normal'de geri gelme, Edit keys,
önceki UI/import/native testleri PASS;900parityPASS. Canlı görünüm kabulü yok.
Yedekli/hash kontrollü kurulum: before-0.24.3-40aeb9dd; web build PASS.
/reload yeterli; push/oyun girdisi/SavedVariables müdahalesi yok.

0.24.4: ReboundUI ortak düz/ince çerçeveli button-panel stili bridge/planner/set
akışında. Kompakt ve geniş editörde Learning UI / ElvUI doğrudan girişi.
ReboundPanel:OpenLearning ayrı review akışı: ilgisiz advanced/daily controls gizli,
Apply Learning UI / Refresh preview / Back to planner görünür. Önce review;
Apply mevcut reviewed Setup çağırır. Native targeting tercih değişimi review'ı
geçersiz kılar. /rb ui ve Guide.OpenPreview aynı yola bağlandı. F8/restore açıklaması
ve özel frame konumlarının yeniden kurulacağı uyarısı görünür. Third-party skin yok.
Simple_flow özel review/no-write/apply/re-review, planner UI ve import_payload mock
PASS; canlı görünüm kabulü yok. Hash kontrollü kurulum before-0.24.4-70763a7c;
web build PASS. /reload yeterli; push/oyun girdisi yok.

0.24.5 özel tema: özgün64x64 uncompressed BGRA ThemeSurface.tga;
tools/build_ui_assets.py deterministik üretir. ReboundUI panel/button surface,
InputBox texture temizliği/koyu zemin, custom flat Close; planner keycap kalın
Tooltip-Border kaldırıldı, popup ve fontlar uyumlandı; Loadouts input/close aynı.
Üçüncü parti artwork veya addon skin değişikliği yok. Yeni texture için tam oyun
restart önerilir. Simple_flow/planner_ui (native/loadouts/recovery dahil) mock PASS;
canlı görünüm kabulü yok.17dosya hash kurulum backup before-0.24.5-67220596;
web build PASS. Push/oyun girdisi yok.

Sonraki adım: kullanıcı `/rb` ile görsel/atama/Preview denesin; canlı sonuçları
LOCAL_TRIAL'a yaz. Webi eşdeğer akış kanıtlanmadan silme.

## 7 Aralık Git teslimi / kullanıcı kabulü

Kullanıcı 0.24.5 görünümünü göz yormayan ve uygun buldu; bu görsel onaydır,
bütün spec/macro/restore canlı matrisinin kabulü değildir. Git gönderimi açıkça
istendi. Planner900parity, planner_ui, simple_flow, aura_review ve import_payload
kontrolleri PASS; native/loadouts/recovery mock testleri bu zincirde geçti.
ZIP kaynak dosyalarıyla birebir doğrulandı. Kişisel .vscode, SavedVariables,
profiller, build ve backups teslim dışında. Commit/push sonucu git log ve uzak
main ile doğrulanmalı; gelecekteki push için bu izin kalıcı sayılmaz.

## 7 Aralık — web/addon fark değerlendirmesi (uygulama değil)

Kullanıcı kalan web özelliklerini önceliklendirmeyi ve mount sağ tık→ground/flying/
aquatic→macro→tuşsuz Utility fikrini değerlendirmeyi istedi. Kod karşılaştırması
ROADMAP.md'ye işlendi. Sıra: editable saved/current set + ayrı mode drafts;
typed action/Utility model; macro editor+mount presets; portable profile/migration;
keyboard/native preview parity; live context/pet/artifact; practice.
Bar6 bugün spell/flyout kabul eder, arbitrary macro/item kabulü iki tarafta da
YENİ altyapı. Mount type API belgeleri fizibilite desteği, Tauri7.3.5 kabulü değil.
Öneri ilk Rebound mount listesi, sonra istemci sürümü doğrulanmış Journal context
menu; basit mount directaction, conditional seçim macro. Kişisel macro ve dolu
slotları koru, review/create/place combat dışında. Kullanıcıyla öncelik değerlendirme
bekleniyor; bu tur runtime değişimi, kurulum veya push yapılmadı.

## Güncel öncelik teslimi — 0.25.0 set + Utility

Kullanıcı öncelik1/2 uygulamasını istedi; binek/macro authoring sonraya kaldı.
PlannerDB modeDrafts[spec][raid|dungeon], selectedMode ve geriye uyumlu drafts
alias; eski tek draft kendi moduna bir kez taşınır. Reset yalnız açık mod.
Save/Save as oyun yazmadan Review+Save; Loadouts listesinde Edit; Edit active set
son uygulanan Rebound kaydı (manuel oyun değişikliklerinin taraması DEĞİL).
LoadSet atomik dönüşüm; beforeLoad ile aynı mod önceki draft restore. Snapshot
locks/excluded/included/pet/mouse/shared ve parked binding korur. Native/mouseover/
fixed-compact tercihleri reviewed Apply'dan tekrar kaydedilir. Custom/rez macro
prefix/body opaque korunur, ilk yüklemede locked; authoring hâlâ yok.

Utility editörü12slot, arama/paging, spell click/drag, sağ tık clear; Mage travel
menüleri. Utility/key mutual exclusion, locked key ve occupied slot koruması;
Generate utility'yi atlar. Utility-only Export destekli; mevcut Native Bar6
validation/preflight/recovery yolu kullanılır. Genel item/mount/custom-macro
Utility bu teslimde yok; sonraki faz. UI kompakt Utility veya Edit keys→Utility
bar; Saved sets→Edit; Save/Save as; Restore previous draft.

Yeni tools/test_planner_sets.py mode migration/isolation, set round trips, macro
exact retention, malformed atomic rejection, utility constraints/UI, reviewed Apply
metadata ve previous draft restore PASS (mock, no game writes).900parity PASS;
simple_flow/import_payload ve içerdikleri native/loadouts/recovery PASS. Canlı
0.25 akış kabulü yapılmadı.17dosya hash kurulumu, backup before-0.25.0-0abf1b11.
Kaynak/ZIP/webZIP eşleşti; web build PASS. /reload yeterli; oyun girdisi/push yok.
README/FEATURE/STATUS/USER_GUIDE/ROADMAP güncellendi. Git tabanı c56bc10;
0.25.0 ve önceki fark değerlendirmesi yerel, commit/push edilmedi.

## Güncel teslim — 0.26.0 mount ve Utility macro

Kullanıcı binek sağ tık ground/flying/aquatic→Utility ve macro çalışmasını istedi.
Rebound mount picker C_MountJournal.GetMountIDs/GetMountInfoByID collected+hidden
filtreli liste; rol seçimi manual tercih, uçuş yetkisi garantisi değil. Sağ tık
menüsü Rebound listesindedir, Blizzard MountJournal hook yok. 0.26.2 ile seçim ilk
boş Utility slotuna otomatik eklenir; reviewed Apply macro oluşturur/native Bar6'ya koyar.
Smart mount swimming/flyable/ground koşulları, ground zorunlu;255byte sınırı.
Mount name RBM_spellID, smartname gövdehash'i; aynıseçim tekrar macro üretmez.
Farklıseçim yeni macro olabilir; eski macro otomatik silinmez. Macro draft generic
text+equip6/15/13/14 şablonları. Utility'de existingmacro seçip metin açılabilir;
kişisel aynıad farklıbody overwrite edilmez, yeniisim gerekir. Key-bound/replacement
macro editor ve bag picker henüz yok; mevcut imported macro keys korunur.

Utility value artık spellID/flyout string veya {kind='macro',name,body,...}.
Loadouts named-set V5 SLOT:6:n:CUSTOM:namehex:bodyhex ekledi; eskiV1-4 decodekorundu.
MacroPlan typedutility'yi exactbody/capacity/duplicatekontrole katar, Apply creation
sonrası LearningGuide macro Check+place yapar. Native restore/slot ownership mevcut.
Metadata mountChoices ve icon/displayName korunur. Yeni payload Bridge0.26gerektirir.

Yeni tools/test_mount_utility: collected filtering, roles, V5 roundtrip, UI sağtık,
body limits + gerçek addoncode Apply/nativeBar6/reuse/conflict/combat/restore PASS
(mock APIs). Planner900parity, import_payload, simple_flow zinciri PASS. Canlı
mount/flyable/zone testleri YAPILMADI.17dosya hashkurulum, backup before-0.26.0-338e9669;
web build PASS. /reload yeterli. Push/oyun girdisi yok;0.25+0.26 yerel değişiklikler.
Öneriler: sharedUtility profili, çantadan item seçimi/sayı, portableprofiles, sonra
replacement/keymacro editörü. Kullanıcı ayrıca önceliklendirebilir.

## Güncel düzeltme — 0.26.1 koyu tema gerilemesi

Kullanıcı yeni Utility ekranlarında eski WoW görünümünün döndüğünü bildirdi;
öncelik tema, yeni özellik ekleme değil. Kodda UIPanelButtonTemplate Left/Middle/
Right texture parçaları normal texture temizliğinden sonra kalabiliyordu; Input
tekrar skinlemesi kendi backdrop texturelarını da gizleyebiliyordu. ReboundUI
one-time stripping + explicit FontString + NewButton ekledi. Planner/Utility/
Mounts/macrodraft ve bridge/loadouts düğmeleri plain Button; tooltip panel borders
kaldırıldı. Koyu tema ortak factory üzerinden gelir. Önceki0.24.5 görsel onayı
0.26 yeni ekranların kabulü olarak kullanılmamalı.

Yeni test_theme template parçalarının gizlenmesi ve repeated skin sonrası kendi
surface'ının korunmasını mock doğruladı. MountUtility/simple_flow/planner zinciri
PASS. Canlı ekran görülmedi; görsel kabul bekliyor.17dosya hashkurulum backup
before-0.26.1-86a092b3;webbuildPASS. /reload yeterli;push/oyun girdisi yok.


## Güncel çalışma — 0.26.2 görünür Utility ataması

Kullanıcı canlı Utility/Mount/Macro görünümü istedi; bir WoW ana ekranı görüldü,
ancak girdi öncesi kullanıcı başka uygulamaya geçti. Kullanıcı sonrasında açıkça
"oyunu ön plana getirme, başka türlü kontrol et" dedi. Canlı etkileşim durduruldu;
Utility/Mount/Macro canlı ekranları görülmedi, görsel kabul ve gerçek mount Apply
kanıtlanmadı. Önceki canlı kontrol izni bu yeni kısıtlamayı geçersiz kılmaz.

Planner:AddUtility ilk boş slotu kullanır, mevcut aynı kimliği yerinde tutar,
dolu barı reddeder. Mount/Smart mount/Macro draft callback bunu kullanır; artık
ikinci bir slot tıklaması şart değil. Hatalar açık alt pencerede gösterilir.
Utility bağımsız koyu paneldir; arkasındaki tam editör gizlenir. Done kompakt
panele döner. 0.26.3 ile Utility içindeki mükerrer Preview & Apply kaldırıldı;
ana planın ortak Preview/Apply işlemi bütün tuş/macro/Utility atamalarını kapsar. Kompakt panelde dolu Utility ikonları,
slot numaraları ve draft tooltip görünür; canlı cast barı değildir. Var olan koyu
ReboundUI teması üç pencerede ortaktır. Tema görünümü canlı onay bekliyor.

Planner.lua, PlannerUI.lua, TOC ve kullanım belgeleri güncellendi. Mount/Utility
ve tema testleri, içerdikleri loadouts/native/recovery zincirleri PASS (mock).
Yeni testler otomatik yerleştirme, tekrar seçim, dolu bar koruması ve kompakt ikon
varlığını denetler; piksel/görsel test değildir. Git push yapılmadı.

0.26.2 kurulum: 17 kaynak dosyası oyun kopyasıyla SHA256 eşleşti; backup
`backups/before-0.26.2-c1c74ed1`. Dağıtım ZIP kaynakla eşleşti, mevcut web build
ZIP kopyası güncellendi. Oyun reload yapılmadı; kullanıcı yapmalı.


## 0.26.3 — tek ortak uygulama akışı
Kullanıcı ayrı Utility uygulama düğmesine itiraz etti. PlannerUI'dan mükerrer
düğme kaldırıldı; açıklamalar Utility'nin ana planla birlikte uygulandığını söyler.
Ana panel Preview zaten bütün Utility/macro slotlarını içeriyordu; önceki yanıtta
Utility içine girmek gerekiyormuş gibi anlatılması yanlıştı. test_mount_utility.py
ana Preview payload'ında mount ve ekipman macrosunu birlikte doğrular; suite PASS
(mock). Oyun girdisi, canlı kabul ve push yok. Kullanım kılavuzu güncellendi.

0.26.3 oyun kurulumu 17 dosyada hash eşleşti; yedek
`backups/before-0.26.3-0d8059de`. ZIP kaynakla doğrulandı; mevcut web ZIP
kopyası güncellendi. Kullanıcı /reload yapmalı.


## 0.26.4 — Generate serbest S kisitlamasi kaldirildi
Kullanici channel orneginin S icin yasaga donusturulmesine itiraz etti.
Lua Planner.Generate ve Dart Profile.suggest icindeki stationary-only S kurali
kaldirildi. Serbest S her spell turunu alabilir. Hareket parmak maliyeti yumusak
tercihtir; yakin SADWEQRF harfleri uzak tuslardan once gelir. Katman onceligi,
ortak rol tercihleri, kilitler, hareket ve exclusions korunur. Az aksiyon varsa
her bos tusun dolmasi garanti degildir; S artik spell turu yuzunden elenmez.

Dosyalar: Planner.lua, model.dart, recommendation_rules yorumlari, model testleri,
movement audit uretici/raporu, 900 parity fixtures, TOC, dagitim ZIP ve belgeler.
37 model/recommendation testi, 4536 hareket/talent/mouse senaryosu, 900 Lua-Dart
parity ve planner UI/native/loadouts mock zinciri PASS. Web build PASS. Bunlar
canli ergonomi/kullanici kabul testi degildir. Oyun girdisi verilmedi.
17 addon dosyasi hash kontrolu ile kuruldu; yedek before-0.26.4-e452bf5c.
Kullanici /reload -> Generate -> ortak Preview/Apply yapmali; kilitli atamalar
Generate tarafindan korunur. Push yok.


## 0.26.5 — Clear ve tus geri bildirimi
Clear artik yalniz bindings girdisini siler; included tercihine dokunmaz.
PlaceUtility de included=false yazmaz; Generate zaten Utility aksiyonlarini
atlar. Utility'den kaldirilan onceden dahil spell tekrar onerilebilir. Acik
sag tik exclude tercihi korunur. Eski Clear islemlerinin false degerleri manuel
exclude ile ayirt edilemez; hepsi otomatik acilmadi. Eski Excluded girdiler
spell listesinden sag tik ile tekrar dahil edilebilir.

PlannerUI tam klavyede ve kompakt gorunumde mevcut tuslarda kisa mavi overlay,
Pressed kombinasyon/spell metni verir. Modifier capleri, Mouse3/4/5 polling ve
panel ustunde wheel destekli. Metin kutusu odaginda klavye feedback atlanir.
Normal gozlem oyun girdisini iletir; capture modu mevcut davranisini korur.
Tuslar fiziksel basimla yeniden atanmaz. Yeni dugme eklenmedi.

PlannerUI mock testleri Clear->Generate, explicit exclusion, Utility->clear,
keyboard/modifier, focus, mouse/wheel, glow expiry ve no-binding-write denetler.
MountUtility/native/loadouts zinciri PASS (mock). Canli input/gorsel kabul yok;
kullanici oyunu one getirmeme kisitlamasi devam ediyor. Push yok.

0.26.5 kuruldu: 17 dosyada hash eslesti; yedek before-0.26.5-5d8ac01c.
ZIP dogrulandi, mevcut web ZIP yenilendi. /reload kullaniciya birakildi.


## 7 Aralık — eksik analizi ve Destruction mekanik test önerisi
Kullanıcı eksikleri değerlendirmek ve Practice altında private-server talent/
legendary doğrulamasını Destruction ile başlatmanın fizibilitesini istedi.
docs/MECHANIC_TEST_PLAN.tr.md hazırlandı; uygulama henüz YOK. Web practice mevcut,
addon practice/recorder yok. WA trackerlar mekanik doğrulama kanıtı değil.
Details opsiyonel segment/spell karşılaştırması; temel kanıt Rebound ham olayları,
metadata ve sürümlenmiş beklenti kuralları. İkisi aynı client verisine dayanır;
Details toplamı tek başına server doğruluğu kanıtı değil. Belirtilen Legion AddOns
klasöründe Details paketi bulunmadı; 7.3.5 sürümü/API henüz doğrulanmadı.
İlk öneri: kayıt altyapısı -> Backdraft/Empowered Life Tap/Eradication ->
Soul Conduit + sahip olunan legendary -> kapsam genişletme. RNG/gear-stat farkı,
shard cap, event eksikliği ve kaynak sürüm çelişkisi raporda açık ele alınır.
Tauri spell/item sayfaları web aracıyla açılamadı; oranlar tahminen sabitlenmedi.
STATUS/ROADMAP eski Utility/macro/set eksiklik iddiaları düzeltildi, docs index
bağlantısı eklendi. Bu tur kod değişikliği, yeni test koşusu, oyun girdisi,
kurulum veya push yok. Kullanıcıyla tasarımı değerlendirme aşaması.


## 0.27.0 — RB regression checks and first server mechanic experiment
User installed Details and authorized RB completion then server-test development.
Installed Details source: v7.3.5.5572/core130, Interface70300; GetCurrentCombat,
GetCombatId, damage container/actor serial/spell fields inspected locally.
Earlier "Details absent / design only" observation is superseded by this entry.

Added MechanicTests.lua + MechanicTestUI.lua, TOC and ReboundTestDB. One Practice
entry in full/compact planner; one Start/Stop, result history and copy export.
Read-only bounded CLEU/UNIT cast/aura/power recorder; 4000 events/300 seconds,
five histories, context interruption, reload recovery, no auto casts/gear/binds.
Backdraft117828 correlation with Conflagrate and successful Incinerate/Chaos Bolt;
cast intervals, cancelled casts and haste changes handled. Three observations
are only a display threshold, NOT statistical certification. Local talent source
contains a 0% placeholder; no numeric percentage verdict. Artifact traits and
full dynamic aura context not captured; no damage/proc/legendary certification.
Details snapshots are segment context ONLY, not matched test-session totals.
JSON export aliases player/target GUIDs and stores no player/realm names.

RB planner/set/Utility/native/recovery/theme mock chains pass. New mechanic replay
and UI tests pass: prerequisites, ownership, trigger/consumption/cancellation,
haste, invalid event shape, limits, context, history/reload, Details errors and
no-write behavior, JSON decoding/anonymization. No foreground game control,
no live cast/UI acceptance and no push. Remaining RB live matrix is not claimed
complete. Docs STATUS/README/USER_GUIDE/MECHANIC_TEST_PLAN updated.
Next: real Destro Backdraft recording/export, verify event/aura IDs and timing;
then ELT/Eradication and owned legendary, numeric reference validation and A/B.

0.27.0 installed: 19 files hash-matched; backup before-0.27.0-9fa559da.
All Lua sources parse under Lua5.1; ZIP verified, local web ZIP refreshed.
New files/TOC require full game restart recommendation, not agent-controlled reload.


## VMware background access — keyboard verified via MKS
User authorized background VM testing while preserving host foreground focus.
VM encryption and guest credentials were entered manually and remain DPAPI local
under ignored build/vm-access. Never print or commit credentials/screenshots.

Working path (2026-12-07): tools/vmware-access.ps1 Capture uses authenticated
vmrun captureScreen. tools/vmware-mks-probe.py uses installed vmcli MKS through
pywinpty/ConPTY; vmcli rejects redirected stdin but accepts a real pseudoterminal.
The helper decrypts the saved VM password through a private subprocess pipe and
answers the console prompt without logging raw console output or secret argv.
pywinpty 3.1.2 is installed only in ignored build/vm-access/python-deps.
Run under the real host user (sandbox require_escalated for DPAPI), no Windows
Administrator/UAC elevation needed for the successful MKS test.

Verified: query exits 0; test-key sends MKS sendKeySequence a, exits 0; fresh
capture shows one a in Notepad, status bar 1 character, caret column 2. Host
foreground was not activated. This proves background single-key delivery and
capture, NOT mouse control, all chords, WoW input or live addon acceptance.
No Codex install inside VM needed for this verified keyboard/capture route.

Failed path: vmrun typeKeystrokesInGuest reports host permissions with and without
guest credentials; user RunAs attempt also failed. Do NOT repeat that command or
assert admin elevation fixes it. VMAuthdService Running. No security settings,
groups, persistent elevated broker, game files or host foreground changed.
Probe now supports a small allowlist of key actions, 20s timeout, no raw PTY
output. In this vmcli build sendKeySequence takes literal text: 'enter' typed
letters and opened a spec panel; sendKeyEvent 40 0 did not open chat. Literal
CR via sendKeySequence DID open WoW chat; '/rb' was visually verified before
CR submission. WoW rejected /rb because the addon was absent, not a UI bug.

2026-12-08 guest installation: active game C:\Games\Tauri\Legion\Wow-64.exe,
Destruction observed. Rebound and Details initially absent. Installed repository
Rebound 0.27.0 and host's existing Legion-compatible Details family (16 addon
directories) with no-overwrite and archive traversal guards. All 408 guest file
SHA256 values match the source manifest; no extra files. No SavedVariables or
profiles changed. Turkish guest regex case-folding rejected a legitimate addon
name; fixed validation to case-sensitive regex before extraction. InspectGame
confirms Interface70300 / Version0.27.0 and Details present. Host focus untouched.
User restarted guest WoW and logged in. Live /rb now opens the compact dark
planner successfully, with Practice and Utility visible; DRAFT contains only
movement keys (fresh guest profile). Details Damage Done window visible. No
Generate/Apply or binding/profile changes performed. User clicked Practice;
live screenshot confirms shared dark Practice / Server mechanics panel, all four
bottom buttons visible, 'No test recorded yet', no visible error dialog. Host
focus preserved. User explicitly confirmed Rebellious Felguard is the training
dummy and authorized agent-driven casts; this supersedes manual-cast requests.

2026-12-08 LIVE TEST completed by agent: /rb test start/stop subcommands added to
ReboundBridge.lua, deployed with backup; controlled /cast Incinerate and
/cast Conflagrate sent via background MKS, no host focus. Saved recording copied
to ignored build/vm-access/mechanic-saved.lua after stop + reload. 185.542 seconds,
640 events, 3 Conflagrates, 9 Incinerates, no issues, status stopped. Each Conflag
applied Backdraft117828 with 2 stacks; first Incinerates produced 3 removals to
1 stack. Three remaining auras expired about 10s after application; slow command
transport pushed second casts near expiry. 4 baseline/5 buffed timing samples,
but variable procs/haste and cast-event latency prevent certifying 30% reduction.
No confirmed server bug in this limited test; two-consumption-before-expiry and
Chaos Bolt branch remain unverified. Details read-only adapter loaded.

Fixed genuine addon UI issue: recording state incorrectly said conditions changed;
now Recording / collecting evidence, actual dirty sessions still incomplete.
Haste display rounded to 2 decimals. MechanicTests.lua deployed with backup and
reload. Synthetic regression test added, full existing chain passed. /rb test
opens results; start/stop record only, addon itself never auto-casts.
Control transport needs separate chat-open and command calls (>=500ms wait);
combined CR+text lost leading characters, caught/cleared before submission.
Literal backspace works; literal ESC returned failure. Mouse still unverified.
Report: docs/BACKDRAFT_VM_TRIAL_2026-12-08.tr.md. Next improve transport timing
and capture planned client cast interval before strict numeric certification.
No push. Detailed diagnostic history is in docs/LOCAL_TRIAL.tr.md.

## Current Destruction test handoff — 8 December 2026

User requests comprehensive Destruction checks before Affliction. VM is controlled
in background with existing vmware-access.ps1 / vmware-mks-probe.py; never steal
host focus or reposition the mouse. User positioned cursor over four Rebellious
Imp AoE dummies (NPC102052). No push authorized or performed. Preserve dirty tree,
personal .vscode, profiles, raw SavedVariables and credentials outside commits.

Current code: generic Destruction recorder, planned pet/target transition modes,
owned summon events, channel timing, HP/absorbs, charges/cooldowns, raw resource
and energize suffix, per-state target association, explicit diagnostic talent
backup/restore. Updates deployed individually to VM with backups; release ZIP
not refreshed in this test session. Synthetic mechanic/UI chain and analyzer
regressions passed; this is not live acceptance of every mechanic.

Live reports and current gaps:
- docs/DESTRUCTION_COVERAGE.tr.md: all21talents, measured vs pending.
- docs/DESTRUCTION_EXTENDED_TRIAL_2026-12-08.tr.md: single-target talent/resource,
  absorb, pet, cooldown results; sample-size and simulation limits.
- docs/DESTRUCTION_AOE_TRIAL_2026-12-08.tr.md: four-target test and early aura loss.
- docs/LOCAL_TRIAL.tr.md: historical run details. Earlier stat/Immolate reports
  retain full numbers; do not repeat setup or mislabel the T19 sim sample.

Key results: CDF3channels/45hits; Eradication7s; SoulConduit2refunds/10spent
(not probability certification); DarkPact cost/400%absorb plus versatility
matches; DemonSkin1%HP/s and20%cap observed; Shadowburn5fragments; SoulHarvest
oneImmolate16s; WreakHavoc25sCD vs45sbaseline. Chrono860 live6574haste matches
SimC6573.85. SimC735-02/build25901 vs game26972; no matched fullDPS profile.
Rift log amount0 despite raw+3fragments repeated: log limitation, not failed
resource generation. No all-mechanics-pass or confirmed gameplay-bug verdict.

AoE: each of4Imp received3Incinerates; Cataclysm4hits/4Immolates; RainOfFire
5hits/target; Shadowfury4IMMUNE. Havoc copied Conflagrate to second target.
IMPORTANT: off-target Immolate removed after3.9–4.92s, Havoc after6.747s and
3.948s. CB arrived later, so its missing copy is NOT evidence of broken Havoc.
Follow-up below confirmed reset transitions and tested a pet-maintained target;
these earlier failed copies must not be presented as a Havoc defect.
Analyzer targetAuras now shares anonymous damage target aliases.

### Current continuation: reset investigation and remaining dummy tests
User restricts further testing to dummies; defer kill/CC/incoming-damage tests.
Reset26: off-target combat ends + aura removed, then health restores to full.
PetHavoc27: Imp keeps target active, Havoc full10s; pet passive then reset.
FocusHavoc29: oneCB successfully copied to2targets within Havoc. Early missing
copies were confounded by reset/late arrival, not a confirmed spell defect.
Roaring28:2Conflag + refresh; damage trend present, coefficient not certified.
HarvestCDF30:2Immolates =>SoulHarvest20s; CDF15hits on each4targets=60hits.
See docs/DESTRUCTION_RESET_TRIAL_2026-12-08.tr.md; raw ignored build/vm-access.

Current continuation: runs38–52 completed; restoration verified in run53.
Rain41/42/45 and Roaring28/51 show repeated reference mismatches. Rift guardians
all3 variants observed; full hits approx15% above local735-02, normalImp matches.
52CDF15primary/45splash ~half damage, Harvest1Immolate16s, DrainLife12ticks
6x grossheal. Detail: docs/DESTRUCTION_COEFFICIENT_TRIAL_2026-12-08.tr.md.
Original7 talentIDs196406,235157,30283,196408,111400,108503,196447 restored
and run53 confirmed original7, backupPending=false, pet=false, fullHP2427121. No gear/bindings
changed. No push. Affliction not started; no blanket spec acceptance.
Artifact capture command /rb test artifact inspects equipped weapon only;
captures rank/relic/tooltip evidence without spending AP or inserting relics.
897 Scepter,35points,tier1; MasterOfDisaster5(+2),FireAndFlames4(+1).
Actual Troll/stat/rank-matched local SimC coefficient fixture now exists under
ignored build/vm-access/simc-reference, not a matched fullDPS/HP profile.
Incinerate haste-normalized planned cast1.84s matches effective rank4.
Rain41/42:6ticks each;42Imp kept primary combat active, no reset duringeffect.
Berserking45:38.7394%haste,5ticks; localSim bothhastevalues8ticks. Reproduced
dummy-scene reference mismatch; no blanket Destruction pass/Affliction switch.
GetItemStats artifact values are base/unscaled. Weapon13623int resolved:
SimCdebug has2110+11513; JSON summary exposes only11513, not serverstatbug.
Fullgear/ref relic/rank fixture WITHOUT stat overrides now matchesSP/int36654,
ratings6561crit/6854haste/6154mastery/1287vers; HP differs1rounding. An'she
bonus604 must be included for926haste. Nightwell3000 source=head/shoulder2set.
LordFlames47: previous226802 expired600s after43, nextInfernal3extras;44within
ICD noextras.43terminated on unplannedpettransition;47explicitpetmode clean
apart from declaredpettransition. Never label43 a clean fullsession.
Soulsnatcher effective3rank9%, SoulConduitDestro15% (spec modifier-5), not
genericdescription multiplications.46SoulSnatcher1shard,CoC4buffs/3consumed
crit, EternalStruggle6s/Devourer15s observed. Proc probabilities unproven.
Rift46/48/50:85uncapped Incinerates,2early charge gains at cast completion in50.
DimensionRipper functional; exact5%rate unproven. tools/analyze_rift_charges.py
separates natural45s charge/capped casts. First zero-proc samples not a bug.

Run34 clean201.75s/41Incinerate: largest matched cell9baseline/16ELT ratio1.05551.
Run36 reversed order clean253.6s/41Incinerate: largest10/10cell ratio1.11930.
First low effect did NOT reproduce; do not claim ELT5%bug or exact10% acceptance.
Client descriptions235156/235157 both say10%; localisolatedSim1000iterations
noncritmeans135081/148590 ~1.10001 (not matched fullcharacterDPS).
Initial reverseAB failed Start after DrainLife combat; interrupted and discarded.
Corrected36 started only after Recording visually verified. Reports keep both.
Run35 SupremacyInfernal+LordFlames3extras, ownedmelee/AoE observed. Cleanup done.
Run31 petDarkPact cost242712/absorb997153, playerHP unchanged. Run32 Shadowburn
2charge then3rdrejected, Rift3then4threjected. Run33 uncapped CB mana64988->449988
exact385000=35%maxmana, furtherregen separate. Raw ignored build/vm-access.

Recorder samples target/focus/nameplate/pet HP/combat/debuff250ms, deduped,
capped. Runtime cache excluded from export. Mana, ownedguardianSWING_DAMAGE,
client spellDescriptions added. Export GUID map keys also anonymized. Latest
module deployed with backup and finalreload. Synthetic samplerdedup/privacy,
foreignmelee exclusion/reset/analyzer and mechanic/UI chain passed; diffcheck
passed. Not blanket live certification. Release ZIP not refreshed; no commit.

Next meaningful work (dummy-only): resolve reproduced Rain/Roaring discrepancies
and Rift+15% reference difference; enlarge strict Eradication/proc distributions,
CDFcancel/partialtick boundaries. SoulHarvest36s cap needs6targets, current4
cannot certify. Owned artifact/relic inventory and fullgear stats now checked;
rank0traits/unavailable items remain untested. Non-dummy kill/CC/incomingdamage
explicitly deferred. No Affliction while Destruction full acceptance is unmet.


### Rain of Fire report package — 8 December 2026
User requested shareable video/report. Prepared docs/RAIN_OF_FIRE_BUG_REPORT.en.md
and ignored build/bug-reports/rain-of-fire-report.zip: English report, two portable
SimC profiles/original outputs, selected anonymized evidence.json, SHA256 hashes,
24s1280x720MP4. Video is explicitly a LOG ANIMATION, NOT gameplay footage;
previous trials had no screen video. Uses actual primary-target timestamps from
42/45, shows SimC count8 as static reference (no invented simulation timing).
25/37.5% describes missing tick opportunities, not measured overall DPS loss.
SimC25901 vs client26972 and static-haste approximation disclosed. MP4 decoded
288frames/24s; preview checked. No game interaction, upload, commit or push.


### Completed: actual Rain of Fire gameplay video — 8 December 2026
Actual VM footage replaces the rejected log animation. New deliverable:
build/bug-reports/rain-of-fire-gameplay-report.zip (42.1MB); combined actual
rain-of-fire-gameplay.mp4 is72s/1360x940, two complete36s clips, no speed changes.
ElvUI/WA/Details off, names/chat hidden, live CLEU42223 panel via temporary
observer in Rebound (NOT native Combat Log tab). Observer source included.
Baseline20.6431%cast-haste6hits; Berserking38.7396%5hits. Both have post-cast
haste procs: NOT fixed-haste isolation. Earlier42/45 logs remain separate.
Second selected target is adjacent full-health dummy in unchanged groundarea.
All11displayed amounts independently matched native WoWCombatLog rows;
redacted excerpts included. Videos fully decoded and start/mid/end inspected.
Docs/RAIN_OF_FIRE_BUG_REPORT.en.md updated. Oldanimation not innewZIP.
Original module/Toc restored and checked; original addon flags0/2 restored;
all15AddOns.txt byte-identical after reverting explicit default-enabled entries.
Display CVars/logging restored through savedstate, pet sacrificed/buff cancelled,
original talents/gear unchanged. OriginalUI visually verified before guest
interactive session became unavailable; remainingfilechecks backgroundonly.
Temporary captureState remains inactive/restored in SavedVariables for audit;
original module no longer loads observer. Guestbackup retained at
C:/Users/Public/ReboundCaptureBackup-20261208. Helpers ignored build/vm-access;
capture-guest.ps1 now NONinteractive forfileops. Recording needs -interactive
VMconsole (never hostfocus). No public upload, commit or push.


Latest video delivery supersedes previous package: user requested Class Hall
strip and Windows activation watermark removed. Both actual source recordings
spatially cropped x0/y28/w1000/h912; combined72s timing unchanged, all CLEU text
and dummy impact area retained. No gameplay input or settings changes this turn.
Final video build/bug-reports/rain-of-fire-gameplay-clean/rain-of-fire-gameplay.mp4;
new package build/bug-reports/rain-of-fire-gameplay-clean-report.zip. Report
and hashes updated. Original uncropped videos retained locally outside newZIP.
Full ffmpeg decode passed; sampled cropped frames visually inspected.


### Native Combat Log video completed — 9 December 2026
User requested native unchanged Combat Log, no pet, overhead name hidden,
ClassHall/rightWindows cropped. Final accepted clip is the 08:45:04.028 cast,
NOT the subsequent failed08:50cast or latestretry. Initially thought its disklog
missing; later read proves buffered original rows existed. Corrected diagnosis:
delayed disk writes, not evidence that logging stopped. Video first8 and later16
visible damage amounts match originalrows exactly. One5740cast,24damage42223,
6per4targets at +.985,1.990,2.984,3.949,4.949,5.931sec. SelectedGUID endingC54B6
has no intermediate aura removal (04.358–10.859); othertargets have aurachurn.
SimC735-02 reference onecast8ticks; SP37105,19.21startinghaste. Reference is NOT
fullgear/procreplay or fullDPScomparison. Report discloses DBC/targetlevel/procs.
Files: docs/RAIN_OF_FIRE_NATIVE_REPORT.en.md; ignored deliverable folder
build/bug-reports/rain-of-fire-native and rain-of-fire-native-report.zip.
36s1000x912crop, actualnativeChatFrame2, no customCLEUpanel; no testpet/Sacbuff.
Mountedpasserby appears briefly (notplayerpet); retained/disclosed, not editedout.
Rawexcerpt same08:45cast, originalselectedplayerlines unchanged. JSONgrouping,
SimCinput+actualoutputs, SHA256manifest included. FullffmpegdecodePASS; sampled
start/damage/endframes visuallyinspected. Originaluncroppedvideoretainedlocal.
RESTORED: originalMechanicTests.lua/Toc hashverified,15AddOns.txt exactbackupmatch;
originaladdons/CVars/font/fading/logging restored, Sacrificebuff restored (60m
visible), nativeChatFrame2 redocked and General selected; finalElvUI screenshot
confirms nooverlay. Temporaryone-shotredock removed and reloadcompleted.
Backup C:/Users/Public/ReboundCaptureBackup-20261209 preserved. No hostfocus,
no push/upload. Earliercustompanelvideos are superseded for this delivery.

9 December reviewed delivery supersedes native ZIP for sharing:
build/bug-reports/rain-of-fire-reviewed-report.zip (17files), presentation
rain-of-fire-reviewed/rain-of-fire-explained.mp4 (88seconds,1000x912,15fps).
User asked remove Firestorm: absent from reviewedreport/video/ISSUE. Only
Blizzard26Sep2016 and BrusalkLegion7.1.5 quoted+linked. Sourcequotes verifiedonline.
Timeline0intro/8sources/20native36s/56result/66earlier5tick/80conclusion.
No counter/replacementlog overgameplay; raw36s alsoincluded. Explanatorycards
clearlyseparateeditorialcontent fromnativefootage. Fullffmpegdecode1320frames88s
PASS; source/highhaste/gameplayframesvisuallyinspected. Silentvideo, external
SRT contains fullsourceURLs, reporthasclickablelinks.
Recovered original8Dec17:30:36.136 castfromnative-rain-log-verified.txt:5damage
rows onselectedGUID, amounts55751/57322/117280/57067/60016 matchobserverexactly.
Aura17:30:36.385–42.055 nointermediateremoval. Startinghaste38.7396fromobserver;
petpresent and laterprocs. Shared15s originalplayer-sourcedexcerpt unchanged,
separatesummaryJSON+highhasteSimCinput/output. Earliercustompanelclip excluded;
5tickshownaslog-evidencecard, NOT freshnativevideo. Specificproc causality and
serverrootcause remainunproven. README ISSUE.en.md iscopyableissuebody. Updated
docs/RAIN_OF_FIRE_NATIVE_REPORT.en.md; hashes/ZIPchecked. No livegamecontrol,
no newcapture, no publish/push. Originals/backups preserved.


9Dec final gameplay-only delivery replaces explanatory-card video:
User explicitly wants actualpets-free5tick footage and shortidlecuts, noexplain.
Fresh09:23:48.530cast recorded in28srealVMvideo native-high-game.mp4. Passive
castaudit:37.0941619873haste,berserkingtrue,petfalse,SP37105. Disklog flushed on
/logout; reentered samecharacter immediately. Exact20damage42223rows=5each4targets;
selectedC54B6aura48.812–54.484 nointermediateremoval. Source and displayedfirst4
61266/108970/63995/55200 plusremaining16match. Laterprocs/Berserkingexpiry remain
confounders; nofixed-haste orspecificproc-causeclaim.
New deliverables build/bug-reports/rain-of-fire-short-report.zip (16files),
rain-of-fire-short/rain-of-fire-comparison.mp4 (~20.33s,1000x912,15fps): baseline
first~10.5sec thennewhighhaste~10sec, nocards/counters/customlog/pet. Bothfullcast
intervals retained atnormalspeed; onlyidleedges andtop/rightcrop. Originalsources
preserved. RevisedREPORT/ISSUE and2rawlogexcerpts/summaries,SimCinputs/results.
SimC newBerserkingprofile with6328haste explicitlycasts racialthenRoF:1cast8ticks
verified. EarlymistypedAPLruns hadnocast andwerereplaced; onlyverifiedoutputs
packaged. Blizzard+Brusalk quotationslinked; Firestormabsent.
Restorecomplete: originalmodule/Toc hashcheck,15/15Addonconfigs matchfresh
ReboundCaptureBackup-20261209-high; nativechatredocked,normalElvUIverified.
FirstSacrestorefailed0shards; afterreloginConflagrate thenSummonImp/Sacrifice
succeeded (60minDemPower anddeadpet visible). Noactivecapturehelperloaded.
Fullfinalvideodecode305frames20.33sPASS, native/highframesvisuallychecked.
Nohostfocus,publish,push. Docs/RAIN_OF_FIRE_NATIVE_REPORT.en.md current.


9Dec CURRENT DELIVERY: fresh Rain of Fire footage completed after isolating
periodic screenshot observer. DX11 alone did NOT fix stutter. Host pythonw
command_bridge.py (Documents/Codex/2026-10-20/7/bot, PID16296) polled VM screenshot
every~2.7s; stopping only it removed .33-.37s pauses. Remains stopped intentionally;
do not silently restart it during captures. Timer probe now writes [] correctly.
New full raw videos build/vm-access/rain-smooth-baseline.mp4 and rain-smooth-haste.mp4
have max gaps .100/.0667s, no>150ms gaps/repeated runs. No interpolation or retiming.
Deliverable build/bug-reports/rain-of-fire-smooth/comparison-extended.mp4 ~26.6s,1360x912;
first12s baseline then Berserking. Full native buff area retained, native combat
log, no pet or Demonic Power, no cards/counters. Cropped desktop/ClassHall top
and trimmed only idle edges. ZIP includes logs, GUID counts, SimC and report.
10:06:35.915 cast:haste19.2122%,24hits=6each4targets. 10:07:37.310 cast:
haste37.0941%,Berserkingtrue,20hits=5each4targets. Bothpetfalse,SP37105.
Fresh logs have aura resets/reapplications; explicitly disclose, do NOT claim
reset-free controls. Earlier09:23 uninterrupted C54B6 evidence included separately.
Docs/RAIN_OF_FIRE_NATIVE_REPORT.en.md updated with fresh evidence/limits.
Final794frames~26.6s full decode and frame timing PASS; cropped buff frame and
full raw contact sheets visually inspected. User visual acceptance still pending.
Restoration complete: /rbperf restore then /rbnative restore; originalmodule/Toc
from ReboundCaptureBackup-20261209-smooth restored, addonconfigs15/15match after
removing only extra enabled-default lines. NormalElvUI and60minDemonicPower
verified; temporary observer module removed; ElvUI tutorial Hide clicked.
VM still running DX11 override (VulkanFALSE,DX12FALSE,DX11TRUE), original backup
build/vm-access/renderer-original-vmx.txt. Override is NOT necessary/proven fix;
revert only three keys at a later normal shutdown, not suspend resume (GPUstate
incompatibility). Hostfocus preserved; no security/hypervisor changes or push.

9Dec video pacing revision: user rejected immediate cut after final ticks.
Extended baseline raw range3–15s and haste3.4–18s, retaining approx4–5s real
post-hit footage each; no added stills or internal edits. Updated comparison.mp4,
comparison-extended.mp4, ZIP, reports and hashes. No game interaction this revision.


## 10 Aralık 2026 — yerel durum denetimi

Kaynak sürümü0.27.0, main HEAD c56bc10; uzak fetch/push yapılmadı. Çalışma ağacında
çok sayıda teslim edilmemiş değişiklik var. Kaynak/ZIP byte karşılaştırmasında
MechanicTests.lua, MechanicTestUI.lua ve ReboundBridge.lua farklı; ZIP güncel değil.
Bu rapor isteğinde ZIP veya ürün kodu değiştirilmedi.
Yeniden çalıştırılan test_mount_utility.py (bağımlı planner/set/import/restore zinciri),
test_mechanic_tests.py ve test_theme.py geçti. Bunlar mocked/synthetic kontroller;
yeni oyun içi kabul veya bütün-spec testi değil. Canlı oyun kontrol edilmedi.
En büyük açıklar: dağıtım eşitleme; set/spec/restart/restore/combat canlı matrisi;
addon portable editör profili, key-bound/replacement macro authoring, bag item
picker, ortak Utility, TR/EN native planner parity; all-spec WA özel mekanikleri;
oyun içi speed/accuracy practice. Server-test altyapısı kayıt+export ve Backdraft
odaklı ilk deneydir; bütün talent/legendaryler için otomatik karar/sim karşılaştırma
ürünü değildir. Destruction açık bulguları sürüyor, Affliction testine geçilmedi.
Roadmap başlığı0.26.0 ve bazı tarihi kabul notları güncel kaynak0.27.0 gerisinde.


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

Changed source: ActionSlots.lua(new), Planner.lua, LearningGuide.lua, Loadouts.lua,
TOC0.28.0. Tests:test_action_slots.py(new), test_planner_ui.py role-default expectation.
Local host C:/Repositories/Tauri/Legion/Interface/AddOns/ReboundBridge updated with
source files; old code backed up under ignored build/local-backups. WTF untouched.
VM addon not updated this turn; no game input/profile Apply, no push. Download ZIP
regenerated from all current sources, closing the stale-mechanic-files discrepancy.
