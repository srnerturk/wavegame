# Faz 4E Uygulama Planı: Hikâye ve İlk Sinematikler

Durum: konsept, anlatıcı sesi ve fal ile üretim onaylandı; resim tarzı seçimi bekleniyor · Yol haritası: Aşama 4'ten (Bölüm 2) önce

**Amaç:** Oyuncu neden dövüştüğünü bilsin, boss bir olay gibi hissettirsin, Bölüm 1'in sonu Bölüm 2'yi merak
ettirsin. Hikâye oyunu bekletmez: her sahne en çok 15-16 saniyedir, bir tuşla geçilir ve bir kez tam gösterilir.

## 1. Hikâye

Yalın hâli ve bütün metinler: `docs/superpowers/specs/2026-12-24-hikaye.md`. Aşağıdaki sahne planlarında
yazan altyazılar ilk taslaktır, geçerli olan o belgedir. 4 mü 5 bölüm mü kararı Bölüm 2 bitince verilir.

## 2. Anlatım biçimi

| Yol | Artı | Eksi |
|---|---|---|
| **A) Karma (öneri):** açılış ve son resimli, boss sahneleri oyunun içinde | Boss sahnesinden dövüşe kesintisiz geçilir; görünüş oyunla aynı | İki ayrı düzen kurulur |
| B) Baştan sona yapay zekâ videosu | En gösterişli tek kareler | Şövalye ve golem her çekimde biraz değişir, oyuna benzemez, düzeltmek yeniden üretmektir |
| C) Yalnızca oyun içi sahne | Bedava | Güneşin parçalanması, kral, dünya için yeni modeller gerekir |

Resimler doğrudan fal ile üretilir (oyun sahibinin kararı). Şövalye modelimize göre tarif edilir; seçilen ilk resim
sonrakilere referans verilir, böylece hepsinde aynı kalır. Oyunda resmin üstünde yavaş kamera, uçuşan kor ve altyazı vardır.

## 3. Sahne planları (taslak)

**Açılış, 16 sn.** İlk "Başla"da, kılıç seçiminden önce.

| Sn | Resim | Altyazı |
|---|---|---|
| 0-4 | Katedralin üstünde kocaman güneş, balkonda taçlı kral | Son kral, günün hiç bitmemesini diledi. |
| 4-8 | Güneş tacın üstünde parçalanıyor | Güneş dileğini duydu ve kırıldı. |
| 8-12 | Karanlık katedral, derinde kor ışığı | Parçaları karanlığa düştü. Karanlık onları sahiplendi. |
| 12-16 | Diz çökmüş şövalye, kılıcı yanıyor | Geriye bir şövalye kaldı. Ve sönmeyen bir ışık. |

**Boss önü, 10 sn.** Oyunun içinde, 8. odadan sonra. Sonraki karşılaşmalarda bugünkü kısa giriş kalır.

| Sn | Çekim | Altyazı |
|---|---|---|
| 0-3 | Kapı şövalyenin arkasından kapanır, mumlar söner | – |
| 3-6 | Zeminde kor çatlakları yayılır, kamera onları izler | Güneşin sıcaklığı burada atıyor. |
| 6-10 | Golem yerden doğrulur, kükrer, adı çıkar; kamera oyun açısına döner | Onu geri al. |

**Boss arkası, 14 sn.** Bugünkü yıkılışın devamı, koşu sonu ekranından önce.

| Sn | Çekim | Altyazı |
|---|---|---|
| 0-5 | Oyunda: golem dağılır, içinden sıcak bir parça yükselir, kılıca girer | Sıcaklık geri döndü. |
| 5-10 | Resim: katedralin camlarından ilk ışık süzülür | Ama ışık hâlâ kayıp. |
| 10-14 | Resim: ufukta karla kaplı surlar, merdivenlerde binlerce donmuş asker | Surların ardında bir ordu sabahı bekliyor. |

**Yenilgi ekranı.** Altına tek cümle gelir, 6 cümleden biri: "Kılıçtaki ışık sönmedi." gibi. Bedavadır ve
hikâyeyi en çok görülen yerde anlatır.

## 4. Maliyet

Fiyatlar 24 Aralık 2026'da fal hesabından okundu. Her şey için 3 deneme sayıldı. Vergi dahil değildir; resim fiyatı yaklaşıktır.

| İş | Hesap | Tutar |
|---|---|---|
| Resim tarzı denemesi | 6 x 0,068 $ | 0,41 $ |
| 6 resim, 2K | 6 x 3 x 0,068 $ | 1,23 $ |
| Anlatıcı sesi, Türkçe ve İngilizce (isteğe bağlı) | 2.000 harf x 3 x 0,00008 $ | 0,48 $ |
| Müzik: 2 parça, 60 sn | 2 x 60 x 3 x 0,0025 $ | 0,90 $ |
| Sahne ve boss sesleri: 10 ses, 3 sn | 10 x 3 x 4 deneme x 0,002 $ | 0,24 $ |
| **A yolu, Bölüm 1 toplamı** | | **yaklaşık 3,3 $** |

**Üst sınır önerisi: 5 $.** Aşılacaksa önce sorulur. Kod, kamera, Blender sahneleri ve altyazı ücretsizdir.

Karşılaştırma, B yolu: 8 klip x 5 sn x 3 deneme. H3 Max 1080p ile 19,2 $, Kling 4.0 1080p ile 28,2 $; ses, müzik ve
başlangıç resimleriyle birlikte Bölüm 1 için yaklaşık 22-32 $. Dört bölümde A yaklaşık 13 $, B yaklaşık 90-125 $ tutar.

## 5. Görevler
- [x] **1. Hikâyeci ajan:** `.claude/agents/storyteller.md`. Dünya, bölüm hikâyeleri ve iki dilde altyazı ondadır; kısa cümle
  yazar, kuralı ya da modeli değiştirmez. Sahneyi `cinematic-director`, sesi `sound-designer`, modeli `model-artist` yapar
- [x] **2. Hikâye belgesi:** onaylanan hikâye `docs/superpowers/specs/2026-12-24-hikaye.md` olur; tasarımın "hikâye yok" satırı değişir
- [x] **3. Lisans:** oyunun ticari amacı yok (oyun sahibi, 24 Aralık 2026). fal'ın koşulları üretilenlerin satılan bir oyunda
  kullanılabileceğini açıkça söylemiyor. Oyun bir gün satılırsa bütün resim, ses ve müzik için bu soru yeniden açılır;
  Steam yapay zekâ kullanımının bildirilmesini ister
- [x] **4. Tarz denemesi:** açılışın dördüncü karesi üç tarzda, ikişer kez üretildi (gerçek tutar 0,46 $). Oyun sahibi çizgi roman tarzını seçti
- [x] **5. Sahne oynatıcı:** `game/cinematics`. Resim, yavaş kamera, altyazı, geçme, "görüldü" bilgisi kayıtta.
- [x] **6. Açılış:** 4 resim, müzik, altyazı. Süre 16,25 sn: güneş, müziğin 6,65. saniyedeki vuruşunda kırılır
- [x] **7. Boss önü:** oyun içi; bu sırada kurallar çalışmaz, bitince dövüş aynı kareden başlar. Kapının kapanışı görünmez (arkadaki duvar kameraya açık), sarsıntı ve sesle anlatılır
- [x] **8. Boss arkası:** oyun içi parça sahnesi ve 2 resim. Resimler 10,75 sn, donmuş kale müziğin 6,25. saniyedeki vuruşunda gelir
- [x] **9. Yenilgi cümleleri**

**Testler:** her sahnenin süresi, herhangi bir anda geçilmesi, geride bir şey bırakmaması, ikinci kez kısalması, iki dilde
altyazının sığması, duraklatma, az sarsıntı ve az parlama ayarları, botların takılmaması.

## 6. Kapsam dışı
Diyalog ve seçim, dudak oynatma, Bölüm 2-4'ün sahneleri, boss sahnelerini menüden yeniden izleme (açılış için ana menüde "Açılışı İzle" var)
