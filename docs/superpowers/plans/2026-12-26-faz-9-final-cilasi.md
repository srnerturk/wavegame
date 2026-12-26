# Aşama 4: Final cilası (0.4.0)

Amaç: sabah kalktığında oyunun tamamını baştan sona deneyebilmen. Sıra: tabanca biter, denge turu yapılır, sonra bu plan başlar. Yeni sistem eklenmez, var olanlar parlatılır.

## Dövüş ve oynanış
- [x] 1. **Silahların vuruş hissi:** Altı silahın animasyonu, duraksaması, sarsıntısı ve kıvılcımı yan yana gözden geçirilir. Zayıf kalan güçlendirilir; önce çekiç ve tabanca.
- [x] 2. **Hediyeler her vuruşta görünsün:** Duvardan seken ve çatallanan ışık da ateşi, buzu, şimşeği taşır. Bugün yalnızca ana ışık taşıyor.
- [x] 3. **Okunurluk:** Efektler üst üste binince düşman uyarıları kaybolmaz. En kalabalık odada bütün hediyelerle ölçülür, fazlası kısılır.
- [x] 4. **Okçular:** Sur okçusunun atacağı yön, ok çıkmadan daha belirgin olur (yerde çizgi yok, okçu ve yayı kızarır).

## Karakterler ve görüntü
- [x] 5. **Düşman hareketleri:** 1. ve 2. bölümün eski düşmanları (Koşucu, Sürü, Okçu, Kalkanlı) son bölümlerin kalitesine çıkar: koşu, vuruş, darbe alma. Modelleri değişmez.
- [x] 6. **Mezarcı:** Kürek savuruşuna iz, pelerinine sallanma.
- [x] 7. **Dört bölümün ışığı ve rengi** yan yana karşılaştırılır; sönük kalan odalar düzeltilir.
- [x] 8. **Küçük resimler:** Taç Işığı ve Gölge Adımı küçükken de seçilir.

## Arayüz
- [x] 9. **Tutarlılık turu:** Bütün ekranlar aynı boşluk, yazı boyu ve geçişlerle, iki dilde ve 720p'den 4K'ya taşma olmadan.
- [x] 10. **Oyun kolu:** Mühürlerin altında kol takılıyken kolun tuşları görünür; bütün menüler kolla gezilir.
- [x] 11. **Ödül anları:** Seviye ödülü, başarım ve tabancanın tamamlanması kısa bir kutlamayla gelir.
- [x] 12. **Metin turu:** Yeni bütün Türkçe cümleler son kez okunur; kullanılmayan metinler silinir.

## Ses (ücretli, onayın gerekir)
- [x] 13. (0,126 $; üretildi ve bağlandı, `tools/fetch_sounds.sh` ile inecek, kimse duymadı) Tabanca (atış, ağır atış, doldurma, saçma, ışın), üç element, hediye alma, mum yakma, ölümden kalkma, başarım: yaklaşık 12 ses, 36 deneme. **Tahmini 0,15 $, en fazla 0,50 $.** İndirmeyi sabah senin çalıştıracağın tek komut yapar; o zamana kadar eldeki sesler çalar.

## Sağlamlık ve teslim
- [x] 14. **Takılma ve hız:** En kalabalık odalarda kare süresi ölçülür, yeni efektler ilk kullanımda takılmaz.
- [x] 15. **Hata avı:** Ayrı bir ajan botlarla bütün bölümleri, seviyeleri ve silahları gezer; bulunanlar düzeltilir. Eski kayıtlar açılır.
- [ ] 16. Bütün testler, belgeler, sürüm 0.4.0, `ilerleme` dalına commit ve gönderme. `development` ve `main`e dokunmam.

## Sabah seni bekleyenler
- Oynama komutu, ses indirme komutu ve gerçek görüntü almak için bir komut.
- Yeni metinlerin, logo seçeneklerinin, denge tablosunun ve senin yerine verdiğim kararların listesi.
- Burada ekran ve hoparlör yok: hareketi ve sesi ilk sen göreceksin. Bir madde yetişmezse açıkça yazarım.

## Bu planda yok
Yeni bölüm, seslendirme, oyunun gerçek adı, yeni resim ya da müzik üretimi, modellerin yeniden yapılması.

## Onay
Oyun sahibi 26 Aralık'ta onayladı; ses üretimi için en fazla 0,50 $ dahildir. Bu gece ara onay beklenmez.
