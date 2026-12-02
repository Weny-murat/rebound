# Git öncesi yerel deneme — 0.15.4

Amaç: mevcut web sürümünü ve oyun aktarımını küçük, anlaşılır bir örnekle denemek.
Bu deneme Git push veya yayınlama işlemi değildir.

## Hazırlık

- Web: `http://127.0.0.1:8085`. Ctrl+Shift+R ile güncelleyin.
- Mevcut taslağınızı **Profile & downloads → Download JSON** ile yedekleyin.
- Otomatik kayıt her spec/Raid-M+ için tek taslak tutar. Ad değiştirmek ikinci
  taslak oluşturmaz. Yalıtılmış deneme için aynı tarayıcıda `http://localhost:8085`
  kullanılabilir; bu adresin ayrı yerel kaydı vardır.
- Oyun için **Download addon** ile Bridge 0.15.4'yi alın. ZIP içindeki
  `ReboundBridge` klasörünü `Interface/AddOns` altına yerleştirip WoW'u yeniden başlatın.

## 1. Web: Destruction

1. **Warlock · Destruction**, **Raid**, set adı `TEST Raid` seçin.
2. **Talents** içinde kullandığınız talentleri seçin. Artifact onay kutusu olmamalı.
3. Incinerate'i kolay bir tuşa atayın ve kilitleyin. **Generate recommended layout**
   düğmesine basın: aynı tuşta kalmalı, diğer öneriler kilitli tuşu kullanmamalı.
4. **Demonic Gateway** ve **Ritual of Summoning**'i Bar 6'da iki ayrı yuvaya bırakın.
   Tuşları kaldırılmalı. Generate sonrasında Bar 6'da ve tuşsuz kalmalılar.
5. JSON indirin; sayfayı yenileyin. Kilit ve iki Bar 6 yuvası korunmalı.
6. **Dungeon / Mythic+** seçin, adını `TEST M+` yapıp bir atamayı değiştirin.
   Raid'e dönün: Raid taslağı önceki haliyle gelmeli. İndirdiğiniz JSON'u yükleyerek
   aynı atama ve kilitlerin geri geldiğini kontrol edin.
7. **Copy to WoW** çıktısını inceleyin. İki click-only spell için `SLOT:6:...`
   satırları bulunmalı; Gateway/Ritual için doğrudan tuş satırı bulunmamalı.

## 2. Web: Mage menüleri

1. Bir Mage spec'i seçin. Aramada **Teleport** ve **Portal** tek giriş olarak
   görünmeli; şehir şehir liste olmamalı. Track ekleri bulunmamalı.
2. İkisini Bar 6'ya koyun. Bu sürümde menülere web'den klavye tuşu atanmaz.
3. Export `REBOUND_SET:3:70305` ile başlamalı ve `FLYOUT:TELEPORT` /
   `FLYOUT:PORTAL` satırları içermeli.

## 3. Oyun: küçük import ve geri dönüş

1. Destruction karakterinde savaş dışında `/rb → Client report` açın. Bridge
   sürümü 0.15.4 görünmeli. Raporu saklayın; spell'in listelenmesi öğrenildiği
   anlamına gelmez. `learned`, `known`, `usable`, `catalogAction` alanlarını inceleyin.
2. **Import text** içine TEST Raid çıktısını yapıştırın. **Preview → Sets**.
   **Native bars** açık olsun. **Review / Save** ile inceleyip ikinci kez kaydedin.
3. **Apply TEST Raid**: Incinerate tuşunu ve Bar 6'daki Gateway/Ritual konumlarını
   kontrol edin. Tıklamayla kullanımda oyunun hedef/party/katılımcı koşulları geçerlidir.
4. F8 ana barları gizlemeli; Bar 6 görünür ve tıklanabilir kalmalı. Tekrar F8 ile açın.
5. TEST M+ setini de aktarıp kaydedin; Raid → M+ → Raid geçişini deneyin.
   Talent değişiklikleri için oyunun izin verdiği bölge/tome koşullarını sağlayın.
6. **Restore previous set** ile önceki sete dönüşü kontrol edin. Ayrı olarak
   **Restore last import** tuş/slotları; **Restore native layout** ilk native
   yedeği geri getirmeli. Bu üç düğmenin amaçları farklıdır.
7. Mage karakteriniz varsa kendi spec'inin menülü setini aktarın. İki native menü
   açılmalı, yalnız öğrenilmiş hedefler görünmeli. Mage yoksa bu testi bekliyor olarak bırakın.

Manuel Bar 6 aksiyonuyla veya o yuvanın mevcut tuşuyla çakışmada addon durmalıdır.
Beklenmeyen sonuçta diğer denemelere geçmeden mesajı ve import metnini saklayın.
Talents kısmen değişmişse önce oyun içindeki gerçek seçimi kontrol edin.

## Sonuç kaydı

[Deneme kaydı](local-trial-results.md) otomatik, tarayıcı ve oyun sonuçlarını ayrı
tutar. Başarısız adım için: adım numarası, beklenen/görülen sonuç, spec/talent,
Bridge sürümü ve mümkünse Client report yeterlidir. Gerçek oyun kontrolleri
geçmeden çalışma tamamıyla doğrulanmış sayılmaz.

## 1 Aralık 2026 — Bridge 0.15.5 canlı kontrol

Kurulu addon önce `backups/before-0.15.5` altına yedeklendi, kaynakla eşitlendi;
eski DesktopImport.lua kaldırıldı. İndirilebilir ZIP ve yerel web derlemesi yenilendi.

Destruction / MDung üzerinde gözlenenler:
- `/rb` menüsü açıldı; eski Load desktop düğmesi yok.
- F8 öğrenme barlarını gizledi, sağdaki click-only Bar 6 açık kaldı;
  ikinci F8 öğrenme barlarını geri getirdi (savaş dışında).
- Bar 6 Create Healthstone cast'i tamamlandı. F ile Life Tap canı düşürdü;
  Shift+E taşı kullandı, can doldu, kullanım 3 → 2 oldu ve cooldown göründü.
- Saved sets → Apply MDung başarılı; Restore previous set talent onayından
  sonra tekrar Active set: MDung durumuna döndü. Bu aynı set kontrolüdür;
  farklı talentli Raid/M+ geçişini veya spec yedeklerini kanıtlamaz.
- Client report artık aktif kitap/pasif/diğer spec/pet ayrımını yapar.

Otomatik doğrulama: test_bridge.py, test_loadouts.py ve test_binding_labels.py
başarılı; Flutter web derlemesi başarılı. Flutter kaynak kodu değiştirilmedi.
Kalan: farklı talentli setler, spec A→B→A, combat F8 kuyruğu, gerçek mouseover rez,
Mage flyout, meslek/ırk/pet kapsamı ve fiziksel klavye/mouse kontrolleri.
WeakAuras ve CI bu turda ele alınmadı. Commit/push yapılmadı.

Yeni rapor `/reload` sonrası oyunda açıldı: katalog dışı aktif kitap adayları
686 Shadow Bolt, 5019 Shoot, 6603 Auto Attack, 26297 Berserking ve
195710 Honorable Medallion. Pet yok; pet kitap slotu 0. Berserking ırk kapsamı
açığını doğruluyor; diğer girdiler otomatik öneriye eklenmedi. Yeni rapor kodu
çalışmasına rağmen GetAddOnMetadata sürümü bu açık oturumda 0.15.4 kaldı;
diskteki TOC 0.15.5. Tam istemci yeniden başlatma sonrası sürüm etiketi tekrar
kontrol edilmeli; `/reload` TOC metadata yenilenmesini kanıtlamıyor.

## 2 Aralık 2026 — Bridge 0.16.0, arka plan çalışması

Kullanıcının isteğiyle açık oyuna odaklanılmadı ve klavye/fare girdisi gönderilmedi.
Bu bölüm gerçek oyun kabul testi değildir.

- `/rb → Character spells` oyuncu/genel, meslek kitabı ve mevcut petin aktif
  girdilerini kopyalanabilir metin olarak verir. Pasif/gelecek seviye/başka spec/
  gizli sekme ve flyout hedefleri alınmaz.
- Web'de Character spells → Review spellbook → Add optional eklendi. Yanlış spec,
  bozuk/yinelenen satırlar ve macro koşul/komut eklemeleri reddedilir.
- Oyuncu girdileri isteğe bağlı spell, pet girdileri manuel cast makrosu olur.
  Tuşlar/kilitler korunur; JSON ve reset sonrası otomatik öneriye girmezler.
- Katalog dışı Bar 6 spell'i için aynı spec'in güncel oyuncu/meslek kitabı kontrol
  edilir. Pet makroları hâlâ key-only; tarif/envanter/tinker taraması yok.
- 84 Flutter testi, flutter analyze, dört Lua test scripti ve web build geçti.
  Bunlar gerçek cast veya pet/profession API kabulünü kanıtlamaz.
- Kurulu addon `backups/before-0.16.0-2026-12-02` altına yedeklendi. Güncel
  dosyalar arka planda kopyalandı; yeni dosyalar için tam WoW yeniden başlatma gerekir.

Kalan canlı kontroller: farklı talentli M+/Raid geçişi, spec A→B→A ve binding-set
izolasyonu, combat F8 kuyruğu, mouseover Soulstone/Raise Ally, Mage seyahat menüsü,
mount/potion/ekipman şablonları, fiziksel TR Q/mouse tuşları ve yeni Character spells
aktarımı. Kaynak replacement varyantları uygun spec'lerde doğrulanana kadar
otomatik kataloğa eklenmedi. WeakAuras/CI ertelenmiş durumda; commit/push yok.

## 2 Aralık 2026 — web karakter kütüphanesi düzeltmeleri

Kullanıcı canlı kontrollerin beklemesini ve arka planda devam edilmesini istedi.
Oyuna odak/girdi gönderilmedi; addon kaynakları bu turda değişmedi.

- Yeni spellbook incelemesi, önce eklenmiş ama bu export'ta olmayan aksiyonları
  ayrı uyarıyla gösterir. Eksik görünmek otomatik silme veya kullanılmazlık kanıtı değildir.
- Tek tek Remove seçilen aksiyonun binding/enabled/öneri/Bar 6 kaydını temizler;
  diğer atamalara dokunmaz. Kilitli atama kaldırılmaz; JSON geri yüklemede kaldırılan
  karakter aksiyonu yeniden eklenmez.
- Kullanıcının değiştirdiği pet makrosu otomatik içe aktarılmış aksiyon olarak
  silinmez. Aynı makro adında farklı gövde varsa ekleme durur, mevcut makro korunur.
- Yapıştırılan export düzenlenince önceki inceleme iptal edilir; tekrar Review gerekir.
- Flutter analyze temiz, tüm 86 test geçti. Log: build/remaining-fixes-tests-2026-12-02.log.
  Yerel web derlemesi yenilendi. Bu değişiklikler henüz commit/push edilmedi.

Kalan kapsam değişmedi: gerçek set/spec/combat/rez/flyout/physical-input kontrolleri
ve şüpheli replacement varyantları canlı doğrulama bekliyor. WeakAuras ve CI önceki
kararla ertelendi. Undo/history, reach preferences ve practice progression yol
haritasındaki sonraki ürün özellikleridir; bu test kapanışının tamamlandı ölçütü değildir.

## 2 Aralık 2026 — yerleşim sürekliliği / Bridge 0.17.0

- Yeni profillerde Fixed ElvUI positions açık. Ana barlar 12 sütun, Normal/Shift/
  Alt/Ctrl satır yükseklikleri sabit; boş satırlar görünmez ama yerleri ayrılır.
  S ve modifier+S ilgili barın 12. düğmesinde kalır. Ek tuşların kapasiteye göre
  slot seçimi bu garantinin dışında; Bar 6'nın bağımsız kullanıcı konumu korunur.
- Compact seçeneği eski sıkışık satır düzenini korur. V4 set zarfı LAYOUT metadata
  taşır; eski V1–V3 aktarımı desteklenir. Güncel web çıktısı Bridge 0.17.0 ister.
- Ortak görev tercihi: interrupt Shift+R/Mouse4, defansif Shift+F/Mouse5,
  mobility Shift+V, Healthstone Shift+E, combat rez Shift+Q. Öncelik sırasıyla
  ayrılır; kilitli/mevcut korunan atama ve hariç tuşlar önceliklidir. Generate
  dışındaki tercih değişikliği mevcut atamaları yeniden yazmaz.
- Eski JSON profilleri iki tercihi kapalı yükler; yeni profiller açık başlar.
- 89 Flutter testi ve analiz geçti. Lua paketleri geçti; yeni V4 testi sabit
  koordinat, compact, boş satır ve Restore previous set geri dönüşünü kapsıyor.
- Yerel web ve ZIP güncellendi; oyun klasörü before-0.17.0 yedeği sonrası eşitlendi.
  Canlı oyuna odak/girdi gönderilmedi. Görsel oyun kabulü hâlâ bekliyor.
- WeakAuras bu turda uygulanmadı; kullanıcının isteğiyle sonraki aşamada.
  Yeni değişiklikler henüz commit/push edilmedi.
