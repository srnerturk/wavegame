# Faz 5G Uygulama Planı: Karanlığı Sen Aydınlatıyorsun

Durum: onaylandı (25 Aralık 2026)

## 1. Amaç
Oyunu benzerlerinden ayıran tek ve güçlü bir fikir: oda karanlık ve puslu başlar, dövüştükçe aydınlanır. Görsel şölen
süs değil, iyi oynamanın ödülü olur. Oyun sahibinin referansı: puslu gotik katedral, vitraylar ve mumlar.

## 2. Oda nasıl aydınlanır
| Olay | Görüntü |
|---|---|
| Oda başlar | karanlık, dizin altında pus; mumların çoğu sönük |
| Vuruş | pus kılıcın arkasından savrulur, birkaç saniyede geri dolar |
| Düşman ölür | ışığı en yakın sönük muma uçar ve onu yakar |
| Kombo büyür | vitraylar parlar, renkleri yere düşer |
| Özel saldırı | oda bir an kararır, yalnızca kılıç aydınlatır |
| Oda biter | kısa ağır çekim, bütün oda ışıkla dolar, kapı açılır |

- Aydınlanma yalnızca görüntüdür: hasarı, düşmanı ve puanı değiştirmez.
- En parlak şey hep kılıçtır. Kırmızı uyarılar ve düşmanlar en karanlık anda bile açıkça görünür.
- Mangallar baştan yanar; oyuncu odanın sınırlarını ve tuzakları hep görür.

## 3. Görüntüyü yükselten beş iş
1. **Boşluk:** oda dışındaki düz siyahın yerine sisin içinde kaybolan sütunlar, kemerler ve uzak vitraylar.
2. **Kılıç hüzmesi:** uçları kesik bitmez, incelip ışık tozuna dağılır; ön duvarın üstüne taşmaz.
3. **Şövalye:** çevresinde hafif ışık, kenarlarında ince parıltı; kalabalıkta kaybolmaz.
4. **Düşman çeşitliliği:** aynı modelde boy, ten ve miğfer tonu biraz değişir. Vurulma alanı değişmez.
5. **Vitraylar:** düzensiz, kurşun çerçeveli mor, kızıl ve altın camlar; yerdeki ışık aynı deseni taşır.

## 4. Kritik vuruş: "Işık Patlaması"
- Her savuruşta bir kez zar atılır: %5 şans. O savuruş iki kat vurur ve ilk vurduğu düşmanda küçük bir patlama çıkar.
- Eşyalarla şans en fazla %35 olur. Kör Nokta'nın kesin kritiği bu sınıra bağlı değildir.
- Yalnızca kılıç savuruşu kritik olur: özel saldırı, büyü, yankı, zincir ve patlama kritik olmaz, yeni patlama başlatmaz.
- Düşmanlar kritik vurmaz. Oyuncu şanssızlıktan ölmez.
- Görüntü: hüzme beyaz-altın olur, oyun çok kısa donar, pus halka halka açılır, en yakın mum yanar.

| Eşya | Etki | Fiyat | Nasıl açılır |
|---|---|---|---|
| Keskin Işık | kritik şansı +%10 | 3.000 | baştan açık |
| Yükselen Işık | kombo büyüdükçe şans artar, en yüksek komboda +%20 | 3.000 | baştan açık |
| Kör Nokta | atılmadan sonraki ilk savuruş kesin kritik (2 sn içinde) | 5.000 | yeni hedef: 50 kritik vuruş |
| Parlama | kritik patlaması %50 daha geniş alana yayılır | 3.000 | yeni hedef: bir koşuda 15 kritik vuruş |

Ses: önce var olan sesler denenir. Uymazsa yeni ses için ayrıca fiyat sorulur; bu planda ücretli üretim yoktur.

## 5. Nasıl kurulur
- **Pus:** var olan `mist.gdshader` birkaç ince katmana çıkar; son vuruşların yeri gölgelendiriciye verilir ve pus oradan
  açılır. Reddedilen: Godot'nun gerçek hacimli sisi. Daha gerçekçi, ama 5K ekranda ve zayıf bilgisayarda pahalı.
- **Oda ışığı:** `RunSession` odanın ne kadarının temizlendiğini oran olarak söyler; `game/rooms` mumları ve vitrayı
  buna göre yakar. Kurallar ışığı bilmez.
- **Kritik:** kural `core/domain` içinde, şans `RandomSource` ile gelir. Kendi zar kaynağı olur; böylece odaların ve
  dükkânın rastgeleliği değişmez. `StrikeReport` savuruşun kritik olduğunu söyler, `game` gösterir.
- **Çevre ve vitray:** `art/dungeon` Blender betikleri. Oda dışı parçaların çarpışması ve gölgesi olmaz.
- **Ayar:** Ayarlar'daki parlama seçeneği kritik ve oda sonu ışığını da kısar.

## 6. Görevler (kurallarda önce test)
- [x] **1. Deneme odası:** Bölüm 1'in açık salonunda karanlık, pus, yanan mumlar ve şövalyenin ışığı; oda dışı ve vitray.
- [x] **2. Durak:** oyun sahibi `tools/look.sh` ile öncesini ve sonrasını görür. Beğenmeden devam edilmez.
- [x] **3. Dövüş:** pusu yaran vuruş, yeni hüzme uçları, muma uçan ışık, oda sonu ve özel saldırı anı.
- [x] **4. Kritik vuruş:** kural, dört eşya, iki hedef, resimler, Türkçe ve İngilizce metinler, günlüğe kritik sayısı.
- [x] **5. Düşman çeşitliliği.**
- [x] **6. Yayma:** Bölüm 1'in bütün odaları, sonra Bölüm 2. Orada mumun yerini donmuş fenerler, pusun yerini kar dumanı alır.
- [x] **7. Ölçüm:** botlarla kritik öncesi ve sonrası denge, boss süreleri, kare süresi, bütün testler.
  - Eşyasız 64 bot koşusu, aynı tohumlar, kritiksiz → kritikli: Bölüm 1'de kaybedilen kalp 40,1 → 39,4 (%2 az),
    Bölüm 2'de 61,9 → 60,3 (%3 az). Sınır %10'du.
  - Boss süreleri, rastgele eşyalı 8 dövüşün toplamı, kritiksiz → kritikli: 337 sn → 328 sn (%3 kısa).
  - Kritikli hüzmenin kare süresi ölçülmedi; `tools/look.sh` oyun sahibinin bilgisayarında ölçer.
- [x] **8. Belgeler:** bölüm rehberi, tasarım belgesi ve ilgili skill dosyaları güncellenir; Bölüm 3 bunlarla başlar.
- [ ] **9. Durak:** oyun sahibi oynar.

## 7. Bitti sayılması için
- Kare çizimi bugün bu bilgisayarda 5K'da yaklaşık 10 ms; en fazla 13 ms olur. Aşarsa pus katmanı azaltılır.
- Kırmızı uyarılar en karanlık odada da görünür; resimlerle bakılır, son sözü oyun sahibi söyler.
- Kritik, eşyasız bir koşunun toplam zorluğunu %10'dan fazla kolaylaştırmaz.
- Burada pencere olmadığı için hareketi yalnızca oyun sahibi görebilir.

## 8. Kapsam dışı
Bölüm 3, yeni düşman, kamera açısı. Sonraya kalanlar: ıslak zemin ve yosun, vuruş yönüne savrulan ölümler,
boss girişinde yaklaşan kamera.
