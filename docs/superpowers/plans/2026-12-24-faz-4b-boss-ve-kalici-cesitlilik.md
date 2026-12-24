# Faz 4B Uygulama Planı: Boss ve Kalıcı Çeşitlilik

Durum: onaylandı, Görev 1 kodlandı ve oyun sahibinin denemesini bekliyor · Tasarım: `docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`

**Amaç:** Koşunun bir finali olsun ve her koşu bir sonrakine yeni bir şey bıraksın.

**Bitiş ölçütü:** Koşu Kor Golemi ile biter. Açılan kılıç ve eşya sonraki koşuda görünür ve oyun
kapatılıp açılınca kaybolmaz.

**Bu fazda olmayanlar:** Ses, menüler, ayarlar, kaydı sıfırlama düğmesi ve 5 zorluk seviyesi (Faz 5).

## Koşu

```
O1 → O2 → O3 → DÜKKÂN → O4 → O5* → O6 → O7 → DÜKKÂN → O8* → BOSS
```

- `*` işaretli odalarda iki kapı vardır. O5'in zor hâli bugün var, O8'inki bu fazda gelir.
- O8'in zor hâlini geçen, boss'tan hemen önce üç eşyadan birini bedava seçer.
- Boss ölünce koşu kazanılır, yanındaki düşmanlar da dağılır.

## Kor Golemi

Siyah taştan, çatlaklarından kor sızan, yaklaşık 3 metrelik bir dev. 900 can, 5.000 puan; puanı kombo
çarpanıyla artmaz. Odası tuzaksız ve engelsiz büyük salondur.

| Aşama | Can | Yaptığı |
|---|---|---|
| 1 | %100-60 | Yumruk ve koşu |
| 2 | %60-25 | Bunlara ek olarak Koşucu çağırır, zeminde yanan şeritler açar |
| 3 | %25-0 | Hızlanır, gövdesinden iki dönen ateş çubuğu çıkar |

| Saldırı | Uyarı | Etki | Karşılığı |
|---|---|---|---|
| Yumruk | 0,8 sn kırmızı daire, 2,2 m | 2 kalp | Daireden çık, inen kola vur |
| Koşu | 1 sn kırmızı şerit, 2 m en | 1 kalp | Yana atıl. Duvara çarpar ve 1,5 sn sersemler: en iyi vuruş anı |
| Yanan şeritler | 0,9 sn, ardından 3 sn ateş | 1 kalp | Şeritlerin arasında dur |
| Çağırma | Portallar | 6 Koşucu, en fazla 10 | Kes: kombo ve özel saldırı bunlarla dolar |
| Ateş çubukları | Aşama geçişinde 1 sn | 1 kalp | Çubukla aynı yöne dön ya da üstünden atıl |

- **Aşama geçişi:** Golem 1 sn kükrer, bu sırada hasar almaz, kimseye de vermez.
- **Eşyalar boss'ta da işe yarar.** Yalnızca iki istisna var: Kara Delik ve geri itme onu yerinden
  oynatmaz; Buz Özü onu %50 yerine %15 yavaşlatır. Kırılgan Buz tam çalışır.
- **Sahne:** girişte adı yazar, ekranın üstünde aşama çizgileri olan can çubuğu durur. Ölümü oyunun en
  büyük gösterisidir: ağır çekim, çatlaklardan taşan ışık, dağılan gövde. 3 saniyeyi geçmez.

## Kalıcı çeşitlilik

Oyun baştan bir kılıç (Şafak) ve 8 eşyayla açılır. Kalanlar hedeflerle açılır. Güç değil çeşit
açılır; hiçbir hedef oyuncuyu kalıcı olarak güçlendirmez.

| Hedef | Açılan |
|---|---|
| Boss'a ulaş | Mızrak Işığı |
| Toplam 1.000 düşman öldür | Güneş Çekici |
| x10 komboya ulaş | Zincir Kıvılcım |
| Boss'u yen | Yankı |
| Tek özel saldırıyla 10 düşman kes | Kara Delik |
| Buz Özü ile bir koşuda 50 düşman kes | Kırılgan Buz |
| Tek koşuda 50.000 skor yap | Açgözlü Işık |
| Bir odayı 1 kalple bitir | Son Nefes |
| Tuzaklarla toplam 30 düşman öldür | Tuzak Ustası |

- Hedef tutunca ekranda resmiyle bir bildirim çıkar ve **o anda** kaydedilir. Ölmek ya da oyunu
  kapatmak açılanı geri almaz. Açılan içerik bir sonraki koşudan itibaren çıkar.
- **Kılıç ekranı:** kapalı kılıç silüet olarak, açılma hedefiyle birlikte görünür ve seçilemez.
- **Koşu sonu ekranı:** bu koşuda açılanlar resimleriyle, en yüksek skor ve en yakın üç hedefin
  ilerlemesi (`112 / 150` gibi).
- **Kayıt:** `user://` altında sürüm numaralı tek JSON dosyası. Bozuksa yedeklenir ve oyun temiz
  kayıtla açılır; oyun hiçbir durumda kayıt yüzünden çökmez.

### Onaylanan değişiklikler (2026-12-24)
- Güneş Çekici: "tek koşuda 150 düşman" yerine **toplam 1.000 düşman**. Altı bot koşusunda 331-356 düşman
  çıktı ve 150, 6. oda dolayında geçildi; eski hedef ilk koşuda tutar. Yenisi yaklaşık üç koşu ister.
- Kor Golemi'ni yenmek Yankı'nın yanında Bölüm 2'yi de açacak. Kayıt bunu baştan taşır, menüde Aşama 4'te görünür.
- Buz ve alev büyüleri baştan açıktır.
- Hata ayıklama sürümünde U tuşu her şeyi açar ve kılıç seçimine döner; oyunun kaydını değiştirmez.

## Yapı

```
core/domain/
  boss_stages.gd          can oranından aşama
  goal.gd, goal_catalog.gd  9 hedef: ne sayılır, kaçta tutar, neyi açar
  progress.gd             açılanlar, birikenler, en yüksek skor
  ports/progress_store.gd kayıt arayüzü
core/application/
  progress_tracker.gd     koşuda olanları hedeflere sayar, tutanı bildirir ve kaydettirir
  run_session.gd          boss adımı; dükkân ve ödül yalnızca açık eşyalardan seçer
adapters/
  json_progress_store.gd  dosya, sürüm, bozuk dosyanın yedeği
game/enemies/boss/        golem sahnesi, saldırı başına bir betik
game/hud/                 boss can çubuğu, açılma bildirimi
art/characters/golem.py
```

- Kurallar boss'un nasıl hareket ettiğini bilmez: canını, aşamasını ve puanını bilir. Saldırının
  zamanı ve yeri `game`'dedir, bugünkü düşmanlarla aynı ayrım.
- Her saldırı ayrı bir parçadır; yeni saldırı eklemek golemi değiştirmez.
- Hedefler kayıt dosyasından, kayıt da oyundan habersizdir. Testlerde dosya yerine sahte kayıt
  kullanılır; gerçek dosya yalnızca bağdaştırıcının kendi testinde, geçici klasörde yazılır.
- Botlar ve testler oyuncunun gerçek kaydına asla yazmaz.

## Görevler

### Görev 1: Kor Golemi oyunun içinde
En riskli iş önce yapılır ve sonunda **durulur**.
- [x] Kurallar (önce test): 900 can, aşamalar, çarpansız puan, ölünce koşu kazanılır, ağır vuruş 2 kalp
- [x] Golem modeli: bekleme, yürüme, yumruk, koşu, sersemleme, kükreme
- [x] Yumruk, koşu ve sersemleme; ardından çağırma, şeritler ve ateş çubukları
- [x] Can çubuğu, giriş ve ölüm gösterisi
- [x] Doğrudan boss'a girmek için geliştirme kısayolu (B tuşu, rastgele 6 eşyayla), yalnızca hata ayıklama sürümünde
- [ ] Oyun sahibi boss'u oynar: adil mi, kaç denemede yendi, ne kadar sürdü?

### Görev 2: Hedefler ve ilerleme (önce test)
- [x] 9 hedefin her biri tam sınırında tutar, bir eksiğinde tutmaz
- [x] Dükkân ve ödül yalnızca açık eşyaları sunar; eşya azalınca bozulmaz
- [x] Hedef tuttuğu an kaydedilir; yarıda bırakılan koşu açılanı silmez

### Görev 3: Kayıt
- [x] Yazılan ilerleme aynen geri okunur
- [x] Dosya yoksa, bozuksa ya da sürümü yeniyse oyun açılır; bozuk dosyanın yedeği kalır

### Görev 4: Ekranlar
- [x] Kilitli kılıç kartları, açılma bildirimi
- [x] Koşu sonunda açılanlar, en yüksek skor ve en yakın üç hedef

### Görev 5: İkinci zor oda
- [x] O8 iki yolla sunulur (öncesinde dükkân olduğu için seçim dükkânın çıkışındadır), ödülü boss'tan önce seçilir

### Görev 6: Doğrulama ve onay
- [ ] Tam test takımı yeşil, bağımlılıklar yalnızca içeri doğru
- [ ] Bot üç kılıçla boss dahil birer koşuyu bitirir; bütün aşamaları gördüğü kayıtta görünür
- [ ] Oyun sahibi iki koşu oynar ve şunları yanıtlar:
  1. Boss koşuya yakışan bir final mi, fazla mı uzun ya da kısa?
  2. Seni vuran saldırıyı her seferinde önceden gördün mü?
  3. Açılan bir şey bir koşu daha oynama isteği verdi mi?
  4. Koşu kaç dakika sürdü?

## Riskler

- **Boss adil gelmeyebilir.** Bunu bot ölçemez, bu yüzden Görev 1'in sonunda durulur. Can, süre ve
  uyarı değerleri tek yerde durur.
- **İlk koşular fakir hissettirebilir.** 8 eşya iki dükkân ve iki ödüle az gelebilir. Böyle olursa
  hedefler kolaylaştırılır ya da baştan açık eşya sayısı artırılır.
- **Koşu süresi hâlâ bilinmiyor.** Hedef 10 dakika. Oyun sahibinin süresi belirgin biçimde kısaysa
  oda bütçeleri Görev 6'da, denge ayarı olarak konuşulur.
