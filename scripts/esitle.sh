#!/usr/bin/env bash
# Ürün reposunu ortak standardın bir sürümüne getirir. Commit atmaz.
# Kullanım: esitle.sh <ürün-yolu> <etiket>   (ör. esitle.sh ~/Projects/urun v1.0.0)
set -euo pipefail

[ $# -eq 2 ] || { echo "Kullanım: $0 <ürün-yolu> <etiket>" >&2; exit 1; }
KOK="$(cd "$(dirname "$0")/.." && pwd)"
CI="$1/.github/workflows/ci.yml"
KOPYA="$1/.claude/skills/verify/ortak.md"
ETIKET="$2"
CAGRI='^([[:space:]]*uses:[[:space:]]*ftenoz/claude-proje-iskeleti/\.github/workflows/dotnet-vue-ci\.yml@).*$'

dur() { echo "HATA: $1" >&2; exit 1; }

[[ "$ETIKET" =~ ^v[0-9]+\.[0-9]+\.[0-9]+$ ]] || dur "etiket vX.Y.Z biçiminde olmalı: $ETIKET"
SHA="$(git -C "$KOK" rev-parse --verify --quiet "refs/tags/$ETIKET^{commit}")" \
  || dur "$ETIKET etiketi yok; önce 'git -C $KOK fetch --tags' çalıştır."
[ -f "$CI" ] || dur "$CI yok."
sayi="$(grep -vE '^[[:space:]]*#' "$CI" | grep -ciF 'ftenoz/claude-proje-iskeleti/.github/workflows/' || true)"
{ [ "$sayi" = 1 ] && grep -qE "$CAGRI" "$CI"; } || dur "ci.yml ortak iş akışını tam bir kez ve tırnaksız çağırmalı ($CI)."

# Önce ikisini de hazırla: sürümde eksik varsa ürün dosyalarına hiç dokunulmaz.
GECICI="$(mktemp -d)"
trap 'rm -rf "$GECICI"' EXIT
git -C "$KOK" show "$SHA:standart/verify-ortak.md" > "$GECICI/ortak.md" || dur "$ETIKET içinde standart/verify-ortak.md yok."
sed -E "s|$CAGRI|\\1$SHA # $ETIKET|" "$CI" > "$GECICI/ci.yml"

mkdir -p "$(dirname "$KOPYA")"
cat "$GECICI/ortak.md" > "$KOPYA"
cat "$GECICI/ci.yml" > "$CI"
echo "$ETIKET ($SHA) yazıldı. Farkı gözden geçirip commit'le: git -C $1 diff"
