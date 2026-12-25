# Faz 7A: Kopuk Saray'ın müziği ve sesleri

Durum: **onaylandı (25 Aralık 2026, en çok 2,5 $, vergi hariç); üretildi, indirilmeyi bekliyor** · Üst plan: `2026-12-25-faz-7a-bolum-4.md`, 11. görev

## 1. Karar
**Üretilen: 21 ses (43 deneme) ve 4 müzik (8 deneme), 51 dosya. Hesaplanan harcama 1,464 $.** Hiçbir iş başarısız olmadı, yeniden
üretim yapılmadı. Tutar birim fiyatlardan hesaplandı, fal'ın faturasına bakılmadı.

- `music_dawn` üretilmedi: süresi final sahnesine bağlı. Onun 0,15 $'ı sınırın içinde ayrıldı; onunla toplam 1,614 $ olur.
- Bölümün açılış müziği eklendi: `music_palace_opening`, 0,10 $.
- Sınırdan geriye, `music_dawn` ayrıldıktan sonra 0,886 $ kalır.

Hazırdaki 10 ses, 13 yerde yeniden kullanılır ve para tutmaz.

Onaya sunulan ilk hesap (`music_dawn` içinde, açılış müziği dışında):

| Kalem | Hesap | Tutar |
|---|---|---|
| Müzik | 4 parça x 2 deneme, 540 sn x 0,0025 $ | 1,350 $ |
| Sesler | 21 ses, 43 deneme, 82 faturalanan sn x 0,002 $ | 0,164 $ |
| **Toplam** | | **1,514 $** |

- Fiyatlar 25 Aralık 2026'da fal hesabından okundu, vergi hariçtir. Üretim gününde yeniden bakılır.
- Ses modeli her denemeyi tam saniyeye yuvarlar: 0,6 saniye 1 saniye, 1,4 saniye 2 saniye sayılır. fal'ın kesin tahmini üç
  örnekte bunu doğruladı. Müzik modeli için fal kesin tahmin vermiyor; tutar birim fiyat x saniye x denemedir.
- Üst sınır, beğenilmeyen birkaç kaydın yeniden üretilmesine pay bırakır.

## 2. Yeni müzikler
Model `sonilo/v1.1/text-to-music`, parça başına 2 deneme (`num_samples` 2). İlk üçü döngüdür, son ikisi bir kez çalar.

| Kimlik | Nerede | Karar | sn | Deneme | Fiyat | İstem |
|---|---|---|---|---|---|---|
| `music_palace_calm` | Odalar arası, dükkân, ödül | yeni | 60 | 2 | 0,300 $ | Quiet medieval music for a rest in a broken marble palace floating above the clouds at night, 68 BPM, D minor. Slow lonely harp and soft solo viola, warm low strings, faint airy flute like wind between towers, tiny silver bells, very sparse and wide. Noble, lonely, with a little hope. Even level from start to end, no drums, no intro, no outro, seamless loop. Instrumental. |
| `music_palace_fight` | Oda dövüşleri | yeni | 90 | 2 | 0,450 $ | Dark gothic orchestral battle music for a fight on a ruined palace high in the sky, 128 BPM, D minor. Galloping low strings ostinato, big war drums and tight snare, sweeping violin runs like strong wind, proud horn calls, tubular bells, short wordless choir accents. Daring, dizzy, driving, heroic. Constant energy from the first second to the last, no intro, no outro, no breakdown, seamless loop. Instrumental. |
| `music_king` | Taçlı Kral dövüşü, üç aşaması da | yeni | 90 | 2 | 0,450 $ | Epic dark gothic final boss battle music, duel with a crowned king who stole the sun, 138 BPM, D minor. Majestic heavy brass and full pipe organ in a twisted royal march, powerful wordless choir, furious strings, thunderous war drums and anvil hits, a heroic horn melody fighting against it. Grand, tragic, decisive. Constant energy from the first second to the last, no intro, no outro, no breakdown, seamless loop. Instrumental. |
| `music_palace_opening` | Bölümün açılış sahnesi | yeni | 20 | 2 | 0,100 $ | Dark gothic cinematic intro, slow: a proud old royal theme on solo horn and low strings for 6 seconds, then a deep drum hit and a rising wave of strings and brass as a marble palace tears loose and is flung into the sky, and in the last 7 seconds wide cold quiet high above the clouds: airy high strings, a lonely harp and one distant dark organ chord. No vocals with words. |
| `music_dawn` | Final sahnesi: çatlayan miğfer, doğan güneş | yeni | 30 | 2 | 0,150 $ | Cinematic orchestral ending after the last victory, slow: near silence with one held high violin note and a soft harp for 6 seconds, then a warm swell of horns, strings and wordless choir opens like the first sunrise after a long night and peaks at second 16, then it calms into a gentle hopeful harp and solo cello that ends resolved in D major. No drums at the end, no vocals with words. |

## 3. Yeni sesler
Model `elevenlabs/sound-effects/v3`, çıktı `mp3_44100_192`, döngü yok. "Bağlılık", modelin `prompt_influence` ayarıdır.
İstemler modelin 450 karakter sınırının altındadır.

| Kimlik | Ne zaman | Karar | sn | Deneme | Bağlılık | Fiyat | İstem |
|---|---|---|---|---|---|---|---|
| `edge_fall` | Düşman kenardan bulutlara düşünce; Koçbaşı kaçırıp düşünce de | yeni | 1,4 | 3 | 0,5 | 0,012 $ | Suit of iron armour tumbles off a high cliff edge: quick scrape and loose clank, then a falling airy whoosh that drops in pitch and is swallowed by thick soft clouds, no impact at the end, short. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `edge_cling` | Ağır düşman kenara tutununca | yeni | 0,8 | 2 | 0,5 | 0,004 $ | Iron gauntlets catch the edge of a broken marble floor: sudden hard metal grab, fingers scrape on stone, a few pebbles drop away, tense, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `hollow_windup` | Boş Zırh vurmaya hazırlanınca (uyarı) | yeni | 0,6 | 2 | 0,5 | 0,004 $ | Empty suit of plate armour lifts its sword: loose hollow tin rattle, thin steel plates knock with nothing inside, quick rising scrape that stops abruptly, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `whelp_windup` | Taş Yavru tünediği yerden atlamadan önce (uyarı) | yeni | 0,6 | 2 | 0,5 | 0,004 $ | Small stone gargoyle statue wakes on its perch: quick gritty stone crack, little stone claws grind on marble, rising tension, stops abruptly, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `whelp_stuck` | Taş Yavru kaçırıp başı yere saplanınca | yeni | 0,7 | 2 | 0,5 | 0,004 $ | Small stone gargoyle rams its head into a marble floor and gets stuck: instant blunt stone thunk, a tiny crumble, then two short muffled wiggling scrapes, comical, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `anchor_swing` | Çapacı çapayı başında çevirince (uyarı) | yeni | 1,5 | 2 | 0,5 | 0,008 $ | Heavy iron ship anchor on a chain is swung in circles overhead: deep whooshing passes getting faster and louder, chain links rattle, menacing, stops before the throw, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `anchor_chain` | Çapa fırlayınca ve zincir seni çekerken | yeni | 0,9 | 2 | 0,5 | 0,004 $ | Thick iron chain is pulled out at great speed: instant heavy clatter of many links racing, strong metallic rush, ends in a hard taut snap, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `anchor_hit` | Çapa yere ya da sütuna saplanınca | yeni | 0,9 | 2 | 0,5 | 0,004 $ | Heavy iron anchor bites into a marble pillar: instant dull iron clang and stone crack, chain slaps against stone, small chips fall, short tail. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `banners_tighten` | Rüzgârdan 1 saniye önce flamalar gerilince (uyarı) | yeni | 1 | 2 | 0,5 | 0,004 $ | Large torn cloth banners suddenly pull tight in a rising wind: heavy fabric flaps twice, ropes creak and stretch, air builds up, stops at its tightest, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `iron_ball_swing` | Sallanan gülle her geçişinde (uyarı) | yeni | 1,2 | 2 | 0,5 | 0,008 $ | Huge iron ball on a long chain swings past once: low heavy whoosh that swells and fades, chain creaks quietly at the top, dark, smooth, no impact, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `terrace_cracks` | Terasın kenarı kopmadan önce (uyarı) | yeni | 1,2 | 2 | 0,5 | 0,008 $ | Edge of a marble terrace is about to break off: dry stone cracks run along the floor, getting quicker and louder over a low strain, dust trickles, stops before the collapse. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `throne_windup` | Yürüyen Taht pençesini kaldırınca ve koşmadan önce (uyarı) | yeni | 1 | 2 | 0,5 | 0,004 $ | Giant golden throne with stone lion legs rears up: heavy gilded wood groans, stone paw grinds upward, deep hollow lion-like stone growl, tension rising until it stops, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `throne_teeter` | Tahtın ön ayakları boşluğa sarkınca; Kral savunmasız | yeni | 2 | 2 | 0,4 | 0,008 $ | Giant heavy throne skids to a stop and teeters on a cliff edge: long stone claw scrape, wood creaks back and forth, claws scramble in the air, rubble falls away, helpless, no crash. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `throne_falls` | Taht yıkılınca; Kral ayağa kalkar | yeni | 2,5 | 2 | 0,4 | 0,012 $ | Giant golden throne collapses: legs of stone snap one after another, massive gilded wood and marble crash to the floor, metal ornaments scatter and ring, dust settles, large open space. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `king_windup` | Kral'ın her saldırı hazırlığı (uyarı) | yeni | 1 | 2 | 0,5 | 0,004 $ | Mighty king in heavy golden armour raises a greatsword of light: gold plates shift, heavy cloak sweeps, low humming tone rises in pitch and tightens, stops sharply, threatening, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `king_cut` | Kral'ın kılıç vuruşu | yeni | 1 | 2 | 0,5 | 0,004 $ | Huge royal greatsword slashes: strong low whoosh, bright heavy steel ring with a burning hum behind the blade, sharp attack, powerful, short tail. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `king_roar` | Kral gelince ve aşama değişince (kod her boss için ister) | yeni | 2,5 | 2 | 0,4 | 0,012 $ | Ancient giant king rises in fury: deep hollow inhuman bellow through a golden helmet, layered with low brass-like resonance and a rumble of marble, wide open sky echo, threatening. Single isolated sound effect, starts immediately, no music, no words. |
| `helmet_cracks` | Şövalyenin miğferi çatlayınca | yeni | 2 | 2 | 0,4 | 0,008 $ | Steel knight helmet slowly cracks under pressure from within: three sharp metal cracks, each louder, a thin glassy hum of light leaks out and grows, stops right before it bursts. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |
| `sun_returns` | Miğferden güneş taşınca | yeni | 3,5 | 2 | 0,4 | 0,016 $ | A small sun bursts out of a cracked helmet: instant bright metal and glass burst, then a huge warm wave of light rolls outward, deep soft boom, radiant shimmering choir-like glass tones, long golden tail. Single isolated sound effect, starts immediately, no music, no words. |
| `king_fall` | Son vuruşta Kral aşağı uçunca | yeni | 3,5 | 2 | 0,4 | 0,016 $ | Giant armoured king is struck off a sky palace: massive golden armour impact, marble edge breaks, then a long fall, heavy cloak flutters, deep hollow bellow sinks and fades far below into clouds, no landing. Single isolated sound effect, starts immediately, no music, no words. |
| `crown_rolls` | Taç yerde döner ve durur | yeni | 3,5 | 2 | 0,4 | 0,016 $ | Heavy gold crown drops on a marble floor: one clear metal bounce, it rolls in a small circle, wobbles faster and faster in a ringing spin, then stops with one last tap, silence, close, dry. Single isolated sound effect, starts immediately, no music, no voice, no background noise. |

`edge_fall` bölümün en sık sesi olacağı için 3 denemelidir; iyi çıkanların hepsi sırayla çalar. Ötekilerde de iki kayıt iyiyse
ikisi birden kullanılır.

## 4. Yeniden kullanılanlar
| Ne zaman | Kimlik | Karar | Fiyat | Neden uyuyor |
|---|---|---|---|---|
| Sağlam korkuluğa ya da başka düşmana çarpma | `shield_block` | hazır | 0 $ | Bugün de bu çalıyor (`StrikeSounds.crash`); tok demir çınlaması uyuyor |
| Taş Yavru'nun havadaki atlayışı | `wolf_leap` | hazır | 0 $ | Taşa sürten pençe, hızlı uçuş, kapanan çene. İçinde hafif kürk hışırtısı var |
| Koçbaşı yeri eşeler (uyarı) | `golem_charge` | hazır | 0 $ | İstemi zaten "koşmadan önce boğa gibi taşı eşeleyen ayak" |
| Koçbaşı koşar | `golem_run` | hazır | 0 $ | Hızlı, ağır ayak sesi; duvarda, düşüşte ya da durunca kesilir |
| Yürüyen Taht koşar | `golem_run` | hazır | 0 $ | Taş ayaklar; Koçbaşı ile aynı dövüşte çıkmamalı |
| Rüzgâr eser | `snowstorm` | hazır | 0 $ | Yüksek surda uluyan rüzgâr, döngü. Rüzgâr dinince susturulur. İçinde ince kar hışırtısı var |
| Gülle düşmana çarpar | `shield_block` | hazır | 0 $ | Ağır demir vuruşu; oyuncuya çarpınca `player_hurt` zaten çalar |
| Teras kenarı kopup düşer | `golem_crash` | hazır | 0 $ | Taş taşa çarpar, moloz dökülür; öncesinde yeni `terrace_cracks` uyarır |
| Tahtın pençesi iner, Kral'ın yere vuruşu | `golem_fist` | hazır | 0 $ | Taş zemini kıran dev vuruş |
| Kral'ın ışık kalkanına vurma | `shield_block` | hazır | 0 $ | Oyuncu bu sesi "vuruş geçmedi" diye biliyor. Sık çalar, alışılmış olması iyi |
| Işık kalkanı kırılır | `light_bursts` | hazır | 0 $ | Cam patlaması ve yayılan ışık; anlamı aynı: "şimdi vur" |
| Kral şövalyenin ışığını çeker | `light_swallowed` | hazır | 0 $ | Bilge'nin aynı hareketi; oyuncu tanır. İçinde sönen mum sesi var |
| Güneş doğar | `run_won` | hazır | 0 $ | Tek derin çan ve yükselen ışık; altında yeni `music_dawn` |

Bu eşleşmeler kayıtların istemlerine bakılarak yapıldı, dinlenerek değil.

## 5. Kurallar
- "(uyarı)" yazan sesler `Danger` kanalına, `DANGER` önceliğiyle girer; kalabalıkta da duyulur.
- `iron_ball_swing` sürekli tekrarlanır: kısık olur, uzaklıkla azalır, oda kazanılınca susar.
- `edge_fall` tehlike değildir, `Action` kanalına girer. Aynı anda en çok 3 tane çalar; toplu düşüş gürültüye dönmez.
- `shield_block`, `snowstorm` ve `golem_*` kayıtlarının ayarları değişmez; önceki bölümler aynı kalır.

## 6. Bağlanan olaylar
| Olay | Sinyal ya da çağrı | Ses |
|---|---|---|
| Düşme, tutunma | `Hit.fell`, `StrikeReport.clung` (`StrikeSounds`) | `edge_fall`, `edge_cling` |
| Boş Zırh, Taş Yavru uyarır | `attack_started` | `hollow_windup`, `whelp_windup` |
| Taş Yavru atlar, saplanır | `leapt`, `head_stuck` | `wolf_leap`, `whelp_stuck` |
| Koçbaşı eşeler, koşar, durur | `attack_started`, `run_started`, `run_ended` | `golem_charge`, `golem_run`, susturma |
| Çapacı çevirir, atar ve çeker, ıskalar, vuracak | `attack_started`, `anchor_thrown` ve `prey_caught`, `anchor_stuck`, `fists_raised` | `anchor_swing`, `anchor_chain`, `anchor_hit`, `shieldbearer_windup` |
| Rüzgâr uyarır, eser | `phase_changed` | `banners_tighten`, `snowstorm` |
| Gülle geçer, düşmana çarpar | `swooped` (0,45 s önce), `enemies_struck` | `iron_ball_swing`, `shield_block` |
| Teras çatlar, kopar | `RunSounds.ledge_loosened`, `broke_away` | `terrace_cracks`, `golem_crash` |
| Taht: uyarı, koşu, pençe, sarkma, yıkılma | `blow_prepared`, `blow_fell`, `left_open` (yalnız tahttayken), `throne_fell` | `throne_windup`, `golem_run`, `golem_fist`, `throne_teeter`, `throne_falls` |
| Kral: uyarı, kesiş, yere vuruş, kükreme | `blow_prepared`, `blow_fell`, `roared` | `king_windup`, `king_cut`, `golem_fist`, `king_roar` |
| Kalkan kırılır, ışık çekilir, ışık döner | `shield_broken`, `blow_prepared(drain)`, `light_flowed_back` | `light_bursts`, `light_swallowed`, `sun_returns` |
| Kral düşer, tacı yuvarlanır | `burst`, `crown_fell` | `king_fall`, `crown_rolls` |
| Final sahnesi | hikâyenin `heard` yolu | `helmet_cracks`, `run_won` sahneyi bekliyor |

## 7. Açık sorular
- **Final müziğinin süresi:** `music_dawn` 30 saniye varsayıldı, final sahnesi henüz yazılmadı. Sahne 10. görevde kesinleşince
  üretilmesi önerilir; süre sonradan değişirse yeniden üretmek 0,15 $ tutar.
- **Seslendirme** bölümün kapsamı dışındadır.
- **Lisans:** fal, ElevenLabs ve Sonilo'nun ticari koşulları hâlâ okunmadı. fal'ın tanıtımı Sonilo müziğine "ticari kullanıma
  uygun" diyor, ama bu sözleşmenin yerini tutmaz. Yayından önce çözülmeli.

## 8. Onaydan sonra
- [x] Fiyata yeniden bakmak, sonra her işi bir kez göndermek
- [x] Oyun sahibine tek indirme komutu, kayıtlar `art/sounds/raw/` içine
- [x] `sources.csv` satırları; `file` sütunu seçime kadar boş
- [x] İndirmeden sonra `prepare.py` ile ölçüm ve seçim
- [x] Final sahnesi kesinleşince `music_dawn`: 45 sn x 2 deneme, 0,225 $; kralın son sözünde başlar. Toplam 1,689 $
- [x] `music_dawn` indirildi, ikinci deneme seçildi (güneşle birlikte 7. saniyede yükseliyor) ve `content/story/broken_palace.tres` içindeki ödünç müziğin yerine geçti
- [x] Ses kayıtları, `library.tres`, `RunSounds` ve `MusicPlayer.TRACKS`, önce testle.
- [ ] Oyun sahibi dinler. Seçim o ana kadar yalnızca ölçümledir
