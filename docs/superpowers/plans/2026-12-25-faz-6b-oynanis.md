# Faz 6B Uygulama Planı: Canlı Dövüş

Durum: onaylandı, birinci kısım beğenildi, ikinci kısım kodlandı ve deneme bekliyor · Dal: `oynanis` · Ücretli üretim: ilk kısımda yok

Oynayanların yorumu: Hades hissi güzel, ama sürekli kılıç sallıyoruz; temel vuruş animasyonları beğenilmedi, daha çok, daha
akıcı olmalı; sağ tık çok güçlü ve çok hızlı doluyor.

## 1. Bugün neden tekdüze
| Neden | Nerede |
|---|---|
| Silah başına üç vuruş var. Şafak'ta aynı üçü 1,2 saniyede bir başa döner | `SwingSeries`, `sword_play.py` |
| Koşarken bacaklar koşuya verilir, vuruşun yalnızca üst gövdesi görünür. Adım, hamle ve dönüşler kaybolur; oyuncu ise hep koşar | `CharacterModel._give_legs_to_run` |
| Vuruş şövalyeyi yerinden oynatmaz, hızını da değiştirmez: ağırlığı yoktur | `Player._move` |
| Kılıç hedefin önünden 4 karede geçer, göz hareketi yakalayamaz | `sword_play.py` |
| Atılma ile vuruş birbirine bağlanmaz | `Player._update_slash` |
| Ulti botlarda 12-27 saniyede bir geldi, Bölüm 3'te bir odada dört kez | `SpecialCharge` |

## 2. Değişmeyecekler
- Tuşa basınca hüzme hemen çıkar. Ağırlık vuruşun önüne değil devamına eklenir.
- Seri üç vuruştur ve üçüncüsü bitiriştir; Yankı, kalkan kırma ve hasar sayıları aynı kalır.
- Modellerin geometrisi, nişan yardımı, büyüler, eşyalar.

## 3. Birinci kısım: Şafak ile deneme
- [x] **1. Temel vuruşlar.** Üç vuruşluk serinin üç ayrı çeşitlemesi olur, toplam dokuz hareket; aynı çeşitleme arka arkaya gelmez.
      - Dans: bugünkü geniş kesişlerin yenilenmiş hali, sonda dönüş
      - Yükseliş: alttan yukarı kesiş, omuzdan iniş, sonda sıçrayıp yere vuruş
      - Hamle: çapraz kesiş, ters kesiş, sonda uzun adımla ileri kesiş
      - Hüzmenin şekli değişmez, eğimi ve yönü kılıcın yolunu izler
- [x] **2. Bütün gövdeyle vuruş.** Vuruşun ilk 0,18 saniyesinde bacaklar da vuruşa katılır, sonra koşuya yumuşak döner.
      Şövalye nişana doğru 0,35 m, bitirişte 0,8 m kayar; düşmanın içine ve duvara girmez. O anda koşu hızı yarıya iner.
- [x] **3. Vuruşun gücü.** Kılıcın yolunda kalan ışık izi, isabette çok kısa duraklama, vurulan düşmanın darbe yönünde sarsılması.
      Kalabalıkta duraklamalar üst üste binmez.
- [x] **4. Atılma vuruşu.** Atılırken ya da bitince 0,2 saniye içinde sol tık: ileri hamle, 1,5 kat hasar, kalkan kırmaz.
      Atılma her vuruşu hemen keser. Bekleme süresi 2,5'ten 1,5 saniyeye, Rüzgâr Çizmesi'yle 1,0 saniyeye iner.
- [x] **5. Sağ tık ikinci hareket olur.** Şafak bir ışık hilali fırlatır: 8 m gider, içinden geçtiği herkese vurur, 2,5 saniyede dolar.
- [x] **6. Ulti R tuşuna, gamepad'de R1'e geçer.** Öldürme sayısıyla değil, düşmanın oda bütçesindeki ağırlığıyla dolar; kalabalık
      sayfa yaratıkları onu artık hızla doldurmaz. Kusursuz kaçış %5 ekler. Hedef: koşu başına 4-6 ulti (bugün 10-19).
- [x] **7. Ekran ve metinler.** Dövüş ekranında ikinci hareketin mührü, Nasıl Oynanır, ipuçları; Türkçe ve İngilizce.
      Bot ölçümü (Şafak, aynı tohumlar): koşu başına ulti 10 / 11 / 20 iken üç bölümde de 4; koşu süreleri %2-11 kısaldı.
- [x] **Oyun sahibi dener.** ("yeni mekanikleri beğendim, çeşitli oldu") His doğru değilse ikinci kısma geçilmez. Diğer silahlar bu denemede eski vuruşlarıyla kalır,
      sağ tıkları boştur.

- [x] **Ek yorum: uyarılar göz yoruyor.** Düşman vurmadan önce kendisi kızarır, altındaki çember kalktı. Alev püskürtecinin ağzı ve
      diken ızgarası kızarır, yoldaki şerit kalktı.

## 4. İkinci kısım: diğer silahlar
- [x] 8. Her silaha dokuz vuruş, bir atılma vuruşu ve ikinci hareket:

| Silah | İkinci hareket |
|---|---|
| Mızrak | Fırlatılır, saplanır; tekrar basınca dönerken de vurur |
| Çekiç | Sıçrar, nişan yerine iner |
| Hançerler | Yelpaze gibi beş ışık bıçağı |
| Kırbaç | Uzaktaki düşmanı yanına çeker, boss'u çekmez |

- [x] 9. Savurma: bitiriş ve atılma vuruşu düşmanı iter. Duvara ya da başka düşmana çarpan 6 hasar alır, tuzağa itilen tuzağa yakalanır.
- [x] 10. Denge: beş silah, silah başına altı koşu, üç bölüm, öncesi ve sonrası aynı tohumlarla. Çekiç ve kırbaç en çok kazanan
      iki silah oldu; Şafak aynı kaldı. Hiçbir sayı değişmedi.
- [x] 11. Sesler: hepsi eldekilerden seçildi, ücretli üretim yapılmadı
- [x] 12. Belgeler, bütün testler, sürüm 0.1.6
- [ ] **Oyun sahibi dener.**

## 5. Kararlar
| Karar | Vazgeçilen |
|---|---|
| Seri üç vuruş kalır, çeşitlemeleri artar | Beş vuruşluk seri: bitiriş, Yankı ve beş silahın dengesi baştan kurulurdu |
| Çeşitlemeler sırayla değişir, art arda gelmez | Oyuncunun seçtiği tuş dizileri: basılı tutarak oynayanı zorlar |
| Ulti seyrekleşir, gücü şimdilik aynı kalır | İkisini birden kısmak: hangisinin işe yaradığı anlaşılmazdı |
| Önce tek silah denenir | Beş silaha birden 55 hareket yapmak |

## 6. Riskler
- Bütün gövdeyle vuruş ayakları kaydırabilir. Oyun açısından kare kare çizilir, son kararı oynayan verir.
- Sık atılma oyunu kolaylaştırır. Botlar atılmadığı için bunu ölçemez; oyun sahibi ve arkadaşların koşuları gösterir.
- Kâtip ve Gölge Bilge oyuncunun vuruşlarını kullanır; ikisi de yeni vuruşlarla denenir.

## 7. Kapsam dışı
Işık lütufları (her koşuda hareketleri değiştiren güçler): bu faz beğenilirse Faz 6C. Bölüm 4, yeni silah, yeni eşya.
