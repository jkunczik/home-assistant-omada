# Changelog

## Version release 6.4.0.57 2026-12-30

- Updated to Omada version 6.4.0.57
  - `WARNING` v6.4 adds new upgrade requirements. Take a backup before upgrading. In short:
  - `WARNING You must upgrade from v6.3`; 6.2 and older can't upgrade directly
  - Update devices running firmware that 6.4 no longer supports before upgrading, using 6.3
  - The add-on checks both requirements on the first start of 6.4, and refuses to start without changing your data if they are not met. Restore your backup to go back to 6.3, or turn on the optional `skip_upgrade_check` option to upgrade anyway
  - The firmware upgrade port is now `8044/tcp` (it can no longer share management port `8043`, and v6.4 ignores `8043` in favor of `8044`). Default `upgrade_https_port` has been updated to `8044` for new installs; existing users should update `upgrade_https_port` to `8044` in the add-on configuration and ensure `8044/tcp` is reachable from managed devices
- Add optional `java_max_heap_mb` and `mongodb_cache_gb` add-on options to limit memory usage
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

## Version release 6.2.14.11 2026-07-20

- Updated to Omada version 6.2.14.11

## 6.2.10.17

- Initial release of the HA OS variant.
- Uses MongoDB 7.0 (Ubuntu 22.04 base) to avoid tcmalloc `MmapAligned()` failures
  that occur when running MongoDB 8.0 inside HA OS containers on ARM64 hardware (e.g. Raspberry Pi 5).
