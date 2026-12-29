# Changelog

## Version release 6.3.0.112-ha3 2026-12-29

- Fix MongoDB sometimes being force-killed on stop instead of shutting down cleanly
- Stop the Omada Controller before MongoDB, and force-kill the controller if it has not stopped after 30 seconds (it can hang on stop in Omada 6.3)

## Version release 6.3.0.112-ha2 2026-12-05

- Add configurable `manage_http_port`, `manage_https_port`, `portal_http_port`, and `portal_https_port` add-on options
- Update `healthcheck.sh` to read `manage.https.port` from `omada.properties`
- Move `server.log` and `mongod.log` tailing into dedicated S6 services and fix escaped MongoDB URI handling

## Version release 6.3.0.112-ha1 2026-12-05

- Fix S6 startup race condition between MongoDB and Omada Controller (initialize `omada` user, symlinks, and permissions synchronously in `01-omada-init` and wait for MongoDB to accept connections before starting Omada)
- Update healthcheck endpoint from `/login` to `/api/info`

## Version release 6.3.0.112 2026-11-26

- Updated to Omada version 6.3.0.112

## Version release 6.3.0.111 2026-10-17

- Updated to Omada version 6.3.0.111

## Version release 6.3.0.45 2026-09-05

- Updated to Omada version 6.3.0.45

## Version release 6.3.0.44 2026-08-30

- Updated to Omada version 6.3.0.44

## Version release 6.2.14.11 2026-07-21

- Updated to Omada version 6.2.14.11

## 6.0.0.23-noavx 2026-01-11

- Initial release of the No-AVX variant.
- Includes MongoDB compiled without AVX instructions to support older x86_64 CPUs.
- Based on Omada Controller v6.0.0.23.
