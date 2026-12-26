# Işık Kılıcı (çalışma adı): Oyun Tasarım Dokümanı

Durum: onaylandı · Tarih: 2026-12-24 · Motor: Godot 4.6 · Platform: bilgisayar

**[K]** oyun sahibinin kararıdır. **[Ö]** sohbette önerilen ve itiraz edilmeyen fikirdir.
**[T]** bu dokümanda ilk kez yapılan tercihtir. Sayıların hepsi başlangıç değeridir,
oynayarak ayarlanır.

## 1. Niyet

Oyuncu, izometrik bir zindanda üzerine koşan düşman kalabalığını kılıcından çıkan
ışık hüzmesiyle biçer [K]. Oyunu ayıran şey vuruşların Final Fantasy tadında bir görsel
şölen olmasıdır [K]. Görseller cartoon tarzındadır [K]. Oyun bir roguelike'tır: skorla
eşya alınır, ölünce koşu biter, ama yeni kılıçlar ve eşyalar kalıcı olarak açılır [K].

### Hedefler
- Tek bir düşmanı kesmek bile keyif versin.
- Bir koşu yaklaşık 10 dakika sürsün ve sıkmasın [K].
- Zorluk ve düşman çeşitliliği koşu boyunca kolaydan zora artsın [K].
- Eşya birleşimleri her koşunun görüntüsünü ve oynanışını değiştirsin [Ö].

### İlk sürümde olmayanlar [T]
Çok oyunculu, mobil, seçimli hikâye (konuşmalar seçeneksizdir: `2026-12-24-hikaye.md`), birden fazla kat, kalıcı güçlenme, koşu ortasında
kayıt, çevrimiçi skor tablosu, tamamen rastgele üretilen odalar.

### Olursa başarısız sayılacağımız şeyler
- Efektler yüzünden tuzağın, ateşin ya da düşman saldırısının görülememesi.
- Eşyaların yalnızca yüzdelik artış gibi hissettirmesi.
- Oyuncunun odalar arasında beklemesi ya da boş dolaşması.

## 2. Üretim yaklaşımları

| Yaklaşım | Artı | Eksi |
|---|---|---|
| **A) 3D + hazır cartoon modeller + özel efektler (Faz 1-3 için seçildi) [K]** | Şölene en hızlı yol, ışık sahneyi gerçekten aydınlatır | Modeller başka oyunlarda görülebilir |
| **B) 3D + özgün modeller (Faz 4'ten itibaren seçilen) [K]** | Kendine ait görünüm | Eğlence kanıtlanmadan büyük emek |
| C) 2D elle çizilmiş izometrik | En saf çizgi film görünümü | Her animasyon birçok yöne çizilir, ışık taklit edilir |

Başta A seçildi, çünkü emek önce oyunun iddiası olan vuruş hissine gitmeliydi. Faz 3 sonunda
eğlence kanıtlandı ve B'ye geçildi: modeller Blender'da oyuna özel üretilir. Tarz, cartoon oranlı
ortaçağdır; zindanlar dark gothic havadadır [K]. Animasyon kanıtı başarısız olursa yedek yol
KayKit ve Quaternius paketleridir.

## 3. Koşunun akışı

```
O1 → O2 → O3 → DÜKKÂN → O4 → O5* → O6 → O7 → DÜKKÂN → O8* → BOSS
```

- **Süre:** 8 oda x ~50 sn, 2 dükkân x ~30 sn, boss ~2 dk.
- **Oda [Ö]:** Elle tasarlanır; sırası ve düşman dizilimi rastgele seçilir. Her odada 2-3
  dalga vardır. Önceki dalganın %80'i ölünce ya da 20 sn geçince sonraki dalga gelir [T].
  Oda, son düşman ölünce biter ve kapı açılır. İlk sürüm için 10 oda düzeni yapılır [T].
- **Yıldızlı odalar [T]:** Oyuncu iki kapıdan birini (O8 için dükkânın iki çıkışından birini) seçer: normal oda ya da zor oda. Zor
  odada düşman bütçesi %50 fazladır; ödülü üç eşyadan birini bedava seçmektir.
- **Dükkân:** Koşuda henüz alınmamış, açılmış eşyalardan 4 tanesi ve can yenileme satılır.
- **Ölüm:** Can bitince koşu biter. Skor, ulaşılan oda ve yeni açılan içerik gösterilir.
  "Tekrar" düğmesi 3 saniye içinde yeni koşuyu başlatır.
- **Zafer:** Boss ölünce o bölümün bir üst zorluk seviyesi açılır (bölüm başına 5 seviye). Sayılar
  `core/domain/difficulty.gd` içindedir ve Plan 8'in denge turunda botlarla ayarlandı:

  | Seviye | Bütçe ve fiyat, büyüme x | Hız | Boss canı | Sonraki dalga, ölen pay | Kalp | Ayrıca |
  |---|---|---|---|---|---|---|
  | 1 | 0 | 1,00 | 1,00 | %80 | 5 | |
  | 2 | 1,0 | 1,06 | 1,12 | %72 | 5 | Seçkinler iki oda erken gelir |
  | 3 | 2,9 | 1,12 | 1,24 | %64 | 4 | Can yenileme 1,5 kat pahalıdır |
  | 4 | 3,4 | 1,18 | 1,36 | %56 | 4 | Seçkinler sıklaşır |
  | 5 | 4,4 | 1,24 | 1,48 | %48 | 4 | |

  Bütçe = 1 + tablodaki sayı x bölümün büyümesi. Büyüme Bölüm 1'de 0,40, 2'de 0,28, 3'te 0,26, 4'te 0,21'dir: ilk bölüm hafif başlar, bu yüzden en
  hızlı o büyür. 3. seviyeye kadar hızlı artar, çünkü kalıcı mumların çoğu o zamana kadar yanar. Uyarı süreleri hiç kısalmaz; tek vuruşluk
  kalabalık her seviyede tek vuruşluk kalır.

**Yeniden oynama:** Her bölümün her seviyesi ilk yenildiğinde kalıcı bir şey açar (4 x 5 = 20 ödül). 1. seviye eşya ya da silah, 2. seviye
nadir bir ışık lütfu, 3. seviye antik tabancanın bir parçası, 4. seviye yeni bir eşya, 5. seviye şövalyenin yeni görünüşüdür. Dört parça
tabancayı açar. Her bölümün ayrıca iki kendi hedefi vardır: boss'unu hiç yara almadan yenmek ve oraya özgü bir iş. Koşu içindeki
çeşitliliği Mumcu'nun **ışık lütufları** sağlar: 1., 4. ve 6. odadan sonra üç seçenekten biri. Liste, sayılar ve kimlikler:
`../plans/2026-12-25-faz-8-ilerleme.md`.

**Prolog, "Bölüm 0: Mezar":** İlk "Başla"da kendiliğinden açılır, 2-3 dakika sürer ve altı dersle oynamayı öğretir: yürü,
atıl (2), üçlü seri, kızaran düşman (3 Koşucu), ikinci hareket (2 Okçu), özel saldırı (12 Sürü, 4 Koşucu). Bir ders, işi yapılınca ve
gelenler ölünce biter; süre yoktur. Hep Şafak'la oynanır. Son kalp gidince kalpler dolar; altın, hedef, günlük ve kritik vuruş yoktur.
Sonunda Mezarcı vardır. Bölüm ekranından yeniden oynanır, duraklatma ekranından geçilir. Ayrıntı: `../plans/2026-12-25-faz-7b-prolog.md`.

## 4. Oyuncu ve kontroller

| Eylem | Klavye ve fare | Gamepad |
|---|---|---|
| Hareket | WASD | Sol çubuk |
| Nişan | Fare | Sağ çubuk, boştaysa hareket yönü |
| Kesme | Sol tık (basılı tutulabilir) | X / Kare |
| İkinci hareket (her silahta başka) | Sağ tık | Y / Üçgen |
| Özel saldırı | R | RB / R1 |
| Atılma | Boşluk | A / Çarpı |
| Duraklatma | Esc | Start |

- **Bakış [T]:** Şövalye koştuğu yöne bakar. Vuruşta nişana döner, 0,4 sn sonra yeniden koştuğu yöne bakar;
  atılırken atıldığı yöne, özel saldırıda nişana bakar.
- **Nişan yardımı [T]:** Fare düşmanın gövdesini gösterir, arkasındaki zemini değil. Vuruş, menzildeki düşmanlardan
  nişana en yakın olana en çok 25° kayar. Özel saldırıya yardım yoktur.

- **Can [T]:** 5 kalp. Normal saldırı ve tuzaklar 1, boss'un ağır saldırısı 2 kalp götürür.
  Hasardan sonra 1 sn dokunulmazlık vardır.
- **Atılma [T]:** 0,25 sn sürer, bu sırada hasar alınmaz, bekleme süresi 1,5 sn'dir ve ekranda gösterilir.
- **Atılma vuruşu [T]:** Atılırken ya da bitince 0,2 sn içinde vurulursa şövalye ileri fırlar; vuruş 1,5 kat hasar verir ve
  1,25 kat uzağa erişir. Kalkan kırmaz, seriyi baştan başlatır.
- **Vuruş adımı [T]:** Her vuruş nişana doğru 0,35 m, bitiriş ve atılma vuruşu 0,8 m taşır; düşmana kol boyu kala durur.
  İlk 0,18 sn'de bacaklar vuruşa katılır ve koşu hızı yarıya iner.
- **İkinci hareket [T]:** her silahın kendi hareketi vardır.

  | Silah | Hareket | Menzil | En | Hasar | Dolma |
  |---|---|---|---|---|---|
  | Şafak | Işık hilali, geçtiği herkese vurur | 8 m | 2,4 m | 15 | 2,5 sn |
  | Mızrak | Fırlatılır, saplanır; tekrar basınca ya da 2,5 sn sonra vurarak döner | 9 m | 1,2 m | gidiş 16, dönüş 16 | 4 sn |
  | Çekiç | Sıçrar, havada hasar almaz, indiği yerin çevresine vurur | 6 m | 2,8 m yarıçap | 26 | 4,5 sn |
  | Hançerler | Yelpaze gibi beş ışık bıçağı | 7 m | 0,6 m | bıçak başına 8 | 2,5 sn |
  | Kırbaç | Vurduğunu yanına çeker; boss çekilmez | 7,5 m | 1,8 m | 12 | 4 sn |
  | Tabanca | Kalan mermileri 18° arayla saçar, sağ kalanı savurur, altıncı mermi de gittiği için kalkanı kırar | 6 m | 0,7 m | mermi başına 20 | doldurma 1 sn |
- **Savurma [T]:** bitiriş, atılma vuruşu ve çekicin inişi ve tabancanın saçışı sağ kalan düşmanı 2,4 m geriye atar. En az 0,4 m uçup duvara ya da başka
  düşmana çarpan 6 hasar alır. Boss savrulmaz, kalkanı tutan da savrulmaz.
- **Kusursuz kaçış:** Bir darbeden önceki son 0,25 sn'de atılınca zaman 0,5 sn yavaşlar ve 3 sn içindeki
  ilk isabetli vuruş iki kat hasar verir. Zaten yanan ateş ve oda tuzakları sayılmaz.
- **Özel saldırı [T]:** Öldürülen düşmanların oda bütçesindeki ağırlığıyla, yaklaşık 1,6 odada dolar; kusursuz kaçış %5 ekler.
  Hedef koşu başına 4-6'dır. Zaman 0,8 sn boyunca %30 hıza iner ve kılıca
  özgü büyük bir hüzme atılır. Bu sırada oyuncu hasar almaz.

## 5. Hüzme, kılıçlar ve eşyalar

Hüzme saldırının kendisidir: değdiği her düşmana hasar verir [Ö]. **Kılıç hüzmenin
şeklini, eşyalar ona ne olacağını belirler** [Ö].

### Kılıçlar

| Kılıç | Hüzme | Menzil | Hasar | Saniyedeki vuruş | Açılma |
|---|---|---|---|---|---|
| Şafak | 120° yay | 4 m | 10 | 2,5 | Baştan açık |
| Mızrak Işığı | 1 m enli çizgi | 9 m | 14 | 1,8 | İlk kez boss'a ulaş |
| Güneş Çekici | 360° patlama | 4 m | 26 | 0,9 | Toplam 1.000 düşman öldür |
| İkiz Hançer | 22° ayrılan, 0,9 m enli iki çizgi | 3,4 m | 8 | 4,4 | Donmuş Surlar'a ilk kez gir |
| Işık Kamçısı | 75° ince yay | 6,5 m | 14, son 1,6 m'de 28 | 1,5 | Şafaksız Komutan'ı yen |
| Antik Tabanca | 1,1 m enli mermi, beşinci düşmanda ya da duvarda durur | 6 m | 14 | 3,2; altıda bir 1 sn doldurma | Dört bölümü de 3. seviyede bitir |

Işık Kamçısı fizikle sallanan bir zincir olarak görünür; vuruşu yine hüzmenin alanı belirler.

Antik Tabanca'nın serisi altı atıştır; altıncısı bitiricidir (1,5 kat); kalkanı o ve saçış kırar. Atarken öne adım
atılmaz ve hızın %90'ıyla koşulur (kılıçlarda %50). Nişan 35° içindeki düşmana döner (kılıçlarda 25°), mermi 0,9 m iter
(kılıçlar 0,5 m). Kusursuz kaçış namluyu o anda doldurur. Duraklamak ya da atılmak namluyu boşaltmaz ve doldurmayı kesmez; her odaya dolu girilir. Doldurma, ikinci
hareketin dolması sayılır: Kâtip Kalemi ve Rüzgâr Mumu hızlandırır, İkiz Gölge her üçüncü saçışta hemen doldurur.
Ultisi 24 m x 2 m'lik, 50 hasarlık ışındır; 1,6 sn durur, içine giren herkese bir kez vurur. Bu sırada şövalye
kıpırdayamaz, hasar da almaz.

Her kılıcın üç vuruşluk serisi vardır. Şafak'ın üç ayrı serisi sırayla gelir: dans, yükseliş, hamle. Hüzme, kılıcın
yönünü ve eğimini izler. Üçüncü vuruş %50 daha geniş ve güçlüdür. "Genişlik"
yayda açı, çizgide en, patlamada kapladığı alandır. Yay, bütün genişlik artışlarıyla en fazla 240° olur.
Sohbetteki İkiz Ay kılıcı ilk sürümden sonraya bırakıldı [T].

### Eşyalar (25) [T]

| # | Eşya | Etki | Fiyat | Açılma |
|---|---|---|---|---|
| 1 | Ayna Kırığı | Hüzme duvardan bir kez seker | 3.000 | Baştan |
| 2 | Çatal Işık | Hüzmenin iki yanından yarım hasarlı kopya çıkar | 5.000 | Baştan |
| 3 | Buz Özü | Vurulan düşman 2 sn %50 yavaşlar | 1.500 | Baştan |
| 4 | Kor Tohumu | Ölen düşman patlar, 2 m çevreye 10 hasar verir | 3.000 | Baştan |
| 5 | Uzun Ufuk | Hüzme menzili %30 artar | 1.500 | Baştan |
| 6 | Rüzgâr Çizmesi | Atılma bekleme süresi 1,0 sn'ye iner | 1.500 | Baştan |
| 7 | Işık İzi | Atılma, geçtiği yerde 8 hasarlık iz bırakır | 3.000 | Baştan |
| 8 | Kalkan Mührü | Her odada ilk hasar engellenir | 5.000 | Baştan |
| 9 | Zincir Kıvılcım | Vuruş en yakın 2 düşmana 5 hasarla sıçrar | 5.000 | x10 komboya ulaş |
| 10 | Yankı | Serinin üçüncü vuruşu 0,3 sn sonra tekrarlanır | 5.000 | Boss'u yen |
| 11 | Kara Delik | Özel saldırı önce düşmanları merkeze çeker | 5.000 | Tek özel saldırıyla 10 düşman kes |
| 12 | Kırılgan Buz | Yavaşlamış düşman %50 fazla hasar alır | 3.000 | Buz Özü ile bir koşuda 50 düşman kes |
| 13 | Açgözlü Işık | Kazanılan skor %25 artar, can 1 kalp azalır | 3.000 | Tek koşuda 50.000 skor yap |
| 14 | Son Nefes | 1 kalp kaldığında hasar iki katına çıkar | 3.000 | Bir odayı 1 kalple bitir |
| 15 | Tuzak Ustası | Tuzakların düşmanlara verdiği hasar 3 katına çıkar | 1.500 | Tuzaklarla 30 düşman öldür (toplam) |
| 16 | Keskin Işık | Kritik vuruş şansı %10 artar | 3.000 | Baştan |
| 17 | Yükselen Işık | Kritik şansı komboyla artar, x10'da +%20 | 3.000 | Baştan |
| 18 | Kör Nokta | Atılmadan sonraki 2 sn içindeki ilk savuruş kesin kritik olur | 5.000 | 50 kritik vuruş yap (toplam) |
| 19 | Parlama | Kritik patlaması %50 daha geniş alana yayılır | 3.000 | Bir koşuda 15 kritik vuruş yap |
| 20 | Kâtibin Kalemi | İkinci hareket %35 erken döner | 3.000 | Batık Kütüphane, seviye 1 |
| 21 | Kırık Taç | Ölen her seçkin özel saldırıyı %15 doldurur | 3.000 | Kopuk Saray, seviye 1 |
| 22 | Golem Kalbi | En çok kalp 1 artar, yeni kalp dolu gelir | 3.000 | Sönen Katedral, seviye 4 |
| 23 | Kurt Dişi | Son anda atılmadan sonraki 3 vuruş %50 sert olur | 3.000 | Donmuş Surlar, seviye 4 |
| 24 | İkiz Gölge | Her üçüncü ikinci hareket bedelsizdir | 5.000 | Batık Kütüphane, seviye 4 |
| 25 | Kralın Mührü | Eşyalar ve kalpler %20 ucuzlar | 1.500 | Kopuk Saray, seviye 4 |

Şekil değiştiren iki eşyanın her hüzmedeki karşılığı:

| Eşya | Yay | Çizgi | Patlama |
|---|---|---|---|
| Ayna Kırığı | Ortası menzil içinde duvara değerse, o noktadan yansıma yönüne aynı yay | Duvardan yansıyıp kalan menzili kadar gider | Menzildeki en yakın duvar noktasından odaya doğru 120° yay |
| Çatal Işık | İki yanına 40°'lik ek yay (240° sınırına dahil değildir) | 20° sağa ve sola birer kopya | Dışına 1,5 m'lik ek halka |

Yansıma ve kopyalar yarım hasar verir. Bir düşman aynı vuruştan yalnızca bir kez, en yüksek
hasarla etkilenir.

**Ne sayılır:** Kaynağı ne olursa olsun (hüzme, eşya, tuzak, patlama) her düşman ölümü skor,
kombo ve özel saldırı dolumu kazandırır; düşmanı tuzağa çekmek bu yüzden değerlidir. Tek
istisna: özel saldırının öldürdükleri özel saldırıyı doldurmaz. İsabet eşyalarını (3, 9)
yalnızca hüzme, yansıması, kopyası ve yankısı tetikler; iz, patlama ve tuzak tetiklemez.

Eşyalar birlikte çalışır ve etkileri şu sırayla uygulanır: şekil (1, 2, 5) → isabet
(3, 9, 12, 14) → ölüm (4) → tekrar (10). Sıçrama, patlama ve yankı başka bir sıçrama,
patlama ya da yankı başlatmaz; sonsuz zincir böylece engellenir.

### Kritik vuruş: "Işık Patlaması"
Her savuruşta bir kez zar atılır: %5 şans, eşyalarla en fazla %35. Kritik savuruş iki kat vurur ve kalkanla
engellenmeden ilk vurduğu düşmanda patlar: 1,6 m çevresindeki diğer düşmanlara 8 hasar. Yalnızca kılıç savuruşu
kritik olur; özel saldırı, yankı, zincir ve patlama olmaz. Düşmanlar kritik vurmaz. Kör Nokta'nın kesin
kritiği %35 sınırına bağlı değildir.

### Işık lütufları

1., 4. ve 6. odadan sonra üç seçenekten biri alınır, yalnızca o koşuda geçer. Üçüncü vuruş, atılma, ikinci hareket ve özel saldırıya birer element gelir.
Hareketin vurduğu ve ölmeyen herkes elementi alır; yankı, engellenen vuruş ve yeni buz heykeli olan almaz. Lütfun kendi hasarı başka lütuf, patlama ya da
zincir başlatmaz.

| Element | Tek | İki lütufla |
|---|---|---|
| Ateş | Tutuşur: 4 sn, yarım saniyede 2 hasar | Ateş yakındakine de sıçrar |
| Buz | 2 sn yarı hızda yürür; özel saldırıda 3 sn donar | 1 sn donar |
| Şimşek | Her birinden en yakın 2 düşmana 6 hasar | 4 düşmana |

- Aynı vuruşta kimseye iki şimşek değmez. Donan, sonraki vuruşta kırılır; boss donmaz, yavaşlar.
- Atılma lütfunda yoldakiler ayrıca 6 hasar alır, Işık İzi'nin 8'ine eklenir.
- Dolu hareket bir daha gelmez. Boş hareket üçten azsa biri ikinci bir elementle gelir. Açık bir nadir lütuf iki seçimden birinde çıkar.
- Nadirler: Kor Yürek (yanarken ölen 2 m'ye 10 hasarla patlar, ateş yaymaz), Sessiz Kar (son anda atılma 5 m içini yavaşlatır),
  Gölge Adımı (atılma bittikten sonra 1,5 sn içinde kılıçla öldüren hemen yine atılır, atılma başına bir kez), Taç Işığı (kılıç ışığıyla en az 5 düşman öldüren özel saldırı
  %25 dolu başlar).

### Buz ve ateş

- Donmuş düşman ilk vuruşta kırılıp ölür, kalkanı da korumaz. Boss donmaz.
- Yanan boss dört kat hasar alır. Sıçrayan ateş 1,2 m yakındakine bir kez geçer.
- **Kor Tohumu:** Donmuş düşmanın patlaması sağ kalanları 3 sn dondurur, yanan ya da yanarak ölen düşmanınki tutuşturur.
- **Zincir Kıvılcım:** Kıvılcım önce donmuşlara sıçrar ve 4 m yerine 6 m uzağa ulaşır; donmuşu kırar.

Q'daki iki büyü (Buz Dalgası ve Alev Dalgası) Plan 8'de kaldırıldı: buz ve ateş artık lütuflarla gelir. Koşuda yalnızca eşya
ve lütuf seçilir.

## 6. Skor, kombo ve ekonomi

- **Skor:** Düşmanın taban puanı x kombo çarpanı. Harcanmaz.
- **Altın:** Düşmanın taban puanı x kombo payı. Pay x1 komboda 0,9, x10 komboda 1,7'dir. Skor aynı
  zamanda para olduğunda uzun bir kombo bütün dükkânı satın alıyordu.
- **Kombo [T]:** x1 ile başlar, her 5 öldürmede 1 artar, en fazla x10 olur. Hasar alınca x1'e
  döner. 4 sn isabet yoksa bir kademe düşer. Bu sayaç dükkânda ve odalar arasında durur.
- **Beklenen gelir:** Botlar ilk dükkâna 2.500-3.300, ikinciye 5.300-7.400 yeni altınla varır; daha uzun
  kombo yapan bir oyuncu daha fazla kazanır.
- **Yenileme:** Satılmamış eşyalar 500 altına değişir; aynı dükkânda her yenileme iki kat pahalıdır.
- **Fiyatlar:** Eşya tablosundaki fiyatlar ilk dükkân içindir, ikinci dükkânda 1,5 katıdır.
  Zor odaların bedava eşyalarıyla birlikte koşu başına 3-5 eşya hedeflenir.
- **Lanetli sandık:** 4. ve 6. oda temizlenince köşede belirir, yanında 1 sn bekleyince açılır. Rastgele bir
  eşya verir (eşya kalmadıysa 2.000 altın). Sonraki odanın bütçesi normalin yarısı kadar artar ve o odadaki
  ilk darbe 2 kalp götürür. Kalkanın engellediği darbe laneti bitirmez.
- Son dükkândan sonra kazanılan altın kullanılmaz. Boss puanı çarpanla artmaz.
- **Can yenileme:** 1 kalp, 1. bölümün 1. seviyesinde 1.000 altın; fiyatı eşyalarla birlikte artar. Her dükkânda en fazla 2 kez alınır.
- İçerik yalnızca hedeflerle açılır, altınla değil [Ö].

## 7. Düşmanlar ve engeller [T]

| Düşman | Davranış | Can | Puan | Bütçe | İlk oda |
|---|---|---|---|---|---|
| Koşucu | Doğruca koşar, yakından vurur | 10 | 30 | 1 | 1 |
| Sürü | Küçük ve hızlı, 5'li gelir | 5 | 15 | 0,5 | 1 |
| Okçu | Uzak durur, 1 sn nişan alıp ok atar | 15 | 60 | 2 | 3 |
| Patlayan | Yaklaşır, 1 sn yanıp sönerek patlar | 15 | 60 | 2 | 5 |
| Kalkanlı | Önden hasar almaz; üçüncü vuruş kalkanı kırar | 40 | 100 | 3 | 6 |
| Kor Büyücü | Oyuncunun altına 1,2 sn sonra yanan alan açar | 30 | 120 | 3 | 8 |
| Buz Goblini | Koşucu gibi; donmaz ve yavaşlamaz, ateşten iki kat etkilenir | 20 | 60 | 2 | 4 |
| Kor Goblini | Koşucu gibi; yanmaz, iki kat uzun donar ve yavaşlar | 20 | 60 | 2 | 7 |
| Donmuş Asker (Bölüm 2) | İlk ölümde 4 sn buz heykeli olur, kırılmazsa tam canla kalkar | 10 | 45 | 1,5 | 1 |
| Kar Kurdu (Bölüm 2) | 3'lü gelir, 0,45 sn çöküp 4 m sıçrar, terastan atlar | 10 | 25 | 1 | 1 |
| Sur Okçusu (Bölüm 2) | Terastan inmez, 1 sn nişan alıp uzağa ok atar, aynı anda en çok 2 tane | 15 | 70 | 4 | 2 |
| Çancı (Bölüm 2) | Dövüşmez; 1,2 sn savurup çalar, heykeller hemen kalkar | 25 | 120 | 3 | 4 |
| Yansıma (Bölüm 3) | Üçe bölünür; gerçeğe vurulursa sahteler ölür, sahteye vurulursa üçü de gerçek olur (uyanan 20 can) | 30 | 170 | 6 | 1 |
| Sayfa yaratığı (Bölüm 3) | Kalabalık, tek vuruşluk, hızlı | 10 | 30 | 1 | 1 |
| Kopuk sayfa (Bölüm 3) | 5'li gelir | 5 | 15 | 0,5 | 1 |
| Kâtip (Bölüm 3) | Son vuruşunun biçimiyle vurur, 0,95 sn uyarı | 40 | 120 | 4 | 4 |
| Kör Kütüphaneci (Bölüm 3) | Atılma, üçüncü vuruş ve özel saldırıyı duyar; oraya 2 canlık vuruş, 0,9 sn uyarı | 70 | 180 | 6 | 6 |
| Mimik (Bölüm 3) | Zor kapı odasında sandık gibi bekler, arada nefes alır | 60 | 300 | - | zor kapı |
| Boş Zırh (Bölüm 4) | Koşucu gibi, içi boş geçit zırhı; saniyede 4,8 m koşar, 0,38 sn uyarı, savrulunca hemen düşer; ince silahlar ilk vuruşta kırar | 14 | 45 | 1,5 | 1 |
| Taş Yavru (Bölüm 4) | 3'lü gelir, 6 m yaklaşana, vurulana ya da en çok 5 sn geçene kadar heykel gibi durur; Kar Kurdu gibi sıçrar, kaçırırsa 1,6 sn başı yerde saplı kalır | 10 | 25 | 1 | 1 |
| Koçbaşı (Bölüm 4) | 0,8 sn yeri eşeler, 14 m dümdüz koşar; duvarda 1,6 sn sersemler, kırık kenarda 0,55 sn sallanıp düşer ve tutunamaz | 60 | 150 | 5 | 3 |
| Çapacı (Bölüm 4) | 0,9 sn çapa çevirir, 9 m atar; yakaladığını çeker (can almaz), sonra 0,6 sn uyarıyla vurur. Sütun keser, atılma kurtarır; çapası elindeyken savrulmaz | 60 | 140 | 4,5 | 5 |

**Seçkinler:** 6. odadan itibaren üç dalganın birinde taçlı, altın kenarlı ve %30 büyük bir düşman gelir:
Koşucu (50 can), Okçu (45) ya da Kalkanlı (120). Puanı 3, altını 4 kattır.

Oda bütçeleri: 23, 27, 30, 34, 40, 46, 49, 55. Bölüm 2: 35, 41, 53, 59, 70, 80, 87, 97; eşya fiyatları 1,2 kat. Bölüm 3: 52, 60, 77, 88, 104, 117, 129, 142; 2,5 kat. Bölüm 4: 79, 91, 117, 135, 156, 177, 196, 215; 3,3 kat. Fiyat, bölümün kazandırdığı altını izler.
Bölüm 4'te kalabalık dışındaki düşmanlar %15 daha dayanıklıdır; Boş Zırh kalabalıktan sayılır. Ekranda aynı anda en fazla 40 düşman bulunur;
fazlası yer açıldıkça gelir.

| Engel | Davranış | İlk oda |
|---|---|---|
| Diken zemini | 0,7 sn uyarı, 1 sn açık, 2 sn kapalı | 2 |
| Alev püskürteci | 0,7 sn uyarı, 1,5 sn alev, 2 sn kapalı | 4 |
| Dönen ateş çubuğu | Sürekli ve sabit hızda döner | 7 |
| Buz zemini (Bölüm 2) | Hasar vermez; oyuncu da düşman da kayar (hız saniyede 9 m/sn değişir), itilen düşman uzağa savrulur, atılma kaymayı bitirir | 3 |
| Düşen buz (Bölüm 2) | 1 sn uyarı, 1,3 m yarıçapa düşer, 2,2 sn ara | 5 |
| Devrilen raf (Bölüm 3) | 1 sn uyarı, 1,6 × 5 m şeride düşer, 3,4 sn ara | 5 |
| Kırık kenar (Bölüm 4) | Oyuncuyu düşürmez; kenara 1,5 m yakın düşmanı her vuruş, 2,8 m yakını savuran vuruş düşürür; düşen ölmüş sayılır. Kalkanlı ve seçkinler bir kez 1,5 sn tutunur, savunmasız kalır, ikincide düşer | 1 |
| Rüzgâr (Bölüm 4) | Flamalar 1 sn gerilir, 1,6 sn saniyede 2,6 m iter; can almaz, düşmanı kırık kenardan düşürür, oyuncuyu düşürmez | 3 |
| Sallanan gülle (Bölüm 4) | 3,4 saniyede bir gidip gelir, çarptığını savurur | 5 |

Engeller düşmanlara da 5 hasar verir (10 iken odalar kendi kendine boşalıyordu); böylece oyuncu onları silah gibi kullanabilir.
İlk odadan sonra her oda bir ya da iki yeni tehdit tanıtır: O1 Koşucu ve son dalgada Sürü, O2 diken,
O3 Okçu, O4 alev ve Buz Goblini, O5 Patlayan, O6 Kalkanlı, O7 ateş çubuğu ve Kor Goblini, O8 Kor Büyücü. Oda düzeni, o ana
kadar tanıtılmış engelleri içerenler arasından seçilir; engel tanıtan odada o engeli içeren
düzen zorunludur. 10 düzenin 2'si engelsiz, 3'ü dikenli, 3'ü alevli, 2'si ateş çubukludur.

**Prologun mini boss'u: Mezarcı, 350 can.** Küreğini yere indirir (1,4 sn uyarılı daire) ve iki kez savurur (1,2 ve 1 sn uyarı, kendi
kızarır). Tek aşamadır. Yenilince ölmez, pes edip oturur.

**Boss: Kor Golemi, 900 can, 5.000 puan.**
1. %100-60: Yumruk (uyarılı daire) ve düz hat boyunca koşu.
2. %60-25: Koşucu çağırır, zeminde yanan şeritler açar.
3. %25-0: Hızlanır, dönen ateş çubuklarını vücudundan çıkarır.

**Bölüm 2'nin boss'u: Şafaksız Komutan, 850 can, 8.000 puan.**
1. %100-50: Peş peşe iki kesik (uyarılı daireler) ve dar bir şerit boyunca hamle.
2. %50-0: Üç kesik, üç kola ayrılan buz hilalleri, Donmuş Asker çağırır.
3. Canı bitince 3 sn buz heykeli olur, zarar görmez; %35 canla kalkar. Kar fırtınası başlar, hızlanır ve üst üste üç hamle yapar.

**Bölüm 3'ün boss'u: Gölge Bilge, 2.000 can, 10.000 puan.** %65'e kadar üçe bölünür. %65-30 arasında altı mumun ışığını
yutar ve hasar almaz; mumlar yakılınca 5 saniye açık kalır, 20 saniyede yakılmazsa fırsat kaçar. Sonra şövalyenin gölgesi
olur, onun kılıcıyla üçlü seri yapar. Ayrıntı: `../plans/2026-12-25-faz-6a-bolum-3.md`.

**Bölüm 4'ün boss'u: Taçlı Kral, 2.500 can, 15.000 puan.**
1. %100-65: Yürüyen Taht'ın üstündedir. Pençe atar ve dümdüz koşar; kırık kenara koşarsa taht 3,5 sn boşluğa sarkar, Kral iki kat hasar alır.
2. %65-30: Yayadır, ışıktan kalkanı 12 vuruş dayanır. Ona doğru (4,5 m içinden) vurulan muhafız kalkanı hemen kırar; kalkan 9 sn sonra
   döner. Kılıcını yere indirince terasın gevşek bir parçası 1,5 sn uyarıyla kopar.
3. %30-0: Şövalyenin ışığını 2,6 sn çeker. Uzak durulursa ışık geri döner: ulti dolar, Kral 3 sn açık kalır. Son vuruş onu aşağı uçurur.

## 8. Görsel şölen ve okunabilirlik

Şölen kademelidir [Ö]:

| An | Donma | Kamera | Görsel |
|---|---|---|---|
| Normal vuruş | 0,045 sn | Çok hafif sarsıntı | İnce hüzme, kıvılcım, kılıcın ardında ışık izi, düşman sarsılır |
| Üçüncü vuruş | 0,08 sn | Orta sarsıntı | Geniş hüzme, zeminde ışık izi |
| Kritik vuruş | 0,1 sn | Orta sarsıntı | Beyaz-altın hüzme, pus halka halka açılır, en yakın mum parlar |
| Ölüm | yok | yok | Işık parçalarına dağılma, uçan skor |
| Özel saldırı | 0,12 sn + yavaş çekim | Yakınlaşma | Ekran kararır, büyük hüzme, şok dalgası |

Donma, sarsıntı ve düşmanın gövdesinin savruluşu silahın ağırlığıyla çarpılır; hasarı değiştirmez:

| Silah | Ağırlık | Normal / üçüncü vuruşta donma | Kendine özgü |
|---|---|---|---|
| Şafak, Işık Kamçısı | 1 | 0,045 / 0,08 sn | Kılıcın izi, zincir |
| Mızrak Işığı | 1,15 | 0,052 / 0,092 sn | Uzun iz |
| Güneş Çekici | 1,7 | 0,077 / 0,136 sn | Hüzmeden 0,06 sn sonra yer çatlar, taş sıçrar, kamera sarsılır; kimse vurulmasa da |
| İkiz Hançer | 0,6 | 0,027 / 0,048 sn | Hızlı ve hafif |
| Antik Tabanca | 0,6 | 0,027 / 0,048 sn | Her atış gövdeyi 14 cm geri teper ve kamerayı hafifçe, altıncı atış sertçe sarsar |

Donmalar üst üste eklenmez: kalabalığa vurmak tek düşmana vurmak kadar durdurur. Bir donmanın ardından oyun onun 1,5 katı kadar
akmadan aynı ya da daha zayıf bir donma gelmez. Zayıf sarsıntı güçlü olanı kesmez.

- **Kombo hüzmeyi büyütür:** x1-2 camgöbeği, x3-5 mavi, x6-9 mor, x10 beyaz ve altın kenarlı.
  Genişlik her renk
  basamağında %10, en fazla %30 artar ve vuruş alanını da büyütür.
- **Tehlike rengi ayrıdır:** Parlak kırmızı ve turuncu yalnızca oyuncuya zarar veren şeylerde
  kullanılır; mumlar soluk sarı, kumaşlar mat bordodur. Durduğu yerden vuran düşman, vuruşuna kadar kendisi kızarır; altına bir şey çizilmez. Okçular da öyledir: 1 sn boyunca okçu ve yayı kızarır, okun ucunda kor toplanır, son 0,4 sn gövde dönmez; ok o yöne uçar. Alev püskürtecinin ağzı, diken
  zemininin ızgarası da öyle kızarır. Zemindeki kırmızı işaret yalnızca darbe başka bir yere inecekse çizilir: boss
  saldırıları, Kâtip, Kör Kütüphaneci, yere atılan ateş, düşen buz ve raf. Zemindeki uyarılar her zaman oyuncu efektlerinin üstünde çizilir. Karakterler ise uyarının üstünde durur.
- **Kalabalık tek tip değildir:** Aynı türün düşmanları boyda en fazla %12, ten ve zırh tonunda da ayrılır.
  Vuruş alanları aynıdır; seçkinler ve boss'lar kendi boyunda kalır.
- **Kalabalık sınırı:** Aynı anda en fazla 8 dinamik ışık yanar; aynı vuruşta çok sayıda düşman
  ölürse donma bir kez uygulanır.
- **Rahatlık ayarları:** Sarsıntı kapatılabilir ya da azaltılabilir. Az parlama ani ışıkları %30'a indirir.
- **Çözünürlük ve kare hızı:** 720p, 1080p, 2K ve 4K seçilir; ekrandan büyük olan gösterilmez, ilk değer en fazla 2K'dır.
  Yalnızca oyun dünyasının çizimi değişir, yazılar keskin kalır. Kare hızı 60 ya da sınırsızdır; sınırsız, ekranın yenileme
  hızında durur ve hareket de en fazla saniyede 144 adımla ona uyar.
- **Takılmasız ilk kullanım:** Oyun açıldıktan sonraki ilk dövüşten önce ekran kısa süre kararır ve bütün efektler bir
  kez çizilir ("Işıklar hazırlanıyor"). Böylece ekran kartı onları dövüşün ortasında hazırlamaz.
- **Sayılar:** Her vuruşun hasarı düşmandan fırlar, büyür, yana savrulur ve düşerek söner. Öldüren vuruşta hasar yerine
  yaldızlı ve daha büyük skor çıkar. Kritik en büyüğüdür; skor ve kritik gotik
  rakamlı ve altın çerçevelidir. Sayılar akkor doğar, kendi rengine soğur, gövdelerden küçük kalır. Aynı anda en fazla 12 hasar sayısı görünür, yanma tek sayıda toplanır.
- **Yön:** Şövalyenin önünde, zemine yatan soluk bir ışık yayı durur; uyarılar hep onun üstüne çizilir.
- **İmleç:** Menüde dövülmüş bir uç, dövüşte küçük bir nişan. Oyun kolu kullanılınca gizlenir.
- **Kamera:** Sabit izometrik açı, ortografik, oyuncuyu yumuşak izler, dönmez.
- **Yumuşak görüntü:** Kenarlar pürüzsüz, ışık geçişleri ve gölge kenarları yumuşaktır; görüntü bulanıklaştırılmaz.
  Her bölümün kendi renk ayarı vardır.
- **Performans hedefi:** 1080p'de, 40 düşmanla, geliştirme bilgisayarında 60 FPS.

Dövüşürken göz ortada kalır. Sol üstte kalpler ve bölümün yolu (her oda için ışığı yanan bir pencere, sonunda boss),
sağ üstte altın ve skor, altta atılma, ikinci hareket ve özel saldırı mühürleri tuşlarıyla durur. Kombo yalnızca x2'den sonra
sağda bir gül pencere olarak belirir; yaprakları süresi azaldıkça söner, rengi değişince ışığı halka gibi açılır. Oyunda ilerlemeyi atlatan hiçbir tuş yoktur. Kontroller ekranda anlatılmaz. Diğer ekranlar: ana menü, kılıç seçimi, dükkân, duraklatma, ayarlar, koşu
sonu ve açılacak hedeflerin listesi. Arayüz Türkçe ve İngilizcedir; ilk açılışta bilgisayarın dili Türkçe
değilse İngilizce başlar. "Blade of Light" geçici bir kod adıdır.

## 9. Teknik yapı

Dil GDScript'tir [T]. Kurallar Godot sahnelerinden ayrıdır, bağımlılık yalnızca içeri doğrudur:

```
sahneler, efektler, ses, kayıt dosyası  →  bağdaştırıcılar  →  kullanım durumları  →  kurallar
```

| Katman | Klasör | Sorumluluk |
|---|---|---|
| Kurallar | `core/domain` | Kombo, skor ve cüzdan, can, hüzme tanımı, eşya etkileri, oda bütçesi, hedefler |
| Kullanım durumları | `core/application` | Koşu başlat, vuruş uygula, oda bitir, eşya al, koşu bitir |
| Bağdaştırıcılar | `adapters` | Kayıt, rastgelelik, içerik verisi okuma, sahne ile kurallar arasında çeviri |
| Oyun | `game` | Sahneler, fizik, düşman hareketi, efekt, ses, arayüz |

- `core` hiçbir `Node`, sahne, dosya ya da `Input` kullanmaz. Rastgelelik ve kayıt arayüz
  üzerinden dışarıdan verilir; aynı tohum aynı koşuyu üretir.
- **Vuruşun akışı:** Kılıç bir hüzme tanımı üretir → eşyalar tanımı değiştirir → sahne
  düşmanların konumunu verir → kurallar kimin vurulduğunu, hasarı, ölümü ve skoru hesaplar → sonuç olayları
  efektlere ve arayüze gider. Efektler hiçbir oyun kararı vermez.
- Kılıç, eşya, düşman ve oda değerleri veri dosyalarında durur.
- Kayıt `user://` altında sürüm numaralı tek JSON dosyasıdır: açılan içerik, hedef ilerlemesi,
  en yüksek skor. Ayarlar ayrı bir dosyada durur ki bozulurlarsa ilerleme kaybolmasın. Bozuk dosya
  yedeklenir, oyun temiz kayıtla açılır.
- `core` test önce yazılarak, GUT 9.6.1 ile geliştirilir [K]. Görsel his otomatik test edilmez, oynanarak onaylanır.

## 10. Fazlar

| Faz | İçerik | Bitti sayılması için |
|---|---|---|
| 1. Vuruş hissi | Tek oda, Şafak, Koşucu, atılma, kombo, hüzme, donma, parçalanma, uçan skor; geçici görseller | Oyun sahibi 5 dakika oynayıp tek düşmanı kesmenin keyifli olduğunu onaylar |
| 2. Koşu döngüsü | Dalgalar, can, ölüm, 3 oda düzeni, dükkân, 5 eşya (1, 2, 4, 5, 8), koşu sonu ekranı | Koşu baştan ölüme ya da son odaya oynanır ve yeniden başlar |
| 3. Çeşitlilik | 3A: kalan 5 düşman, 3 engel, 10 oda, zor oda (O5), Buz Özü. 3B: 3 kılıç, özel saldırılar, kalan 9 eşya; içerik henüz kilitsiz, görseller geçici | Art arda iki koşu belirgin biçimde farklı hissettirir |
| 4A. Dark gothic görünüm | Kendi ortaçağ modellerimiz, animasyonlar, gotik zindan, ortak gölgelendirici, nihai efektler | Tek ekran görüntüsü oyunu anlatır ve tehlikeler yine okunur |
| 4B. Boss ve kalıcı çeşitlilik | Boss, ikinci zor oda (O8), hedefler, kilit açma ve kayıt | Koşu boss'la biter, açılan içerik sonraki koşuda görünür |
| 5. Cila | Ses, müzik, menüler, ayarlar, zorluk seviyeleri, denge, Windows ve macOS paketleri | Oyunu bilmeyen biri yardımsız bir koşu bitirir |

Her faz oynanabilir bir sürümle biter. Faz 1 onaylanmadan Faz 2'ye geçilmez. Her fazın uygulama
planı kendi başında ayrıca yazılır.

## 11. Açık konular

- **Yayın yeri ve oyunun adı:** Faz 5'ten önce kararlaştırılır, önceki fazları etkilemez.
