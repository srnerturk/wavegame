# Işık Kılıcı

İzometrik, dark gothic bir zindanda geçen roguelike. Üzerine koşan düşmanları ışık hüzmesi salan
kılıcınla biçer, kombo yapar, topladığın altınla eşya alır ve sekiz odanın sonunda Kor Golemi'yle
dövüşürsün. Bir koşu yaklaşık 10 dakika sürer.

## Çalıştırma

1. [Godot 4.6](https://godotengine.org) kur (standart sürüm, .NET gerekmez).
2. Godot'da **Import** ile `project.godot` dosyasını aç, ilk içe aktarmanın bitmesini bekle.
3. **F5** ile oyna.

| Eylem | Klavye ve fare | Oyun kolu (Xbox) |
|---|---|---|
| Hareket / nişan | WASD / fare | Sol / sağ çubuk |
| Kes | Sol tık | X |
| Atıl | Boşluk | A |
| Özel saldırı | Sağ tık | Y |
| Büyü | Q | B |
| Duraklat | Esc | Start |

Oyun Türkçe ve İngilizcedir; dil, sesler, sarsıntı ve parlama ana menüdeki **Ayarlar**'dan değişir.

Geliştirme sürümünde, koşu sırasında **R** baştan başlatır. **B** tuşu rastgele eşyalar ve bir büyüyle doğrudan boss'a götürür; yeniden basınca normal koşuya döner.
**U** tuşu bütün kılıç ve eşyaları açar; **L** tuşu koşuyu bir sonraki zorluk seviyesinde baştan başlatır. Üçü de oyuncunun kaydına dokunmaz.

## Geliştirme

```
tools/test.sh all                     # bütün testler
tools/test.sh shop screens            # yalnızca adı verilen test dosyaları
tools/bot.sh normal:1:0 boss:3:2      # botlar koşu oynar, denge sayılarını yazar
tools/diary.sh                        # bu bilgisayarda oynanan koşuları özetler
art/build.sh                          # modelleri ve resimleri Blender ile yeniden üretir
```

Araçlar macOS'taki varsayılan yolları kullanır. Başka bir yer için `GODOT` ve `BLENDER` değişkenlerini ver.

| Klasör | İçerik |
|---|---|
| `core` | Oyunun kuralları. Godot sahnelerini bilmez |
| `adapters` | Kurallar ile Godot arasındaki çeviri |
| `game` | Sahneler, düşmanlar, efektler, arayüz, ses |
| `content` | Modeller, resimler, sesler, kılıçlar, metinler |
| `art` | Modelleri, resimleri ve sesleri hazırlayan Blender betikleri |
| `tests` | Birim ve sahne testleri (GUT 9.6.1) |
| `tools` | Test ve bot araçları |
| `docs/superpowers` | Tasarım dokümanı ve faz planları |

Claude Code ile çalışırken `CLAUDE.md` her oturumda okunur. Konuya özel bilgiler `.claude/skills`
altındadır ve yalnızca gerektiğinde açılır.

## Durum

Üç kılıç, 15 eşya, iki büyü, sekiz düşman türü, 10 oda düzeni ve boss oynanabilir durumda. Sıradaki
işler [Faz 4C planında](docs/superpowers/plans/2026-12-24-faz-4c-denge-ve-buyuler.md).

Sesler ve müzik yapay zekâ ile üretildi; kaynakları `art/sounds/sources.csv` dosyasında. Oyun
yayımlanmadan önce bu servislerin ticari kullanım koşulları doğrulanmalı.
