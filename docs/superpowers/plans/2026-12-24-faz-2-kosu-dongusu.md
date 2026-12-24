# Faz 2 Uygulama Planı: Koşu Döngüsü

Durum: oyun sahibi onayladı · Tasarım: `docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`

**Amaç:** Faz 1'deki vuruş hissini gerçek bir koşuya çevirmek: odalar, dalgalar, kalpler,
dükkân, eşyalar, ölüm ve yeniden başlama.

**Bitiş ölçütü:** Oyun sahibi koşuyu baştan ölüme ya da son odaya kadar oynar, "Tekrar" ile
yenisini başlatır ve eşyaların hüzmeyi gözle görülür biçimde değiştirdiğini onaylar.

## Kapsam

```
O1 → O2 → O3 → DÜKKÂN → O4 → O5 → O6 → O7 → DÜKKÂN → O8 → KOŞU SONU
```

| Var | Yok (hangi fazda) |
|---|---|
| 8 oda, 3 oda düzeni, dalgalar, kapı | Boss, kilit açma, kayıt (4) |
| 5 kalp, ölüm, koşu sonu ekranı | Diğer düşmanlar, tuzak ve ateş, zor odalar (3) |
| Cüzdan, 2 dükkân, can yenileme | Özel saldırı, diğer kılıçlar ve 10 eşya (3) |
| 5 eşya | Ses, ana menü, duraklatma (5) |

Bu fazda tek düşman Koşucu'dur. Son odalar bu yüzden tekdüze gelebilir; çeşitliliği Faz 3 getirir.

## Tasarımda önerilen değişiklik: Buz Özü yerine Kalkan Mührü

Tasarım bu faza 1-5 numaralı eşyaları koyuyor. Koşucu'nun canı 10, en zayıf vuruş da 10 hasar
verdiği için Koşucu tek vuruşta ölür ve Buz Özü'nün yavaşlatacağı düşman kalmaz. Buz Özü dayanıklı
düşmanlarla birlikte Faz 3'e geçer, yerine kalplerle birlikte anlam kazanan Kalkan Mührü (8) gelir.
Reddedilen seçenek Koşucu'nun canını artırmaktı: Faz 1'de onaylanan tek vuruşta kesme hissini bozar.

| Eşya | Etki | Fiyat |
|---|---|---|
| Ayna Kırığı | Hüzme duvardan bir kez seker | 3.000 |
| Çatal Işık | İki yana yarım hasarlı 40°'lik ek yay | 5.000 |
| Kor Tohumu | Ölen düşman patlar, 2 m çevreye 10 hasar | 3.000 |
| Uzun Ufuk | Menzil %30 artar | 1.500 |
| Kalkan Mührü | Her odada ilk hasar engellenir | 5.000 |

## Tasarımın açık bıraktığı, burada kararlaştırılan kurallar

**Dalgalar**
- O1 ve O2'de 2, diğer odalarda 3 dalga vardır. Bütçe eşit bölünür, artan son dalgaya eklenir.
- Sonraki dalga, öncekinin %80'i ölünce ya da başlangıcından 20 sn sonra gelir.
- Düşmanlar 0,15 sn arayla, 0,4 sn'lik bir belirme efektiyle çıkar. Ekranda 40 düşman varken
  sıradakiler bekler.

**Vuruş**
- Şekil sırası: önce Uzun Ufuk, sonra Çatal Işık, sonra Ayna Kırığı. Menzil böylece sekmeyi de uzatır.
- Yalnızca ana hüzme seker, çatal kopyaları sekmez. Sütunlar da duvar sayılır.
- Hüzmeyi hiçbir şey durdurmaz: sekse de sütunun arkasındaki düşmana ulaşır.
- Önce hüzmenin öldürdükleri yakından uzağa, sonra patlamalar puanlanır. Patlamayla ölen
  düşman yeniden patlamaz.

**Can ve kombo**
- Kalkan Mührü'nün engellediği darbe komboyu bozmaz, ama 1 sn dokunulmazlık verir.
- Kombo süresi yalnızca odada düşman varken ya da dalga beklenirken işler; kapı açıkken ve
  dükkânda durur. Kombo odalar arasında korunur.

**Akış**
- Dükkân yürünen bir oda değil, kart ekranıdır; 30 saniyelik hedefe böyle ulaşılır.
- Can yenileme her dükkânda 1.000 puandır; 1,5 kat yalnızca eşyalara uygulanır.
- Alınan eşya ikinci dükkânda çıkmaz. Satılacak eşya 4'ten azsa olanlar gösterilir.
- Aynı oda düzeni art arda iki kez gelmez.
- Faz 1'in `1` ve `2` deneme tuşları kaldırılır. `R` koşuyu baştan başlatır.

## Yapı

```
core/domain/
  hearts.gd            can, darbe engelleyen kalkan, iyileşme
  wallet.gd            harcanabilir puan
  placed_beam.gd       bir hüzmenin yeri ve yönü
  swing.gd             tek vuruşun bütün hüzmeleri
  item.gd  item_catalog.gd  inventory.gd
  effects/             shape_effect.gd  long_reach.gd  fork.gd  mirror.gd  death_blast.gd
  wave_director.gd     ne zaman kaç düşman çıkacağı
  run_route.gd         oda ve dükkân sırası
  shop.gd              teklifler, fiyat, alım
  ports/               wall_probe.gd  random_source.gd (kurallar kullandığı için burada)
core/application/
  arena_session.gd     (genişler) vuruş, patlama, kombo, skor
  run_session.gd       koşunun durumu
adapters/              ground.gd  physics_wall_probe.gd  engine_random_source.gd
game/run/              run.tscn  run.gd            arena.gd'nin yerini alır, tek bağlama noktası
game/rooms/            room.gd  open_hall.tscn  pillars.tscn  split_hall.tscn  door.gd
game/shop/             shop_screen.tscn  shop_screen.gd  item_card.tscn  item_card.gd
game/hud/              hearts_hud, run_end_screen eklenir
tests/integration/     test_physics_wall_probe.gd
```

`core` kuralları Faz 1'deki gibidir: `Node`, `Resource`, `Input`, `Engine` ve dosya erişimi yoktur.
Bu fazda iki şey ilk kez dışarıdan gerekir, bu yüzden iki arayüz eklenir: duvarın nerede olduğu
(`WallProbe`) ve rastgele seçim (`RandomSource`). Testlerde yalnızca bu ikisi taklit edilir.

## Sözleşmeler

```gdscript
Hearts.new(maximum: int)
  current, maximum: int
  take_hit() -> Outcome              # BLOCKED, HURT, DIED
  heal(amount: int) -> void;  raise_shield() -> void

Wallet       balance: int;  earn(points) -> void;  try_spend(price) -> bool

PlacedBeam   beam: Beam;  origin, direction: Vector2
Swing        beams: Array[PlacedBeam];  is_finisher: bool
  damage_to(target: Vector2, radius: float) -> int   # değen hüzmelerin en yükseği, yoksa 0

ShapeEffect  apply(swing: Swing, walls: WallProbe) -> Swing
Item         id: StringName;  price: int;  shape: ShapeEffect;  blast: DeathBlast;  grants_shield: bool
Inventory    add(item);  has(id) -> bool;  shape(swing, walls) -> Swing;  blast: DeathBlast

WallProbe    probe(from: Vector2, direction: Vector2, distance: float) -> Contact   # yoksa null
  Contact    point, normal: Vector2
RandomSource pick_index(count: int) -> int

WaveDirector.new(budget: int, wave_count: int)
  tick(delta: float, alive: int) -> int    # bu karede çıkacak düşman sayısı
  enemy_died() -> void;  is_cleared: bool

Shop         offers: Array[Offer];  buy(offer) -> bool;  buy_heart() -> bool

ArenaSession
  try_swing(origin: Vector2, direction: Vector2) -> Swing
  strike(swing: Swing, targets: Array[Target]) -> StrikeReport
  Target     id: int;  position: Vector2;  radius: float
  Hit        (eklenir) source: BEAM | BLAST

RunSession   state: FIGHTING | DOOR_OPEN | SHOPPING | ENDED
  hearts, wallet, inventory, shop, room_number, layout_index, total_score, did_win
  tick(delta, alive);  player_was_hit() -> Hearts.Outcome;  enter_door();  leave_shop()
```

**Sorumluluk değişikliği:** Faz 1'de hangi düşmanın vurulduğunu `arena.gd` topluyordu. Patlamalar
da düşman konumuna bağlı olduğundan sahne artık yalnızca konumları verir; kimin vurulduğuna,
sıralamaya ve patlamalara `ArenaSession` karar verir. Tasarımın 9. bölümündeki "sahne kimin
vurulduğunu fizikle bulur" cümlesi buna göre güncellenir.

## Görevler

Görev 1-6'da her madde önce yazılan bir testtir. Komutlar Faz 1 planındakiyle aynıdır. Her görevin
sonunda bütün testler yeşildir. Commit'ler oyun sahibinin isteğiyle sonraya bırakıldı.

### Görev 0: Hazırlık
- [ ] Faz 1 commit'lenmiş durumda
- [x] Tasarımda eşya değişikliği ve vuruş akışı güncellenir

### Görev 1: Kalpler ve cüzdan
- [x] 5 kalple başlar, darbe 1 götürür, son kalpte `DIED` döner
- [x] İyileşme azami kalbi aşmaz
- [x] Kalkan ilk darbeyi engeller, ikincisi can götürür; yeniden kaldırılan kalkan birikmez
- [x] Cüzdan kazanılanı ekler; yetmeyen bakiyede harcama reddedilir ve bakiye değişmez

### Görev 2: Eşyalar ve vuruş şekli
- [x] Eşyasız vuruş tek hüzmedir ve Faz 1'dekiyle aynıdır
- [x] Uzun Ufuk: 4 m menzil 5,2 m olur
- [x] Çatal Işık: 120° yayın iki yanına, ona bitişik, 5 hasarlı 40°'lik yay eklenir
- [x] Ayna Kırığı: 3 m ötedeki duvarda, değdiği noktadan yansıma yönüne yarım hasarlı aynı yay çıkar
- [x] Ayna Kırığı: menzilde duvar yoksa vuruş değişmez
- [x] Uzun Ufuk ve Ayna Kırığı birlikte: 5 m ötedeki duvardan da seker
- [x] İki hüzmenin de değdiği düşman yalnızca yüksek hasarı alır
- [x] Eşyaların alınma sırası sonucu değiştirmez

### Görev 3: Vuruşun çözülmesi
- [x] Faz 1'in oturum testleri yeni sözleşmeyle aynı sonuçları verir
- [x] Hedefler hangi sırayla verilirse verilsin yakından uzağa puanlanır
- [x] Kor Tohumu: ölenin 2 m çevresindeki düşman 10 hasar alır, dışındaki almaz
- [x] Patlama ölümü skor ve kombo kazandırır, `BLAST` olarak raporlanır ve yeni patlama başlatmaz
- [x] Ayrı iki patlamanın ortasındaki dayanıklı düşman iki kez hasar alır

### Görev 4: Dalgalar
- [x] 24 bütçe 2 dalgada 12 + 12; 32 bütçe 3 dalgada 10 + 10 + 12 olur
- [x] Düşmanlar 0,15 sn arayla çıkar
- [x] Dalganın %80'i ölünce sonraki başlar; ölmese de 20 sn sonra başlar
- [x] 40 canlı düşman varken yenisi çıkmaz, yer açılınca devam eder
- [x] Oda, bütün dalgalar çıkıp son düşman ölünce temizlenir; daha önce temizlenmez

### Görev 5: Rota ve dükkân
- [x] Sıra kapsamdaki şemayla aynıdır; bütçeler 24, 28, 32, 36, 42, 48, 52, 58
- [x] Aynı düzen art arda gelmez; aynı rastgele kaynak aynı rotayı verir
- [x] Dükkân alınmamış eşyalardan en fazla 4 farklı teklif sunar
- [x] İkinci dükkânda 3.000'lik eşya 4.500, can yine 1.000'dir
- [x] Alım bakiyeyi düşürür, eşyayı ekler ve teklifi kapatır; toplam skor değişmez
- [x] Parası yetmeyen alım hiçbir şeyi değiştirmez
- [x] Can en fazla 2 kez alınır, kalpler doluyken satılmaz

### Görev 6: Koşu
- [x] Oda temizlenince kapı açılır; kapıdan geçince sıradaki oda ya da dükkân gelir
- [x] Dükkândan çıkınca sıradaki oda başlar
- [x] Kazanılan puan hem toplam skora hem cüzdana yazılır
- [x] Son kalp gidince koşu biter, `did_win` yanlıştır; O8'den çıkınca doğrudur
- [x] Kalkan Mührü her odanın başında yenilenir
- [x] Engellenen darbe komboyu bozmaz, can götüren bozar
- [x] Kapı açıkken ve dükkânda kombo düşmez

### Görev 7: Odalar ve düşman yolu
- [x] Üç düzen: açık salon, dört sütunlu salon, ortası bölünmüş salon; hepsi 20 x 14 m
- [x] Her düzende yürüme ağı vardır; Koşucu sütun ve duvarda takılmadan oyuncuya
  ulaşır; önü başka bir Koşucu'yla kapanırsa yandan dolaşır
- [x] Kapı oda temizlenince ışıkla açılır; geçiş 0,3 sn karartmayla olur ve oyuncu güneyde başlar
- [x] Düşman, oyuncudan en az 6 m uzakta mor bir belirme halkasıyla çıkar
- [x] `PhysicsWallProbe` gerçek bir duvarın noktasını ve yönünü bulur (`tests/integration`)

### Görev 8: Ekranlar
- [x] Üst çubuk: kalpler, cüzdan, oda numarası; Faz 1'in skor ve kombosu yerinde kalır
- [x] Hasarda kalp kırılır ve ekran kenarı kısa süre kızarır; kalkan engellerse mavi parlar
- [x] Dükkân kartı: ad, etki, fiyat; alınamayan kart soluk; fare, klavye ve gamepad ile seçilir
- [x] Koşu sonu: kazandın ya da öldün, skor, ulaşılan oda, alınan eşyalar, "Tekrar"
- [x] "Tekrar" 3 saniye içinde yeni koşuyu başlatır
- [x] Metinler çeviri anahtarıyla tutulur

### Görev 9: Eşyaların görüntüsü
- [x] Ekrandaki her hüzme `Swing.beams` içinden çizilir; görünen ile vuran aynıdır
- [x] Ayna Kırığı: temas noktasında parlama, ardından geri dönen hüzme
- [x] Kor Tohumu: genişleyen ışık halkası; tehlike sanılmasın diye kırmızı ve turuncu kullanılmaz
- [x] Çok sayıda patlamada donma ve sarsıntı vuruş başına bir kezdir; 8 ışık sınırı korunur

### Görev 10: Doğrulama ve onay
- [x] Tam test takımı yeşil, `core` temizlik kontrolü sonuçsuz
- [x] Taklit girdiyle görüntüsüz koşu: 8 oda, 2 dükkân, ölüm ve "Tekrar" hatasız tamamlanır
- [ ] `--print-fps` ile O8'de 60 FPS (oyun sahibinin bilgisayarında)
- [x] Oyun sahibi oynar ve şunları yanıtlar:
  1. İlk dükkânda bir şey alabildin mi, seçim yapmak zor muydu?
  2. Hangi eşya hüzmeyi en çok değiştirdi, hangisi fark edilmedi?
  3. Koşu kaç dakika sürdü, nerede sıkıldın?
  4. Ölünce "bir daha" dedin mi?
- [x] Sonuç: İlk dükkâna ~8.000 puanla girildi, koşu ilk denemede ölmeden 8/8 bitti, can kaybı
  yaşandı, belirgin bir sıkılma olmadı. Fiyat, bütçe ve dalga süreleri değiştirilmedi. FPS bildirilmedi.

## Riskler

- **Ekonomi:** Hasarsız oynayan ilk dükkâna ~18.000 puanla, sık vurulan ~3.000 puanla gelebilir.
  İlk soru bunu ölçer; sorun çıkarsa önce fiyatlar değişir.
- **Tekdüzelik:** Tek düşmanla 8 oda uzun gelebilir. Bütçeleri düşürmeden önce Faz 3'teki
  çeşitlilik beklenir.
- **Aynı anda çok ölüm:** Kor Tohumu bir karede onlarca efekt doğurabilir. FPS düşerse uçan
  skorlar tek yazıda birleştirilir.
