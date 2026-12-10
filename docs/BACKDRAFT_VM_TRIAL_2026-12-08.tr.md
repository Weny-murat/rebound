# Backdraft — VM canlı deneme, 8 Aralık 2026

Testi ajan VM içinde klavye girdileriyle yürüttü. Kullanıcı seçili Rebellious
Felguard hedefinin eğitim kuklası olduğunu doğruladı. Ana bilgisayar odağı
alınmadı; ekipman, talent, profil ve bind değiştirilmedi. Binekten inildi.

## Kanıt ve sonuç

- Legion 7.3.5; Destruction; Details v7.3.5.5572/core130.
- 185.542 saniye, 640 kayıt olayı, temiz durdurma; context sorun bayrağı yok.
- 3 Conflagrate ve 9 başarılı Incinerate.
- Üç Conflagrate de Backdraft (117828) uyguladı; APPLIED_DOSE 2 doğrulandı.
- İlk Incinerate tamamlanmalarında üç REMOVED_DOSE 1 olayı doğrulandı.
- Geriye kalan auralar uygulamadan yaklaşık 10 saniye sonra sona erdi.
- İkinci castler komut gönderme gecikmesi nedeniyle buff süresinin sonuna kaldı;
  birinin başlangıcında buff yoktu, diğer ikisinin casti sürerken buff sona erdi.

**Bu denemede doğrulanmış bir sunucu hatası bulunmadı.** Tetiklenme ve ilk stack
 tüketimi çalışıyor. İki stack'in de süre dolmadan tüketimi ve Chaos Bolt dalı
 bu denemeyle doğrulanmış sayılmaz.

## Sayısal sınır

4 baseline ve 5 bufflı örnek sınıflandırıldı. Aynı bildirilen %20.64 haste ile
baseline süreleri 1.383–1.553 s, bufflı süreler 0.900–1.027 s arasında. Başka bir
baseline örneğinde haste %38.52 idi. Bu süreler istemci olaylarının geliş
aralığıdır; tam dinamik proc bağlamı, planlanan cast aralığı ve artifact trait
bağlamı tamamlanmadan %30 açıklamasının sayısal doğruluğunu sertifikalandırmaz.
Details verisi segment bağlamıdır, birebir deney toplamı değildir.

## Bizim kodda düzeltilen sorun

Kayıt sürerken rapor yanlışlıkla “Incomplete / conditions changed” diyordu.
Recording durumu ayrıldı; gerçek context değişimleri hâlâ incomplete sayılır.
Haste metni iki ondalığa indirildi. Regresyon testi ve mevcut test zinciri geçti.
VM dosyaları yedeklenerek güncellendi, reload yapıldı.

Tek /rb komutu altında test, test start ve test stop alt komutları eklendi.
Bunlar sadece kayıt ve pencereyi yönetir; addon otomatik spell basmaz.

Ham SavedVariables yerel ignored build/vm-access/mechanic-saved.lua içinde;
karakter ve ekipman bilgileri içerdiği için Git'e eklenmez.
