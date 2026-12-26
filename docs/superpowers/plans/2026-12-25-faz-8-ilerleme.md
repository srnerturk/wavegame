# Plan 8: Her koşuda yeni bir şey (Aşama 1 ve 2)

Oyun sahibi 25 Aralık 2026'da onayladı. Dal: `ilerleme`. Sonraki aşamalar: 3 denge botları, 4 final cilası.

Amaç: oyuncunun her bölümü 5 zorluk seviyesinde de oynamak istemesi. Denge botları ve final cilası bundan sonra, ayrı planla.

## Aşama 1: Hızlı kazançlar
- [x] 1. **Aktif güçler ekranda:** Koşuda alınan eşyalar kenarda küçük simgelerle durur, devreye giren simge parlar. Duraklatınca adı ve etkisi okunur.
- [x] 2. **Logo:** Yazısız simge, yüzü bizim şövalye: kapalı miğferi, kızıl sorgucu ve yüzünü aydınlatan ışık kılıcı, arkada karanlık gotik kemer. Oyundaki modelden Blender'da yapılır. İki üç duruş sunarım, sen seçersin; küçük boyda da okunur, Mac ve Windows paketlerine girer.
- [x] 3. **İki hata:** Onay sesi artık ekran değişse de çalar (`ScreenBoard`). Kalkanlının takılması gerçek çıkmadı: 40 odada tek başına ve 12'li
  kalabalıkla ölçüldü, hepsi yerine vardı; yürüme kodu değişmedi.

## Aşama 2: Tekrar oynama isteği
- [x] 4. **Işık lütufları:** Koşu başına 3 kez, üç lütuftan biri bedava seçilir (1., 4. ve 6. odadan sonra). Lütufları Mumcu verir, böylece bir işlevi de olur.
  - 12 lütuf: üçüncü vuruş, atılma, sağ tık ve ulti için birer ateş, buz ve şimşek hâli. Örnek: atılma arkanda ateş bırakır.
  - Aynı elementten iki lütuf birbirini güçlendirir. Yalnızca o koşuda geçerlidir.
- [x] 5. **Seviye ödülleri:** Bir bölümün bir seviyesini ilk kez bitirmek her zaman bir şey açar (4 bölüm x 5 seviye = 20 ödül).
  - Seviye 1: Bölüm 1 ve 2'de bugünkü ödüller, Bölüm 3 ve 4'te birer yeni eşya.
  - Seviye 2: o bölümün nadir lütfu. Seviye 3: tabancanın bir parçası. Seviye 4: yeni bir eşya.
  - Seviye 5: şövalyeye o bölümün pelerini ve zırh rengi. En zoru bitiren bunu gösterebilsin, oyun kolaylaşmasın.
  - **Başarımlar 4 bölüm x 5 seviyeye göre yeniden kurulur** (oyun sahibi, 25 Aralık). Bugünkü 13 hedef gözden geçirilir; çoğu Bölüm 1-2'de ve
    ilk koşularda bitiyor. Her bölümün kendi başarımları olur, her seviye yeni bir tanesine yaklaştırır, son seviyelerde de açılacak şey kalır.
    Liste, ödülleri ve metinleriyle kodlanmadan önce oyun sahibine gelir.
- [x] 6. **Ödül görünsün:** Bölüm kartında her seviyenin ödülü yazar. Koşu sonunda, yenilsen bile, en yakın hedefe ne kadar kaldığı çıkar.
- [x] 7. **Antik tabanca:** Her bölümü 3. seviyede bitirmek bir parça verir, dört parça altıncı silahı açar.
  - 6 ışık mermisi, sonra 1,4 sn doldurma. Altıncı mermi en serti; lütuflar ona işler.
  - Sağ tık kalan mermileri birden saçar, ulti odayı boydan boya kesen bir ışındır. Kılıçlardan güçlü değil, uzaktan ve riskli olacak.
  - Blender modeli, şövalyenin tutuş ve ateş animasyonları, namlu ışığı ve kart resmi.
- [x] 8. Bütün yeni metinler Türkçe ve İngilizce. Oyun sahibi beklenmemesini istedi: taslaklar oyunda, onun okuması bekleniyor.
- [x] 9. Bot, bütün testler, belgeler, sürüm 0.4.0.

## Nasıl ilerleyeceğiz
- Önce 1, 2, 3 biter ve denersin. Sonra 4, ardından 5 ile 6, en son 7. Her adımda oynarsın.
- Kurallar `core` içinde ve önce testle yazılır; büyük ve ayrı parçaları ajanlara dağıtırım.
- Eski kayıtlar bozulmaz: daha önce bitirdiğin seviyelerin ödülleri kendiliğinden verilir.
- Dal: `ilerleme`, `prolog` `development`a birleşince oradan açılır.
- Tabanca için yeni ses gerekirse önce fiyatını getiririm. Başka ücretli üretim yok.

## Oyun sahibinin sonradan söyledikleri (25 Aralık)
- Bütün liste (Aşama 1-4) durmadan bitirilir, aralarda commit atılır. Oyun sahibi ara denemeler yapmaz, en sonda hepsini birden oynar.
- **Aşama 4, final cilası: önce planı oyun sahibine gösterilir, onaylanmadan başlanmaz.** Aşama 1-3 için bekleme yoktur.
- Metinler ve logo beklemeden konur, sonunda listesi gösterilir. Ücretli üretim yine fiyatı söylenip onaylanınca yapılır.

## Bu planda yok
Yeni bölüm, yeni büyü, seslendirme, oyunun gerçek adı, sayıların son dengesi (Aşama 3).

---

# Aşama 2 ve 3: tasarım ve sözleşme

Adlar kesindir. Değişmesi gerekirse önce ana oturuma sorulur.

## A. Işık lütufları (oyunda adı: Mumcu'nun hediyeleri)
- 12 temel lütuf: hareket x element. Kimlik `<hareket>_<element>`: hareketler `finisher`, `dash`, `throw`, `special`; elementler `fire`, `ice`, `spark`.
- **Ne yapar:** O hareketin değdiği ve ölmeyen her düşman elementi alır.
  - `fire`: tutuşur (`Burn`). `ice`: yavaşlar (`Chill`), ultide donar. `spark`: yakındaki 2 düşmana 6 hasarlık şimşek sıçrar.
  - `dash_*`: atılmanın yolundaki düşmanlar 6 hasar ve elementi alır; Işık İzi varsa üst üste gelir.
- **Eşleşme:** Aynı elementten iki lütuf varsa o element güçlenir: ateş yakındakine sıçrar, buz yavaşlatmak yerine 1 sn dondurur, şimşek 4 düşmana gider.
- Donan düşman bir sonraki vuruşta kırılır; boss donmaz, ateşten her zamanki gibi etkilenir. Lütuf vuruşu yeni bir lütuf tetiklemez.
- 4 nadir lütuf (kimlik = ödül): `ember_heart` (yanarken ölen patlar), `still_snow` (son anda atılma 5 m içindekileri yavaşlatır),
  `shadow_step` (atılmadan sonraki 1,5 sn'de öldüren, atılmayı hemen geri alır), `crown_light` (en az 5 düşman öldüren ulti %25 dolu başlar).
- **Ne zaman:** 1., 4. ve 6. oda temizlenince. Mumcu zaten o odalarda bekler; konuşması bitince üç seçenek açılır. Onunla konuşmadan kapıdan geçen
  oyuncuya seçim kapıda açılır, kimse kaçırmaz. Üç seçenek farklı hareketlerdendir; dolu hareket ve alınmış lütuf bir daha gelmez.
  Açılmış nadirlerden en fazla biri üç seçenekten birinin yerini alır. Prologda lütuf yoktur.
- Kod: `core/domain/boons/boon.gd` `Boon` (`id`, `move: Move`, `element: Element`, `is_rare`), `boon_catalog.gd` `BoonCatalog.all()/find(id)/basic()/rare()`,
  `boon_set.gd` `BoonSet` (`boons: Array[Boon]`, `has(id)`, `on(move) -> Boon`, `is_paired(element)`). `RunSession.boons: BoonSet`,
  `RunSession.boon_options: Array[Boon]` (boşsa seçim yok), `choose_boon(index)`, `offers_boon: bool`. `RunSession._init` açık lütufları
  `p_boons: Array[Boon] = BoonCatalog.all()` olarak alır. `power_worked(id)` lütuflar için de yayılır.
- Ekran: `BoonScreen` (`game/shop/boon_screen.tscn`), `chosen(index)`, `open(options: Array[Boon], owned: BoonSet)`. Simgesi `content/icons/<kimlik>.png`.
- **Büyüler kalkar (karar 25 Aralık, oyun sahibi kararı ana oturuma bıraktı):** Lütuflar bitip çalışınca Q tuşundaki Buz Dalgası ve Alev Dalgası,
  2. odadan sonraki büyü seçimi, büyü mührü ve büyü metinleri kaldırılır. Buz ve ateş lütuflarla oyuncunun kendi hareketlerine geçer.
  - Neden: aynı iki element iki ayrı sistemde olurdu; bir tuş ve bir seçim ekranı eksilir; toplu dondurma güç eğrisini bozuyordu.
  - Kalan: düşmanların buza ve ateşe direnci, Buz Özü ve Kor Tohumu eşyaları, yanma ve donma kuralları.
  - Elenen: ikisini birden tutup sayıları kısmak. Geri dönüş gerekirse git geçmişinden.

## B. Seviye ödülleri ve başarımlar (4 bölüm x 5 seviye)
- `LevelRewards.of(chapter_id, level) -> StringName` (`core/domain/level_rewards.gd`), `LevelRewards.kind_of(id)`: ITEM, WEAPON, BOON, PART, LOOK.

| Bölüm | Sv 1 | Sv 2 (nadir lütuf) | Sv 3 | Sv 4 (eşya) | Sv 5 (görünüş) |
|---|---|---|---|---|---|
| Sönen Katedral | `echo` | `ember_heart` | `pistol_barrel` | `golem_heart` | `look_ember` |
| Donmuş Surlar | `whip` | `still_snow` | `pistol_lock` | `wolf_fang` | `look_frost` |
| Batık Kütüphane | `scribe_quill` | `shadow_step` | `pistol_grip` | `twin_shadow` | `look_ink` |
| Kopuk Saray | `cracked_crown` | `crown_light` | `pistol_powder` | `kings_seal` | `look_marble` |

- Dört parça `antique_pistol` silahını açar. `Progress.beaten_level(chapter) -> int` (0-5), `is_unlocked(id)` ödülleri de bilir, `parts_found`.
  Kayıtta `open_levels` 6 olabilir: 5. seviye de bitmiş demektir. Eski kayıtların ödülleri kendiliğinden açılır.
- Yeni eşyalar: `scribe_quill` sağ tık %35 erken döner; `cracked_crown` seçkin öldürmek ultiyi %15 doldurur; `golem_heart` en çok kalp +1;
  `wolf_fang` son anda atılmadan sonraki 3 vuruş %50 sert; `twin_shadow` her üçüncü sağ tık bedelsizdir; `kings_seal` dükkân %20 ucuz.
- 8 yeni bölüm başarımı (`GoalCatalog`), her biri bir temel lütfu açar; öbür 6 temel lütuf baştan açıktır (`finisher_fire`, `finisher_ice`, `dash_fire`, `dash_spark`,
  `throw_ice`, `special_spark`). Kilitli olanlar:
  - Katedral: `golem_flawless` (Golem'i hiç kalp kaybetmeden yen) -> `special_fire`; `untouched_rooms` (Katedral'de 10 odayı hiç vurulmadan bitir, toplam) -> `throw_fire`.
  - Surlar: `commander_flawless` -> `special_ice`; `statues_broken` (40 buz heykeli kır, toplam) -> `dash_ice`.
  - Kütüphane: `sage_flawless` -> `throw_spark`; `truths_found` (Yansıma'nın gerçeğini 20 kez bul, toplam) -> `finisher_spark`.
  - Saray: `king_flawless` -> `look_dawn`; `pushed_over` (30 düşmanı kenardan düşür, toplam) -> `look_candle`.
- `Goal.chapter: StringName` (boşsa genel). Sıra `GoalCatalog.all()` içindedir. Toplam: 13 eski + 8 yeni hedef + 20 seviye ödülü.
- `ProgressTracker.level_reward: StringName` bu koşunun açtığı ödül (yoksa boş). Silah da açıldıysa `opened_pistol: bool`.
- Görünüşler: `KnightLook` (`game/player/knight_look.gd`), `Progress.look: StringName` (boş: asıl görünüş). Kılıç seçme ekranında değişir.
- Ekranlar: ana menüde **Başarımlar** (bölüm bölüm: 5 seviye ödülü, bölümün başarımları, en sonda genel hedefler ve tabancanın 4 parçası).
  Bölüm ekranında seçili seviyenin ödülü simgesiyle durur. Koşu sonunda yeni ödül ve en yakın üç hedef, yenilince de görünür.

## C. Antik tabanca (`antique_pistol`)
- 6 atış, son atış serinin bitiricisidir (1,5 kat). Sonra 1,4 sn doldurma; atılma doldurmayı kesmez. Atışlar 0,7 m enli çizgidir, 10 m gider, 13 hasar, saniyede 3,2
  (ilk sayı 7 hasar ve 0,4 m idi; usta bot bile 4. bölümü 3. seviyede bitiremedi).
  İlk üç düşmandan sonra durur. Yakında ek güç yoktur: kılıçtan zayıf ama güvenli.
- Sağ tık: kalan mermileri 18° arayla yelpaze gibi saçar (mermi başına 20), sağ kalanı savurur, sonra doldurur. Boşken çalışmaz, kalkan kırmaz. Ulti: odayı boydan boya kesen 1,6 sn'lik ışın.
- Seri uzunluğu silaha geçer: `Sword.series_length` (kılıçlarda 3), `Sword.reload_seconds` (kılıçlarda 0). `RunSession.shots_left`, `is_reloading`.

## D. Oyuncu gibi oynayan bot
- `tools/player_bot.gd` ve `tools/career.sh`. Acemi, orta, usta: tepki süresi, kaçma oranı, nişan hatası, durma süreleri farklıdır. İyileştirilmez, ölebilir.
- Dükkânda, sandıkta, zor kapıda ve lütufta seçim yapar. Kariyer: aynı kayıtla koşu üstüne koşu oynar, açılanlar sonraki koşuya geçer.
- Çıktı: bölüm x seviye x silah için kazanma oranı, süre, ölüm odası ve sebebi, altın, kaçıncı koşuda ne açıldı.
- **Oyun sahibinin denge ölçütü (25 Aralık):** Oyun 1. bölümden başlayarak zorlaşır, en zoru 4. bölümdür. Her bölümün içinde de zorluk
  seviyeden seviyeye kademeli artar.
  - Ölçüm: aynı bot, aynı seviyede bölümden bölüme; aynı bölümde seviyeden seviyeye daha az kazanır ve daha çok kalp kaybeder.
  - Sıçrama da düz yer de olmamalı: komşu iki basamağın farkı ölçülür, düzeltme sayılarla yapılır.
  - **Hiçbir seviye imkânsız ya da kolay olmayacak; 4 bölümün 5 seviyesi de denenir.** İlk hedefler (o ana kadar açılmış eşya ve mumlarla kazanma oranı, denemelerle
    düzeltilir): ortalama oyuncu seviye 1'de %60-80, seviye 3'te %35-55, seviye 5'te %15-30. Usta seviye 5'te %40-65; acemi seviye 1'de en az %30.
    Hiçbir hücre %0 ya da %100 olmaz. Takılan ortalama oyuncu en çok 6 koşuda bir seviye geçer.
  - **Zorluğun kolları (oyun sahibi izin verdi):** düşman sayısı ve düşmanların gücü artırılabilir. Seviye bugün bütçe, hız, boss canı, seçkin sıklığı ve kalp sayısıyla
    zorlaşıyor; düşman canı, aynı anda gelen sayı ve bölüme göre bütçe de kullanılabilir. Uyarı süreleri kısalmaz: zor olan kaçılabilir kalır.
  - Bilinen açık: eski botlarda 4. bölüm, 3. bölümün 0,8 katı kadar zordu. Düzeltilecek.

### Tabancanın hazır parçaları (bağlayacak olana)
- `content/models/swords/antique_pistol.glb` (`muzzle` düğümü ışığın çıktığı yer), sol el için `antique_pistol_flask.glb` (0,20-0,55 sn) ve `antique_pistol_rod.glb` (0,62-1,00 sn), kart resmi.
- Klipler `antique_pistol_<ad>`: `1`-`6` (atış 0,033 sn'de), `reload` (hazır: 1,40 sn), `fan` (altı atış 0,033'ten 0,20 sn'ye, -45 ile 45 derece), `gather`, `special`
  (ışın 0,033-1,633 sn), `dash` (atılmadan çıkan atış). Ortak kliplerin yerine geçenler: `idle`, `run`, `run_back`, `hurt`, `dash_end`.
- Koşarken atış `Lunge.SLOWED_SECONDS` ile; doldurma bacaksız, 6. atıştan 0,3 sn sonra başlar; `special` `whole_body_actions` içine; `BladeTrail` kapalı.
- Bütün silahları dolaşan testler dokuz vuruş ve `_throw` klibi bekler, değişecek.

### Hazır efektlerin çağrıları (`run.gd`'ye bağlanacak)
Yer: `_add_effect(efekt, _room.relief.on_ground(yer))`. Hepsi kendini siler, hepsi `Rehearsal` içindedir.
- `BoonEffect.touch(element, is_paired, body_radius)`: elementi alan düşmana. `blade(element, placed)`: bitirici, ulti, iniş; `placed.origin`.
- `path(element, from, to)`: atılma, yolun ortasına. `crescent.add_child(BoonEffect.flight(element, width))`: atılan ışığa. `leap(link.to - link.from)`: sıçrayan şimşek, `link.from`.
- `ember_heart(reach)`: ölenin yeri. `still_snow(reach)`: şövalye. `add_child(shadow_step(_player, from))`, `add_child(crown_light(_player))`.
- Seçim: `add_child(BoonEffect.blessing(mum_yeri, _player, boon.element))`.
- Tabanca: `PistolShot.create(placed, tier, is_from_muzzle := true)` ve `.as_critical()`; `PistolShot.fan(bullets, tier)`; `add_child(ReloadGlints.create(_player, seconds, tier))`;
  `SpecialEffect.create(&"antique_pistol", beam, _player)` ve `release(placed)`.
- Mermi ve ulti `LineBeam` olmalı, menzil merminin durduğu yere kısaltılır; duvardan dönende `is_from_muzzle = false`. Büyük ışın olduğu yerde durur, gerçek zamanda 1,6 sn sürer.
- Görünüş: `KnightLook.wear(model, look_id)`; koşuda `_progress.look` ile de çağrılır.

## F. Kalıcı güçlenme: Mumcu'nun mumları
Oyun sahibi (25 Aralık): "Level 1'de bitiren oyuncu level 3'te imkânsızı yaşayabilir; onu koruyacak şey geçmiş koşulardan gelen kalıcı güçlenmeleri."
- Her koşu, kaybedilse de **balmumu** kazandırır: temizlenen her oda 1 x seviye, boss 5 x seviye. Zor seviyede ölmek de ilerletir.
- Balmumu ile Mumcu'da kalıcı mumlar yakılır. Etkileri her koşuda baştan vardır:

| Kimlik | Etki (basamak başına) | Basamak ve fiyat |
|---|---|---|
| `candle_heart` | En çok kalp +1 | 30, 70 |
| `candle_blade` | Işık vuruşları %5 sert | 15, 25, 40, 60 |
| `candle_breath` | Koşuda bir kez ölünce 2 kalple kalkılır | 80 |
| `candle_purse` | Koşu 300 altınla başlar | 10, 20, 30 |
| `candle_sun` | Ulti %25 dolu başlar | 20, 40 |
| `candle_wind` | Atılma ve sağ tık %7 erken döner | 15, 30, 45 |

- Prologda etkileri yoktur. Fiyatlar ve etkiler denge turunda kariyer botlarıyla ayarlanır.
- **Denge hedefi:** Seviye 1 hiç mum olmadan, seviye 3 mumların yarısıyla, seviye 5 hemen hemen hepsiyle ortalama oyuncu için oynanır olmalı.
  Takılan oyuncu birkaç koşu sonra geçebilmeli. Mumlar zorluğu silmez: tam mumla bile seviye 5, mumsuz seviye 1'den zordur.
- Kod: `core/domain/strengths/` `Strength` (`id`, `prices`), `StrengthCatalog`, `Strengths` (basamaklar -> değerler). `Progress.wax`, `Progress.strengths`,
  `Progress.earn_wax(n)`, `Progress.light(id) -> bool`. `ProgressTracker.earned_wax`. `RunSession._init(..., p_strengths)`. Kayıt eski dosyaları açar.
- Ekran: `CandleScreen`, ana menüden ve koşu sonundan açılır. Koşu sonunda kazanılan balmumu ve alınabilen mum görünür.

## E. Sahipler
1. Ana oturum: B'nin kuralları (`core`), birleştirme, metinlerin son hâli, belgeler.
2. `gameplay-engineer`: A'nın kuralları ve `run.gd` bağlantısı; sonra C'nin kuralları.
3. `interface-engineer`: Lütuf ekranı, Başarımlar ekranı, bölüm ekranı, koşu sonu, görünüş seçimi ve bütün metinlerin taslağı.
4. `model-artist`: 6 eşya, 16 lütuf, 4 parça ve 6 görünüşün resimleri; ayrı bir `model-artist`: tabanca, şövalyenin tabanca klipleri.
5. `effects-artist`: lütufların üç elementi, tabancanın ışığı, 6 görünüşün renkleri.
6. `gameplay-engineer` (ikinci): D, yalnızca `tools`.
