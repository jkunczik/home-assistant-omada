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

## Version release 6.2.14.11 2026-07-19

- Updated to Omada version 6.2.14.11

## Version release 6.2.10.17 2026-04-30

- Updated to Omada version 6.2.10.17

## Version release 6.2.0.17 2026-04-02

- Updated to Omada version 6.2.0.17

## 6.1.0.19-ha1 2026-01-31

- **Architecture Overhaul:**
  - Complete refactor to use native Home Assistant S6 overlay v3 service supervision.
  - Removed dependency on `mbentley` upstream submodule.
  - Improved process management and reliability.
- **New Features:**
  - Added `show_mongodb_logs` option to debug internal database issues.
  - Added `show_server_logs` option (enabled by default) to control server log verbosity.
  - **Networking:** Enabled `host_network: true` by default to improve device discovery and simplify port management.
- **Fixes & Improvements:**
  - Optimized startup time by checking permissions before applying them.
  - Fixed `UnsatisfiedDependencyException` during boot.
- Add stop_timeout of 60 seconds and S6_SERVICES_GRACETIME for graceful MongoDB shutdown,
  this might be needed for hardware with limited resources.

## Version release 6.1.0.19 2026-01-21

- Updated to Omada version 6.1.0.19
  - `WARNING` v6 is a major version please read previous release notes if upgrading from v5

## Major Version release 6.0.0.25 2025-12-04

- First Omada Controller version 6 release
  - This is a completely separate installation from the old Stable branch
  - To migrate, please make a back up from the old Stable branch and import it here.
  - This new version 6 no longer works on a Raspberry Pi 4, due to the new Mongo DB version being not campatible with that instruction set.
