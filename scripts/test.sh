#!/usr/bin/env bash
# denetle.sh ve esitle.sh testleri. Geçici klasörde kurulan sahte repolarla çalışır.
set -uo pipefail

KOK="$(cd "$(dirname "$0")/.." && pwd)"
GECICI="$(mktemp -d)"
trap 'rm -rf "$GECICI"' EXIT

IS_AKISI='ftenoz/claude-proje-iskeleti/.github/workflows/dotnet-vue-ci.yml'
hata=0

sonuc() { # <ad> <0: geçti>
  if [ "$2" -eq 0 ]; then echo "GEÇTİ  $1"; else echo "KALDI  $1"; hata=1; fi
}

g() { git -C "$STANDART" -c user.name=test -c user.email=test@example.com -c commit.gpgsign=false -c tag.gpgsign=false "$@"; }

# Sahte standart reposu: v1.0.0 ve v1.1.0 etiketleri, ortak dosya ikisinde farklı.
STANDART="$GECICI/standart"
mkdir -p "$STANDART/scripts" "$STANDART/standart"
cp "$KOK"/scripts/*.sh "$STANDART/scripts/"
git init -q "$STANDART"
echo 'ortak kurallar 1' > "$STANDART/standart/verify-ortak.md"
g add -A && g commit -qm bir && g tag -a v1.0.0 -m v1.0.0
SHA1="$(g rev-parse HEAD)"
echo 'ortak kurallar 2' > "$STANDART/standart/verify-ortak.md"
g commit -qam iki && g tag v1.1.0
SHA2="$(g rev-parse HEAD)"

urun_kur() { # <ad> <ref> → URUN
  URUN="$GECICI/$1"
  mkdir -p "$URUN/.github/workflows" "$URUN/.claude/skills/verify"
  printf 'name: CI\non: push\njobs:\n  ci:\n    name: CI\n    uses: %s@%s\n' "$IS_AKISI" "$2" > "$URUN/.github/workflows/ci.yml"
  cp "$STANDART/standart/verify-ortak.md" "$URUN/.claude/skills/verify/ortak.md"
}

denetle() { CIKTI="$(bash "$STANDART/scripts/denetle.sh" "$URUN" "$STANDART" 2>&1)"; KOD=$?; }
esitle() { CIKTI="$(bash "$STANDART/scripts/esitle.sh" "$URUN" "$1" 2>&1)"; KOD=$?; }
kaldi_ve_yazdi() { [ "$KOD" -eq 1 ] && grep -q "$1" <<< "$CIKTI"; }

urun_kur uygun "$SHA2 # v1.1.0"; denetle
[ "$KOD" -eq 0 ]; sonuc 'uygun ürün geçer' $?

urun_kur farkli "$SHA2 # v1.1.0"; echo 'elle eklendi' >> "$URUN/.claude/skills/verify/ortak.md"; denetle
kaldi_ve_yazdi 'ortak.md'; sonuc 'elle değiştirilen ortak dosya kalır' $?

for ref in v1.0.0 main "${SHA2:0:12}"; do
  urun_kur "ref-$ref" "$ref"; denetle
  kaldi_ve_yazdi 'SHA'; sonuc "@$ref kalır" $?
done

urun_kur eksik "$SHA2 # v1.1.0"; rm "$URUN/.claude/skills/verify/ortak.md"; denetle
kaldi_ve_yazdi 'ortak.md'; sonuc 'ortak dosya yoksa kalır' $?

urun_kur cagirmayan "$SHA2"; printf 'name: CI\n# uses: %s@%s\n' "$IS_AKISI" "$SHA2" > "$URUN/.github/workflows/ci.yml"; denetle
kaldi_ve_yazdi 'ci.yml'; sonuc 'ortak iş akışını çağırmayan ürün kalır' $?

for ikinci in "$IS_AKISI@$SHA1" "\"$IS_AKISI@main\"" "'FTENOZ/Claude-Proje-Iskeleti/.github/workflows/dotnet-vue-ci.yml@main'"; do
  urun_kur iki-cagri "$SHA2 # v1.1.0"; printf '  ek:\n    uses: %s\n' "$ikinci" >> "$URUN/.github/workflows/ci.yml"; denetle
  kaldi_ve_yazdi 'bir kez'; sonuc "ikinci çağrı kalır: $ikinci" $?
  once="$(cat "$URUN/.github/workflows/ci.yml")"; esitle v1.0.0
  [ "$KOD" -eq 1 ] && [ "$once" = "$(cat "$URUN/.github/workflows/ci.yml")" ]; sonuc '  esitle.sh da durur, dosya değişmez' $?
done

urun_kur esitlenen v1.0.0; rm -r "$URUN/.claude"; esitle v1.0.0
[ "$KOD" -eq 0 ] && grep -qF "    uses: $IS_AKISI@$SHA1 # v1.0.0" "$URUN/.github/workflows/ci.yml" \
  && [ "$(cat "$URUN/.claude/skills/verify/ortak.md")" = 'ortak kurallar 1' ]
sonuc 'ilk eşitleme SHA ve o sürümün dosyasını yazar' $?

esitle v1.1.0; ilk="$(cd "$URUN" && find . -type f -exec cksum {} + | sort)"; denetle; ilk_kod=$KOD
esitle v1.1.0; ikinci="$(cd "$URUN" && find . -type f -exec cksum {} + | sort)"
[ "$ilk_kod" -eq 0 ] && [ "$KOD" -eq 0 ] && [ "$ilk" = "$ikinci" ] \
  && [ "$(grep -c '#' "$URUN/.github/workflows/ci.yml")" -eq 1 ] && grep -q 'name: CI' "$URUN/.github/workflows/ci.yml"
sonuc 'sürüm yükseltme denetimden geçer, tekrarı bir şey değiştirmez' $?

once="$(cd "$URUN" && find . -type f -exec cksum {} + | sort)"; esitle v9.9.9
[ "$KOD" -eq 1 ] && [ "$once" = "$(cd "$URUN" && find . -type f -exec cksum {} + | sort)" ]
sonuc 'olmayan etiket ürünü değiştirmez' $?

[ "$hata" -eq 0 ] && echo 'Hepsi geçti.' || echo 'Kalan test var.'
exit "$hata"
