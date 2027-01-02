# Changelog

## beta-6.5.0.7 2027-01-02

- Updated to Omada version beta-6.5.0.7
- `WARNING` If you use `enable_hass_ssl`, your certificate must not be expired and must include Extended Key Usage `serverAuth`. Otherwise v6.5 replaces it with its own self-signed certificate. Let's Encrypt certificates are not affected

## beta-6.4.0.55-ha1 2026-12-30

- Check the v6.4 upgrade requirements on the first start, and refuse to start without changing your data if they are not met: your data must come from a fully started v6.3 or later, and no devices may run firmware that 6.4 no longer supports
- Add optional `skip_upgrade_check` add-on option to start anyway. If you already use v6.4 and the check stops the add-on, turn this on

## beta-6.4.0.55 2026-12-29

- Updated to Omada version beta-6.4.0.55 (Release Candidate)
- Add optional `java_max_heap_mb` and `mongodb_cache_gb` add-on options to limit memory usage
- Fix add-on intermittently hanging on stop until it was force-killed, which prevented MongoDB from shutting down cleanly
- Stop the Omada Controller before MongoDB, and force-kill the controller if it has not stopped after 30 seconds

## beta-6.4.0.53 2026-12-16

- Updated to Omada version beta-6.4.0.53 (Release Candidate)

## beta-6.4.0.51 2026-12-12

- Updated to Omada version beta-6.4.0.51

## beta-6.4.0.41-ha3 2026-12-05

- Add configurable `manage_http_port`, `manage_https_port`, `portal_http_port`, and `portal_https_port` add-on options
- Update `healthcheck.sh` to read `manage.https.port` from `omada.properties`

## beta-6.4.0.41-ha2 2026-12-05

- Move `server.log` and `mongod.log` tailing into dedicated S6 services (`log-server` and `log-mongodb`)
- Fix escaped MongoDB URI written to `omada.properties`
- Clean up `install.sh`, `Dockerfile`, and controller classpath handling

## beta-6.4.0.41-ha1 2026-12-05

- Fix S6 startup race condition between MongoDB and Omada Controller (initialize `omada` user, symlinks, and permissions synchronously in `01-omada-init` and wait for MongoDB to accept connections before starting Omada)
- Update healthcheck endpoint from `/login` to `/api/info` (fixes HTTP 404 healthcheck failures in Omada v6.4+)

## beta-6.4.0.41 2026-12-01

- Updated to Omada version beta-6.4.0.41
  - `WARNING` v6.4 adds new upgrade requirements. Read 6.4 - Upgrade Requirements and take a backup before upgrading. In short:
  - `WARNING You must upgrade from v6.3`; 6.2 and older can't upgrade directly
  - Update devices running firmware that 6.4 no longer supports before upgrading, using 6.3. The add-on does not check this for you
  - The firmware upgrade port is now `8044/tcp` (it can no longer share management port `8043`, and v6.4 ignores `8043` in favor of `8044`). Default `upgrade_https_port` has been updated to `8044` for new installs; existing users should update `upgrade_https_port` to `8044` in the add-on configuration and ensure `8044/tcp` is reachable from managed devices
  - External MongoDB must be 4.0 or newer

## beta-6.4.0.33 2026-11-21

- Updated to Omada version beta-6.4.0.33
  - `WARNING` v6.4 adds new upgrade requirements. Read 6.4 - Upgrade Requirements and take a backup before upgrading. In short:
  - `WARNING You must upgrade from v6.3`; 6.2 and older can't upgrade directly
  - Update devices running firmware that 6.4 no longer supports before upgrading, using 6.3. The add-on does not check this for you
  - The firmware upgrade port is now 8044/tcp
  - External MongoDB must be 4.0 or newer

## beta-6.4.0.25 2026-11-16

- Updated to Omada version beta-6.4.0.25
  - `WARNING` v6.4 adds new upgrade requirements. Read 6.4 - Upgrade Requirements and take a backup before upgrading. In short:
  - `WARNING You must upgrade from v6.3`; 6.2 and older can't upgrade directly
  - Update devices running firmware that 6.4 no longer supports before upgrading, using 6.3. The add-on does not check this for you
  - The firmware upgrade port is now 8044/tcp
  - External MongoDB must be 4.0 or newer

## beta-6.3.0.111 2026-10-11

- Updated to Omada version beta-6.3.0.111

## beta-6.3.0.110 2026-09-24

- Updated to Omada version beta-6.3.0.110

## beta-6.3.0.108 2026-09-18

- Updated to Omada version beta-6.3.0.108

## beta-6.3.0.106 2026-09-14

- Updated to Omada version beta-6.3.0.106

## beta-6.3.0.43 2026-08-15

- Updated to Omada version beta-6.3.0.43

## beta-6.3.0.42 2026-08-06

- Updated to Omada version beta-6.3.0.42

## beta-6.3.0.36 2026-08-01

- Updated to Omada version beta-6.3.0.36

## beta-6.3.0.32 2026-07-18

- Updated to Omada version beta-6.3.0.32

## beta-6.3.0.28 2026-07-12

- Updated to Omada version beta-6.3.0.28

## beta-6.2.14.10 2026-07-02

- Updated to Omada version beta-6.2.14.10

## beta-6.2.10.15 2026-04-18

- Updated to Omada version beta-6.2.10.15

## beta-6.2.10.11 2026-04-04

- Updated to Omada version beta-6.2.10.11

## beta-6.2.10.9 2026-03-31

- Updated to Omada version beta-6.2.10.9

## beta-6.2.0.15 2026-03-11

- Updated to Omada version beta-6.2.0.15

## beta-6.2.0.12 2026-02-14

- Updated to Omada version beta-6.2.0.12

## beta-6.1.0.19-ha2 2026-01-26

- Add stop_timeout of 60 seconds and S6_SERVICES_GRACETIME for graceful MongoDB shutdown,
this might be needed for hardware with limited resources.

## beta-6.1.0.19-ha1 2026-01-25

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

## beta-6.1.0.19 2026-01-19

- Updated to Omada version beta-6.1.0.19
  - `WARNING` v6 is a major version please read previous release notes if upgrading from v5

## beta-6.1.0.18 2026-01-10

- Updated to Omada version beta-6.1.0.18
  - `WARNING` v6 is a major version please read previous release notes if upgrading from v5

## beta-6.1.0.17 2026-01-03

- Updated to Omada version beta-6.1.0.17
  - `WARNING` v6 is a major version please read previous release notes if upgrading from v5

## beta-6.1.0.11 2025-12-17

- Updated to Omada version beta-6.1.0.11
  - `WARNING` v6 is a major version please read previous release notes if upgrading from v5

## beta-6.1.0.10 2025-12-12

- Updated to Omada version beta-6.1.0.10
  - `WARNING` v6 is a major version please read previous release notes if upgrading from v5

## beta-6.0.0.24 2025-11-01

- `WARNING` This is a major version upgrade!
  - This needs a clean install from scratch, since the MongoDB database had a major version bump.
  1. Please backup your settings with export function on the `https://<ip-address-or-hostname>:8043/#maintenance` page first.
  1. Then uninstall the Add-On, and choose the option to permanantly remove persistent data.
  1. Now perform a new install of Add-On.
- Updated to Omada version beta-6.0.0.24
- Use a new Ubuntu 24.04 base image. (This is needed for the new MongoDB 8.x version).
- Update mbently submodule to adopt new version 6 changes.
- Add healthcheck for Watchdog functionality.

## beta-6.0.0.23 2025-09-24

- `WARNING` This is a major version upgrade!
  - This needs a clean install from scratch, since the MongoDB database had a major version bump.
  1. Please backup your settings with export function on the `https://<ip-address-or-hostname>:8043/#maintenance` page first.
  1. Then uninstall the Add-On, and choose the option to permanantly remove persistent data.
  1. Now perform a new install of Add-On.
- Updated to Omada version beta-6.0.0.23
- Use a new Ubuntu 24.04 base image. (This is needed for the new MongoDB 8.x version).
- Update mbently submodule to adopt new version 6 changes.
- Add healthcheck for Watchdog functionality.

## beta-5.15.24.17-ha1 2025-06-19

- Updated mbentley submodule

## beta-5.15.24.17 2025-06-19

- Updated to Omada release candidate - version 5.15.24.17

## beta-5.15.24.15 2025-05-31

- Updated to Omada version beta-5.15.24.15

## beta-5.15.24.14 2025-05-15

- Updated to Omada version beta-5.15.24.14

## beta-5.15.20.16 2025-03-20

- Updated to Omada version beta-5.15.20.16

## beta-5.15.20.12 2025-02-28

- Updated to Omada version beta-5.15.20.12

## beta-5.15.20.10 2025-01-25

- Updated to Omada version beta-5.15.20.10

## beta-5.15.8.2-ha2 2025-01-8

- Fix workaround 509 option being unavailable in the home assistant interface.

## beta-5.15.8.2-ha1 2025-01-8

- Add option to use workaround 509 from `mbentley`.
- This also solves the bug that Omada does not start when it has not been set. #73
- Omada is still on the same version: beta-5.15.8.2

## beta-5.15.8.2 2025-01-7

- Updated to Omada version beta-5.15.8.2

## beta-5.15.8.1 2024-12-24

- Updated to Omada version beta-5.15.8.1

## 5.15.6.7 2024-12-12

- Updated to Omada version pre-release 5.15.6.7

## beta-5.15.6.4 2024-11-16

- `WARNING` slug has changed.
  This will make it look like the repository disappeared in HA.
  Please export your configuration and import it again in a new installation.
- Restructured the repostory, mbentley is now a submodule
- Implemented pipeline
- Updated to the upstream version beta-5.15.6.4

## 5.14.32.3 - 2024-11-10

- Upgrade to 5.14.32.3
- Fix SSL configuration
- Fix restoring backup old file structure. Manual backup no longer needed.

## 5.14.32.2 - 2024-09-5

- Updated to the upstream version 5.14.32.2
- fully merged all files (`install.sh`, `entrypoint.sh`, `Dockerfile`)
- only storing essential data (`data` and `logs`) in the persistent `/data` volume

## 5.14.7 - 2024-09-5

- Updated to the upstream version 5.14.30.7

## 5.13.300 - 2023-03-28

- Clean up Dockerfile and scripts
- Fix to make log files persistent

## 5.13.30 - 2023-03-27

- Support for using the SSL certificate from Home Assistant in Omada

## 5.13.3 - 2023-08-31

- Version bump to latest Omada Beta

## 5.9.3 - 2023-08-31

-Fix for the healthcheck Thanks nathanielks!

## 5.9.2 - 2023-04-3

- Updated to 5.9.31 image

## 5.9.1 - 2023-03-11

- Experimental support for AMD64 platforms.
