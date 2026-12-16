#!/usr/bin/env bash
# Build the static docs site into ./dist (one bundled spec + pinned Scalar).
set -euo pipefail
cd "$(dirname "$0")/.."
SCALAR_VERSION=1.88.1        # @scalar/api-reference; standalone bundle exposes the Scalar.createApiReference global
SPEC=admin-openapi-1.2.59.yaml
BUILD=$(git rev-parse --short HEAD)

rm -rf dist && mkdir -p dist/assets
npx -y @redocly/cli@2 bundle "$SPEC" -o dist/admin-openapi.yaml
curl -sfL "https://cdn.jsdelivr.net/npm/@scalar/api-reference@${SCALAR_VERSION}/dist/browser/standalone.js" \
  -o "dist/assets/scalar-api-reference-${SCALAR_VERSION}.standalone.js"
cp assets/trackier.css assets/trackier-logo.png dist/assets/
cp favicon.ico robots.txt dist/
sed -e "s/__BUILD__/${BUILD}/" -e "s/scalar-api-reference-[0-9.]*\.standalone\.js/scalar-api-reference-${SCALAR_VERSION}.standalone.js/" \
  index.html > dist/index.html
echo "built dist/ at ${BUILD}"
