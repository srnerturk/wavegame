# Yol haritası

Durum: sıra ve kapsam oyun sahibiyle kararlaştırıldı · Güncelleme: 2026-12-24

Her aşama oynanabilir bir sürümle biter ve başlamadan önce kendi planı yazılıp onaylanır.
"Bölüm" bir haritadır: 8 oda ve 1 boss. Eski planlardaki "Faz" sözcüğüyle karışmasın diye bu ad seçildi.

## Bitenler
Bölüm 1 baştan sona oynanır: 3 kılıç ve özel saldırıları, 15 eşya, 2 büyü, 6 düşman, 10 oda düzeni,
Kor Golemi, sesler ve müzik, gotik görünüm, altın ekonomisi, beklemeli atılma.

## Aşama 1: Kalıcı ilerleme
- [x] Hedefler yeni kılıç ve eşya açar
- [x] Kayıt: açılanlar, hedef ilerlemesi, en yüksek skor. Bölümleri de taşıyacak biçimde kurulur
- [x] Koşu sonunda açılanlar ve en yakın hedefler görünür
- [x] 8. odaya ikinci zor yol, dükkânın çıkışında

Ayrıntı: `2026-12-24-faz-4b-boss-ve-kalici-cesitlilik.md`, Görev 2-5

Kodlandı, oyun sahibi beğendi.

## Aşama 2: Dövüşe çeşitlilik
- [x] Kusursuz kaçış
- [x] Seçkin düşmanlar
- [x] Buza ve ateşe dayanıklı düşmanlar; dayanıklılık modelden okunur
- [x] Element tepkimeleri: büyüler eşyalarla birleşir
- [x] Lanetli sandık: ödül verir, odayı zorlaştırır

Ayrıntı: `2026-12-24-faz-4c-denge-ve-buyuler.md`, Görev 3-4. Son iki maddenin kuralları
tasarım belgesinde; oyun sahibinin denemesini bekliyor.

## Aşama 3: Menüler
- [x] Ana menü: Başla, Ayarlar, Nasıl Oynanır, Çıkış
- [x] Türkçe ve İngilizce; seçim kaydedilir
- [x] Duraklatma, ses seviyeleri, sarsıntı ve parlamayı azaltma

Ayrıntı: `2026-12-24-faz-4d-menuler.md`. Kodlandı, oyun sahibinin denemesini bekliyor.

## Aşama 3B: Hikâye ve ilk sinematikler
- [x] Hikâyenin omurgası ve hikâyeci ajan
- [x] Bölüm 1'in açılışı, boss önü ve boss arkası

Ayrıntı: `2026-12-24-faz-4e-hikaye-ve-sinematik.md`, çizgi roman tarzı seçildi, sahneler, sesler ve müzik bağlandı; oyun sahibinin izlemesi bekleniyor. Oyunun tamamı 4 ya da 5 bölüm olacak.

## Aşama 4: Bölüm 2
Ayrıntı: `2026-12-24-faz-5a-bolum-2.md` ve `2026-12-24-faz-5b-bolum-2-hikaye-ve-ses.md`. Kodlandı, oynanmayı bekliyor.

- [x] Deneme odası: büyük, merdivenli, iki katlı tek oda. Beğenilirse kalanı yapılır
- [x] Menüde bölüm seçimi; Bölüm 2 kilitliyken nasıl açılacağı görünür
- [x] Bölüm kavramı: her bölümün kendi odaları, düşmanları, bütçeleri, boss'u, görünümü ve müziği
- [x] Yeni harita görünümü ve 8 oda
- [x] Yeni düşmanlar; en az biri yükseklik farkını kullanır
- [x] Yeni silahlar
- [x] Yeni boss
- [x] Bölüm 2'nin sesleri, müziği ve üç sahnesi

Merdivenin bedeli: kurallar bugün düz bir zeminde çalışır, düşmanların yüksekliği kilitlidir ve
hüzme, büyü, uyarı işareti ile nişan sıfır yükseklikte çizilir. Bu yüzden önce deneme odası yapılır.

Öneri: yükseklik görünüşü ve yolu değiştirsin, isabeti değiştirmesin; merdiven ve basamaklar
düşmanları dar geçitlere toplasın. Yüksekliğin isabeti de değiştirmesi bütün kılıçları,
büyüleri ve dengeyi yeniden ele almayı gerektirir.

## Aşama 5: Son cila ve yayın
- [x] Yumuşak ve pürüzsüz görüntü: kenarlar, gölgeler, ışık geçişleri, köşe gölgeleri, renk ayarı; modeller değişmedi
- [x] Akıcı şövalye ve yeni arayüz: `2026-12-25-faz-5c-animasyon-ve-arayuz.md`
- [x] Çevre sanatı, bütün odalar: `2026-12-25-faz-5d-cevre-sanati.md` (oyun sahibinin son bakışı bekleniyor)
- [x] Boss ve büyülere özel sesler: `2026-12-25-faz-5e-boss-ve-buyu-sesleri.md` (oyun sahibi beğendi)
- [ ] Zorluk seviyeleri ve iki bölümün son dengesi: `2026-12-25-faz-5f-zorluk-ve-denge.md` (kodlandı, oynanıyor)
- [ ] Karanlıktan aydınlığa odalar, pus, kritik vuruş: `2026-12-25-faz-5g-isik-ve-pus.md` (kodlandı, oynanacak)
- [ ] Arkadaşlara dağıtılacak sürüm: `2026-12-25-faz-5h-arkadas-surumu.md` (başladı)
- [x] Anlaşılır hikâye, Mumcu ve boss konuşmaları: `2026-12-25-faz-5i-hikaye-anlatimi.md` (bitti, 0.1.4)
- [ ] Oyunun final sahnesi: son bölümle birlikte. Bölüm açılışları, boss girişleri ve kapanışlar zaten var
- [ ] Ses ve müzik servislerinin ticari koşulları
- [ ] Oyunun adı ve yayın yeri
- [ ] Windows ve macOS paketleri

## Kararlar
- Bölüm 2 ayrı başlanır: Kor Golemi yenilince açılır ve menüden seçilir. Bir koşu yaklaşık 10 dakika kalır.
- Merdivenler yalnızca yolu değiştirir, isabeti değiştirmez.

## Aşama 6: Bölüm 3
- [x] Batık Kütüphane ve Gölge Bilge: `2026-12-25-faz-6a-bolum-3.md` (0.1.5; oyun sahibi oynadı ve onayladı)

## Aşama 7: Oynanış
- [ ] Canlı dövüş: `2026-12-25-faz-6b-oynanis.md` (0.1.6; kodlandı, ikinci kısım deneme bekliyor)
- [x] Bölüm 4, Kopuk Saray, oyunun sonu: `2026-12-25-faz-7a-bolum-4.md` (bitti, 0.2.0)
- [x] Prolog, Bölüm 0 "Mezar": `2026-12-25-faz-7b-prolog.md` (bitti, 0.3.0)
- [x] Her koşuda yeni bir şey (aktif güçler, logo, ışık lütufları, seviye ödülleri, antik tabanca): `2026-12-25-faz-8-ilerleme.md` (kodlandı, oynanacak)
- [x] Oyuncu gibi oynayan botlarla denge turu. Açık: usta için 5. seviye kolay, 4-5'te tabanca ve mızrak zayıf, ilk üç bölümün farkı küçük
- [x] Final cilası: `2026-12-26-faz-9-final-cilasi.md` (kodlandı, oynanacak)
