# proje-iskeleti — Claude Code eklentisi

Her yeni proje klasörüne aynı düzeni kurar ve ana oturumun işi bölüp alt agent'lara dağıttığı bir yapı getirir.

```
Sen  ⇄  Ana oturum (planlar, böler, raporları toplar)
              ├── arastirmaci      (Haiku)  çok dosyalı arama, salt okuma
              ├── uygulayici       (Sonnet) onaylı planı kodlar, testleri geçirir
              └── gozden-gecirici  (Sonnet) commit öncesi diff incelemesi, salt okuma
```

Alt agent'lar paralel çalışır, raporunu verir ve kapanır; ana oturumun context'i şişmez.

## Kurulum

Claude Code'da:

```
/plugin marketplace add ftenoz/claude-proje-iskeleti
/plugin install proje-iskeleti@ftenoz-claude
```

## Kullanım

Proje klasöründe Claude Code'u aç ve:

```
/proje-iskeleti:proje-baslat
```

Kurulan dosyalar (var olanlara dokunulmaz):

```
CLAUDE.md              proje bilgisi + agent düzeni + handoff kuralları
.claude/settings.json  git okuma komutları izinli, .env okuması yasak
.gitignore             .env, node_modules, .venv, settings.local.json …
docs/HANDOFF.md        güncel durum ve sonraki adım
docs/DECISIONS.md      tarihli, tek satırlık kararlar
```

Klasörde git repo'su yoksa `main` dalıyla başlatılır. Sonra `CLAUDE.md` içindeki **Proje** bölümünü doldur.

Alt agent'lar kurulumdan sonra her projede kullanılabilir; Claude onları gerektiğinde kendisi çağırır ya da "bunu uygulayıcıya ver" diyebilirsin.

## Güncelleme

```
/plugin marketplace update ftenoz-claude
```

## Ortak standart

.NET + Vue ürün repoları iki şeyi buradan alır:

| Paylaşılan | Kaynağı | Üründeki yeri |
|---|---|---|
| CI | `.github/workflows/dotnet-vue-ci.yml` | `.github/workflows/ci.yml` içinden çağrılır |
| `verify` skill'inin ortak kuralları | `standart/verify-ortak.md` | `.claude/skills/verify/ortak.md` (kopya) |

Kod kütüphanesi ve ürüne özel kural paylaşılmaz. **Bu repo herkese açık:** şirket, müşteri, uygulama adı ya da adres yazma.

Ürün, sürümü commit SHA'sı ile sabitler; buradaki yeni bir commit ürünleri kendiliğinden etkilemez:

```yaml
jobs:
  ci:
    name: CI
    uses: ftenoz/claude-proje-iskeleti/.github/workflows/dotnet-vue-ci.yml@<40 haneli SHA> # v1.0.0
```

CI'daki "Ortak standart" işi, kopyanın sabitlenen sürümle aynı olduğunu denetler.

**Yeni sürüm:** değişikliği PR ile birleştir, sonra `main` üzerinde `git tag -a v1.1.0 -m v1.1.0 && git push origin v1.1.0`.

**Ürünü bağlama ya da güncelleme:** `ci.yml` yukarıdaki satırı içermeli (ilk seferde `@v1.0.0` yazman yeter). Sonra:

```
git fetch --tags
bash scripts/esitle.sh <ürün-yolu> v1.1.0
```

Betik SHA'yı ve kopyayı yazar, commit atmaz. Testler: `bash scripts/test.sh`
