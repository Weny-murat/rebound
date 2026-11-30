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
