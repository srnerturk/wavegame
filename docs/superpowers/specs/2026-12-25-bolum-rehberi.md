# Bölüm Rehberi

Yeni bir bölüm yaparken uyulacak kurallar. İlk iki bölümde alınan kararlardan çıktı. Her cila planı bitince burası
güncellenir; Bölüm 3'ün planı bu belgeyle başlar. Sayıların ve kuralların tamamı tasarım belgesindedir.

## 1. Her bölümde aynı kalanlar
- 8 oda ve 1 boss, yaklaşık 10 dakika. 1., 4. ve 6. odadan sonra Mumcu'nun hediyesi, 3. ve 7. odadan sonra dükkân, 5. odadan önce zor kapı.
- Bölüm menüden ayrı başlar; önceki bölümün boss'u herhangi bir seviyede yenilince açılır.
- 5 zorluk seviyesi vardır ve kendiliğinden gelir (`Difficulty`). Uyarı süreleri hiçbir seviyede kısalmaz.
- Bütün silahlar, eşyalar ve hediyeler bütün bölümlerde kullanılır.
- Her seviyenin ilk zaferi bir şey açar (`LevelRewards`): yeni bölüm beş ödül ve iki başarım ister. Balmumu her odada kazanılır.
- Oyuncuya zarar veren her şey önce uyarır ve her vuruştan kaçılabilir.
- Durduğu yerden vuran kendisi kızarır (`Enemy._threaten`, tuzakta `Heat`). Yere işaret yalnızca darbe başka yere inecekse çizilir.
- Kritik vuruş bütün bölümlerde aynıdır: %5 şans, eşyalarla en fazla %35. Düşmanlar kritik vurmaz.
- Merdiven ve yükseklik yalnızca yolu değiştirir, isabeti değiştirmez.

## 2. Her bölümde yeni olanlar
- Yalnızca düşmanlar değil atmosfer de değişir: zemin, duvarlar, ışık, renk, hava, müzik.
- Kendine ait bir oda kuralı: Bölüm 1'de ateş, Bölüm 2'de herkesi kaydıran buz ve düşen sarkıtlar.
- Kendi kalabalığı, sürüsü, özel düşmanları ve en az üç seçkin düşmanı. Özelliği renginden değil biçiminden anlaşılır.
- Can azaldıkça aşama değiştiren, kendi numarası olan bir boss: Kor Golemi, bir kez dirilen Şafaksız Komutan.
- Üç hikâye anı: açılış (menüden başlayan her koşuda), boss öncesi ve kapanış (yalnızca ilk kez). Çizgi roman resmi ve altyazı.
- Boss dövüşten önce ve yenilince şövalyeyle konuşur; sonraki koşularda yalnızca seslenir.
- Mumcu 1., 4. ve 6. oda bitince kapının yanında bekler, bölümün hikâyesini koşudan koşuya anlatır: en az dört karşılama, beş sohbet.
- Oyuncu bölümü bitirince şunları bilmelidir: kim olduğunu, boss'un kim olduğunu, ne kazandığını, sırada neresi olduğunu.
  Dil günlük konuşma Türkçesidir, devrik cümle yoktur. Yazım kuralları: `2026-12-24-hikaye.md`.

## 3. Zorluk
- Zorluk iki yönde artar: aynı seviyede bölümden bölüme, aynı bölümde seviyeden seviyeye. Bölüm başına bir büyüme (`Chapter.growth`),
  seviye başına bir çarpan (`Difficulty.GROWTH`) vardır; tek tek odalar için düzeltme yapılmaz.
- Oyuncu gibi oynayan botlarla ölçülür: `tools/career.sh grid gear=earned seeds=1-24`. Ortalama oyuncu 1. seviyede koşuların yaklaşık
  %70'ini, 5. seviyede %10-50'sini kazanır. Oda başına kaybedilen kalp, kazanma payından daha az oynar; önce ona bakılır.
- Eşya fiyatı bölümün kazandırdığı altını izler (1, 1,2, 2,5 ve 3,3 kat); izlemezse geç bölümler zengin oyuncuya kolay gelir.
- `tools/bot.sh` hangi düşmanın kaç kez vurduğunu yazar ("BOT blows"); vuramayan düşmanın hızı ve uyarısı ayarlanır.
- Kırık kenarlı bölümde `PUSH=1` botları düşmanı kenara doğru vurur; iki türlü de ölçülür.
- Ölçüm: beş kılıç, kılıç başına en az dört oyun, iki tarafta aynı tohumlar.
- Dükkânda bir ya da iki eşya alınabilir, hepsi değil.
- Yeni bir güç eklenince `BUYS=nothing` ile eşyasız koşular ölçülür; oyunu en çok %10 kolaylaştırabilir.
- Botlar kaçmaz ve kamçının ucunu kullanmaz. Son sözü oyun günlüğü (`tools/diary.sh`) ve oyun sahibi söyler.

- İki düşman aynı noktada doğmaz ve itilen düşman duvarın öbür yanına geçmez; ikisi de kapıyı kilitlemişti.
- Yeni bir numaranın görünür bir sebebi, büyük bir ipucu ve bir sonucu olur, ilk seferinde tek cümleyle açıklanır.
  Uyarılar asla yalan söylemez. (Bölüm 3'ün ilk denemesinde küçük ipucu hiç anlaşılmadı.)
- Bir oda bölümün başına uygun değilse `Chapter.late_layouts` ile geciktirilir.

## 4. Görünüş
- Koyu gotik, ortaçağ, çizgi film oranları. Zengin ve dövülmüş demir; sade ya da deneme gibi duran çizim kabul edilmez.
- Görüntü yumuşak ama asla bulanık değildir. Dövüş ekranında tuş bilgisi yoktur.
- Kırmızı ve turuncu yalnızca oyuncuya zarar verendir. Soluk altın oyuncunun gücü, buz mavisi donmadır.
- Sayılar, yön yayı, imleçler ve çözünürlük bütün bölümlerde ortaktır; yeni bölümde ek iş istemez.
- Oyuncunun ışıkları ortak bir parlaklık bütçesini paylaşır (`SharedLight`); tehdit eden beden hepsinin üstünde kızarır.
- Her silahın bir ağırlığı vardır (`weight`): duraksamayı, sarsıntıyı ve savrulmayı büyütür, hasara dokunmaz.
- Kendiliğinden açılan ekran ilk yarım saniyede tuş dinlemez (`LatePress`). Her menü yalnız oyun koluyla da gezilir.
- Yeni efekt ya da silah `game/run/rehearsal.gd` içinde de gösterilir; yoksa ilk kullanımda oyun bir an takılır.
  Düşmanlar `EnemySpawner.SCENES`, silahlar `Run.SWORDS` üzerinden kendiliğinden girer. Ölçüm: `tools/hitch.sh`.
- Uyarı süresi değişen düşmanın vuruş animasyonu da `art/characters` içinde yeniden üretilir; `character_models` denetler.
- Oyuna deneme tuşu konmaz. Bölüm `Run._chapter` ile, boss `tools/boss_trial.gd` ile oyunun dışından denenir.
- Yeni görünüm önce tek odada denenir, öncesi ve sonrası resimlerle onaylanır, sonra yayılır.

### Karanlığı sen aydınlatıyorsun (Faz 5G; iki bölümde de var)
- Oda karanlık ve puslu başlar, düşmanlar öldükçe aydınlanır, oda bitince ışıkla dolar.
- Her bölümün kendi ışığı ve pusu olur: Bölüm 1'de mum ve vitray, Bölüm 2'de donmuş fener ve kar dumanı.
- Her oda kabuğunda (`*_shell.tscn`) üç düğüm bulunur: `Haze` (`PartingMist`, iki pus katmanı), `Awakening` (`RoomAwakening`,
  en az altı `VotiveCandles` ve odanın ateşleri) ve oda dışını gösteren uzak model. `test_awakening.gd` hepsini denetler.
- Oda dışı boşluk kalmaz: Bölüm 1'de sisli katedral (`art/dungeon/nave.py`), Bölüm 2'de surların dibindeki karlı kasaba
  (`art/dungeon/far_town.py`). Uzak parçalar gölgesiz ve çarpışmasızdır, dövüşü örtmez, ondan koyu kalır.
- Işığın başlangıç payı bölüme göre seçilir (`darkest`): katedral 0,26, surlar 0,42.
- Kritik vuruş pusu halka halka açar ve en yakın mumu parlatır; bunun için odada `Haze` ve `Awakening` yeterlidir.
- Aynı türün düşmanları boyda ve tonda kendiliğinden ayrılır (`Enemy.vary`). Yeni düşmanın gövdesi `toon.gdshader`
  kullanıyorsa ek iş yoktur; vuruş alanı değişmez.
- En parlak şey hep kılıçtır. Pus dizin altında kalır, uyarıları ve düşmanları örtmez.
- Odanın dışı siyah boşluk değildir; bölümün dünyası orada devam eder.

## 5. Yeni bölüm için yapılacaklar
| Parça | Yer |
|---|---|
| Bütçeler, odalar, düşman sırası, boss, fiyat katı, hedefler | `ChapterCatalog`, `EnemyCatalog`, `LayoutCatalog`, `GoalCatalog` |
| Gökyüzü ve güneş | `content/chapters/<bölüm>.tres`, `game/rooms/<bölüm>_environment.tres`, `Run.LOOKS` |
| Oda sahneleri ve parçaları | `art/dungeon`, `game/rooms`, `Run.LAYOUTS` |
| Düşmanlar ve boss | `art/characters`, `game/enemies`, `EnemySpawner` |
| Hikâye sahneleri | `content/story`, `StoryStage` |
| Konuşmalar | `TalkCatalog`, `Story`, `strings.csv` (`TALK_…`), `SpeechBubble.NAME_COLORS`, `StoryStage.BOSS_HEIGHTS` |
| Müzik, uyarı ve boss sesleri | `MusicPlayer`, `RunSounds`, `content/sounds` |
| Bölüm kartı ve metinler | `art/items/icons.py`, `ItemCard.HUES`, `strings.csv` |
| Seviye ödülleri, nadir hediye, zırh görünümü | `LevelRewards`, `BoonCatalog`, `KnightLook`, `strings.csv` |
| Bot ve resim araçları | `tools/bot_player.gd`, `tools/player_eyes.gd`, `tools/look.gd` |

## 6. Çalışma sırası
1. Sorular sorulur, plan yazılır, oyun sahibi onaylar.
2. Bir deneme odası yapılır ve onaylanır.
3. Kurallar önce testle yazılır, sonra düşmanlar, odalar, boss, hikâye ve sesler gelir.
4. Ücretli resim, ses ya da müzik için önce fiyat söylenir ve onay beklenir.
5. Botlarla ölçüm, bütün testler, commit, oyun sahibinin oyunu.
