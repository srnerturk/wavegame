# Faz 3A Uygulama Planı: Düşmanlar ve Tuzaklar

Durum: oyun sahibi onayladı · Tasarım: `docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`

**Amaç:** Her odanın yeni bir şey öğretmesi ve zorluğun koşu boyunca artması.

**Bitiş ölçütü:** Oyun sahibi art arda iki koşu oynar; odaların birbirinden farklı hissettirdiğini,
her ölümün ya da can kaybının nedenini anladığını onaylar.

## Faz 3 neden ikiye bölündü?

Tasarımdaki Faz 3; 5 düşman, 3 engel, 10 oda, 3 kılıç, özel saldırılar ve kalan eşyaları birlikte
içeriyor. Hepsi bir arada denenirse neyin iyi, neyin kötü olduğu ayırt edilemez.

| Yarı | İçerik | Soru |
|---|---|---|
| **3A (bu plan)** | 5 düşman, 3 engel, 10 oda düzeni, zor oda, Buz Özü | Tehditler çeşitli ve adil mi? |
| 3B (sonraki plan) | Mızrak Işığı, Güneş Çekici, özel saldırılar, kalan 9 eşya | Koşular birbirinden farklı mı? |

## Faz 2'den gelen bilgi

Oyun sahibi ilk koşusunu ölmeden bitirdi. Koşucu'nun hızı ve bütçeler değişmez; zorluk yeni
tehditlerden gelir. Hedef: oyunu bilen biri koşuların yaklaşık yarısını bitirebilsin.

## İçerik

| Düşman | Can | Puan | Bütçe | İlk oda | Aynı anda en fazla |
|---|---|---|---|---|---|
| Koşucu | 10 | 30 | 1 | 1 | sınırsız |
| Sürü (5'li gelir) | 5 | 15 | 0,5 | 1, son dalga | sınırsız |
| Okçu | 15 | 60 | 2 | 3 | 4 |
| Patlayan | 15 | 60 | 2 | 5 | 4 |
| Kalkanlı | 40 | 100 | 3 | 6 | 3 |
| Kor Büyücü | 30 | 120 | 3 | 8 | 2 |

| Engel | Döngü | İlk oda |
|---|---|---|
| Diken zemini | 0,7 sn uyarı, 1 sn açık, 2 sn kapalı | 2 |
| Alev püskürteci | 0,7 sn uyarı, 1,5 sn alev, 2 sn kapalı | 4 |
| Dönen ateş çubuğu | Durmadan döner, bir tur 4 sn | 7 |

**Oda düzenleri (10):** 2 engelsiz (açık salon, sütunlar), 3 dikenli (bölünmüş salon dahil),
3 alevli, 2 ateş çubuklu.

## Burada kararlaştırılan kurallar

**Dalga içeriği**
- Bütçenin en az yarısı Koşucu ve Sürü'ye gider; kalabalığı biçme hissi korunur.
- Bir düşmanın ilk odasında ilk dalgada ondan tam 2 tane bulunur, böylece tanımak kolaydır.
- "Aynı anda en fazla" sınırına takılan düşman bekler, yerine sıradaki başka tür çıkar.

**Düşmanlar**
- **Sürü:** 5,5 m/sn koşar, uyarısı 0,3 sn'dir.
- **Okçu:** 6-9 m uzakta durur. 1 sn kırmızı nişan çizgisi gösterir, çizgi son 0,3 sn'de sabitlenir.
  Ok 12 m/sn gider; duvar ve sütun oku durdurur.
- **Patlayan:** Yaklaşınca durur, 1 sn yanıp söner, 2 m çevreye patlar. Oyuncudan 1 kalp, düşmanlardan
  10 can götürür. Patlamadan önce kesilirse patlamaz.
- **Kalkanlı:** Önündeki 120°'den gelen hüzme hasar vermez. Üçüncü vuruş kalkanı kırar ve hasar
  verir. Yan, arka, sekme ve patlama hasarları kalkana takılmaz; Ayna Kırığı burada parlar.
- **Kor Büyücü:** Oyuncunun altında 1,5 m'lik daire açar. Daire 1,2 sn sonra yanar, 2 sn yanık kalır.

**Engeller**
- Oyuncudan 1 kalp, düşmandan her açılışta bir kez 5 can götürür (ölçümden sonra 10'dan indirildi). Ateş çubuğu aynı hedefe saniyede
  en fazla bir kez vurur.
- Engelle ya da Patlayan'la ölen düşman da skor ve kombo kazandırır. Kendini patlatan
  Patlayan ise puan vermez.
- Düşmanlar engellerden kaçmaz. Bu bilerek böyledir: onları tuzağa çekmek bir taktiktir.

**Zor oda**
- 4. odanın sonunda iki kapı açılır: normal ve zor. Zor odanın bütçesi 42 yerine 63'tür; bitince üç
  eşyadan biri bedava seçilir. Seçenek üçten azsa boş kalan yere 2.000 puan konur.
- Tasarımdaki ikinci zor oda (O8) Faz 4'e kalır: ödülü boss'ta kullanılacak, boss ise henüz yok.

**Buz Özü (1.500):** Vurulup ölmeyen düşman 2 sn %50 yavaşlar. Yavaşlama, saldırı uyarılarını uzatmaz.

## Yapı

```
core/domain/
  enemy_kind.gd  enemy_catalog.gd     can, puan, bütçe, ilk oda, sınır
  wave_planner.gd                     bütçeyi rastgele kaynakla dalgalara çevirir
  wave_director.gd                    (değişir) artık "kaç" yerine "hangi türler" döner
  shield.gd                           yönlü engelleme ve kırılma
  hazard_cycle.gd                     uyarı, açık, kapalı döngüsü
  effects/chill.gd                    yavaşlatma
core/application/
  arena_session.gd                    (genişler) hazard ve düşman patlaması hasarı, bakış yönü
  run_session.gd                      (genişler) kapı seçimi, ödül
game/enemies/
  enemy.gd                            ortak gövde: belirme, yol bulma, itilme, yavaşlama
  runner  swarmling  archer  bomber  shieldbearer  ember_mage   (.gd ve .tscn)
  arrow, fire_patch
game/hazards/                         spikes  flame_jet  fire_bar
game/rooms/                           7 yeni düzen; ikinci kapı
game/shop/reward_screen               bedava eşya seçimi
```

Sözleşme değişiklikleri:

```gdscript
WaveDirector.tick(delta, alive: Dictionary) -> Array[StringName]   # çıkacak türler
RunSession.tick(delta) -> Array[StringName]                       # canlıları kendisi sayar
Target       (eklenir) facing: Vector2
Hit          (eklenir) blocked, broke_shield: bool;  slow_seconds: float
             source: BEAM | BLAST | HAZARD
ArenaSession.damage_enemies(ids: Array[int], amount: int) -> StrikeReport
RunSession   enter_door(is_hard: bool);  choose_reward(index);  state (eklenir) REWARD
             hazard_struck(ids);  bomber_struck(ids);  enemy_expired(id)
```

Yeni düşman eklemek, katalogda bir satır ve `Enemy`'den türeyen bir sahne demektir; dalga, skor ve
hasar kuralları değişmez.

## Görevler

Görev 1-4 önce test yazılarak yapılır. Her görevin sonunda bütün testler yeşildir.

### Görev 1: Dalga içeriği
- [x] Planlanan düşmanların bütçe toplamı oda bütçesini aşmaz, en fazla 1 eksik kalır
- [x] Bir tür, ilk odasından önce hiç çıkmaz; ilk odasının ilk dalgasında tam 2 tanedir
- [x] Bütçenin en az yarısı Koşucu ve Sürü'dür; Sürü 5'li gelir
- [x] Aynı rastgele kaynak aynı dalgaları verir
- [x] Sınırdaki tür bekler, sıradaki tür çıkar; oda yine de temizlenebilir
- [x] Faz 2'nin %80, 20 sn ve 40 düşman kuralları korunur

### Görev 2: Hasar kuralları
- [x] Kalkan önden gelen hüzmeyi engeller, engellenen vuruş kombo süresini yeniler
- [x] Yandan, arkadan, sekmeden ve patlamadan gelen hasar geçer
- [x] Üçüncü vuruş kalkanı kırar ve hasar verir; kırılan kalkan geri gelmez
- [x] Engel hasarı öldürürse skor ve kombo kazandırır, Kor Tohumu'nu tetiklemez
- [x] Buz Özü sağ kalan düşmanı 2 sn yavaşlatır, ölen için yavaşlama raporlanmaz

### Görev 3: Engel döngüsü
- [x] Uyarı, açık ve kapalı süreleri tabloyla aynıdır ve başa döner
- [x] Aynı açılışta aynı hedefe ikinci kez vurmaz; sonraki açılışta vurur
- [x] Ateş çubuğu aynı hedefe bir saniye dolmadan yeniden vurmaz

### Görev 4: Rota ve zor oda
- [x] Engel tanıtan odada o engeli içeren düzen gelir; tanıtılmamış engel hiç gelmez
- [x] Aynı düzen art arda gelmez
- [x] Zor kapı 63 bütçe ve bitince ödül verir; normal kapı 42 bütçe verir, ödül vermez
- [x] Ödülde sahip olunmayan 3 farklı seçenek vardır; eksik kalan yer 2.000 puandır
- [x] Ödül cüzdandan düşmez, seçim yapılmadan koşu ilerlemez

### Görev 5: Düşman sahneleri
- [x] `Runner` içindeki ortak davranış `Enemy`'ye taşınır; Koşucu'nun hissi değişmez
- [x] Beş düşman yukarıdaki kurallarla çalışır, her biri uzaktan silüetiyle ayırt edilir
- [x] Okçu, oyuncuyu göremediği yerde nişan almaz, görüş açısı arar

### Görev 6: Engeller ve odalar
- [x] Üç engel çalışır (uyarıların hüzmenin üstünde görünmesi gözle doğrulanmadı)
- [x] Yedi yeni düzen; giriş ve kapı önünde engel yoktur, her düzende güvenli bir alan kalır
- [x] Her düzende her düşman türü oyuncuya ya da atış menziline ulaşır

### Görev 7: Ekran ve geri bildirim
- [x] İki kapı renk ve simgeyle ayrılır; zor kapıda kurukafa ve "bedava eşya" yazısı vardır
- [x] Ödül ekranı dükkân kartlarını kullanır
- [x] Engellenen vuruş metalik kıvılcım, kırılan kalkan büyük parçalanma gösterir
- [x] Yavaşlayan düşman buz mavisine döner

### Görev 8: Doğrulama ve onay
- [x] Tam test takımı yeşil, `core` temizlik kontrolü sonuçsuz
- [x] Bot normal ve zor kapıdan birer koşuyu hatasız bitirir; 10 düzenin hepsi denenir
- [x] Bot hiç kesmeden beklerken engellerin öldürdüğü düşman payı ölçülür (hedef: %15'in altı).
  Sonuç: 10 hasarla %21-42, 5 hasarla ortalama %11; en yüksek düzen flame_pillars, %33
- [x] Oyun sahibi oynadı: öldü ve çok beğendi. Tek tek yanıt vermedi, denge değiştirilmedi. Sorular:
  1. Hangi düşman seni en çok zorladı, hangisi haksız geldi?
  2. Can kaybettiğinde nedenini her seferinde gördün mü?
  3. Düşmanları bilerek tuzağa çektin mi?
  4. Zor kapıyı seçtin mi, ödül değdi mi?

## Riskler

- **Okunabilirlik:** Kalabalıkta altı düşman ve üç engel üst üste binebilir. Sorun çıkarsa önce "aynı
  anda en fazla" sınırları düşürülür.
- **Kendi kendine temizlenen odalar:** Düşmanlar engellerden kaçmadığı için oda oyuncusuz
  boşalabilir. Bot ölçümü bunu yakalar; ilk ölçümde aşıldı ve hasar 5'e indirildi.
- **Ani zorluk artışı:** O5 ve O6 art arda iki yeni düşman getirir. Ölümler burada toplanırsa
  Kalkanlı'nın sayısı azaltılır.
