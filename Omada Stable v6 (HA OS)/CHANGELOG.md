# Changelog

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
