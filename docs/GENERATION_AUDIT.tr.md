# Generate denetimi — Bridge 0.32.0

10 Aralık 2026. Tüm 36 Legion spec için ortak addon akışı kontrol edildi.

## Düzeltilen durumlar

- Seçili aktif talent: öncelik tanımı veya eski `included=false` nedeniyle atlanmaz.
- Normal önerilen beceri: eski, kökeni belli olmayan false kaydı öneriyi susturmaz.
  Yeni **Exclude** kararı `explicitExcluded` ile korunur. Opsiyonel hazırlık
  becerileri otomatik olarak zorunlu hale gelmez.
- Seçili talent eylemi katalogda eksikse veya adı henüz önbellekte yoksa listede
  tutulur. Bu fallback Apply'nin isim/öğrenilme doğrulamasını atlamaz.
- Başka seçili talentin değiştirdiği eylemler ve pasifler öneriye sızmaz.
- Kayıt yüklemek otomatik atamaları elle atanmış hale getirmez. Gerçek elle
  atamalar, kilitler ve açık dışlamalar korunur.
- Preview eski dışlamadan toparlanan eylemleri gösterir. Utility'ye yerleştirilen
  eylemlere sırf seçili talent diye ikinci bir tuş ayrılmaz.
- Boş native tuş yuvalarında gerçek atanmış kısayollar görünür; hareket veya
  başka oyun atamasını çalan sahte kısayol etiketleri oluşturulmaz.

## Doğrulama

`tools/test_talent_generation.py`, gerçek Lua `Actions → Generate` yolunu mock
oyun API'leriyle çalıştırır. 36 spec × Raid/M+ × 21 talent seçimi = **1512 senaryo**;
**792 aktif talent grant kontrolü**. Her senaryoda normal önerilen becerilerin eski
false kaydına rağmen atanması da doğrulanır. Diğer satırlar ilk seçimde tutulur;
bu test bütün talent kombinasyonlarının veya katalog doğruluğunun kanıtı değildir.

Eksik tanım/ad, pasif, replacement, Utility, açık dışlama, kapasite, elle atama,
kilit, tekrar Generate ve set kaydet/yükle kontrolleri ilgili regresyon testlerindedir.
Web ile öncelikler aynı kalır; addon'un yanlış basma önlemi nedeniyle birebir
aynı tuş düzeni beklenmez. Kapsam, deterministik sonuç ve çakışmalar test edilir.

30 Python test betiği ve 99 Flutter testi geçti. Harici schema86 WeakAuras kaynağı
isteyen `test_auras_modern.py` bu makinede fixture bulunmadığından çalıştırılmadı.
Oyun kontrolü yapılmadı; test sonuçları canlı kabul değildir.

## Kullanıcı akışı

Güncel addon ile `/reload`, ardından `/rb → Generate → Preview → Apply`.
Eski false kayıtlarından dönen eylemler Preview'de **RECOVERED FROM OLD EXCLUSION**
olarak görünür. İstenmeyen eylem yeniden açıkça Exclude edilebilir. Mevcut düzen
Apply'ye kadar oyuna yazılmaz. Kişisel profil/SavedVariables dosyaları değiştirilmedi.
