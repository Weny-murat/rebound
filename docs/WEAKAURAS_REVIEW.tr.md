# WeakAuras ayrıntılı kod denetimi — 3 Aralık 2026

İlk 36-spec teslimi `47af6c7` ile origin/main dalına gönderildi. Sonraki denetim
0.21.1 düzeltmelerini üretti. Canlı oyuna odak/girdi verilmedi.

## Sonuç ve kapsam sınırı

36 paketin tümü / 985 tanım / 756 talent envanteri tarandı. **306 talentte aura/CD
bağı var; 450 talentin özel takip ihtiyacı açık.** Bu sayılar tamamlanmış mekanik
yüzdesi değildir: pasif etkiler ayrı gösterge gerektirmeyebilir, CD bağı olan talent
de tüm etkileşimleriyle izlenmiş sayılmaz. Paket sayısı kalite/kapsam kabulü yerine
kullanılmamalı. Kullanıcıdan 36 karakter açarak bunları keşfetmesi beklenmiyor.

## Doğrulanıp düzeltilen hatalar

| Bulgu | Etki | Düzeltme / regresyon |
| --- | --- | --- |
| DK spell CD tetikleyicisinde Ignore Rune CD kapalı | Rune beklemek, ayrı spell CD gibi görünüyordu | Bütün DK spell-CD tetikleyicilerine use_matchedRune=true. Gerçek WA cache seçicisi ve üretilen koşul mock ile eski yanlış görünürlüğü üretip yeni durumda gizlendiğini doğruluyor |
| İlk üç paketin alt satırları 768 yüksekliğe sığmıyor | Destruction alt sınırı -518; WW/Frost yaklaşık -451.2, etiket payı hariç | 8 sütunlu kompakt ikon yerleşimi; channel üstte, rune/kaynak korunur. 36 grubun etiket payı dahil alt sınırı otomatik test ediliyor. Gerçek görsel kabul ayrıca bekliyor |
| Review ekranı açıkken spec değişimi | Eski açıklama onaylanıp yeni spec paketi açılabiliyordu | UI reviewedSpec tutuyor, import öncesi eşleşme aranıyor. Farklı spec durumunda WA.Import çağrılmadığı test edildi |

Etkilenen eski manifestler yenilendi: Destruction v3; WW/Frost/Blood/Unholy v2.
UID/adlar korundu. Mevcut kişisel gruplara otomatik yazma yok. Kullanıcı ilgili
Rebound grubunu gerekiyorsa export edip siler ve yeniden import eder.

## Yanlış alarm olarak elenenler

- SubText default tablosu anchorXOffset diyor; fakat gerçek modify yolu
  text_anchorXOffset/text_anchorYOffset okuyor. Shard ayırıcıları bu nedenle değiştirilmedi.
- Kurulu WA IsSpellKnown, IsPlayerSpell OR IsSpellKnown kullanıyor. Kullanıcının
  Shadowburn learned=true / known=false durumu bu kodda öğrenilmiş kabul edilir.
  Gerçek helper çalıştırılarak test eklendi; bu cast başarısı kanıtı değildir.
- Eski WA şablonunda Monk Teachings of the Monastery talent8 ve Guardian Moonfire
  talent15 yazıyor. Class snapshot baseline Teachings116645 ve Moonfire8921 içeriyor;
  bu iki temel mekanik yanlışlıkla talent arkasına saklanmadı.

## Her pakette yapılan kontroller

Class/spec load, 21 talent satırı, emitted talentId/index eşleşmesi, aura evidence
kaynak sınıf/spec üyeliği, kaynak türü, benzersiz UID/ad, parent/child transport,
fresh builder izolasyonu, target attackable/alive koşulları, healer ownOnly/group,
CD GCD/learned/rune koşulları, sabit grid sınırları. 36 grup aynı mock store içinde
gerçek kurulu WA Transmission coroutine koduyla birlikte kuruldu.

Bunlar NPC üzerinde tüm spell/talent kombinasyonlarını çalıştıran canlı testler
değildir. Kaynak şablonunun aura ID doğruluğu, stack tüketimi, caster nil davranışı,
healer range ve özel guardian/DoT/snapshot mekanikleri gerçek veri gerektirir.

## Spec bazlı mevcut denetim kaydı

Her satırın yapısal kontrolleri geçti. Sağ sütun takip bağını ifade eder, eksiksizliği değil.

| Spec | Aura/CD bağı olan talent | İnceleme bekleyen talent |
| --- | --- | --- |
| Warrior · Arms (71) | 8 / 21 | 13 |
| Warrior · Fury (72) | 8 / 21 | 13 |
| Warrior · Protection (73) | 5 / 21 | 16 |
| Paladin · Holy (65) | 8 / 21 | 13 |
| Paladin · Protection (66) | 6 / 21 | 15 |
| Paladin · Retribution (70) | 11 / 21 | 10 |
| Hunter · Beast Mastery (253) | 6 / 21 | 15 |
| Hunter · Marksmanship (254) | 10 / 21 | 11 |
| Hunter · Survival (255) | 10 / 21 | 11 |
| Rogue · Assassination (259) | 7 / 21 | 14 |
| Rogue · Outlaw (260) | 7 / 21 | 14 |
| Rogue · Subtlety (261) | 6 / 21 | 15 |
| Priest · Discipline (256) | 9 / 21 | 12 |
| Priest · Holy (257) | 6 / 21 | 15 |
| Priest · Shadow (258) | 7 / 21 | 14 |
| Death Knight · Blood (250) | 7 / 21 | 14 |
| Death Knight · Frost (251) | 9 / 21 | 12 |
| Death Knight · Unholy (252) | 9 / 21 | 12 |
| Shaman · Elemental (262) | 8 / 21 | 13 |
| Shaman · Enhancement (263) | 8 / 21 | 13 |
| Shaman · Restoration (264) | 9 / 21 | 12 |
| Mage · Arcane (62) | 8 / 21 | 13 |
| Mage · Fire (63) | 6 / 21 | 15 |
| Mage · Frost (64) | 9 / 21 | 12 |
| Warlock · Affliction (265) | 13 / 21 | 8 |
| Warlock · Demonology (266) | 14 / 21 | 7 |
| Warlock · Destruction (267) | 14 / 21 | 7 |
| Monk · Brewmaster (268) | 9 / 21 | 12 |
| Monk · Windwalker (269) | 18 / 21 | 3 |
| Monk · Mistweaver (270) | 10 / 21 | 11 |
| Druid · Balance (102) | 7 / 21 | 14 |
| Druid · Feral (103) | 7 / 21 | 14 |
| Druid · Guardian (104) | 7 / 21 | 14 |
| Druid · Restoration (105) | 9 / 21 | 12 |
| Demon Hunter · Havoc (577) | 6 / 21 | 15 |
| Demon Hunter · Vengeance (581) | 5 / 21 | 16 |

## Kullanıcıdan istenecek canlı kabul

Önce tek mevcut Warlock üzerinde import/iptal, reload ve görünüm. Sonra uygun
karakter bulunduğunda bir DK için rune açlığı ile gerçek spell CD ayrımı; bir
healer için solo/party kendi aura sayımı; WW için gerçek başarılı cast ve channel
geçmişi. Kod/manifest/katalog kaynaklı hatalar kullanıcıya keşif işi olarak devredilmez.
Bütün 36 spec için daha sonra canlı örnek gerekir; henüz oynanmayan karakterleri
açıp tek tek test etme talebi yok. Spec başına özel eksikler
[kapsam listesinde](WEAKAURAS_ALL_SPECS.tr.md); ayrıntılı talent kaydı
[JSON envanterinde](aura-coverage.json).
