#!/bin/sh
# ينشر ملفات المراحل إلى Cloudflare (الخادم الأساسي؛ GitHub Pages احتياطي بالملفات نفسها):
# https://brain-puzzle-stages.mrggames9097.workers.dev/
set -e
cd "$(dirname "$0")"
rm -rf .deploy && mkdir .deploy
for platform in Android iOS; do
  [ -d "$platform" ] && cp -R "$platform" .deploy/
done
# إعدادات اللعبة (آخر إصدار والتحديث الإجباري) تُنشر مع المراحل
[ -f game-config.json ] && cp game-config.json .deploy/
cat > .deploy/_headers <<'H'
/*.hash
  Cache-Control: no-cache
/*.bin
  Cache-Control: no-cache
/*.json
  Cache-Control: no-cache
/*.bundle
  Cache-Control: public, max-age=31536000, immutable
H
cf deploy .deploy "$@"
