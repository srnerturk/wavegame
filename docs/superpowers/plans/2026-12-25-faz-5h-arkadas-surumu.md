# Faz 5H Uygulama Planı: Arkadaşlara Dağıtılacak Sürüm

Durum: onaylandı (25 Aralık 2026). Paketleme, öteki işler bitince ele alınır.

## 1. Amaç
Oyunu ilk kez açan biri bitmiş bir oyun görsün: etkileyici bir ana menü, okunur ve canlı bir dövüş, kendi bilgisayarına
uyan ayarlar. Oyunda yalnızca oynayarak ilerlensin.

## 2. İşler

### Yön göstergesi
- Şövalyenin altında, baktığı yöne açılan ince ve soluk bir ışık yayı. Yaklaşık dörtte bir görünürlük, kırmızı ya da turuncu değil.
- Uyarı işaretlerinin altında çizilir, merdivende zemini izler.

### Fare imleci
- Menülerde dövülmüş demirden bir işaretçi, dövüşte küçük ve soluk ışıklı bir nişan. Blender ile çizilir.
- Boyu ekrana göre seçilir. Gamepad kullanılınca imleç gizlenir.

### Hasar, skor ve kombo
- Her vuruşta hasar sayısı düşmanın içinden fırlar, hafifçe yana savrulur, büyüyüp küçülür ve düşerek söner.
- Ölümde skor daha büyük ve yaldızlıdır. Kritik vuruşun sayısı beyaz-altın ve en büyüğüdür.
- Kombo arttıkça gül pencere daha güçlü zıplar; renk basamağı değişince kısa bir ışık halkası açar.
- Kalabalıkta en fazla 12 sayı görünür. Yanma gibi küçük hasarlar tek sayıda toplanır.

### Ana menü
- Oyun içi şövalyenin yerine tam ekran çizgi roman resmi: surların kenarında, arkası bize dönük, ışık kılıcını göğe kaldıran şövalye;
  önünde yıkık katedral şehri ve kara güneş. Sol taraf düğmeler için koyu kalır.
- Resim durağan kalmaz: hafif kayan derinlik, uçuşan kıvılcımlar, kılıcın nefes alan ışığı.
- Aynı şövalye `one_light.jpg` ile sağlanır. Ücretli tek iş budur: en fazla 6 deneme, önceki fiyatla yaklaşık 0,41 $,
  üst sınır 1 $. Üretmeden önce kesin fiyat yeniden hesaplanır.

### Test geçişleri
- R, B, T, U ve L tuşları ve bunların kodu oyundan tamamen kalkar. Yeniden başlatma duraklatma menüsünde kalır.
- Testler ve botlar aynı yerlere oyunun dışından, kendi araçlarıyla ulaşır.
- Oyun sahibi `tools/demo.sh` ile dener (1, 2 bölüm, B boss, L seviye). `tools` klasörü paketlere konmaz.

### Çözünürlük ve kare hızı
| Ayar | Seçenekler | Varsayılan |
|---|---|---|
| Çözünürlük | 720p, 1080p, 2K, 4K; ekrandan büyük olan gösterilmez | ekrana sığan en büyüğü, en fazla 2K |
| Kare hızı | 60, Sınırsız | 60 |

- Çözünürlük yalnızca oyun dünyasının çizimini değiştirir; yazılar ve arayüz her zaman ekranın kendi netliğinde kalır.
  Küçük çizilen görüntü, bulanıklığı azaltan bir yöntemle (FSR) büyütülür. Pencere kipinde pencerenin boyu da değişir.
- "Sınırsız" ekranın yenileme hızına kadar çıkar. Bunun üstü görülemez, yalnızca bilgisayarı ısıtır ve görüntüyü yırtar.
- "Sınırsız" seçilince hareket de ekranla aynı hızda, saniyede en fazla 144 adımda hesaplanır. Ara kare hesabı (fizik ara
  değerlemesi) seçilmedi: her ışınlanmada ayrıca sıfırlanması gerekir ve kontrole bir adım gecikme ekler.

### Paketler
- macOS ve Windows paketini GitHub Actions hazırlar (`.github/workflows/release.yml`). `main` dalına her birleştirme testleri
  çalıştırır, iki zip'i ve taslak bir sürümü bırakır; oyun sahibi deneyip yayımlar.
- Sürüm numarası `project.godot` içindeki `config/version`'dır; ana menünün köşesinde ve oyun günlüğünde yazar.
  Yayımlanana kadar her birleştirme taslağı yeniler, sonra numara artana kadar paket çıkmaz.
- Paketler imzasızdır: iki sistem de ilk açılışta uyarır. Pakete Türkçe ve İngilizce kısa bir açılış notu konur.
- Notta oyun günlüğünün yeri ve nasıl gönderileceği yazar.

## 3. Görevler (kurallarda ve davranışta önce test)
- [x] **1. Test geçişleri** kalkar, bot ve testler taşınır.
- [x] **2. Ayarlar:** çözünürlük, kare hızı, ara kareler, metinler.
- [x] **3. Dövüş:** yön göstergesi, hasar ve skor sayıları, kombo.
- [x] **4. İmleçler.**
- [x] **5. Ana menü:** resim denemeleri, oyun sahibinin seçimi, canlandırma.
- [ ] **6. Ölçüm:** bütün testler, botlar, her çözünürlükte kare süresi (`tools/look.sh`, oyun sahibi çalıştırır).
- [ ] **7. Paketler ve açılış notu.**
- [x] **8. Belgeler:** tasarım belgesi, bölüm rehberi, skill dosyaları, README.
- [ ] **9. Durak:** oyun sahibi paketi oynar, sonra dağıtır.

## 4. Bitti sayılması için
- Oyunda hiçbir tuş bölüm, boss, eşya ya da seviye açmaz.
- 720p'den 4K'ya bütün seçenekler ve iki dil ekrana sığar.
- Paket, Godot kurulu olmayan bir bilgisayarda açılır. Bunu buradan deneyemeyiz.

## 5. Kapsam dışı
Bölüm 3, final sahnesi, oyunun gerçek adı, mağaza sayfası, ücretli imzalama.
