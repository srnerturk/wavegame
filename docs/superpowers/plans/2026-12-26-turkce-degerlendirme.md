# Türkçe değerlendirmesi: hikâye ve konuşmalar

Durum: 49 önerinin hepsi oyun sahibinin onayıyla uygulandı (2026-12-26). Yırtık sayfa için Bilge'nin vedasına bir balon eklendi (`TALK_SHADOW_SAGE_FAREWELL_5`), sonrakiler birer kaydı.

Kapsam: 256 satır (217 konuşma balonu, geri kalanı altyazı, ders ve konuşan adları). 49 satır değişmeli, gerisi kalsın.

**Kısa sonuç: 10 üzerinden 7.** Metin artık anlaşılıyor, devrik cümle yok, şakaların çoğu gerçekten güldürüyor.
"Robotik" hissi şakalardan değil, aradaki bilgi cümlelerinden geliyor: kişiler birbirine tepki vermek yerine sırayla bilgi okuyor.

## 1. Notlar

| Bölüm | Not | Neden |
|---|---|---|
| Açılış (`STORY_OPENING`) | 8 | Kısa ve açık; dört cümlede her şey anlaşılıyor. |
| Prolog ve dersler | 7 | Konuşmalar çok canlı, dersler yer yer kullanma kılavuzu gibi ("üzeredir", "üçüncüsüdür"). |
| Mezarcı | 9 | Oyunun en doğal konuşanı; huysuzluğu ilk cümleden duyuluyor. |
| Bölüm 1, Katedral | 6 | Karşılamalar iyi, ama hikâyeyi anlatan sohbetler soru-cevap sınavına benziyor. |
| Bölüm 2, Surlar | 7 | Karşılamalar çok iyi; sohbetlerde tekrar ve kopuk cümle var. |
| Bölüm 3, Kütüphane | 6 | İyi şakalar var, ama en çok çeviri kokan satırlar da burada. |
| Bölüm 4, Saray | 8 | En olgun bölüm; boş zırh ve kitap sohbetleri çok iyi. |
| Mumcu (bütün oyun) | 7 | Mum satma derdi harika bir damar; bilgi verirken kişiliği kayboluyor. |
| Kor Golemi | 7 | Düz konuşması karakterine uygun; şövalyenin ona verdiği cevaplar soğuk. |
| Şafaksız Komutan | 9 | Yorgun, resmî, dokunaklı; neredeyse hiç dokunmayın. |
| Gölge Bilge | 6 | Fikir güzel, ama bir dilbilgisi hatası, yanlış zamanlar ve havada kalan "bunu" var. |
| Taçlı Kral | 8 | Vedası çok iyi; dövüş ortasındaki iki kısa an zayıf. |
| Son | 9 | Sıcak, sade; mum şakası tam yerinde kapanıyor. |

## 2. En sık üç sorun

**1. Konuşma dilinin küçük kelimeleri yok.** 217 balonda "ya", "işte", "hani", "be", "valla", "hadi" bir kez bile geçmiyor; "yani" iki kez geçiyor.
Cümleler doğru ama kimsenin sesi yok. Örnek: "Çünkü benim mumum hiç sönmedi." (`TALK_CATHEDRAL_CHAT_2_4`). Kişi böyle der: "Benim mumum hiç sönmedi ki."
Her satıra serpmeyin, o da yapay olur. Aşağıdaki öneriler bunları az ve dağıtarak kullanıyor.

**2. İki kopuk cümle ritmi.** 217 balonun 88'i tam iki cümle; çoğu "Bilgi. Bilgi." diye gidiyor. Bağlaç konunca insan sesi geliyor.
Örnek: "Kral onu yıllardır arıyor. Yanlış yerde arıyor." (`TALK_SHADOW_SAGE_FAREWELL_5`). Öneri: "Kral onu yıllardır arıyor ama yanlış yerde arıyor."

**3. Çeviri kokusu ve fazladan "sen", "ben", "o".** Örnek: "Bunu bilerek mi söylüyorsun?" (`TALK_LIBRARY_CHAT_2_2`). İngilizcesi "Do you know that for sure?";
Türkçesi ise "kasten mi söylüyorsun?" anlamına geliyor. Bir de: "Sen ölüyorsun ama geri geliyorsun. Bunu bana da öğret." (`TALK_CROWNED_KING_AGAIN_1_1`).

## 3. Değişmesi gereken satırlar

En kötüden başlar. İlk 5 satır yanlış ya da eksik, 6-28 soğuk ya da belirsiz, sonrası küçük düzeltme.

| # | Anahtar | Şimdi | Öneri | Neden |
|---|---|---|---|---|
| 1 | `TALK_LIBRARY_CHAT_2_2` | Bunu bilerek mi söylüyorsun? | Bunu mum satmak için söylemiyorsun, değil mi? | Çeviri kokuyor. "Bilerek mi söylüyorsun" Türkçede "kasten mi" demek; soru anlaşılmıyor |
| 2 | `TALK_LIBRARY_CHAT_2_3` | Mum satıyorum, tabii bilerek. | Satmak için söylüyorum. Ama doğru söylüyorum. | Yeni soruya cevap; ipucu da şaka da yerinde kalıyor |
| 3 | `TALK_SHADOW_SAGE_MEETING_1` | Hangimiz gerçeğiz şövalye? Onu bile bilmiyorsun. | Hangimiz gerçek, şövalye? Daha onu bile bilmiyorsun. | "Hangimiz gerçeğiz" dilbilgisi hatası |
| 4 | `TALK_LIBRARY_CHAT_5_3` | Bunu ondan duyman daha iyi. | Onu bana sorma. Bilge kendisi anlatsın. | "Ondan duyman daha iyi" çeviri kalıbı |
| 5 | `STORY_PALACE_3` | Sen o gece ölen şövalyesin. Üç parçayı topladın, dördüncüyü kimse bulamadı. Şimdi sıra kralda. | O gece krala bir tek sen "yapma" dedin ve öldün. Üç parça sende, dördüncü kayıp. Sıra kralda. | Oyuncuya zaten bildiğini söylüyor; asıl bilmesi gereken "yapma" kısmı eksik (4. bölüme bakın) |
| 6 | `TALK_CATHEDRAL_CHAT_1_3` | Çok kötü olmuş. | Desene, hepimiz battık. | "Çok kötü olmuş" tepki değil, tutanak. Böyle olunca "satışlar patladı" da oturuyor |
| 7 | `TALK_CATHEDRAL_CHAT_2_2` | Onlar eskiden insandı. Karanlıkta kaldılar, canavar oldular. | Eskiden hepsi insandı. Karanlıkta kala kala böyle oldular. | Ders kitabı gibi; soruda geçen "canavar" tekrar ediliyor |
| 8 | `TALK_CATHEDRAL_CHAT_2_4` | Çünkü benim mumum hiç sönmedi. | Benim mumum hiç sönmedi ki. | "Çünkü" ile başlayan sınav cevabı |
| 9 | `TALK_CATHEDRAL_GREETING_1_3` | Ben mumcuyum. Burada canavar olmayan tek kişi benim. | Ben Mumcu. Buralarda canavar olmayan bir tek ben kaldım. | İlk tanışma, form doldurur gibi; "ben" iki uçta |
| 10 | `TALK_CATHEDRAL_GREETING_1_4` | Artık iki kişi olduk. | İyi işte, artık iki kişiyiz. | "Olduk" soğuk bir tespit; tanışma sıcak bitsin |
| 11 | `TALK_RAMPARTS_CHAT_5_3` | Ama yine de bana yardım ediyorsun. | O zaman bana niye yardım ediyorsun? | Cevap "çünkü" diye başlıyor ama ortada soru yok |
| 12 | `TALK_RAMPARTS_CHAT_5_2` | İşsiz kalacağım. Kim mum alır? | İşsiz kalırım. Güpegündüz kim mum alır? | Şaka gündüzü söyleyince anlaşılıyor |
| 13 | `TALK_CROWNED_KING_STANDS_1` | Tahtım! Beni kimse ayağa kaldıramazdı. | Tahtım! Beni bugüne kadar kimse ayağa kaldıramamıştı! | "Kaldıramazdı" yanlış zaman; şaşkınlık duyulmuyor |
| 14 | `TALK_CROWNED_KING_SEES_2` | Ben mi? Ben de onu her yerde arıyordum. | Ben mi? Ben de bunca zamandır her yerde onu arıyorum. | Oyunun tek sürprizi; "arıyordum" düz kalıyor |
| 15 | `TALK_CROWNED_KING_AGAIN_1_1` | Sen ölüyorsun ama geri geliyorsun. Bunu bana da öğret. | Ölüp ölüp geri geliyorsun. Bunun sırrını bana da öğret. | "Sen ölüyorsun ama geri geliyorsun" kelime kelime çeviri |
| 16 | `TALK_LIBRARY_CHAT_4_1` | Kral hiç ölmeme fikrini nereden buldu? | Kral ölümsüz olmayı nereden aklına koymuş? | "Hiç ölmeme fikri" kimsenin ağzından çıkmaz |
| 17 | `TALK_EMBER_GOLEM_MEETING_6` | Ben diyorum. Olmaz mı? Peki, o zaman dövüşelim. | Bak, ben diyorum işte: bırak. Olmaz mı? Peki, dövüşelim. | "Ben diyorum" tek başına havada kalıyor |
| 18 | `TALK_EMBER_GOLEM_MEETING_4` | O çok eskidendi. Artık bırakabilirsin. | O dediğin çok eskide kaldı. Artık bırakabilirsin. | Kısa ve resmî; şövalye burada gönül almaya çalışıyor |
| 19 | `TALK_EMBER_GOLEM_FAREWELL_6` | Sağ ol. Artık dinlenebilirsin. | Sağ ol koca adam. Hadi, artık dinlen. | "Dinlenebilirsin" izin yazısı gibi; vedaya sıcaklık lazım |
| 20 | `TALK_EMBER_GOLEM_FAREWELL_4` | O, güneşi kendine istedi. Ben herkese geri vereceğim. | Kral güneşi kendisi için istedi. Ben herkes için istiyorum. | "O, güneşi" yazı dili; karşıtlık daha net |
| 21 | `TALK_EMBER_GOLEM_AGAIN_2_1` | Ben seni daha önce ezmiştim. | Seni daha önce ezmiştim. Yine ezerim. | Bilgi veriyor, gözdağı vermiyor |
| 22 | `TALK_SHADOW_SAGE_MEETING_3` | O büyüyü ben yazdım. Kimse bunu görmesin istiyorum. | Güneşi kıran büyüyü ben yazdım. Kimse yüzüme bakmasın istiyorum. | "Bunu" neyi gösteriyor belli değil; vedadaki "yüzümü kimse görmedi"yi de hazırlar |
| 23 | `TALK_SHADOW_SAGE_MEETING_4` | Onun için mi ışıkları söndürüyorsun? | Işıkları o yüzden mi söndürüyorsun? | Sorulan şey başa gelsin |
| 24 | `TALK_SHADOW_SAGE_MEETING_6` | Ben karanlıkta hep bir yere çarpıyorum. Işıkları açalım. | Ben karanlıkta hep bir yerlere çarpıyorum. Hadi, ışıkları yakalım. | Mumlu dünyada ışık "açılmaz", yakılır |
| 25 | `TALK_SHADOW_SAGE_FAREWELL_1` | Işık... Ne zamandır yüzümü kimse görmedi. | Işık... Ne zamandır yüzümü kimse görmemişti. | Zaman yanlış: şimdi görülüyor |
| 26 | `TALK_SHADOW_SAGE_FAREWELL_4` | Şimdi bana söyle. Son parça nerede? | Bari bana söyle. Son parça nerede? | Önceki cümleye bağlanıyor, emir havası gidiyor |
| 27 | `TALK_SHADOW_SAGE_FAREWELL_5` | Kral onu yıllardır arıyor. Yanlış yerde arıyor. | Kral onu yıllardır arıyor ama yanlış yerde arıyor. | İki kopuk cümle; tek nefeste söylenir |
| 28 | `TALK_DAWNLESS_COMMANDER_FAREWELL_6` | Şövalye... Aynı ışık senin içinde de var. | Şövalye... O parçadaki ışık senin içinde de var. | "Aynı ışık" neyin aynısı? Hikâyenin en önemli ipucu kaçıyor |
| 29 | `TALK_RAMPARTS_CHAT_1_2` | Kral onlara "sabaha kadar bekleyin" dedi. Sabah olmadı. | Kral "sabaha kadar bekleyin" demiş. Sabah da bir türlü olmadı. | Olayı anlatıyor ama bıkkınlığı duyulmuyor |
| 30 | `TALK_RAMPARTS_CHAT_2_2` | Ama ben şimdi onunla dövüşeceğim. | İyi de ben birazdan onunla dövüşeceğim. | "Ama ben şimdi" tutuk |
| 31 | `TALK_RAMPARTS_CHAT_2_3` | Sen kazanırsan onun da nöbeti biter. Bence sevinir. | Yenersen nöbeti biter. Bence sevinir bile. | "Sen" ve "onun da" fazla |
| 32 | `TALK_RAMPARTS_CHAT_3_2` | Hayır. Büyüyü sarayın bilgesi yazdı. Kral da okudu. | Yok, sarayın bilgesi yazdı. Kral sadece okudu. | Üç ayrı cümle, "büyüyü" tekrar; kimin ne yaptığı daha açık |
| 33 | `TALK_LIBRARY_CHAT_3_2` | Gördüğü her şeyi yazar. | İşi bu. Gördüğü her şeyi aynen yazar. | "Niye taklit ediyor?" sorusu cevapsız kalıyor |
| 34 | `TALK_LIBRARY_GREETING_4_3` | Reklamı da hiç kaçırmıyorsun. | Reklam fırsatını da hiç kaçırmıyorsun. | Reklam değil, fırsat kaçırılır |
| 35 | `TALK_LIBRARY_GREETING_2_3` | Doğru, bu sensin. | Tamam, bu kesin sensin. | "Doğru, bu sensin" doğrulama ekranı gibi |
| 36 | `TALK_PALACE_CHAT_1_2` | Çıkmıyor. O geceden beri sıkıştı. | Çıkmıyor ki. O geceden beri sıkışık. | Olay değil, hâl anlatılıyor |
| 37 | `TALK_PALACE_CHAT_1_3` | Belki de içinde bir şey saklıyordur. | Miğferin bir bildiği vardır. Belki bir şey saklıyordur. | Kimin sakladığı belirsiz; ipucu güçleniyor |
| 38 | `TALK_PALACE_CHAT_2_3` | Hiç. Yolu ezberledim, ondan geliyorum herhalde. | Hiç. Herhalde yolu ezberledim, ondandır. | Söz dizimi tutuk, "geliyorum" fazla |
| 39 | `TALK_PALACE_CHAT_3_4` | Bunu ona kimse söyleyemedi. | Bunu ona söyleyecek kimse de kalmadı. | "Kimse yok ki"nin üstüne oturan asıl şaka bu |
| 40 | `TALK_PALACE_GREETING_3_3` | İyi. İlk mum bedava, ikincisini satarım. | Olsun. İlki bedava, ikincisini satarım. | "İyi" yanlış tepki, "mum" tekrar |
| 41 | `TALK_CATHEDRAL_GREETING_NEW_1_2` | Kılıcım parlıyor. En azından önümü görüyorum. | Kılıcım parlıyor ya, hiç değilse önümü görüyorum. | "Hâlâ ayaktasın"a bağlanmıyordu |
| 42 | `TALK_CATHEDRAL_GREETING_5_3` | Mezarın için. Ama sen mezarda durmuyorsun. | Mezarın içindi. Ama sen orada durmuyorsun ki. | "Mezar" iki kez; kırgınlık duyulsun |
| 43 | `TALK_CATHEDRAL_CHAT_4_2` | Derdi yok. Kral ona "parçayı koru" dedi. O da koruyor. | Derdi yok. Kral "bunu koru" demiş, o da hâlâ koruyor. | Üç kopuk cümle; Golem'in kendi sözüyle ("bunu koru") aynı olsun |
| 44 | `TALK_SMALL_TALK_2_1` | Dikkat et, ölme. Ölürsen de yine beklerim. | Ölmemeye bak. Ölürsen de yine bekleriz. | Dükkâncı lafı "yine bekleriz" tam Mumcu'luk; "beklerim" şakayı kaçırıyor |
| 45 | `TALK_SMALL_TALK_3_1` | Bir ölüye göre gayet iyi görünüyorsun. | Bir ölüye göre maşallahın var. | "Gayet iyi görünüyorsun" çeviri kalıbı |
| 46 | `TALK_GRAVEDIGGER_FAREWELL_3` | Hayır. Yukarıda ölürsen yukarıda kalkarsın. | Yok artık! Yukarıda ölürsen yukarıda kalkarsın. | Huysuz adam "Hayır." demez, patlar |
| 47 | `LESSON_DODGE` | Kızaran düşman vurmak üzeredir: önce kaç, sonra vur. | Düşman kızardıysa vuracak demektir. Önce kaç, sonra vur. | "Vurmak üzeredir" kılavuz dili |
| 48 | `LESSON_STRIKE` | Üst üste üç kez vur, en serti üçüncüsüdür. | Üst üste üç kez vur, üçüncüsü en sert vurur. | "Üçüncüsüdür" kılavuz dili |
| 49 | `LESSON_DASH` | Atılırken canın yanmaz, dikenlerin üstünden geç. | Dikenlerin üstünden atılarak geç, canın yanmaz. | Önce ne yapacağı, sonra nedeni |

Notlar:
- `TALK_LIBRARY_CHAT_2_2` ile `2_3` ve `TALK_RAMPARTS_CHAT_5_2` ile `5_3` birlikte değişmeli.
- Anlamı değişen satırların İngilizcesi de güncellenmeli: `TALK_LIBRARY_CHAT_2_2`, `2_3`, `STORY_PALACE_3`, `TALK_SHADOW_SAGE_MEETING_3`, `TALK_CATHEDRAL_CHAT_1_3`, `TALK_PALACE_CHAT_1_3`, `TALK_PALACE_CHAT_3_4`, `TALK_RAMPARTS_CHAT_5_3`.

## 4. Yeni oyuncunun anlamayacağı yerler

1. **Şövalye krala "yapma" demişti; bunu çoğu kişi kaçırır.** Kraldan önce yalnızca `TALK_CATHEDRAL_CHAT_6_3` açıkça söylüyor. Mumcu bir koşuda en çok iki
   sohbet yaptığı için bu, Bölüm 1'in en erken üçüncü koşusunda duyulur. Kaçıran oyuncu kralın "O gece bana "yapma" diyen sendin." (`TALK_CROWNED_KING_MEETING_3`) sözünü anlamaz.
   `STORY_PALACE_3` önerisi bunu kapatıyor.
2. **Yırtılan sayfa boşta kalıyor.** Mumcu "Bilge büyünün son sayfasını yırtıp sakladı." (`TALK_LIBRARY_CHAT_5_1`) diyor ve bilgeyi işaret ediyor, ama bilge sayfadan hiç söz etmiyor. Karar sizin:
   ya bilgenin vedasına bir cümle girer ya da bu sohbet değişir.
3. **Son parçanın neden şövalyeye girdiği hiç söylenmiyor.** Sürpriz anlaşılıyor, nedeni anlaşılmıyor. Bilerek açık bırakıldıysa sorun değil.

## 5. En iyi beş satır

1. "Uyku tutmadı." (`TALK_GRAVEDIGGER_MEETING_2`): "Yine mi kalktın?"a iki kelimelik cevap. Kısa olan güldürüyor.
2. "Sen vermeden sabah olmuyor, sabah olmadan sen vermiyorsun. Harika." (`TALK_DAWNLESS_COMMANDER_MEETING_6`): Hem durumu özetliyor hem şövalyenin sesini veriyor.
3. "Çoktan kaçtılar. Zırhlar daha fark etmedi." (`TALK_PALACE_CHAT_4_3`): Şaka açıklanmıyor, oyuncuya bırakılıyor.
4. "Dün acılı çorba içtim, ondandır." (`TALK_RAMPARTS_CHAT_4_4`): Ciddi ipucunu günlük hayatla savuşturuyor; hem komik hem saklıyor.
5. "Olsun. Sabah olsun, bana yeter." (`TALK_CROWNED_KING_FAREWELL_6`): Şakasız, süssüz; en ağır an en sade cümleyle anlatılıyor.
