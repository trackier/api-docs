# Hosting

Public docs: https://api-docs.trackier.io (replaced Stoplight on 2026-12-16).

- Served as static files by nginx on the `api-server` VM (europe-west1-c) from `/var/www/api-docs.trackier.io`.
- nginx site: `deploy/api-docs.trackier.io.conf` (copy in `/etc/nginx/sites-available/`), wildcard cert
  `/root/certs/trackier.io`. Old Stoplight paths (`/docs/...`) and `/admin...` redirect to `/`.
- `deploy/build.sh` builds `dist/`: spec bundled into one `admin-openapi.yaml` and Scalar (`@scalar/api-reference` 1.88.1, standalone bundle downloaded from jsDelivr at build time).
- `deploy/deploy.sh` builds and publishes. The previous version stays in `/var/www/api-docs.trackier.io.prev`;
  to roll back, swap the two folders back.
- Preview locally: `deploy/build.sh && npx serve dist`.

## Viewer (Scalar)

- `index.html` calls `Scalar.createApiReference('#app', {...})`; theme is in `assets/trackier.css` (Scalar CSS variables).
- Hardened on purpose: no `proxyUrl` (customers' API keys must never go through proxy.scalar.com), `hideTestRequestButton`
  and `hideClientButton` on (api.trackier.com sends no CORS headers, and the client button opens Scalar's hosted client),
  `telemetry: false`, `withDefaultFonts: false`, `mcp`/`agent` disabled. Only Inter comes from Google Fonts.
- To bump Scalar: change `SCALAR_VERSION` in `build.sh`, re-check option names in `@scalar/types`
  (`dist/api-reference/api-reference-configuration.d.ts`), rebuild and check no request goes to a `scalar.com` host.

## Pages
- `/` Admin API: `admin-openapi-1.2.59.yaml` in this repo.
- `/publisher/` Publisher API: `openapi-1.0.0.yaml` from github.com/trackier/perf-pub-api-docs (master), fetched at
  build time. Edit that repo, then run `deploy/deploy.sh` here to publish.
- `index.html` is a template for both pages (`__API__`, `__SPEC__`, `__PAGE_TITLE__`, ... filled by `build.sh`).
- nginx changes are not deployed by `deploy.sh`: copy `deploy/api-docs.trackier.io.conf` to
  `/etc/nginx/sites-available/` on api-server, `sudo nginx -t`, then `sudo systemctl reload nginx`.
