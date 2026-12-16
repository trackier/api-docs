#!/usr/bin/env bash
# Build the static docs site into ./dist (one bundled spec + pinned Redoc).
set -euo pipefail
cd "$(dirname "$0")/.."
REDOC_VERSION=2.5.4          # stay on 2.x: redoc 3 is an ES module without the Redoc.init global
SPEC=admin-openapi-1.2.59.yaml
BUILD=$(git rev-parse --short HEAD)

rm -rf dist && mkdir -p dist/assets
npx -y @redocly/cli@2 bundle "$SPEC" -o dist/admin-openapi.yaml
curl -sfL "https://cdn.jsdelivr.net/npm/redoc@${REDOC_VERSION}/bundles/redoc.standalone.js" \
  -o "dist/assets/redoc-${REDOC_VERSION}.standalone.js"
cp assets/trackier.css assets/trackier-logo.png dist/assets/
cp favicon.ico robots.txt dist/
sed -e "s/__BUILD__/${BUILD}/" -e "s/redoc-[0-9.]*\.standalone\.js/redoc-${REDOC_VERSION}.standalone.js/" \
  index.html > dist/index.html
echo "built dist/ at ${BUILD}"
