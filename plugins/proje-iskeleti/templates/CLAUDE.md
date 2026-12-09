# {{PROJE_ADI}}

> Bu dosyayı projeye göre doldur. Boş bıraktığın bölümleri sil.

## Proje

- **Amaç:** (1–2 cümle: ne yapıyor, kimin için)
- **Teknoloji:** (dil, framework, veritabanı)
- **Çalıştırma:** `...`
- **Test:** `...`
- **Lint/Build:** `...`

## Klasör yapısı

- `docs/HANDOFF.md`: güncel durum ve sonraki adım
- `docs/DECISIONS.md`: tarihli, tek satırlık kararlar

## Agent düzeni

Kullanıcı yalnız ana oturumla konuşur. Ana oturum işi böler, alt agent'lara dağıtır, raporları toplar.

| Agent | Model | Ne için |
|---|---|---|
| Ana oturum | Kullanıcının seçtiği model | Planlama, mimari karar, zor hata, son kontrol |
| `proje-iskeleti:arastirmaci` | Haiku | Çok dosyalı arama ve okuma, salt okuma |
| `proje-iskeleti:uygulayici` | Sonnet | Onaylı planın kodlanması, test yazma, testleri geçirme |
| `proje-iskeleti:gozden-gecirici` | Sonnet | Commit öncesi diff incelemesi, salt okuma |

Kurallar:
- Birbirinden bağımsız parçaları aynı mesajda birden çok alt agent'a ver ki paralel çalışsınlar.
- Aynı dosyalara iki yazan agent'ı aynı anda gönderme.
- Tek dosyalık küçük işleri alt agent'a verme; ana oturumda bitir.
- Alt agent raporunu doğrulamadan "bitti" deme: diff'e ve test sonucuna bak.
- Commit'ten önce `gozden-gecirici` çalıştır.
- Başka bir skill/plugin alt agent başlatırsa kodlama için `uygulayici`, inceleme için `gozden-gecirici` kullan.

## Devamlılık (HANDOFF)

- Oturum başında `docs/HANDOFF.md` dosyasını oku, ardından `git log --oneline -15` ve `git status` çalıştır. Çelişki varsa git doğrudur; kullanıcıya söyle.
- Bir iş parçası bitince ve her commit'ten önce HANDOFF.md'yi baştan yaz (en fazla ~50 satır, geçmiş tutma). Commit'e dahil et.
- Kalıcı kararları `docs/DECISIONS.md` dosyasına tarihli tek satır olarak ekle.
- Gizli bilgi (token, şifre, anahtar) yazma; yalnız nerede durduğunu yaz.

## Proje kuralları

- (projeye özel kodlama kuralları, isimlendirme, yasaklar)
