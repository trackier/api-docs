# Hosting

Public docs: https://api-docs.trackier.io (replaced Stoplight on 2026-12-16).

- Served as static files by nginx on the `api-server` VM (europe-west1-c) from `/var/www/api-docs.trackier.io`.
- nginx site: `deploy/api-docs.trackier.io.conf` (copy in `/etc/nginx/sites-available/`), wildcard cert
  `/root/certs/trackier.io`. Old Stoplight paths (`/docs/...`) and `/admin...` redirect to `/`.
- `deploy/build.sh` builds `dist/`: spec bundled into one `admin-openapi.yaml` and Redoc pinned to 2.5.4.
- `deploy/deploy.sh` builds and publishes. The previous version stays in `/var/www/api-docs.trackier.io.prev`;
  to roll back, swap the two folders back.
- Preview locally: `deploy/build.sh && npx serve dist`.
