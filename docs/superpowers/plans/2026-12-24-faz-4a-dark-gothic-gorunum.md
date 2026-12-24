# Faz 4A Uygulama Planı: Dark Gothic Görünüm

Durum: Görev 1-7 onaylandı, Görev 8 (cila) sürüyor · Tasarım: `docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`

**Amaç:** Kutu ve kapsüllerin yerini kendi ortaçağ modellerimizin alması; karanlık bir gotik
zindanda ışık kılıcının parlaması.

**Bitiş ölçütü:** Tek bir ekran görüntüsü oyunu anlatır, tehlikeler eskisi kadar kolay seçilir ve
oyun sahibi görünümü onaylar.

**Bu fazda olmayanlar:** Boss, kilit açma, kayıt ve ikinci zor oda (Faz 4B); ses, ayarlar (Faz 5).
Kurallar, hasarlar, hızlar ve oda düzenleri değişmez.

## Görünüm kararları

### Hava: dark gothic
- **Mimari:** sivri kemerler, kaburgalı sütunlar, vitray pencereler, demir parmaklıklar, zincirler,
  gargoyller, mum kümeleri, mezar taşları ve kemikler. Karakterler cartoon oranlarını korur; kan ve
  vahşet yoktur.
- **Işık:** soğuk, loş ay ışığı ana ışıktır. Duvarlarda sıcak mum ve meşale vardır. Vitraydan yere
  soluk mor-mavi ışık düşer, zeminde ince bir sis gezer.
- **Renk düzeni:** taşlar mavi-gri ve koyudur. En parlak şeyler hep oynanışla ilgilidir:

| Renk | Yalnızca şunun için |
|---|---|
| Parlak kırmızı | Tehlike uyarısı |
| Turuncu | Zarar veren ateş, ok |
| Camgöbeği, mavi, mor, altın | Oyuncunun ışığı |
| Soluk sarı | Mum ve meşale: küçük, yalnızca duvarda, yere uyarı gibi düşmez |

Sancaklar ve pelerin mat, koyu bordodur; uyarı kırmızısıyla karışmaz.

### Oyuncu: Işık Şövalyesi
Kapalı, siperlikli ortaçağ miğferi; siperlik aralığından sızan ışık; çelik zırh, güneş armalı koyu
mavi önlük, bordo pelerin. Denemedeki hatalar düzelir: miğfer Roma askerini andırmaz, zırh önlüğün
içinden çıkmaz.

### Düşmanlar

| Düşman | Yeni hâli | Uzaktan ayırt eden |
|---|---|---|
| Koşucu | Palalı goblin, sivri paslı miğfer | Büyük kulaklar, öne eğik koşu |
| Sürü | Zindan faresi | Alçak gövde, uzun kuyruk |
| Okçu | Kukuletalı iskelet | İnce gövde, büyük yay |
| Patlayan | Sırtında barut fıçısı taşıyan goblin | Kocaman fıçı, yanan fitil |
| Kalkanlı | Kule kalkanlı, zırhlı ork | En geniş gövde, önünde dev kalkan |
| Kor Büyücüsü | Cübbeli büyücü, közlü asa | Sivri kukuleta, yüzen köz |

Hepsinin gözleri hafif parlar; karanlıkta yerleri belli olur.

### Kılıçlar ve eşyalar
Üç kılıcın gerçek modeli olur: Şafak (uzun kılıç), Mızrak Işığı (ince, uzun mızrak), Güneş Çekici
(savaş çekici). 15 eşyanın her biri ortaçağ nesnesi olarak modellenir ve kartlarda resmiyle görünür.

## Kurallar

- **Vuruş alanları değişmez.** Modeller bugünkü çarpışma ölçülerine göre yapılır. Kılıç, kulak ya da
  kuyruk dışarı taşabilir ama vurulma alanı aynı kalır.
- **Animasyon kuralı beklemez.** Hüzme bugünkü gibi tuşa basıldığı an çıkar; savurma hareketi o anda
  vuruş pozundan başlar, toparlanma arkadan gelir. Düşman saldırısının hazırlık hareketi, bugünkü
  uyarı süresine sığdırılır.
- **Ölüm:** kurallarda düşman aynı anda silinir. Modeli 0,35 sn içinde ışığa dönüşerek dağılır;
  bu kalıntı kimseye çarpmaz.
- **Kameraya yakın duvarlar alçak kalır,** oyuncuyu ve düşmanı hiçbir süs örtmez.
- **Model bütçesi** (üçgen): şövalye 12 bin, düşman 5 bin, fare 1.500, bir odanın tamamı 60 bin.
  Hedef, geliştirme bilgisayarında 1080p, 40 düşman ve 60 FPS'tir.

## Yapı

```
art/                      Blender betikleri (Godot görmez: .gdignore)
  kit.py                  ortak parçalar: malzeme, zırh plakası, kumaş, iskelet
  characters/ dungeon/ items/
  build.sh                hepsini yeniden üretir
content/models/           üretilen .glb dosyaları
content/icons/            eşya ve kılıç resimleri
game/characters/
  character_model.gd      sahnenin modelden istediği: koş, saldır, sarsıl, dağıl
game/feedback/
  toon.gdshader           ortak cartoon gölgelendirici ve kenar ışığı
  remains_effect.gd       ışığa dönüşen kalıntı
```

- `core/` değişmez. Kurallar modelden habersizdir. `adapters/` içinde yalnızca `SwordResource`'a
  kılıcın modeli eklenir.
- Oyuncu ve düşman sahneleri yalnızca `CharacterModel` ile konuşur; bir modeli değiştirmek düşman
  kodunu değiştirmez.
- Üretilen dosyalar da depoya girer. Oyunu açmak için Blender gerekmez, yalnızca modeli
  değiştirmek için gerekir.

## Görevler

### Görev 1: Kanıt, şövalye oyunun içinde
En riskli iş önce yapılır ve sonunda **durulur**.
- [x] Şövalye modeli ve iskeleti; bekleme, koşma, atılma, üç savurma, yaralanma hareketleri
- [x] Ortak gölgelendirici ve gotik ışık, bugünkü odada
- [x] Koşarken ayaklar kaymaz, savurma hüzmeyle aynı anda ve aynı yöne gider
- [x] Oyun sahibi oynar ve ekran görüntüsü paylaşır. Animasyon iyi durmazsa hazır iskeletli
  paketlere (KayKit, Quaternius) dönmek burada konuşulur

### Görev 2: Model sözleşmesi (önce test)
- [x] Her karakter modelinde istenen bütün hareketler vardır, koşma ve bekleme döngüye girer
- [x] Her model ileriye bakar, ayakları yerdedir, boyu sahnesindeki ölçüye uyar
- [x] Hiçbir model üçgen bütçesini aşmaz
- [x] Her kılıcın ve eşyanın resmi vardır (Görev 5 ile)

### Görev 3: Altı düşman
- [x] Altı model, tablodaki siluetlerle; bekleme, koşma, saldırı hazırlığı, saldırı
- [x] Portaldan çıkma, yavaşlama rengi, kalkan kırılması ve fitil yeni modellerde çalışır
- [x] Ölen düşman ışığa dönüşerek dağılır
- [x] Altısı yan yana, oyun kamerası açısından çekilen resimde ayırt edilir

### Görev 4: Gotik zindan
- [x] Duvar, zemin, kapı, zor oda kapısı, sütun ve bölme modelleri; 10 oda düzeni aynı kalır
- [x] Vitray, mum, meşale, zincir, gargoyl ve sis; dükkân ve ödül ekranları aynı havada
- [x] Tuzaklar: demir kazıklar, alev püskürten gargoyl başı, zincirli ateş çubuğu
- [x] Uyarı renkleri tabloya uyar; süsler hiçbir uyarıyı örtmez

### Görev 5: Kılıçlar ve eşyalar
- [x] Üç kılıç modeli şövalyenin elinde (Görev 1'e alındı)
- [x] Üç kılıç seçim ekranında, dönen gerçek modeliyle
- [x] 15 eşyanın ve kalbin resmi dükkân ve ödül kartlarında

### Görev 6: Şölen
- [x] Hüzmenin arkasında ışık tozu, vuruş anında kıvılcım; üçüncü vuruş belirgin biçimde daha görkemli
- [x] Gün Doğumu: yerden yükselen ışık sütunları
- [x] Ufuk Çizgisi: önce ince bir çizgi, ardından odayı yaran dev mızrak
- [x] Güneş Düşüşü: tepeden inen küçük bir güneş, zeminde parlayan çatlaklar
- [x] Özel saldırılar yine 1,5 saniyeyi geçmez, tam ekran beyaz parlama yoktur

### Görev 7: Doğrulama ve onay
- [x] Tam test takımı yeşil, `core` değişmemiş
- [ ] Bot üç kılıçla birer koşuyu hatasız bitirir; oda süreleri Faz 3B'den farklı değildir
- [ ] Oyun sahibi oynar ve şunları yanıtlar:
  1. Hava istediğin kadar gotik mi, fazla karanlık mı?
  2. Tehlikeleri eskisi kadar çabuk görüyor musun?
  3. Hangi düşmanı diğeriyle karıştırdın?
  4. Kalabalıkta takılma oldu mu? Koşu kaç dakika sürdü?

### Görev 8: Cila
Oyun sahibinin isteği: arayüz oyunun ruhuna uysun, kırmızı çemberler çiğ durmasın, efektler daha
profesyonel olsun. Boss bunların hepsini kullanacağı için Faz 4B'den önce yapılır.
- [x] Uyarılar zemine yanmış rünlü bir mühürdür: alanın tamamı ilk anda görünür, içindeki kor kenara
      ulaşınca darbe iner. Ölçüler ve süreler değişmez, düşmanlar mührün üstünde durur
- [x] Arayüz: yakut kalpler, dolan güneş mührü, demir çerçeveler, altın başlıklar; tuşlar yalnızca
      ilk odada; koşu sonunda eşyaların resimleri
- [x] Yazı tipi: Grenze Gotisch (OFL); büyük başlıklar süslü, metinler ve eşya adları sade harflerle
- [ ] Oyun sahibi uyarıları, arayüzü ve yeni efektleri oynayarak onaylar
- [x] Hüzme: içinde enerji akan, ucu alev gibi dağılan bir iz
- [x] Vuruş: düşman bir an parlar, ışık darbenin yönüne saçılır
- [x] Özel saldırılar: hafif ekran dalgalanması, zeminde sönen iz, daha katmanlı patlama
- [x] Ortam: mumlarda kor taneleri, pencerelerden ışık demetleri; düşman kapıları da mühür diline geçer

## Riskler

- **Oyunun ekranını göremiyorum.** Modellerin Blender'daki resmini görebiliyorum ama Godot'daki ışığı
  göremiyorum. Bu yüzden Görev 1, 4 ve 6'nın sonunda ekran görüntüsü isteyeceğim.
- **Animasyon tahta gibi durabilir.** Görev 1 bunu en başta ortaya çıkarır.
- **Karanlık, okunabilirliği bozabilir.** Bozarsa önce ana ışık artar, uyarılar kısılmaz.
- **Işık yükü:** Çok sayıda mum gerçek ışık olmaz; çoğu yalnızca parlayan modeldir. Oda başına en
  fazla 4 gerçek süs ışığı kullanılır; tasarımdaki 8 ışık sınırı vuruş efektleri içindir.
