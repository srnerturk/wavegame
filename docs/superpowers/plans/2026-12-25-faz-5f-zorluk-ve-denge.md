# Faz 5F Uygulama Planı: Zorluk Seviyeleri ve İki Bölümün Dengesi

Durum: onaylandı (25 Aralık 2026)

## 1. Amaç
İki bölüm bol bol oynanacak. Denge bot sayılarına değil, insanların oyunlarına dayansın; iyi oynayan da hep
yeni bir zorluk bulsun.

## 2. Bugünkü ölçüm (25 Aralık 2026, beş kılıç, kılıç başına bir oyun)
| | Odalarda kaybedilen kalp | Boss'ta | Toplam |
|---|---|---|---|
| Bölüm 1 | 25,4 | 17,6 | 43,0 |
| Bölüm 2 | 28,0 | 25,6 | 53,6 |

Botlar hiç kaçmaz ve sürekli iyileştirilir; sayılar yalnızca karşılaştırmaya yarar. Örnek küçük: dört tohumlu eski
ölçümde Bölüm 2'nin odaları 1,5 kat zordu, burada 1,1 kat çıktı. Görev 2 bunu daha çok oyunla ölçer.

## 3. Oyun günlüğü
Her koşunun sonunda bilgisayardaki bir dosyaya tek satır eklenir: bölüm, seviye, kılıç, eşyalar, oda oda süre,
kaybedilen kalp ve altın, neyin öldürdüğü, kazanıldı mı. İnternete hiçbir şey gönderilmez.
`tools/diary.sh` bu dosyayı özetler: en çok can alan oda ve düşman, kılıç başına kazanma oranı.

## 4. Zorluk seviyeleri
Tasarımdaki karar geçerli: bölüm başına 5 seviye. Seviye 1 bugünkü oyundur. Bir seviyede boss yenilince o bölümün
sonraki seviyesi açılır. Bölüm 2 yine Bölüm 1'in herhangi bir seviyesiyle açılır.

| Seviye | Düşman bütçesi | Düşman hızı | Boss canı | Yeni kural |
|---|---|---|---|---|
| 1 | bugünkü | bugünkü | bugünkü | yok |
| 2 | +%15 | +%5 | +%10 | seçkin düşmanlar iki oda erken gelir |
| 3 | +%30 | +%10 | +%20 | dükkânda can yenileme pahalanır |
| 4 | +%45 | +%15 | +%30 | seçkin düşmanlar daha sık çıkar |
| 5 | +%60 | +%20 | +%40 | 5 yerine 4 kalple başlanır |

- Tasarımda yalnızca bütçe ve hız vardı. Boss canı ve yeni kurallar benim önerim; bütçe boss dövüşünü zorlaştırmıyor.
- Uyarı süreleri hiçbir seviyede kısalmaz: her vuruştan kaçılabilir kalır.
- Çok düşman çok altın demektir; eşya fiyatları bütçeyle birlikte artar, dükkân yine bir seçim olur.
- Seviye, bölüm kartının altında seçilir; kilitli seviyeler görünür. Koşu sonu ekranı açılan seviyeyi söyler.
- Eski kayıtlar açılır: Kor Golemi'ni ya da Komutan'ı yenmiş oyuncu o bölümün 2. seviyesini açık bulur.

Hedef: her seviye botlara bir öncekinden yaklaşık %20 fazla kalp kaybettirir.

## 5. Görevler (hepsinde önce test)
- [x] **1. Oyun günlüğü** ve özet aracı. Bitince oyun sahibi hemen denemeye başlayabilir.
- [x] **2. Temel denge:** iki bölüm, beş kılıç, kılıç başına dört oyun. Bölüm 2 hedefi Bölüm 1'in 1,5 katı.
      Silahlar arasında aşırı fark varsa yalnızca sayılar değişir; tasarım belgesi de güncellenir.
- [x] **3. Seviye kuralları:** `core/domain` içinde `Difficulty`; bütçe, hız, boss canı, fiyat, kalp.
- [x] **4. Seçim ve kayıt:** bölüm ekranı, ilerleme dosyası, koşu sonu, Türkçe ve İngilizce metinler.
- [x] **5. Ölçüm:** beş seviyede botlar; bütün testler.
- [ ] **6. Durak:** oyun sahibi ve arkadaşları oynar. Günlükle ikinci denge turu yapılır.

### Ölçüm (25 Aralık 2026, bot başına kaybedilen kalp)
Temel denge, beş kılıç, kılıç başına dört oyun, seviye 1:

| | Odalarda | Boss'ta | Toplam |
|---|---|---|---|
| Bölüm 1 | 22,8 | 17,6 | 40,4 |
| Bölüm 2, önce | 25,2 | 29,2 | 54,4 (1,35 kat) |
| Bölüm 2, sonra | 30,5 | 28,1 | 58,5 (1,45 kat) |

Değişen: Bölüm 2'nin 3-8. oda bütçeleri yaklaşık %15 arttı, eşya fiyatı 1,35 yerine 1,5 kat.

Seviyeler, kılıç başına iki oyun, toplam kalp (Bölüm 2 satırı bütçe artışından önce ölçüldü):

| Seviye | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Bölüm 1 | 40,3 | 41,7 | 45,2 | 55,7 | 55,5 |
| Bölüm 2 | 56,2 | 66,0 | 67,4 | 86,4 | 86,1 |

Seviye başına %20 hedefi tutmadı: 1'den 5'e artış %38 ve %53. Seviye 5'in bir kalp eksiği burada görünmez, çünkü
botlar iyileştirilir. Onaylanan tablo değişmedi; karar gerçek oyunların günlüğüne kaldı.
Işık Kamçısı boss'ta en çok kalbi kaybettiriyor, ama botlar 2,8 metrede durduğu için iki kat vuran ucunu hiç kullanmıyor.

## 6. Kapsam dışı
Bölüm 3, yeni düşman ve eşya, çevrimiçi sıralama.

Reddedilen: yalnızca sayıları artırmak. Daha az iş olurdu, ama seviyeler birbirine benzerdi.
Reddedilen: "Kolay" seviye. Önce günlük, yeni oyuncuların nerede takıldığını göstersin.
