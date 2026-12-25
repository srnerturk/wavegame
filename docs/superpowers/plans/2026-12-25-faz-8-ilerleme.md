# Plan 8: Her koşuda yeni bir şey (Aşama 1 ve 2)

Oyun sahibi 25 Aralık 2026'da onayladı. Dal: `ilerleme`. Sonraki aşamalar: 3 denge botları, 4 final cilası.

Amaç: oyuncunun her bölümü 5 zorluk seviyesinde de oynamak istemesi. Denge botları ve final cilası bundan sonra, ayrı planla.

## Aşama 1: Hızlı kazançlar
- [x] 1. **Aktif güçler ekranda:** Koşuda alınan eşyalar kenarda küçük simgelerle durur, devreye giren simge parlar. Duraklatınca adı ve etkisi okunur.
- [ ] 2. **Logo:** Yazısız simge, yüzü bizim şövalye: kapalı miğferi, kızıl sorgucu ve yüzünü aydınlatan ışık kılıcı, arkada karanlık gotik kemer. Oyundaki modelden Blender'da yapılır. İki üç duruş sunarım, sen seçersin; küçük boyda da okunur, Mac ve Windows paketlerine girer.
- [x] 3. **İki hata:** Onay sesi artık ekran değişse de çalar (`ScreenBoard`). Kalkanlının takılması gerçek çıkmadı: 40 odada tek başına ve 12'li
  kalabalıkla ölçüldü, hepsi yerine vardı; yürüme kodu değişmedi.

## Aşama 2: Tekrar oynama isteği
- [ ] 4. **Işık lütufları:** Koşu başına 3 kez, üç lütuftan biri bedava seçilir (1., 4. ve 6. odadan sonra). Lütufları Mumcu verir, böylece bir işlevi de olur.
  - 12 lütuf: üçüncü vuruş, atılma, sağ tık ve ulti için birer ateş, buz ve şimşek hâli. Örnek: atılma arkanda ateş bırakır.
  - Aynı elementten iki lütuf birbirini güçlendirir. Yalnızca o koşuda geçerlidir.
- [ ] 5. **Seviye ödülleri:** Bir bölümün bir seviyesini ilk kez bitirmek her zaman bir şey açar (4 bölüm x 5 seviye = 20 ödül).
  - Seviye 1: Bölüm 1 ve 2'de bugünkü ödüller, Bölüm 3 ve 4'te birer yeni eşya.
  - Seviye 2: o bölümün nadir lütfu. Seviye 3: tabancanın bir parçası. Seviye 4: yeni bir eşya.
  - Seviye 5: şövalyeye o bölümün pelerini ve zırh rengi. En zoru bitiren bunu gösterebilsin, oyun kolaylaşmasın.
  - **Başarımlar 4 bölüm x 5 seviyeye göre yeniden kurulur** (oyun sahibi, 25 Aralık). Bugünkü 13 hedef gözden geçirilir; çoğu Bölüm 1-2'de ve
    ilk koşularda bitiyor. Her bölümün kendi başarımları olur, her seviye yeni bir tanesine yaklaştırır, son seviyelerde de açılacak şey kalır.
    Liste, ödülleri ve metinleriyle kodlanmadan önce oyun sahibine gelir.
- [ ] 6. **Ödül görünsün:** Bölüm kartında her seviyenin ödülü yazar. Koşu sonunda, yenilsen bile, en yakın hedefe ne kadar kaldığı çıkar.
- [ ] 7. **Antik tabanca:** Her bölümü 3. seviyede bitirmek bir parça verir, dört parça altıncı silahı açar.
  - 6 ışık mermisi, sonra 1,4 sn doldurma. Altıncı mermi en serti; lütuflar ona işler.
  - Sağ tık kalan mermileri birden saçar, ulti odayı boydan boya kesen bir ışındır. Kılıçlardan güçlü değil, uzaktan ve riskli olacak.
  - Blender modeli, şövalyenin tutuş ve ateş animasyonları, namlu ışığı ve kart resmi.
- [ ] 8. Bütün yeni metinler Türkçe ve İngilizce, **oyuna girmeden önce senin onayına gelir.**
- [ ] 9. Bot, bütün testler, belgeler, sürüm 0.4.0.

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

## A. Işık lütufları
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
- 6 atış, son atış serinin bitiricisidir (1,5 kat). Sonra 1,4 sn doldurma; atılma doldurmayı kesmez. Atışlar ince çizgidir, 10 m gider, 7 hasar, saniyede 3,2.
  İlk üç düşmandan sonra durur. Yakında ek güç yoktur: kılıçtan zayıf ama güvenli.
- Sağ tık: kalan mermileri yelpaze gibi saçar, sonra doldurur. Boşken çalışmaz. Ulti: odayı boydan boya kesen 1,6 sn'lik ışın.
- Seri uzunluğu silaha geçer: `Sword.series_length` (kılıçlarda 3), `Sword.reload_seconds` (kılıçlarda 0). `RunSession.shots_left`, `is_reloading`.

## D. Oyuncu gibi oynayan bot
- `tools/player_bot.gd` ve `tools/career.sh`. Acemi, orta, usta: tepki süresi, kaçma oranı, nişan hatası, durma süreleri farklıdır. İyileştirilmez, ölebilir.
- Dükkânda, sandıkta, zor kapıda ve lütufta seçim yapar. Kariyer: aynı kayıtla koşu üstüne koşu oynar, açılanlar sonraki koşuya geçer.
- Çıktı: bölüm x seviye x silah için kazanma oranı, süre, ölüm odası ve sebebi, altın, kaçıncı koşuda ne açıldı.

## E. Sahipler
1. Ana oturum: B'nin kuralları (`core`), birleştirme, metinlerin son hâli, belgeler.
2. `gameplay-engineer`: A'nın kuralları ve `run.gd` bağlantısı; sonra C'nin kuralları.
3. `interface-engineer`: Lütuf ekranı, Başarımlar ekranı, bölüm ekranı, koşu sonu, görünüş seçimi ve bütün metinlerin taslağı.
4. `model-artist`: 6 eşya, 16 lütuf, 4 parça ve 6 görünüşün resimleri; ayrı bir `model-artist`: tabanca, şövalyenin tabanca klipleri.
5. `effects-artist`: lütufların üç elementi, tabancanın ışığı, 6 görünüşün renkleri.
6. `gameplay-engineer` (ikinci): D, yalnızca `tools`.
