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
