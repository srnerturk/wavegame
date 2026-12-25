# Plan 7B: Prolog, "Bölüm 0: Mezar"

Oyun sahibi 25 Aralık 2026'da onayladı. Dal: `prolog` (`development`tan). Sürüm 0.3.0. Ücretli üretim yok.
Şövalye katedralin altındaki mezarında uyanır, Mumcu ile ilk kez tanışır ve 2-3 dakikada oynamayı öğrenir.

## 1. Kararlar
- Prolog ilk "Başla"da kendiliğinden açılır; sonra bölüm ekranındaki "Bölüm 0" düğmesinden yeniden oynanır.
  Kaydında bir sahne görmüş ya da bölüm bitirmiş eski oyuncuya kendiliğinden açılmaz.
- Dersler **ekran yazısıyla** anlatılır: tek cümle ve büyük tuş resmi. Mumcu ders anlatmaz, yalnızca hikâyeyi konuşur.
- Sonda **mini boss** vardır: **Mezarcı**. Şövalyeyi her seferinde yeniden gömmekten bıkmış, küreğiyle dövüşen huysuz bir dev.
- Açılış resimleri prologun başında oynar; prologdan hemen sonraki Bölüm 1 koşusunda ikinci kez oynamaz.
- Prologda ölünmez: son kalp gidince kalpler dolar. Skor, altın, günlük, hedef ve kayıt işlemez; kritik vuruş yoktur.
- Silah hep Şafak'tır. Büyü, dükkân, sandık, zor kapı ve seçkin yoktur.
- Duraklatma ekranında prologda "Prologu geç" düğmesi vardır.

## 2. Ders sırası
Oda uzun bir mezardır, güneyden kuzeye üç kısım; aralarında iki demir kapı. Ardından kapıdan boss odasına geçilir.

| Ders (`id`) | Kısım | Yapılacak (`Deed`) | Kaç kez | Gelenler | Bitince |
|---|---|---|---|---|---|
| `walk` | 1 | `MEET`: Mumcu'ya yürü, konuşma bitsin | 1 | | |
| `dash` | 1 | `DASH` (kapının önünde dikenler vardır) | 2 | | 1. kapı açılır |
| `strike` | 2 | `FINISHER`: üçlü seriyi bitir, boşa da olur | 1 | | |
| `dodge` | 2 | `SLAY`: kızaran düşman vuracak demektir | 3 | 3 Koşucu | 2. kapı açılır |
| `throw` | 3 | `SECOND_MOVE` | 1 | 2 Okçu | |
| `special` | 3 | `SPECIAL`; ders başlarken ışık dolar | 1 | 12 Sürü, 4 Koşucu | oda biter, kapı açılır |

Bir ders, işi yeterince yapılınca **ve** gelenlerin hepsi ölünce biter. Süre sınırı yoktur.

## 3. Mezarcı
- Kimlik `EnemyCatalog.GRAVEDIGGER = &"gravedigger"`, yaklaşık 350 can, tek aşama. İki saldırı, ikisi de uzun uyarılı (en az 1 sn):
  küreği yere indirme (yerde daire uyarısı) ve kürekle savurma (kendi kızarır). Ağır ama yavaş; ilk oyuncu 30-60 sn'de yener.
- Yaklaşık 2,6 m, kambur, iri elli, kukuletalı; dev kürek, kemerinde fener ve anahtarlar. Komik huysuz, iskelet değil.
- Girişte ve yenilince iki üçer cümle konuşur. Güneş parçası vermez. Sonra şövalye merdivenden katedrale çıkar.

## 4. Mumcu'nun konuşmaları
- `cathedral_greeting_1` ("Aa, sen ölmedin mi?") tanışmadır ve prologda söylenir. Prologu geçen oyuncu onu Bölüm 1'in ilk odasında duyar;
  bunun için ek kural gerekmez, konuşma "görüldü" diye kayda geçer.
- Hemen arkasına, 2. sıraya yeni bir karşılama girer (hiç ölmemiş oyuncuya uygun). Eski karşılamaların **kimlikleri değişmez**; kayıtlar bozulmaz.
- `library_chat_4`, `cathedral_chat_6`nın aynısı; metni yenilenir.

## 5. Parçalar arasındaki çağrılar
Adlar kesindir; değişmesi gerekirse önce ana oturuma sorulur.

- `core/domain/lessons/lesson.gd` `Lesson`: `enum Deed { MEET, DASH, FINISHER, SLAY, SECOND_MOVE, SPECIAL }`, `id: StringName`, `deed`,
  `times: int`, `foes: Array[StringName]`, `section: int` (1'den), `opens_gate: bool`, `text_key: String` (`LESSON_WALK` ...).
- `core/domain/lessons/lesson_course.gd` `LessonCourse`: `signal began(lesson)`, `signal passed(lesson)`, `current: Lesson` (bitince null),
  `done: int`, `is_over: bool`, `tell(deed, count := 1)`, `foe_died()`.
- `ChapterCatalog.CRYPT = &"crypt"`, `ChapterCatalog.prologue() -> Chapter`; `find(CRYPT)` çalışır, `all()` içinde **yoktur**.
  `Chapter.course: LessonCourse`'u kuran `lessons: Array[Lesson]` alanı; boşsa bölüm normaldir. `RunSession.course` (yoksa null).
- `Story.PROLOGUE = &"prologue"` görülen sahne kimliği; `Progress.needs_prologue: bool`.
- Oda kimlikleri `&"crypt"` ve boss odası `&"crypt_hall"`. `Room.open_gate()` sıradaki demir kapıyı açar,
  `Room.lesson_entries(section: int) -> Array[Vector3]` düşmanların çıkış yerleri, `Room.maker_place() -> Vector3` Mumcu'nun yeri.
- `RunHud.show_lesson(lesson: Lesson, done: int)`, `RunHud.pass_lesson()`, `RunHud.hide_lesson()`. Prologda skor, altın, seviye ve büyü gizlenir:
  `RunHud.is_teaching: bool`.
- `PauseScreen.skip_requested` sinyali ve `PauseScreen.offers_skip: bool`.
- `ChapterScreen.prologue_chosen`; `MainMenu` ilk oyunda bölüm ekranını açmadan `Run._chapter = CRYPT` ile koşuyu başlatır.
- Model `content/models/gravedigger.glb`: klipler `idle`, `run` (döngü), `slam` (iner: 0,7. sn), `slash_1` (0,45. sn), `slash_2` (0,4. sn),
  `roar`, `hurt`, `death`, `talk` (döngü). Kemikler `hand.L`, `hand.R`. Kürek modelin içindedir.
- Metinler: `LESSON_WALK LESSON_DASH LESSON_STRIKE LESSON_DODGE LESSON_THROW LESSON_SPECIAL`, `ENEMY_GRAVEDIGGER` (diğer boss adlarının biçimiyle),
  `CHAPTER_CRYPT`, `MENU_PROLOGUE`, `PAUSE_SKIP_PROLOGUE`, `TALK_CATHEDRAL_GREETING_NEW_1_n`, `TALK_GRAVEDIGGER_MEETING_n`, `TALK_GRAVEDIGGER_FAREWELL_n`.

## 6. Görevler ve sahipleri
- [x] 1. `storyteller`: bütün metinler, bu dosyanın 7. bölümüne. **Oyun sahibi 25 Aralık'ta onayladı**
- [x] 2. `gameplay-engineer`: dersler, bölüm, Mezarcı'nın kuralları ve davranışı, `run.gd`, düşman çıkışı, Bölüm 1'e geçiş, bot (`crypt` modu)
- [x] 3. `level-designer`: `crypt` ve `crypt_hall` odaları, demir kapı, mezar parçaları, bölümün ışığı ve görünüşü
- [x] 4. `model-artist`: Mezarcı
- [x] 5. `interface-engineer`: ders yazısı ve tuş resmi, menü, bölüm ekranı, duraklatma, HUD'un sade hâli, menü metinleri
- [x] 6. Ana oturum: birleştirme, sesler (hazır olanlardan), onaylanan metinler, bütün testler, belgeler, sürüm 0.3.0
- [x] Oyun sahibi oynadı ve beğendi (25 Aralık). Hiç oynamamış bir arkadaşın denemesi hâlâ iyi olur.

## 7. Metinler
Durum: öneri, oyun sahibinin onayını bekliyor. Konuşan: Ş şövalye, M Mumcu, Z Mezarcı.

### Dersler
Tuşun adı yazıda geçmez, resmi yanındadır.

| Anahtar | Türkçe | İngilizce |
|---|---|---|
| `LESSON_WALK` | Mumların yanındaki adama yürü. | Walk to the man with the candles. |
| `LESSON_DASH` | Atılırken canın yanmaz, dikenlerin üstünden geç. | Nothing hurts you while you dash, so cross the spikes. |
| `LESSON_STRIKE` | Üst üste üç kez vur, en serti üçüncüsüdür. | Strike three times in a row: the third hits hardest. |
| `LESSON_DODGE` | Kızaran düşman vurmak üzeredir: önce kaç, sonra vur. | A red enemy is about to strike: get away, then hit back. |
| `LESSON_THROW` | Okçular uzakta, onlara ışığını fırlat. | The archers are far away, so throw your light at them. |
| `LESSON_SPECIAL` | Işığın doldu, şimdi hepsini birden yere ser. | Your light is full, so take them all down at once. |

### Adlar ve menü
| Anahtar | Türkçe | İngilizce |
|---|---|---|
| `ENEMY_GRAVEDIGGER` | Mezarcı | The Gravedigger |
| `CHAPTER_CRYPT` | Mezar | The Grave |
| `CHAPTER_CRYPT_STORY` | Mezarından çık, dövüşmeyi öğren | Climb out of your grave and learn to fight |
| `MENU_PROLOGUE` | Bölüm 0: Mezar | Chapter 0: The Grave |
| `PAUSE_SKIP_PROLOGUE` | Prologu geç | Skip the prologue |

### Mezarcı ile tanışma (Z, Ş, Z, Ş, Z)
Oyuncu gülmeli ve ne istediğini bilmelidir: yukarı çıkıp güneşi geri getirmek.

| Anahtar | Kim | Türkçe | İngilizce |
|---|---|---|---|
| `TALK_GRAVEDIGGER_MEETING_1` | Z | Yine mi kalktın? Seni daha yeni gömdüm! | Up again? I only just buried you! |
| `TALK_GRAVEDIGGER_MEETING_2` | Ş | Uyku tutmadı. | I couldn't sleep. |
| `TALK_GRAVEDIGGER_MEETING_3` | Z | Dokuz kere gömdüm, dokuz kere kalktın. Belim koptu! | Nine times I've buried you. Nine! My back is killing me! |
| `TALK_GRAVEDIGGER_MEETING_4` | Ş | Bu sefer yukarı çıkıp güneşi geri getireceğim. | This time I'm going up there to bring back the sun. |
| `TALK_GRAVEDIGGER_MEETING_5` | Z | Güneş beklesin. Sen geri yat! | The sun can wait. Get back in your grave! |

### Mezarcı ile vedalaşma (Z, Ş, Z, Ş)
Mezarcı ölmez, yorulup pes eder. Üçüncü balon, şövalyenin bundan sonra neden mezarda değil katedralde uyandığını açıklar.

| Anahtar | Kim | Türkçe | İngilizce |
|---|---|---|---|
| `TALK_GRAVEDIGGER_FAREWELL_1` | Z | Tamam, pes ettim. Merdiven arkamda, katedrale çıkıyor. | All right, I give up. The stairs behind me go up to the cathedral. |
| `TALK_GRAVEDIGGER_FAREWELL_2` | Ş | Yine ölürsem beni gömecek misin? | If I die again, will you bury me? |
| `TALK_GRAVEDIGGER_FAREWELL_3` | Z | Hayır. Yukarıda ölürsen yukarıda kalkarsın. | No. If you die up there, you get up up there. |
| `TALK_GRAVEDIGGER_FAREWELL_4` | Ş | Anlaştık. Mezarım sana kalsın. Biraz uzan, beline iyi gelir. | Deal. You can have my grave. Lie down, it'll do your back good. |

### Mumcu'nun yeni karşılaması (M, Ş, M)
Prologdan sonra Bölüm 1'in ilk odasında söylenir. Prologu geçen oyuncu bunu ikinci koşusunda, belki öldükten sonra duyar;
eski oyuncu daha da geç duyar. Bu yüzden ne prologdan ne de "hiç ölmedin" sözünden bahseder, her durumda doğrudur.

| Anahtar | Kim | Türkçe | İngilizce |
|---|---|---|---|
| `TALK_CATHEDRAL_GREETING_NEW_1_1` | M | Bakıyorum, hâlâ ayaktasın. | Still on your feet, I see. |
| `TALK_CATHEDRAL_GREETING_NEW_1_2` | Ş | Kılıcım parlıyor. En azından önümü görüyorum. | My sword glows. At least I can see where I'm going. |
| `TALK_CATHEDRAL_GREETING_NEW_1_3` | M | Biraz kıs, mumlarım kıskanıyor. | Turn it down a bit. You're making my candles jealous. |

### Kütüphanede dördüncü sohbet (Ş, M, Ş, M)
Yeni bilgi: kral hiç ölmeme fikrini bu kütüphanedeki bir masaldan aldı.

| Anahtar | Kim | Türkçe | İngilizce |
|---|---|---|---|
| `TALK_LIBRARY_CHAT_4_1` | Ş | Kral hiç ölmeme fikrini nereden buldu? | Where did the king get the idea of living forever? |
| `TALK_LIBRARY_CHAT_4_2` | M | Burada bir masal okudu. Masaldaki kral hiç ölmüyordu. | From a story he read here. The king in it never died. |
| `TALK_LIBRARY_CHAT_4_3` | Ş | Masal nasıl bitiyor? | How does the story end? |
| `TALK_LIBRARY_CHAT_4_4` | M | Bilmiyorum. Kral kitabı geri getirmedi. | No idea. He never brought the book back. |

### Eski konuşmaların denetimi
- `TALK_CATHEDRAL_GREETING_1_1`-`_4` değişmeden kalır. Mezarda da Bölüm 1'in ilk odasında da doğrudur.
- `..._1_3` "Burada canavar olmayan tek kişi benim" diyor. Mezarcı da konuşan biridir; Kor Golemi gibi o da canavar sayılırsa çelişki
  yoktur. Bunun için kemerindeki fener sönük olmalıdır: Mumcu, mumu sönmediği için canavar olmadığını söylüyor (`TALK_CATHEDRAL_CHAT_2_4`).
- `TALK_CATHEDRAL_GREETING_4_2` "Sonra yine buradayım" diyor, prologda ise şövalye mezarda uyanır. Vedanın üçüncü balonu bunu çözer.
- `TALK_CATHEDRAL_GREETING_5_3` (mezar için mum) prologdan sonra daha da iyi oturur.
- Donmuş Surlar'ın konuşmalarında prologla çelişen bir şey yoktur.

- `LESSON_SPELL` (Bölüm 1, ilk büyü; onaylandı): Büyün hazır, düşmanlar yaklaşınca kullan. / Your spell is ready. Use it when enemies come close.
