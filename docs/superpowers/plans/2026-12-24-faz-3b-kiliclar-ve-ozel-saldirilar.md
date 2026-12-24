# Faz 3B Uygulama Planı: Kılıçlar ve Özel Saldırılar

Durum: kodlandı, oyun sahibinin denemesi bekleniyor · Tasarım: `docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`

**Amaç:** Her koşunun farklı görünmesi ve farklı oynanması; şölenin zirvesi olan özel saldırının gelmesi.

**Bitiş ölçütü:** Oyun sahibi iki farklı kılıçla birer koşu oynar, koşuların belirgin biçimde
farklı hissettirdiğini ve özel saldırıyı atmayı iple çektiğini onaylar.

## İçerik

### Kılıçlar

| Kılıç | Hüzme | Hasar | Saniyede | Üçüncü vuruş | Özel saldırı |
|---|---|---|---|---|---|
| Şafak | 120° yay, 4 m | 10 | 2,5 | 180° yay, 15 hasar | **Gün Doğumu:** 7 m'lik tam daire, 40 hasar |
| Mızrak Işığı | 1 m enli, 9 m çizgi | 14 | 1,8 | 1,5 m enli, 21 hasar | **Ufuk Çizgisi:** 3 m enli, odayı boydan boya geçen ışın, 60 hasar |
| Güneş Çekici | 3,5 m daire | 24 | 1,0 | 5,25 m daire, 36 hasar | **Güneş Düşüşü:** 5 m daire, 80 hasar |

Koşudan önce kılıç seçilir. "Tekrar" aynı kılıçla başlatır, yanındaki "Kılıç değiştir" seçim
ekranına döner. Bu fazda üç kılıç da açıktır, kilitler Faz 4'te gelir.

### Eşyalar (9)

| Eşya | Etki | Fiyat |
|---|---|---|
| Rüzgâr Çizmesi | Atılma bekleme süresi 0,6 sn | 1.500 |
| Işık İzi | Atılma, geçtiği düşmanlara 8 hasar verir | 3.000 |
| Zincir Kıvılcım | Vuruş, vurulmamış en yakın 2 düşmana 5 hasarla sıçrar | 5.000 |
| Yankı | Üçüncü vuruş 0,3 sn sonra tekrarlanır | 5.000 |
| Kara Delik | Özel saldırı önce düşmanları kendine çeker | 5.000 |
| Kırılgan Buz | Yavaşlamış düşman %50 fazla hasar alır | 3.000 |
| Açgözlü Işık | Skor %25 artar, azami kalp 1 azalır | 3.000 |
| Son Nefes | 1 kalp kaldığında hüzme hasarı iki katına çıkar | 3.000 |
| Tuzak Ustası | Tuzakların düşmana verdiği hasar 3 katına çıkar | 1.500 |

## Burada kararlaştırılan kurallar

**Tasarımda bulunan iki çelişki**
- **Güneş Çekici üçüncü vuruşa hiç ulaşamazdı.** Vuruşları 1 sn aralıklı, seri ise 0,8 sn'de
  sıfırlanıyordu. Yeni kural: seri, kılıcın bekleme süresinden 0,4 sn sonra sıfırlanır. Şafak için
  sonuç yine 0,8 sn'dir, onaylanan his değişmez.
- **Yankı'nın neyi tetiklediği belirsizdi.** Yankı, isabet eşyalarını (Buz Özü, Zincir Kıvılcım)
  tetikler; Kor Tohumu'nu ve başka bir yankıyı tetiklemez.

**Özel saldırı**
- 25 öldürmede dolar, odalar arasında korunur, koşu başında boştur. Özel saldırının öldürdükleri
  doldurmaz.
- Atılınca dünya 0,8 sn boyunca %30 hıza iner, oyuncu bu sırada hasar almaz.
- Kalkanları kırar. Buz, sıçrama ve Kor Tohumu'nu tetikler. Şekil eşyaları (Ayna Kırığı, Çatal
  Işık, Uzun Ufuk) ve kombo genişliği uygulanmaz; zaten ekranı doldurur.
- Kara Delik: 0,4 sn boyunca 8 m içindeki düşmanlar 2 m'ye kadar çekilir, sonra saldırı patlar.

**Şekil eşyaları yeni kılıçlarda** (tasarımdaki tablo)
- Ayna Kırığı: çizgi duvardan yansıyıp kalan menzili kadar gider; daire, menzildeki en yakın duvar
  noktasından odaya doğru 120°'lik yay çıkarır.
- Çatal Işık: çizgi 20° sağa ve sola birer kopya, daire dışına 1,5 m'lik yarım hasarlı halka ekler.
- Kombo; çizginin enini, dairenin yarıçapını en fazla %30 büyütür.

**Eşyalar**
- Sıçrama 4 m'ye kadar ulaşır ve kalkana takılmaz.
- Işık İzi aynı atılmada bir düşmana bir kez vurur; kalkana takılmaz.
- Kırılgan Buz yalnızca Buz Özü alınmışsa satılır ya da ödül olarak çıkar; tek başına işe yaramaz.
- Çarpanlar sırayla uygulanır: önce Son Nefes, sonra Kırılgan Buz; sonuç yuvarlanır.
- Açgözlü Işık alınınca dolu kalplerden biri gider, ama oyuncu 1 kalbin altına inmez.

## Yapı

```
core/domain/
  beam.gd                 (değişir) ortak hasar ve kapsama sözleşmesi
  beams/                  arc_beam  line_beam  burst_beam  ring_beam
  sword.gd, sword_catalog (değişir) her kılıç kendi hüzmesini üretir
  special_charge.gd       dolum
  effects/                chain  echo  black_hole  brittle  greed  last_breath  trap_master  dash_trail
  ports/wall_probe.gd     (eklenir) nearest(from, distance) -> Contact
core/application/
  arena_session.gd        (genişler) sıçrama, yavaşlama süresi, hasar çarpanları
  run_session.gd          (genişler) özel saldırı, kılıç, azami kalp
content/swords/           mizrak_isigi.tres  gunes_cekici.tres
game/feedback/
  beam_effect.gd          (değişir) her hüzme şekli için ağ üretir
  time_control.gd         hit_stop'un yerini alır: donma ve yavaş çekim tek yerden yönetilir
  special_effect  chain_effect  trail_effect
game/swords/              sword_select_screen, kılıç modelleri
```

Hüzme şekilleri ayrı sınıflardır; Ayna Kırığı ve Çatal Işık her şeklin kendi `reflected` ve `forked`
sonucunu ister. Yeni bir kılıç, eşya kodunu değiştirmeden eklenir.

Yavaşlama süresi bugün yalnızca sahnededir. Kırılgan Buz için kurallar tarafına taşınır; sahne
yalnızca hızını ve rengini gösterir.

## Görevler

Görev 1-4 önce test yazılarak yapılır. Her görevin sonunda bütün testler yeşildir.

### Görev 1: Hüzme şekilleri ve kılıçlar
- [x] Şafak'ın bütün eski testleri değişmeden geçer
- [x] Çizgi: önündeki 9 m'yi ve yarı enine değen gövdeyi kapsar, arkasını kapsamaz
- [x] Daire: yönden bağımsız kapsar; halka, içindekini kapsamaz
- [x] Üçüncü vuruş ve kombo her şekilde doğru ölçüyü büyütür
- [x] Güneş Çekici durmadan vurunca üçüncü vuruşa ulaşır; bekleme + 0,4 sn boşlukta seri sıfırlanır
- [x] Ayna Kırığı ve Çatal Işık çizgi ve dairede yukarıdaki kurallarla çalışır

### Görev 2: Özel saldırı
- [x] 25 ölümde dolar, fazlası birikmez, kullanınca boşalır; dolu değilken atılamaz
- [x] Özel saldırının öldürdükleri dolum vermez, skor ve kombo verir
- [x] Her kılıcın özel hüzmesi tablodaki gibidir ve kalkanı kırar

### Görev 3: İsabet ve ölüm eşyaları
- [x] Zincir en yakın 2 vurulmamış düşmana sıçrar, sıçrama yeniden sıçramaz
- [x] Yankı yalnızca üçüncü vuruşta gelir, yeni yankı ve Kor Tohumu patlaması başlatmaz
- [x] Yavaşlama 2 sn sürer; Kırılgan Buz yalnızca o sürede %50 artırır
- [x] Son Nefes yalnızca 1 kalpte, yalnızca hüzmede iki katına çıkarır

### Görev 4: Koşu eşyaları
- [x] Açgözlü Işık: 30 puan 38 olur, azami kalp 4'e iner, 1 kalpteki oyuncu ölmez
- [x] Rüzgâr Çizmesi: atılma 0,6 sn'de yenilenir
- [x] Tuzak Ustası: tuzak hasarı 15 olur, Patlayan'ın hasarı değişmez
- [x] Kırılgan Buz, Buz Özü yokken teklif edilmez
- [x] Bütün eşyalar aynı anda alındığında hiçbir vuruş sonsuz zincire girmez

### Görev 5: Sahne ve ekranlar
- [ ] Kılıç seçimi: üç kart, kılıç modeli, tek cümlelik oynanış tarifi; fare, klavye ve gamepad
- [ ] Sağ tık ve gamepad Y özel saldırıyı atar; dolum göstergesi dolunca parlar ve belli olur
- [ ] Işık İzi yolu, sıçrama şimşeği, yankı ve kara delik görünür
- [x] Donma, yavaş çekim ve ölüm birbirini bozmaz; `R` ve "Tekrar" zamanı hep normale döndürür

### Görev 6: Şölen
- [ ] Özel saldırıda ekran kararır, kamera yaklaşır, saldırının adı görünür, hüzme patlar, şok dalgası
  yayılır; hepsi 1,5 saniyeyi geçmez
- [ ] Üç kılıcın özel saldırısı birbirinden farklı görünür
- [x] Rahatlık ayarları gelene kadar tam ekran beyaz parlama kullanılmaz
- [ ] Kararma sırasında kırmızı uyarılar görünür kalır

### Görev 7: Doğrulama ve onay
- [x] Tam test takımı yeşil, `core` temizlik kontrolü sonuçsuz
- [x] Bot üç kılıçla birer koşuyu, biri 15 eşyanın hepsiyle, hatasız bitirir
- [x] Botla kılıçların oda temizleme süreleri karşılaştırılır (hedef: en hızlı ile en yavaş arası %30'un altı)
- [ ] Oyun sahibi iki farklı kılıçla oynar ve şunları yanıtlar:
  1. Hangi kılıcı bir daha seçersin, hangisini seçmezsin?
  2. Özel saldırı "vay be" dedirtti mi, çok mu sık ya da seyrek geldi?
  3. Hangi iki eşya birlikte en iyi çalıştı?
  4. Kaçıncı odada öldün?

## Riskler

- **Tekrarlayan gösteri:** Koşuda ~200 öldürme, özel saldırının 7-8 kez izlenmesi demektir. Bu yüzden
  gösteri 1,5 saniyeyle sınırlı. Sıkarsa dolum 35 öldürmeye çıkar.
- **Baskın kılıç:** Güneş Çekici çoğu düşmanı tek vuruşta öldürür. Süre ölçümü farkı gösterirse önce
  vuruş hızı değişir.
- **Efekt yükü:** Zincir, patlama ve yankı aynı karede buluşabilir. FPS düşerse küçük efektler
  birleştirilir.
