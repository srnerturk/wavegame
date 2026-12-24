# Faz 4C Uygulama Planı: Denge ve Büyüler

Durum: onaylandı, kodlanıyor · Tasarım: `docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`

**Amaç:** Her dükkân bir seçim olsun, üç kılıç da kazanabilsin, oyuncunun yeni bir gücü olsun.
Faz 4B'nin hedefleri ve kaydı bundan sonra gelir, çünkü açılacak içeriği bu faz belirler.

**Seçilen yol:** Buz ve alev Q tuşuyla kullanılan büyülerdir. Kendiliğinden çalışan eşya olmaları
daha basitti, ama oyuncu ne zaman kullanacağına karar veremezdi.

## Görev 1: Ekonomi, çekiç, işaretler
- [x] Skor ve altın ayrılır. Altın = taban puan x kombo payı; pay x1 komboda 1, x10 komboda 2
- [x] Dükkânda satılmamış eşyalar altınla yenilenir: 500, her yenilemede iki katı
- [x] Genişlik artışı patlamada alanı büyütür, yarıçapı değil. Çekiç: menzil 3,2, hasar 20, saniyede 0,9
- [x] Şerit işaretleri çerçevesizdir: gidiş yönüne akan kor çizgileri ve ok uçları

## Görev 2: Büyüler
- [x] 2. odadan sonra iki büyüden biri bedava seçilir. Q ile kullanılır, 12 saniyede dolar
- [x] **Buz Dalgası:** 5 m çevre 3 sn donar. Donmuş düşman ilk vuruşta kırılır ve ölür. Boss donmaz
- [x] **Alev Dalgası:** Öndeki 90° ve 6,5 m tutuşur; 4 sn boyunca yarım saniyede 2 hasar alır. Ateş
  1,2 m yakındakine bir kez bulaşır. Boss dört kat yanar
- [x] Oyuncunun ateşi soluk altın rengidir; turuncu yalnızca oyuncuya zarar veren ateştir
- [ ] **Durulur.** Oyun sahibi üç kılıçla ve iki büyüyle oynar

## Oyun testinden gelenler
- [x] Kapının açılmaması: aynı noktada doğan düşman odadan fırlıyor ya da zemine gömülüyordu
- [x] Atılma 2,5 saniyede dolar (Rüzgâr Çizmesi ile 1,5), ekranda gösterilir, rüzgâr ve solan görüntü bırakır

## Görev 3: Kusursuz kaçış ve seçkin düşmanlar
- [x] Darbeden son anda atılmak zamanı kısa süre yavaşlatır, sonraki vuruşu güçlendirir
- [x] 5. odadan sonra ara sıra parlayan, dayanıklı, bol altınlı bir düşman gelir

## Görev 4: Dayanıklı düşmanlar (oyun sahibinin fikri)
- [x] Buza dayanıklı düşman donmaz, ateşten iki kat etkilenir; ateşe dayanıklının tersi geçerlidir
- [x] Dayanıklılık modelin kendisinden okunur: buz kristalli ya da kor zırhlı gövde, yalnızca renk değil

Uygulanan değerler: son an 0,25 sn; zaman 0,5 sn yavaşlar; sonraki vuruş 3 sn içinde iki kat güçlüdür.
Seçkinler 6. odadan itibaren üç dalganın birinde gelir (Koşucu 50, Okçu 45, Kalkanlı 120 can; puan 3 kat,
altın 4 kat). Buz Goblini 4., Kor Goblini 7. odada tanıtılır. Altın payı x1 komboda 0,9, x10'da 1,7'dir.

## Sonraki iş listesi (oyun sahibinin istekleri, ayrı plan yazılacak)
- [ ] **Ana menü:** oyun açılınca Başla, Ayarlar, Nasıl Oynanır ve Çıkış
- [ ] **Ayarlar:** Türkçe ve İngilizce dil seçeneği; seçim kaydedilir. Bütün metinler iki dilde olur
- [ ] **Nasıl Oynanır:** tuşlar, uyarı işaretleri, kombo, özel saldırı ve büyüler
- Oyunun geri kalanından bağımsız olduğu için bir alt ajana verilebilir
