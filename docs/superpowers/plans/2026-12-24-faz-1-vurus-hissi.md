# Faz 1 Uygulama Planı: Vuruş Hissi

Tasarım: `docs/superpowers/specs/2026-12-24-isik-kilici-roguelike-design.md`

Durum: Mekanikler 2026-12-24'te oyun sahibi tarafından onaylandı. Uyarı halkasının görünürlüğü ve
60 FPS ayrıca doğrulanmadı.

**Amaç:** Tek odada, geçici görsellerle, Koşucu düşmanını Şafak kılıcıyla kesmenin keyifli olup
olmadığını görmek. **Bitiş ölçütü:** Oyun sahibi 5 dakika oynar ve tek düşmanı kesmenin keyifli
olduğunu onaylar. Onay gelmezse Faz 2'ye geçilmez, his ayarları (Görev 9) tekrarlanır.

## Kapsam

| Var | Yok (hangi fazda) |
|---|---|
| Hareket, nişan, atılma, üç vuruşluk seri | Kalpler ve ölüm, dalgalar, cüzdan, dükkân (2) |
| Koşucu, kombo, skor | Diğer düşmanlar, engeller, kılıçlar, özel saldırı (3) |
| Hüzme, donma, sarsıntı, parçalanma, uçan skor | Hazır modeller, nihai gölgelendirici (4), ses (5) |

Kalpler Faz 2'de geldiği için bu fazda Koşucu'nun vuruşu can götürmez: komboyu x1'e indirir,
oyuncuyu yanıp söndürür ve 1 sn dokunulmazlık verir.

## Tasarımın açık bıraktığı, burada kararlaştırılan kurallar

- Ölüm o anki çarpanla puanlanır, **sonra** sayaç ilerler. x1'den x10'a 45 öldürmede çıkılır.
- 4 sn isabet yoksa çarpan 1 düşer, o kademedeki öldürme sayacı sıfırlanır, 4 sn yeniden başlar.
- Üçlü seri, son vuruştan 0,8 sn sonra ilk vuruşa döner. Iskalayan vuruş da seriyi ilerletir.
- Aynı vuruşta ölenler oyuncuya yakınlık sırasıyla puanlanır.
- Atılma sırasında kesilemez; kesme sırasında atılınabilir.

## Dosya yapısı

```
core/domain/        sword.gd  beam.gd  swing_series.gd  combo.gd  score.gd  dash.gd
core/application/   arena_session.gd  strike_report.gd
adapters/           sword_resource.gd
content/swords/     safak.tres
game/               ground.gd (3B dünya ile zemin düzlemi arasında çeviri)
game/arena/         arena.tscn  arena.gd  iso_camera.gd
game/player/        player.tscn  player.gd
game/enemies/       runner.tscn  runner.gd  runner_spawner.gd
game/feedback/      beam_effect.gd  beam.gdshader  hit_stop.gd  camera_shake.gd
					shatter_effect.gd  floating_score.gd
game/hud/           combo_hud.tscn  combo_hud.gd
tests/unit/         core/ altındaki her davranış için test_*.gd
```

`core` dosyaları `RefCounted`'dır; `Node`, `Resource`, `Input`, `Engine` ve dosya erişimi
kullanmaz. `Vector2` gibi yerleşik matematik türleri serbesttir (zemin düzlemi: x, z). Zaman
`tick(delta)` ile dışarıdan verilir. Faz 1'de `core` içinde rastgelelik ve kayıt yoktur, bu
yüzden bu arayüzler şimdi eklenmez.

## Sözleşmeler

```gdscript
Sword.new(reach: float, arc_degrees: float, damage: int, swings_per_second: float)

Beam                      # değişmez değer
  reach, arc_degrees: float;  damage: int;  is_finisher: bool
  covers(origin: Vector2, direction: Vector2, target: Vector2, target_radius: float) -> bool

SwingSeries.new(sword: Sword)
  tick(delta) -> void
  try_swing(combo_tier: int) -> Beam      # hazır değilse null

Combo
  multiplier: int;  tier: int
  register_hit() / register_kill() / break_combo() / tick(delta) -> void

Score        total: int;  add(base_points: int, multiplier: int) -> int   # kazanılan puan
Dash         is_active: bool;  try_start() -> bool;  tick(delta) -> void

ArenaSession.new(sword: Sword)
  add_enemy(id: int, health: int, points: int) -> void
  try_swing() -> Beam
  strike(beam: Beam, enemy_ids: Array[int]) -> StrikeReport   # kimlikler yakından uzağa sıralı
  player_was_hit() -> void
  tick(delta) -> void
  # yalnızca okunur: multiplier, tier, total_score

StrikeReport  hits: Array[Hit];  is_finisher: bool
  Hit         enemy_id, damage, points_awarded, multiplier: int;  died: bool
```

Akış: `player.gd` kesme isteğini iletir → `arena.gd` `try_swing()` çağırır → hüzmenin menzilindeki
Koşucular `Beam.covers` ile süzülür → `strike()` → `StrikeReport` efektlere ve arayüze dağıtılır.
Nesneleri yalnızca `arena.gd` birbirine bağlar. Efektler `ArenaSession`'ı tanımaz.

## Görevler

Görev 1-5 önce test yazılarak yapılır: listedeki her madde bir testtir; test yazılır, başarısız
olduğu görülür, en az kodla geçirilir, toparlanır.

```bash
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
# yeni class_name eklendiğinde bir kez:
$GODOT --headless --path . --import
# tek dosya:
$GODOT --headless --path . -s addons/gut/gut_cmdln.gd -gtest=res://tests/unit/test_combo.gd
# hepsi:
$GODOT --headless --path . -s addons/gut/gut_cmdln.gd
```

### Görev 1: Kombo (`combo.gd`)
- [x] x1 ve basamak 0 ile başlar
- [x] 5. öldürmede x2, 45. öldürmede x10 olur, 50. öldürmede x10'da kalır
- [x] Basamaklar: x2 → 0, x3 → 1, x5 → 1, x6 → 2, x9 → 2, x10 → 3
- [x] `break_combo` x1'e ve sıfır öldürmeye döndürür
- [x] 3,9 sn'de düşmez, 4 sn'de 1 düşer, 8 sn'de 2 düşer, x1'in altına inmez
- [x] İsabet ve öldürme 4 sn'lik sayacı yeniler
- [x] Düşüş, o kademedeki öldürme sayacını sıfırlar

### Görev 2: Skor (`score.gd`)
- [x] 30 taban puan x3 çarpanla 90 kazandırır ve döndürür
- [x] Ardışık kazançlar toplanır

### Görev 3: Hüzme ve seri (`sword.gd`, `beam.gd`, `swing_series.gd`)
- [x] `covers`: öndeki ve menzildeki hedef içeride; arkadaki ve menzil dışındaki dışarıda
- [x] `covers`: merkezi yayın ya da menzilin hemen dışında olup yarıçapı değen hedef içeride
- [x] `covers`: oyuncuyla aynı noktadaki hedef içeride
- [x] İlk iki vuruş 120° ve 10 hasar; üçüncü 180°, 15 hasar ve `is_finisher`; dördüncü yine ilk vuruş
- [x] Basamak 3'te normal vuruş 156°, üçüncü vuruş 234°
- [x] Geniş yaylı bir kılıçta açı 240°'yi aşmaz
- [x] 0,4 sn dolmadan `try_swing` null döner ve seriyi ilerletmez
- [x] 0,8 sn boşlukta seri başa döner

### Görev 4: Atılma (`dash.gd`)
- [x] Başlayınca etkindir, 0,25 sn sonra biter
- [x] Başlangıçtan 1 sn geçmeden yeniden başlamaz, 1 sn'de başlar

### Görev 5: Oturum (`arena_session.gd`, `strike_report.gd`)
- [x] 10 canlı düşman 10 hasarla ölür, 30 puan raporlanır ve toplam skora eklenir
- [x] 15 canlı düşman ilk vuruşta ölmez, `points_awarded` 0'dır, ikinci vuruşta ölür
- [x] Tek vuruşta 6 ölümde ilk 5'i x1, altıncısı x2 ile puanlanır
- [x] Ölmüş ya da bilinmeyen kimlik rapora girmez
- [x] `player_was_hit` komboyu bozar, skoru değiştirmez
- [x] Boşa sallanan vuruş 4 sn'lik kombo sayacını yenilemez
- [x] `try_swing` güncel kombo basamağının genişliğini kullanır

### Görev 6: Oda, kamera, oyuncu
- [x] `project.godot`: oyun adı, ana sahne, 1920x1080 pencere ve ölçekleme, girdi eylemleri
  (`move_*`, `aim_*`, `slash`, `dash`) klavye, fare ve gamepad için
- [x] 20 x 14 m zemin, dört duvar, yönlü ışık, parlama (glow) açık `WorldEnvironment`
- [x] Ortografik kamera: 45° yatay, 35° aşağı, boyut 14, oyuncuyu yumuşak izler, dönmez
- [x] Oyuncu: kapsül gövde ve kutu kılıç, 6 m/sn; hareket ekran yönlerine göredir
- [x] Nişan: fare ışınının zeminle kesişimi; gamepad'de sağ çubuk, boştaysa hareket yönü
- [x] Atılma: hareket yönüne (duruyorsa nişana) 20 m/sn, duvardan geçmez
- [x] Şafak değerleri `safak.tres` içinden `SwordResource.to_sword()` ile okunur

### Görev 7: Koşucu ve üretici
- [x] Oyuncuya 4 m/sn koşar; diğer Koşucularla üst üste binmez
- [x] 1,2 m'de durur, 0,4 sn kırmızı halka gösterir, oyuncu hâlâ menzildeyse vurur
- [x] Atılma ve dokunulmazlık sırasında vuruş işlemez
- [x] Vurulup ölmeyen Koşucu 0,5 m geri itilir
- [x] Deneme tuşları: `1` tek düşman (ölünce 0,5 sn sonra yenisi), `2` kalabalık (ekranda 20'ye
  kadar), `R` baştan. Açılışta `1` etkindir
- [x] Düşmanlar oyuncudan en az 6 m uzakta, duvar kenarında belirir

### Görev 8: Vuruş geri bildirimi

| Parça | Başlangıç değeri |
|---|---|
| Hüzme | Vuruş alanıyla aynı yay; 0,06 sn'de açılır, 0,14 sn'de söner; parlak kenar, saydam iç |
| Renk | Basamak 0 camgöbeği, 1 mavi, 2 mor, 3 beyaz ve altın kenar |
| Üçüncü vuruş | Kalın hüzme ve zeminde 0,5 sn sönen ışık izi |
| Işık | Vuruş başına bir kısa `OmniLight3D`; aynı anda en fazla 8 |
| Donma | İsabette 0,03 sn, üçüncü vuruşta 0,06 sn; vuruş başına bir kez, ıskada yok |
| Sarsıntı | 0,05 m / üçüncü vuruşta 0,15 m; 0,15 sn'de söner |
| Parçalanma | Ölen düşman kaybolur, 12 ışık parçası hüzme yönüne savrulur, 0,5 sn |
| Uçan skor | `+30`, x2 ve üstünde `+90 x3`; 0,7 sn yükselip söner, boyutu çarpanla büyür |

- [x] Donma `Engine.time_scale` ile yapılır, süresi gerçek zamanla ölçülür; üst üste gelen donmada
  uzun olan geçerlidir ve zaman ölçeği her durumda 1'e döner (`R` dahil)
- [x] Görünen hüzme ile hasar veren alan aynı `Beam` değerinden üretilir
- [ ] Kırmızı uyarı halkası hüzmenin üstünde çizilir
- [x] Arayüz: skor, çarpan ve kombonun düşmesine kalan süre çubuğu
- [x] Efekt düğümleri işleri bitince kendilerini siler

### Görev 9: His ayarı ve onay
- [x] Tam test takımı yeşil
- [x] Sahne hatasız açılıyor: `$GODOT --headless --path . --quit-after 600`
- [x] `core` temiz: `grep -rnE "extends (Node|Resource)|Input\.|Engine\.|FileAccess" core` sonuç vermiyor
- [ ] Kalabalık modunda 20 Koşucu'yla 60 FPS (Godot'un hata ayıklama ekranından okunur)
- [ ] Oyun sahibi önce `1`, sonra `2` modunda toplam 5 dakika oynar ve şunları yanıtlar:
  1. Vuruş ağır ve tok mu, yoksa boşluğa sallıyor gibi mi?
  2. Üçüncü vuruşu bekliyor musun?
  3. Hasar aldığında neden aldığını anladın mı?
  4. Kombo büyüdükçe daha güçlü hissediyor musun?
- [ ] Yanıtlara göre Görev 8'deki değerler ayarlanır, en iyi değerler tasarım dokümanına işlenir

## Riskler

- **Donma girdiyi yutabilir:** Donma sırasında basılan kesme ve atılma, bitince uygulanır.
- **Headless çalıştırma görüntüyü sınamaz:** Efektlerin görünüşü yalnızca oynanarak onaylanır.
- **Efektler tehlikeyi örtebilir:** Üçüncü soru bunu yakalamak içindir; sorun çıkarsa önce hüzmenin
  iç saydamlığı artırılır.
