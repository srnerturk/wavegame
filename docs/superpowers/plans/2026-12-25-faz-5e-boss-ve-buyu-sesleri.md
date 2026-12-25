# Faz 5E Uygulama Planı: Boss ve Büyü Sesleri

Durum: onaylandı (25 Aralık 2026, en çok 2 $); kodlandı, oyun sahibinin dinlemesini bekliyor

## 1. Bugün eksik olan
- **Kor Golemi'nin saldırıları sessiz.** Yalnızca kükremesi ve patlaması duyuluyor; yumruk, koşu ve duvara çarpma duyulmuyor.
- **Gün Doğmayan Komutan**'ın hazırlığı kalkanlı düşmanın sesini ödünç alıyor.
- **Buz ve alev büyüsü** eşyaların seslerini ödünç alıyor (`ice_chill`, `ember_seed_blast`).
- **Boss odasında sıradan dövüş müziği** çalıyor.

## 2. Yeni sesler
| Kimlik | Ne zaman | sn | Kayıt |
|---|---|---|---|
| `golem_windup` | yumruk ve yer yarma hazırlığı (uyarı) | 1 | 2 |
| `golem_fist` | yumruk ya da iki yumruk yere inince | 1,5 | 2 |
| `golem_charge` | koşu hazırlığı: taş ayak yeri eşeler (uyarı) | 1 | 1 |
| `golem_run` | duvara kadar koşu; çarpınca kesilir | 2 | 1 |
| `golem_crash` | duvara çarpma | 2 | 2 |
| `commander_windup` | Komutan'ın her saldırı hazırlığı (uyarı) | 1 | 2 |
| `spell_ice` | Buz Dalgası | 1,5 | 2 |
| `spell_flame` | Alev Dalgası | 1,5 | 2 |
| `music_golem` | Golem dövüşü: ağır davul, bakır üflemeli, org | 90 | 1 |
| `music_commander` | Komutan dövüşü: soğuk koro, yaylılar, savaş davulu | 90 | 1 |

Golemin ateş kolları yeni kayıt istemez: hazırda duran `flame_warning` ve `fire_bar_loop` bağlanır.

## 3. Maliyet (25 Aralık 2026, fal hesabının fiyatları, vergi hariç)
| Kalem | Hesap | Tutar |
|---|---|---|
| Sesler | 30 deneme x en çok 2 sn x 0,002 $ | 0,12 $ |
| Müzik | 2 parça x 2 deneme x 90 sn x 0,0025 $ | 0,90 $ |
| **Toplam** | | **yaklaşık 1,1 $; üst sınır 2 $** |

## 4. Görevler
- [x] **1. Üretim:** denemeler, ölçümle seçim, oyun sahibinin tek indirme komutu, `sources.csv`
- [x] **2. Saldırı sesleri** (önce test): golem saldırıları başlangıcını, inişini ve çarpmasını bildirir, `RunSounds` ses seçer.
      Kurallar, süreler ve hasar değişmez. Uyarılar `Danger` kanalında kalır ve her şeyin üstünde duyulur.
- [x] **3. Büyü sesleri** (önce test): `RunSounds.SPELLS` yeni kimliklere geçer; eşyalar eski seslerini korur.
- [x] **4. Boss müziği** (önce test): `MusicPlayer.Mood.BOSS`; dövüş bitince sakin müziğe geçer.
- [x] **5. Kontrol:** bütün testler ve iki bölümde bot koşuları.
- [ ] **6. Durak:** oyun sahibi dinler. Burada hoparlör yok; seçim yalnızca ölçümle yapılır.

Reddedilen: yalnızca eldeki sesleri karıştırmak. Bedava olurdu, ama uyarılar yine başka düşmanlarla karışırdı.
