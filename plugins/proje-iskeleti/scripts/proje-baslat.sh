#!/usr/bin/env bash
# Standart Claude Code proje iskeletini kurar.
# Kullanım: proje-baslat.sh [klasör]   (klasör verilmezse bulunduğun klasör)
# Var olan dosyalara dokunmaz; yalnız eksikleri ekler.
set -euo pipefail

SABLON="${PROJE_SABLON:-$(cd "$(dirname "$0")/../templates" && pwd)}"
HEDEF="${1:-.}"

if [ ! -d "$SABLON" ]; then
  echo "Şablon bulunamadı: $SABLON" >&2
  exit 1
fi

mkdir -p "$HEDEF"
HEDEF="$(cd "$HEDEF" && pwd)"
AD="$(basename "$HEDEF")"
TARIH="$(date +%F)"

kopyala() {  # $1 = şablondaki yol, $2 = hedefteki yol
  local kaynak="$SABLON/$1" hedef="$HEDEF/$2"
  if [ -e "$hedef" ]; then
    echo "  atlandı (zaten var): $2"
    return
  fi
  mkdir -p "$(dirname "$hedef")"
  sed -e "s|{{PROJE_ADI}}|$AD|g" -e "s|{{TARIH}}|$TARIH|g" "$kaynak" > "$hedef"
  echo "  eklendi: $2"
}

echo "Proje iskeleti: $HEDEF"
kopyala CLAUDE.md               CLAUDE.md
kopyala docs/HANDOFF.md         docs/HANDOFF.md
kopyala docs/DECISIONS.md       docs/DECISIONS.md
kopyala .claude/settings.json   .claude/settings.json

# .gitignore: yoksa oluştur, varsa eksik satırları ekle
GI="$HEDEF/.gitignore"
touch "$GI"
eklenen=0
while IFS= read -r satir; do
  [ -z "$satir" ] && continue
  if ! grep -qxF -- "$satir" "$GI"; then
    echo "$satir" >> "$GI"
    eklenen=$((eklenen + 1))
  fi
done < "$SABLON/gitignore"
echo "  .gitignore: $eklenen satır eklendi"

if [ ! -d "$HEDEF/.git" ]; then
  git -C "$HEDEF" init -q -b main
  echo "  git repo başlatıldı (main)"
fi

echo "Tamam. Sonraki adım: CLAUDE.md'deki Proje bölümünü doldur."
