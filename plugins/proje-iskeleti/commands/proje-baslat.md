---
description: Bu klasöre (ya da verilen klasöre) standart proje iskeletini kurar; var olan dosyalara dokunmaz
argument-hint: "[klasör]"
allowed-tools: Bash(bash:*)
---

Şu komutu çalıştır (klasör verilmediyse bulunduğun klasöre kurar):

```bash
bash "${CLAUDE_PLUGIN_ROOT}/scripts/proje-baslat.sh" $ARGUMENTS
```

Çıktıyı kullanıcıya kısaca aktar: hangi dosyalar eklendi, hangileri zaten vardı. Ardından `CLAUDE.md` içindeki **Proje** bölümünü birlikte doldurmayı öner; projeyi tanıyorsan (package.json, pyproject.toml vb. varsa) amaç, teknoloji ve çalıştırma/test komutlarını oradan çıkarıp taslak olarak öner.
