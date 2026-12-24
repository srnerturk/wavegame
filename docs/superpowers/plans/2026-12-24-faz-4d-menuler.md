# Faz 4D Uygulama Planı: Menüler

Durum: onaylandı, kodlanıyor · Yol haritası: Aşama 3 · Tasarım: bölüm 4, 8 ve 9

**Amaç:** Oyunu bilmeyen biri, yanında anlatan olmadan, kendi dilinde oyuna başlasın, tuşları öğrensin,
ara versin ve sesle görüntüyü kendine göre ayarlasın.

**Akış:**

```
Oyun açılır → Ana menü ─ Başla ────────→ Kılıç seçimi → Koşu → Koşu sonu ─ Tekrar / Kılıç değiştir / Ana menü
                       ├ Nasıl Oynanır                   │
                       ├ Ayarlar                         └ Esc: Duraklatma ─ Devam / Ayarlar / Nasıl Oynanır
                       └ Çıkış                                               └ Baştan başla / Ana menü
```

## Görev 1: Ayarların kuralları ve kaydı
- [x] `core/domain/settings.gd`: dil, müzik, efekt ve arayüz sesi (0-10), sarsıntı (kapalı, az, tam), az parlama, tam ekran.
  Sınır dışı değer en yakın geçerli değere çekilir
- [x] `core/domain/ports/settings_store.gd` ve `adapters/json_settings_store.gd`: `user://settings.json`.
  Bozuk dosya yedeklenir, varsayılanlarla açılır; `JsonProgressStore` ile aynı davranış
- [x] İlk açılışta bilgisayarın dili Türkçe ise Türkçe, değilse İngilizce

## Görev 2: Ayarların uygulanması
- [x] `Preferences` (kendiliğinden yüklenen düğüm, `Music` gibi) ayarları okur, uygular, değişince kaydeder
- [x] Sesler `Music`, `Effects` ve `Interface` kanallarına uygulanır; `Ducker` kendi yükselticisini kullandığı için çakışmaz
- [x] Sarsıntı tek yerden, `CameraShake` içinde ölçeklenir
- [x] Az parlama: kenar parlaması, vurulan bedenin beyaz yanması, hüzme ışıkları ve ekran dalgası yumuşar.
  Kırmızı tehlike işaretleri değişmez
- [x] Testler ve botlar oyuncunun gerçek ayar dosyasına dokunmaz

## Görev 3: Ana menü
- [x] `game/menu/main_menu.tscn` oyunun ilk sahnesi olur. Arkada gerçek zindan odası, mum ışığı ve bekleyen şövalye durur
- [x] Başla, Nasıl Oynanır, Ayarlar, Çıkış. Klavye, fare ve gamepad ile gezilir; seçili olan her zaman bellidir
- [x] Kılıç seçiminde Esc ana menüye döner. Koşu sonu ekranına "Ana menü" eklenir
- [x] `project.godot` ilk sahnesi değişir; `tools/bot.sh` ve testler koşu sahnesini doğrudan açmayı sürdürür

## Görev 4: Ayarlar ekranı
- [x] Ana menüden ve duraklatmadan aynı ekran açılır. Değişiklik anında duyulur ve görülür, "Kaydet" düğmesi yoktur
- [x] Gotik tema ile kaydırıcı ve seçici; düz, çiğ çubuk yoktur
- [x] Dil dükkân açıkken değişirse altın ve yenileme yazıları da yeni dile geçer

## Görev 5: Duraklatma
- [x] Esc ve gamepad Start duraklatır; pencere odağı kaybedince oyun kendiliğinden durur
- [x] Devam, Ayarlar, Nasıl Oynanır, Baştan başla, Ana menü. Son ikisi koşuyu sildiği için onay ister
- [x] `TimeControl` gerçek saatle ölçer: duraklatılınca kalan donma ve ağır çekim süresi korunur
- [x] Ölüm, boss girişi, özel saldırı ve geçiş kararması sırasında da güvenle durur ve sürer
- [x] R tuşu yalnızca geliştirme sürümünde baştan başlatır

## Görev 6: İngilizce
- [x] `strings.csv` dosyasına `en` sütunu: yaklaşık 100 metin
- [x] Test: her anahtar iki dilde dolu, `%d` sayıları eşit, yazı tipinde eksik harf yok
- [x] Test: bütün kartlar ve ekranlar iki dilde de 1920x1080'e sığar

Önerilen adlar:

| Türkçe | İngilizce | Türkçe | İngilizce |
|---|---|---|---|
| Şafak | Dawn | Ayna Kırığı | Mirror Shard |
| Mızrak Işığı | Lightspear | Çatal Işık | Forked Light |
| Güneş Çekici | Sunhammer | Kor Tohumu | Ember Seed |
| Gün Doğumu | Sunrise | Uzun Ufuk | Long Horizon |
| Ufuk Çizgisi | Skyline | Kalkan Mührü | Ward Seal |
| Güneş Düşüşü | Sunfall | Buz Özü | Ice Core |
| Buz Dalgası | Ice Wave | Rüzgâr Çizmesi | Wind Boots |
| Alev Dalgası | Flame Wave | Işık İzi | Light Trail |
| Kor Golemi | Ember Golem | Zincir Kıvılcım | Chain Spark |
| Lanetli sandık | Cursed chest | Yankı | Echo |
| Kara Delik | Black Hole | Kırılgan Buz | Brittle Ice |
| Açgözlü Işık | Greedy Light | Son Nefes | Last Breath |
| Tuzak Ustası | Trap Master | | |

## Görev 7: Nasıl Oynanır
- [x] Üç kısa sayfa, az yazı, oyunun kendi resimleri ve işaretleriyle:
  1. **Tuşlar:** klavye-fare ve gamepad yan yana
  2. **Hayatta kal:** kırmızı işaretler, atılma, kusursuz kaçış, tuzakları düşmana karşı kullanma
  3. **Güçlen:** kombo, özel saldırı, büyü ve tepkimeler, dükkân, zor kapı, hedeflerle açılan içerik
- [x] 1. odadaki tuş satırı kalır

## Bitti sayılması için
- [x] `tools/test.sh all` yeşil, üç kılıçla botlar koşuyu bitirir
- [ ] Oyun sahibi iki dilde açar, duraklatır, ayar değiştirir, oyunu kapatıp açınca ayarlarını bulur

## Kararlar
- **Ayarlar ayrı dosyada durur.** Tasarım tek dosya diyordu; ama bozulan bir ayar dosyası ilerlemeyi de
  götürürdü. Onaylanırsa tasarımın 9. bölümü değişir
- **Ana menü ayrı sahnedir.** Koşu sahnesinin üstüne katman koymak daha kısaydı, ama `run.gd` zaten büyük ve
  Bölüm 2 de menüden başlayacak
- **Tam ekran seçeneği eklendi.** Yol haritasında yoktu; bilgisayar oyununda beklenir

- **"Blade of Light" geçici bir kod adıdır.** Oyunun asıl adı sonra kararlaştırılır; ad yalnızca `GAME_TITLE` metninde durur

## Kapsam dışı
Tuş değiştirme, zorluk seviyeleri (Aşama 5), Bölüm 2 seçimi (Aşama 4), yeni ses ya da müzik (ücretli)
