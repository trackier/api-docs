#!/usr/bin/env bash
# Build the static docs site into ./dist (bundled specs + pinned Scalar).
#   /            Admin API      (admin-openapi-1.2.59.yaml in this repo)
#   /publisher/  Publisher API  (openapi-1.0.0.yaml from github.com/trackier/perf-pub-api-docs, master)
set -euo pipefail
cd "$(dirname "$0")/.."
SCALAR_VERSION=1.88.1        # @scalar/api-reference; standalone bundle exposes the Scalar.createApiReference global
ADMIN_SPEC=admin-openapi-1.2.59.yaml
PUB_REPO=https://github.com/trackier/perf-pub-api-docs
BUILD=$(git rev-parse --short HEAD)

rm -rf dist && mkdir -p dist/assets dist/publisher

# Admin spec (this repo)
npx -y @redocly/cli@2 bundle "$ADMIN_SPEC" -o dist/admin-openapi.yaml

# Publisher spec, pinned to the current master commit of perf-pub-api-docs.
# Site fixes: dead blog logo URL -> our logo; old "/admin?v=2" link -> the Admin API page.
PUB_SHA=$(git ls-remote "$PUB_REPO.git" refs/heads/master | cut -c1-40)
curl -sfL "https://raw.githubusercontent.com/trackier/perf-pub-api-docs/${PUB_SHA}/openapi-1.0.0.yaml" \
  | sed -e "s#https://trackier.com/blog/wp-content/uploads/2019/02/dark-logo.png#/assets/trackier-logo.png#" \
        -e "s#(/admin?v=2)#(/)#" \
  > dist/publisher/openapi.yaml
npx -y @redocly/cli@2 bundle dist/publisher/openapi.yaml -o dist/publisher/openapi.yaml >/dev/null

curl -sfL "https://cdn.jsdelivr.net/npm/@scalar/api-reference@${SCALAR_VERSION}/dist/browser/standalone.js" \
  -o "dist/assets/scalar-api-reference-${SCALAR_VERSION}.standalone.js"
cp assets/trackier.css assets/trackier-logo.png dist/assets/
cp favicon.ico robots.txt dist/

# render <api> <path> <spec url> <page title> <description> <out file>
render() {
  sed -e "s#__API__#$1#g" -e "s#__PATH__#$2#g" -e "s#__SPEC__#$3#g" -e "s#__PAGE_TITLE__#$4#g" \
      -e "s#__DESC__#$5#g" -e "s#__BUILD__#${BUILD}-${PUB_SHA:0:7}#g" \
      -e "s#scalar-api-reference-[0-9.]*\.standalone\.js#scalar-api-reference-${SCALAR_VERSION}.standalone.js#g" \
      index.html > "$6"
}
render admin / /admin-openapi.yaml "Trackier Admin API Documentation" \
  "Trackier Admin REST API reference: authentication, campaigns, publishers, conversions, reports and more." \
  dist/index.html
render publisher /publisher/ /publisher/openapi.yaml "Trackier Publisher API Documentation" \
  "Trackier Publisher API reference: campaigns, coupons, deals, reports, conversions and profile for publishers and advertisers." \
  dist/publisher/index.html

if grep -q "__[A-Z_]*__" dist/index.html dist/publisher/index.html; then echo "unfilled placeholder" >&2; exit 1; fi
echo "built dist/ at ${BUILD} (perf-pub-api-docs ${PUB_SHA:0:7})"
