#!/bin/sh
# ينشر المراحل المبنية (Android و iOS) على الخادمين ثم يتحقق منهما.
# يستدعيه Unity من: Tools ← Remote Stages ← Build & Publish (Android + iOS)
# الاستعمال: sh publish.sh [آخر مرحلة منشورة]
set -e
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
cd "$(dirname "$0")"
UPTO="${1:-?}"

for p in Android iOS; do
  if [ ! -f "$p/catalog_stages.hash" ]; then echo "Missing $p build (no $p/catalog_stages.hash)."; exit 1; fi
done

echo "== GitHub"
git add -A
if git diff --cached --quiet; then
  echo "Nothing new to commit."
else
  git commit -q -m "Publish stages up to $UPTO (Android + iOS)"
fi
git push -q origin main

echo "== Cloudflare"
sh deploy-cloudflare.sh

echo "== Verify"
check() {
  host="$1"; tries="$2"
  for p in Android iOS; do
    want=$(cat "$p/catalog_stages.hash")
    i=0
    while :; do
      got=$(curl -s --max-time 20 "$host/$p/catalog_stages.hash?t=$(date +%s)$i" || true)
      [ "$got" = "$want" ] && { echo "OK  $host/$p"; break; }
      i=$((i+1))
      if [ "$i" -ge "$tries" ]; then echo "FAIL $host/$p (got '$got', want '$want')"; return 1; fi
      sleep 15
    done
  done
}
check "https://brain-puzzle-stages.mrggames9097.workers.dev" 4
# GitHub Pages ينشر خلال دقيقة أو دقيقتين بعد الدفع
check "https://mrg-games.github.io/brain-puzzle-stages" 16
echo "Published."
