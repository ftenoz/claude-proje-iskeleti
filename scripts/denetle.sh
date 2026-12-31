#!/usr/bin/env bash
# Ürün reposu sabitlediği ortak standarda uyuyor mu?
# Kullanım: denetle.sh <ürün-yolu> <standart-yolu>   (standart, sabitlenen sürümde olmalı)
set -euo pipefail

[ $# -eq 2 ] || { echo "Kullanım: $0 <ürün-yolu> <standart-yolu>" >&2; exit 1; }
CI="$1/.github/workflows/ci.yml"
KOPYA="$1/.claude/skills/verify/ortak.md"
ASIL="$2/standart/verify-ortak.md"
CAGRI='^[[:space:]]*uses:[[:space:]]*ftenoz/claude-proje-iskeleti/\.github/workflows/dotnet-vue-ci\.yml@'
hata=0

kaldi() { echo "KALDI: $1" >&2; hata=1; }

# Tırnaklı ya da farklı yazılmış ikinci bir çağrı da sayılsın diye sayım gevşek, okuma katıdır.
sayi="$(grep -vE '^[[:space:]]*#' "$CI" 2>/dev/null | grep -ciF 'ftenoz/claude-proje-iskeleti/.github/workflows/' || true)"
ref="$(sed -nE "s#${CAGRI}([^[:space:]]+).*#\1#p" "$CI" 2>/dev/null || true)"
if [ "$sayi" -eq 0 ]; then
  kaldi "ci.yml ortak iş akışını çağırmıyor ($CI)."
elif [ "$sayi" -ne 1 ]; then
  kaldi "ci.yml ortak iş akışını yalnız bir kez çağırmalı; bulunan: $sayi"
elif ! [[ "$ref" =~ ^[0-9a-f]{40}$ ]]; then
  kaldi "ci.yml ortak iş akışını tırnaksız ve 40 haneli commit SHA'sı ile çağırmalı; bulunan: ${ref:-okunamadı}"
fi

if [ ! -f "$ASIL" ]; then
  kaldi "standart dosyası bulunamadı ($ASIL)."
elif [ ! -f "$KOPYA" ]; then
  kaldi "ortak.md yok ($KOPYA); esitle.sh çalıştır."
elif ! diff -u "$ASIL" "$KOPYA"; then
  kaldi "ortak.md sabitlenen sürümden farklı. Elle değiştirme: değişikliği standart repoda yap ya da esitle.sh çalıştır."
fi

[ "$hata" -eq 0 ] && echo "Ortak standarda uygun: $ref"
exit "$hata"
