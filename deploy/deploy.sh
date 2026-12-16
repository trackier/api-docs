#!/usr/bin/env bash
# Build and publish to api-server (nginx serves /var/www/api-docs.trackier.io).
# Needs gcloud IAP SSH access to api-server. Usage: deploy/deploy.sh
set -euo pipefail
cd "$(dirname "$0")/.."
deploy/build.sh
tar czf /tmp/api-docs-dist.tgz -C dist .
gcloud compute scp --zone europe-west1-c --tunnel-through-iap /tmp/api-docs-dist.tgz api-server:/tmp/
gcloud compute ssh api-server --zone europe-west1-c --tunnel-through-iap --command '
  set -e
  NEW=/var/www/api-docs.trackier.io.new
  sudo rm -rf $NEW && sudo mkdir -p $NEW && sudo tar xzf /tmp/api-docs-dist.tgz -C $NEW
  sudo chown -R root:root $NEW && sudo chmod -R a+rX $NEW
  sudo rm -rf /var/www/api-docs.trackier.io.prev
  sudo mv /var/www/api-docs.trackier.io /var/www/api-docs.trackier.io.prev
  sudo mv $NEW /var/www/api-docs.trackier.io
  rm -f /tmp/api-docs-dist.tgz
  echo deployed'
rm -f /tmp/api-docs-dist.tgz
curl -s -o /dev/null -w "https://api-docs.trackier.io/admin-openapi.yaml -> %{http_code}\n" https://api-docs.trackier.io/admin-openapi.yaml
