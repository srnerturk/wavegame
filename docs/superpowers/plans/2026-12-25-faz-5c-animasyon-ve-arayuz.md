# Faz 5C Uygulama Planı: Akıcı Şövalye ve Yeni Arayüz

Durum: onaylandı; görev 1-4 kodlandı, oyun sahibinin denemesi bekleniyor; görev 6'nın resimleri beğenildi, arayüz kodu için başlama sözü bekleniyor · Ücretli üretim yok

## 1. Bugün neden kütük duruyor
| Neden | Nerede |
|---|---|
| Vuruş ilk 0,1 saniyede bitiyor, sonra poz bekliyor ve her seferinde duruşa dönüyor | `knight.py`, `slash` |
| Beş silah da aynı üç hareketi kullanıyor: hançer de çekiç de kılıç gibi savruluyor | `Player.play_swing` |
| Gövde fareye bir karede dönüyor; kalkışın, duruşun ve dönüşün ağırlığı yok | `Player._physics_process` |
| Pelerin ve tüy her seferinde aynı ezberi oynuyor, harekete tepki vermiyor | klipler |
| Büyü, bitiriş hareketini ödünç alıyor; yenilgi hareketi hiç yok | `Run`, `knight.py` |

## 2. Değişmeyecekler
- Vuruş, atılma ve hasar anları. Tuşa basınca hüzme yine hemen çıkar; ağırlık vuruşun önüne değil devamına eklenir.
- Modelin geometrisi ve renkleri. `knight.glb` yalnızca yeni hareketlerle yeniden çıkarılır.
- Skor, ekonomi ve denge sayıları. Düşman animasyonları bu fazda yok.

## 3. Şövalye
- [x] **1. Vuruş zinciri:** Bir vuruşun bittiği yer sonrakinin başladığı yer olur. Kalça, göğüs, kol ve kılıç sırayla
      gelir; kılıç hedefi biraz aşar ve yerine oturur. Duruşa ancak vurmayı bırakınca dönülür.
- [x] **2. Silaha göre hareket** (her silahın kendi üçlü serisi)
      - Şafak: geniş, akan kılıç dansı
      - Mızrak: ileri adımla dürtüş, sonda uzun hamle
      - Çekiç: omuzdan inen ağır darbe, yerden zor kalkış
      - Hançerler: iki elle hızlı çapraz kesikler
      - Kamçı: bilekten şaklatma, kolun arkadan gelişi
- [x] **3. Koşu ve ağırlık:** Kalkışta öne, duruşta geriye, dönüşte içe yatma. Gövde fareye çok kısa sürede, yumuşak
      döner; nişan ve hüzme yine anında döner. Geri koşu için ayrı adımlar.
      Yan koşuda ayrı klip yok: kalça gidilen yöne, göğüs nişana döner.
- [x] **4. Pelerin, etek ve tüy:** Harekete, dönüşe ve atılmaya gerçek zamanlı tepki verir (Godot'nun `SpringBoneSimulator3D`
      düğümü). Olmazsa: bugünkü klipler, gecikmeli salınımla.
- [x] **4b. Zincir kamçı** (oyun sahibinin isteği): Kamçı gerçek fizikle sallanan bir ışık zinciridir (`ChainPhysics`).
      Asılı durur, yere serilir, koşarken sürüklenir; vuruşta hüzmenin ucuna kadar uçar ve geri toplanır.
      Kimin vurulduğuna yine hüzme karar verir; menzil, hasar ve hız değişmedi.
- [x] **5. Eksik hareketler:** büyü atışı (buz için el yere iner, alev için öne savrulur), özel saldırıya hazırlanma
      (her silahın kendi pozu), dizlerin üstüne düşerek yenilgi, atılmadan koşuya yumuşak çıkış, arada bir kılıcına
      bakan canlı duruş. Sonuç ekranı düşüş görülsün diye 0,6 yerine 1,5 saniye sonra açılır. Atılmada gövde kurallardaki
      yerinin en çok yaklaşık 0,3 m arkasında kalır ve kayarak yetişir; kurallardaki yer değişmez.

Kontrol: her hareket oyun açısından kare kare çizilir; testler vuruş anının kaymadığını, ayakların yere bastığını ve her
silahın kendi serisini oynadığını sınar. Akıcılığın son kararı oynayan kişinindir.

## 4. Oyun içi ekran
Fikir: dövüşürken göz ortada kalır; köşede yalnızca gereken durur, gerekmeyen kaybolur.

```
 ♥♥♥♥♥                    ŞAFAKSIZ KOMUTAN                    1.240 ◈
 ●●●○○○○○◆              ━━━━━━━◆━━━━━━━                       9.860

                                                              ×6
                                                            (halka)

                        [Atılma] [ ÖZEL ] [Büyü]
                         Boşluk   Sağ tık    Q
```

- [x] **6. Örnek resimler:** Kodlamadan önce oyun ekranı ve dükkân, gerçek oyun görüntüsü üstünde çizilir. **Oyun sahibi onaylar.**
      Çizildi (`.godot/look/ui`: oda, boss, dükkân ve ek olarak ana menü). İlk hali "çok sade" bulundu.
      İkinci yön **katedral işçiliği** beğenildi ("harika olmuş"): Blender'da dövülmüş koyu demir ve eski altın parçalar; dükkân kartı
      vitraylı sivri pencere, kombo yaprakları sönen gül pencere, oda işaretleri ışığı yanan sekiz küçük pencere.
      Süs yalnızca çerçevelerde; dövüş alanı boş kalır. Taslak betikler: `.godot/look/ui/draft`.
- [x] **7. Yazı tipi:** Gotik harfler yalnızca başlıklarda kalır. Sayılar ve açıklamalar için okunaklı, Türkçe harfli,
      lisansı açık ikinci bir yazı tipi.
      Seçilen: Figtree (SIL OFL). Kod hazır: gövde yazısı tek yerden gelir (`content/fonts/body.tres`, `body_bold.tres`).
      Dosyayı oyun sahibi indirdi; oyundaki bütün harflerin yazı tipinde olduğu ve metinlerin sığdığı sınandı.
- [x] **8. Yeni düzen**
      - Kontrol yazıları kalkar; "Nasıl Oynanır" zaten anlatıyor. Tuşun adı yalnızca yeteneğin altında, küçük bir tuş resmi.
      - "Oda 1 / 8" yerine sekiz küçük işaret ve boss mührü.
      - Kombo ancak x2'den sonra belirir, süresi çevresindeki halkadır, rengi hüzmenin rengidir.
      - Atılma, özel ve büyü aynı aileden üç mühür; dolunca kısa bir ışık.
      - Boss çubuğu ince ve koyu; kaybedilen can kısa süre soluk iz bırakır.
      - Skor ve altın küçülür, artınca kısa süre parlar.

## 5. Diğer ekranlar
- [x] **9. Ortak parçalar:** dövme demir çerçeve, seçilince altın, koyu zemin (görev 6'daki yön); ortak boşluk ve yazı boyları.
- [x] **10. Ekranlar:** ana menü, bölüm ve kılıç seçimi, dükkân, duraklatma, ayarlar, koşu sonu, bildirimler.
      Parçalar `art/items/ironwork.py` ile yapılır (`content/interface`). Kutuların çizimi `ForgedBox`, zemin `Backdrop`.
- [x] **11. Hareket:** açılış ve kapanış geçişleri, seçili düğmede ışık; klavye ve oyun koluyla dolaşma bozulmaz.

## 6. Sıra ve duraklar
1. Görev 1-2, sonra oynama: vuruş hissi doğru mu?
2. Görev 3-5 ve aynı sırada görev 6'nın resimleri.
3. Resimler onaylanınca görev 7-11.
4. Bütün testler, botlarla denge kontrolü (sonuç değişmemeli), `tools/look.sh` ile resim.

## 7. Riskler
- Hançer saniyede 4,4 kez vuruyor: hareket kısa kalmalı, yoksa titrer.
- Yumuşak dönüş kılıcı hüzmenin gerisinde bırakabilir; vuruş anında gövde nişana hemen oturur.
- Yazı tipini oyun sahibi indirir; komut hazır verilir.
