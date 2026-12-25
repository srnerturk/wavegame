# Faz 5D Uygulama Planı: Çevre Sanatı

Durum: kodlandı, oyun sahibinin oynaması bekleniyor · Sırası: yeni arayüzden (5C, görev 7-11) sonra · Ücretli üretim yok

## 1. İstek
Oyun sahibinin sözü: "Hedefimiz daha fazla poligon değil, daha kaliteli bir sanat yönetimi." Örnek: Minecraft Dungeons ve
Torchlight gibi stilize zindan oyunları. Gönderdiği resimde sıcak ateş havuzları koyu, soğuk taşın üstüne düşüyor; taş
araları koyu çizgi değil, yumuşak gölge; zemin tek renk değil.

- İstenenler: yumuşak taş araları, duvar ve zeminde hafif pah, taşta doku ve renk farkı, yumuşak ton geçişi, yumuşak
  karakter gölgesi, soğuk ortama karşı sıcak yerel ışık, hafif sis ve derinlik, temas gölgesi, daha zarif kırmızı uyarılar.
- Değişmeyecekler: karakter modelleri, animasyonlar, kamera açısı, oyun kuralları.
- Önce yalnızca bir oda. Eski sahne kalır; aynı kameradan önce/sonra resmi hazırlanır.
- Önceki "geometri değişmesin" kuralı burada yalnızca duvar ve zemin için kalkar.

## 2. Bugün neden sert duruyor
| Görünen | Neden | Nerede |
|---|---|---|
| Taş aralarında siyah çizgiler | Taşların arasından altlarındaki siyah levha görünüyor | `art/dungeon/hall.py`, `floor`, `slab` |
| Keskin, kâğıt gibi kenarlar | Kenar tek bir eğik yüz; yumuşayan ikinci adım yok | `art/masonry.py`, `Stones` |
| Düz, plastik taş | Her taş tek renk; yüzeyde doku yok, karakterlerle aynı gölgelendirici | `toon.gdshader` |
| Her yer aynı mavi | Ortam ışığı mavi; üç mum ışığı kenarda kalıyor, ortaya ulaşmıyor | `dungeon_environment.tres`, `shell.tscn` |
| Odanın dışı düz siyah | Derinlik veren sis yok | `dungeon_environment.tres` |
| Uyarı neon gibi | Çizgiler tam parlak ve kapatıcı, kenar geçişi dar | `danger_mark.gdshader` |

## 3. Kararlar (öneri)
- **Deneme odası: Açık Salon** (`open_hall.tscn`). Tuzağı yok, zemin en geniş orada görünür. Reddedilen: merdivenli salon;
  kar ve yükseklik karşılaştırmayı karıştırır.
- **Yan yana iki sahne:** Yeni görünüm ayrı bir kabuk sahnesi, ayrı ortam dosyası ve ayrı modellerle kurulur. Eskisine
  dokunulmaz, istenince silinir.
- **Taşa kendi gölgelendiricisi** (`stone.gdshader`). Reddedilen: `toon.gdshader`'ı değiştirmek; karakterler de değişirdi.
- **Ateşin rengi kehribar ve altın.** Oyunda kırmızı ve turuncu "canını yakar" demek. Mangallar sarıya yakın kalır,
  duvar diplerinde durur ve yolu kapatmaz; uyarılar kırmızıya çekilir. Böylece ikisi karışmaz.

## 4. Görevler
- [x] **1. Karşılaştırma aracı:** `tools/look.sh hall` aynı sürümde eski ve yeni odayı aynı kamera, aynı düşmanlarla çeker.
- [x] **2. Taş işçiliği:** Taş araları siyah boşluk yerine koyu harç; kenarlar iki adımlı yumuşak pah; birkaç aşınmış köşe.
      Zemin yüksekliği ve çarpışma alanları aynı kalır.
- [x] **3. Taş gölgelendiricisi:** dünya konumuna bağlı hafif doku, taştan taşa ve büyük lekeler halinde renk farkı,
      kenarda hafif aşınma, yumuşak ton geçişi. Kaplama dosyası kullanılmaz.
- [x] **4. Işık:** soğuk ortam biraz kısılır; dört mangal ve mumlar zemine sıcak havuzlar düşürür. Dövüş alanının ortası
      okunur kalır. Gölge veren mangal en fazla iki.
- [x] **5. Gölge ve temas:** daha yumuşak karakter gölgesi, ayak altında hafif temas gölgesi, duvar diplerinde ve
      eşya birleşimlerinde koyulaşma.
- [x] **6. Sis:** odanın dışına doğru koyu mavi derinlik sisi, zeminde ince pus, mangal çevresinde sıcak parıltı.
- [x] **7. Uyarılar:** yarı saydam kor, yumuşak ve piksel boyuna göre düzgün kenar, daha ince rünler. Şekil, boyut ve
      zamanlama değişmez; uyarı yeni zeminde de ilk bakışta görünmelidir. Önce yalnızca deneme odasında.
- [x] **8. Durak:** oyun sahibi gerçek resimleri gördü: "çok güzel olmuş, genele yayıp eskileri çöpe atabilirsin."
- [x] **9. Yayma:** yeni görünüm iki bölümün bütün odalarında ve menüde. Eski salon, eski gölgelendirici, eski modeller,
      L tuşu ve `look.sh hall` silindi; ayrı bir "yeni görünüm" seçeneği yok.
- [ ] **10. Son bakış:** `tools/look.sh 97589c2` ile önce/sonra resimleri ve çizim süreleri; ışık gerekirse ayarlanır.

Yayarken verilen kararlar:
- **Taş:** `masonry.py` içinde tek taş türü kaldı (`Stones`), zeminler için `Slabs`. Sütun, lahit, gargoyl, kapı ve surlar da
  aynı aşınmış taştan. Modeller bunu `start(has_stone=True)` ile ister; Zangoç aynı rengi giydiği için bu seçim modelde kaldı.
- **Donmuş Surlar:** dört fenerin yerine karların içinde dört altın mangal; gökyüzü ve ay ışığı biraz kısıldı ki ateş görünsün.
- **Batıdaki mangal** yarım metre kaydı: `flame_gates` odasında alev püskürten heykelin içinde kalıyordu.
- **Üçgen sınırı** 60 binden 80 bine çıktı. En kalabalık oda (`split_hall`) 79 bin; yumuşak kenarların bedeli.
- Testler: `test_firelight.gd` her odada ateşlerin altın renkli, duvar dibinde ve tuzakların dışında olduğunu sınar.

## 5. Riskler
- **Hız:** gölgeli ışık ve sis pahalıdır. Araç artık ekrana bağlı olmayan çizim süresini de yazar ("only drawn"). Yavaşlarsa önce gölgeli mangal sayısı iner.
- **Okunurluk:** sıcak ışık ve doku düşmanları gizleyebilir. Zeminin parlaklığı karakterlerin altında tutulur.
- **Atmosfer:** sıcaklık dark gothic havayı bozmamalı; vitray ışığı ve koyu köşeler kalır.
